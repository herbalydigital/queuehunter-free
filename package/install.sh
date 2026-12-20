#!/bin/sh
set -eu
cd "$(dirname "$0")"
sha256sum -c SHA256SUMS
project="${QH_PROJECT:-queuehunter-onprem}"
if ! docker inspect "$project-api-1" >/dev/null 2>&1; then
    exec sh "$PWD/setup.sh" "$@"
fi
files=$(docker inspect "$project-api-1" --format '{{index .Config.Labels "com.docker.compose.project.config_files"}}')
test -n "$files" || { echo 'An existing customer installation is required.' >&2; exit 1; }
api_image=$(docker inspect "$project-api-1" --format '{{.Config.Image}}')
web_image=$(docker inspect "$project-frontend-1" --format '{{.Config.Image}}')
new_api='queuehunter-api:qh-ddbba3202712-free-own'
new_web='queuehunter-web:qh-ddbba3202712'
set -f
saved_ifs=$IFS
IFS=,
workdir=$(docker inspect "$project-api-1" --format '{{index .Config.Labels "com.docker.compose.project.working_dir"}}')
test -d "$workdir" || { echo 'Existing project directory is unavailable.' >&2; exit 1; }
set -- docker compose --project-directory "$workdir" -p "$project"
env_files=$(docker inspect "$project-api-1" --format '{{index .Config.Labels "com.docker.compose.project.environment_file"}}')
case "$env_files" in ''|'<no value>')
    if [ -f "$workdir/.env" ]; then set -- "$@" --env-file "$workdir/.env"; fi ;;
    *) for env_file in $env_files; do
        test -f "$env_file" || { echo 'Existing environment file is unavailable.' >&2; exit 1; }
        set -- "$@" --env-file "$env_file"
       done ;;
esac
for file in $files; do
    test -f "$file" || { echo 'Existing Compose configuration is unavailable.' >&2; exit 1; }
    set -- "$@" -f "$file"
done
IFS=$saved_ifs
set -- "$@" -f "$PWD/compose.release.yaml"
"$@" config --quiet
# Audit 12-18 F8: one rollback point per upgrade, kept in the project directory. It is written once,
# atomically, before anything changes; a retry of the same interrupted upgrade keeps the original images
# and backup, and another package or a mixed container state stops for a recovery decision.
state_dir="$workdir/.queuehunter-upgrade"
target="$new_api $new_web"
backup_done=
if [ -f "$state_dir/state" ]; then
    recorded() { sed -n "s/^$1=//p" "$state_dir/state"; }
    if [ "$(recorded target)" != "$target" ]; then
        echo "An unfinished upgrade to another package is recorded in $state_dir." >&2
        echo 'Finish or roll back that upgrade with its rollback.images.yaml and backup first, then remove its state file.' >&2
        exit 1
    fi
    source_api=$(recorded source_api)
    source_web=$(recorded source_web)
    if { [ "$api_image" != "$source_api" ] && [ "$api_image" != "$new_api" ]; } ||
       { [ "$web_image" != "$source_web" ] && [ "$web_image" != "$new_web" ]; }; then
        echo "The running containers match neither the recorded starting version nor this package ($state_dir)." >&2
        echo 'A recovery decision is needed before another upgrade attempt.' >&2
        exit 1
    fi
    backup_done=$(recorded backup)
    echo "Resuming the unfinished upgrade recorded in $state_dir; the original rollback point is kept."
else
    (umask 077; mkdir -p "$state_dir")
    printf 'services:
  api:
    image: %s
  frontend:
    image: %s
' "$api_image" "$web_image" > "$state_dir/rollback.images.yaml.tmp"
    mv "$state_dir/rollback.images.yaml.tmp" "$state_dir/rollback.images.yaml"
    printf 'target=%s
source_api=%s
source_web=%s
' "$target" "$api_image" "$web_image" > "$state_dir/state.tmp"
    mv "$state_dir/state.tmp" "$state_dir/state"
fi
cp "$state_dir/rollback.images.yaml" rollback.images.yaml.tmp
mv rollback.images.yaml.tmp rollback.images.yaml
# Owner 2026-12-13: back up every data volume of the API before the new version can migrate it,
# so a rollback past a data-format change restores the matching data (QH_BACKUP=0 skips it).
if [ -n "$backup_done" ]; then
    echo "Keeping the data backup taken before this upgrade: $backup_done"
elif [ "${QH_BACKUP:-1}" = 0 ]; then
    echo 'QH_BACKUP=0: no automatic data backup; use your own backup before a rollback.' >&2
    { cat "$state_dir/state"; printf 'backup=%s
' 'skipped (QH_BACKUP=0, own backup)'; } > "$state_dir/state.tmp"
    mv "$state_dir/state.tmp" "$state_dir/state"
else
    volumes=$(docker inspect "$project-api-1" --format '{{range .Mounts}}{{if eq .Type "volume"}}{{.Name}}={{.Destination}} {{end}}{{end}}')
    test -n "$volumes" || { echo 'No Docker volume of the API found to back up; set QH_BACKUP=0 after your own backup.' >&2; exit 1; }
    backup_image=$(docker inspect "$project-api-1" --format '{{.Image}}')
fi
docker load -i images.tar
if [ -z "$backup_done" ] && [ "${QH_BACKUP:-1}" != 0 ]; then
    backup_dir=$(mktemp -d "$PWD/backup-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX")
    chmod 700 "$backup_dir"
    "$@" stop api
    for entry in $volumes; do
        if ! docker run --rm --network none --user 0 --volumes-from "$project-api-1"                 --entrypoint /opt/queuehunter/venv/bin/python "$backup_image" -c 'import sys, tarfile
archive = tarfile.open(fileobj=sys.stdout.buffer, mode="w|gz")
archive.add(sys.argv[1], arcname=".")
archive.close()' "${entry#*=}" > "$backup_dir/${entry%%=*}.tar.gz"; then
            "$@" start api
            rm -rf "$backup_dir"
            echo 'Data backup failed; the installation was not changed.' >&2
            exit 1
        fi
    done
    echo "Data backup before the upgrade: $backup_dir"
    { cat "$state_dir/state"; printf 'backup=%s
' "$backup_dir"; } > "$state_dir/state.tmp"
    mv "$state_dir/state.tmp" "$state_dir/state"
fi
"$@" up -d --no-deps api frontend
running_api=$(docker inspect "$project-api-1" --format '{{.Config.Image}}')
running_web=$(docker inspect "$project-frontend-1" --format '{{.Config.Image}}')
if [ "$running_api" != "$new_api" ] || [ "$running_web" != "$new_web" ]; then
    echo "The new version is not running; the upgrade stays recorded in $state_dir for a retry or rollback." >&2
    exit 1
fi
mv "$state_dir/state" "$state_dir/completed.state"
echo "Upgrade complete; the rollback point stays in $state_dir/rollback.images.yaml."
