# Operations and health checks

Run the commands from the installation directory. They use the project name of a new installation. If yours differs, set it first with `export QH_PROJECT=your-project`. After an upgrade, repeat the project's original Compose files and add `compose.release.yaml` from the new release last.

| Task | Command |
|---|---|
| Status | `docker compose -p "${QH_PROJECT:-queuehunter-onprem}" -f compose.prebuilt.yaml ps` |
| Logs | `docker compose -p "${QH_PROJECT:-queuehunter-onprem}" -f compose.prebuilt.yaml logs --tail=100 api frontend` |
| Restart | `docker compose -p "${QH_PROJECT:-queuehunter-onprem}" -f compose.prebuilt.yaml restart` |
| Stop (keeps data) | `docker compose -p "${QH_PROJECT:-queuehunter-onprem}" -f compose.prebuilt.yaml stop` |
| Start, or apply a changed `.env` | `docker compose -p "${QH_PROJECT:-queuehunter-onprem}" -f compose.prebuilt.yaml up -d` |

`restart` keeps the settings the containers were created with. Use the `up -d` command after editing `.env`.

For more detail in the API log, set `LOG_LEVEL=DEBUG` in `.env`, run `up -d` and reproduce the problem. The value must be `DEBUG`, `INFO`, `WARNING` or `ERROR` in capitals; the API does not start with any other spelling. Debug logs can contain message data, so redact them before sharing and set the level back to `INFO` afterwards.

## Health endpoints

- `GET /healthz`: the web proxy is running.
- `GET /api/license/status`: license state (`active`, `offline_grace`, `inactive` = expired or refused, `invalid`, `unavailable`, `unconfigured`), edition and expiry. Share only the fields needed to diagnose the problem.
- `GET /api/config`: which brokers are configured and enabled.

Both containers have Docker health checks. The web container starts after the API is healthy.

## License checks

The API checks the license at start and then once a day. If the license service cannot be reached, QueueHunter retries every 15 minutes and keeps working from its last successful check for up to 33 days, but never past the expiry date of the license.

A Free license key is valid for one year. From 30 days before it expires the UI shows a notice with a link to the [renewal page](https://queuehunter.com/free-renew.html), and you receive a reminder email 10 days and 1 day before. Renewal is free and keeps the same key. The installation picks up the new expiry date at its next daily check, or at once when you restart the API. After the expiry date capture stops and messages are not shown until you renew. An installation with an expired key checks again every 15 minutes, so a renewal takes effect without a restart.

## Uninstall

Make a [backup](BACKUP_AND_RESTORE.md) first if you may need the captured messages again. The second command deletes them permanently.

```sh
docker compose -p "${QH_PROJECT:-queuehunter-onprem}" -f compose.prebuilt.yaml down
docker volume rm "${QH_PROJECT:-queuehunter-onprem}_queuehunter-data"
```

Then delete the capture queue in RabbitMQ (`queuehunter-capture` unless you changed `RABBITMQ_MIRROR_QUEUE`, plus each `queuehunter-capture.<queue>` with several sources) and the Kafka consumer group used only by QueueHunter. Delete the exchange and queue named in `RABBITMQ_DLX` and `RABBITMQ_DLQ` only if no other application uses them. Finally remove the installation directory, which holds your license key and broker credentials in `.env`.
