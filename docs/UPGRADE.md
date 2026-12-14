# Upgrade and rollback

New versions are published as [releases](https://github.com/herbalydigital/queuehunter-free/releases). Read the release notes and the
[changelog](../CHANGELOG.md) first.

## Upgrade

1. Back up the installation ([backup guide](BACKUP-AND-RESTORE.md)).
2. Download the new package and its `.sha256`, verify it and extract it into a **new** directory,
   for example `/opt/queuehunter-0.1.52`.
3. Run the installer from the new directory:
   ```sh
   cd /opt/queuehunter-0.1.52
   sha256sum -c SHA256SUMS
   ./install.sh
   ```
   It finds the running `queuehunter-onprem` project, reuses its Compose files and `.env`
   exactly where they are, loads the new images and replaces only the `api` and `frontend`
   images. Your configuration, data volume, certificates and port stay unchanged. Before the
   switch it writes `rollback.images.yaml` with the previous image tags. It loads the new images,
   stops the API and backs up its data volumes into `backup-<time>/` in the package directory.
   A successful backup is followed by starting the new version. If the backup fails, the previous
   API restarts. Set `QH_BACKUP=0` to skip the backup if you made your own in step 1.
4. Check health, the UI and your brokers ([operations](OPERATIONS.md)).

If your project uses another Compose project name, run `QH_PROJECT=<name> ./install.sh`.

## Rollback

From the new package directory, reuse the same Compose arguments with the rollback override last:

```sh
docker compose -p queuehunter-onprem --project-directory /opt/queuehunter \
  --env-file /opt/queuehunter/.env \
  -f /opt/queuehunter/compose.prebuilt.yaml \
  -f rollback.images.yaml up -d --no-deps api frontend
```

If you roll back past a version that changed the data format, restore the data from before the
upgrade too, or the older API may not start. Stop `api` and `frontend`, restore the volume from
`backup-<time>/<volume>.tar.gz` as in the [restore steps](BACKUP-AND-RESTORE.md#restore), then
run the rollback command above. Data-format changes: Free 0.1.49 (Kafka quarantine).

**Never run `docker compose down -v`** during an upgrade or rollback: `-v` deletes the data volume.
