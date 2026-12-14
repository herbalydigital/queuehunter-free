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
printf 'services:
  api:
    image: %s
  frontend:
    image: %s
' "$api_image" "$web_image" > rollback.images.yaml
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
# Owner 2026-12-13: back up every data volume of the API before the new version can migrate it,
# so a rollback past a data-format change restores the matching data (QH_BACKUP=0 skips it).
if [ "${QH_BACKUP:-1}" = 0 ]; then
    echo 'QH_BACKUP=0: no automatic data backup; use your own backup before a rollback.' >&2
else
    volumes=$(docker inspect "$project-api-1" --format '{{range .Mounts}}{{if eq .Type "volume"}}{{.Name}}={{.Destination}} {{end}}{{end}}')
    test -n "$volumes" || { echo 'No Docker volume of the API found to back up; set QH_BACKUP=0 after your own backup.' >&2; exit 1; }
    backup_image=$(docker inspect "$project-api-1" --format '{{.Image}}')
fi
docker load -i images.tar
if [ "${QH_BACKUP:-1}" != 0 ]; then
    backup_dir="$PWD/backup-$(date -u +%Y%m%dT%H%M%SZ)"
    (umask 077; mkdir "$backup_dir")
    "$@" stop api
    for entry in $volumes; do
        if ! docker run --rm --network none --user 0 --volumes-from "$project-api-1"                 --entrypoint /opt/queuehunter/venv/bin/python "$backup_image" -c 'import sys, tarfile
archive = tarfile.open(fileobj=sys.stdout.buffer, mode="w|gz")
archive.add(sys.argv[1], arcname=".")
archive.close()' "${entry#*=}" > "$backup_dir/${entry%%=*}.tar.gz"; then
            "$@" start api
            echo 'Data backup failed; the installation was not changed.' >&2
            exit 1
        fi
    done
    echo "Data backup before the upgrade: $backup_dir"
fi
"$@" up -d --no-deps api frontend
