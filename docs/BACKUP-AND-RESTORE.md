## Backup and restore commands

For the sample fresh Compose project, the API stores its data in `queuehunter-onprem_queuehunter-data`. List the project volumes with `docker volume ls --filter label=com.docker.compose.project=queuehunter-onprem`. Use your project and volume names below. For an upgraded install repeat the original Compose arguments, including any env files and image overrides.

Stop the API so the SQLite database can be read consistently. Run the following commands from the installation directory. The backup directory contains private settings and captured messages.

```sh
umask 077
mkdir -m 700 backup-manual
docker compose -p queuehunter-onprem -f compose.prebuilt.yaml stop api
docker run --rm --network none \
  -v queuehunter-onprem_queuehunter-data:/data:ro \
  -v "$PWD/backup-manual":/backup alpine \
  tar -czf /backup/queuehunter-data.tar.gz -C /data .
docker compose -p queuehunter-onprem -f compose.prebuilt.yaml start api
tar -czf backup-manual/config.tar.gz .env certs
```

Restore into a new volume. Keep the current volume, including any messages received since the backup. Read the tar listing before restoring and choose the matching pre-upgrade data archive when rolling back a migration.

```sh
docker volume create queuehunter-restored
docker run --rm --network none \
  -v queuehunter-restored:/data \
  -v "$PWD/backup-manual":/backup:ro alpine \
  tar -xzpf /backup/queuehunter-data.tar.gz -C /data
```

Create `restore.volume.yaml` in the installation directory with this Compose volume override.

```yaml
volumes:
  queuehunter-data:
    external: true
    name: queuehunter-restored
```

Stop API and frontend. Restore `.env` and `certs/` from the configuration archive if those files changed, then bring up the stack with `-f restore.volume.yaml` last, after existing image overrides. Use `docker compose config --quiet` and verify the data volume, UI and license before returning the restored instance to service.
