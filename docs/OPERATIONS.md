# Operations and health checks

Run the commands from the installation directory (for example `/opt/queuehunter`).

| Task | Command |
|---|---|
| Status | `docker compose -p queuehunter-onprem -f compose.prebuilt.yaml ps` |
| Logs | `docker compose -p queuehunter-onprem -f compose.prebuilt.yaml logs --tail=100 api frontend` |
| Restart | `docker compose -p queuehunter-onprem -f compose.prebuilt.yaml restart` |
| Stop (keeps data) | `docker compose -p queuehunter-onprem -f compose.prebuilt.yaml stop` |
| Start | `docker compose -p queuehunter-onprem -f compose.prebuilt.yaml up -d` |

## Health endpoints

- `GET /healthz` — the web proxy is running.
- `GET /api/license/status` — license state (`active`, `offline_grace`, `inactive` = expired,
  `invalid`, `unavailable`, `unconfigured`), edition and expiry. Share only the fields needed to diagnose the problem.
- `GET /api/config` — which brokers are configured and enabled.

Both containers have Docker health checks; the web container starts after the API is healthy.

## License checks

The API validates the license at start and then once a day. If the license service is
temporarily unreachable, QueueHunter keeps working for up to 3 days after the last successful
check. A Free license key is valid for one year. From 30 days before it expires the UI shows a
notice with a link to the [renewal page](https://queuehunter.com/free-renew.html), and you receive a reminder email 10 days and 1 day
before. Renewal is free and keeps the same key; the installation picks up the new expiry date at its
next daily license check, or at once when you restart the API. An expired key shows the license as
expired and stops showing messages until it is renewed. After you renew an expired key, version 0.1.60
and later notice it within 15 minutes.

## Uninstall

```sh
docker compose -p queuehunter-onprem -f compose.prebuilt.yaml down      # keeps the data volume
docker volume rm queuehunter-onprem_queuehunter-data                  # deletes captured data
```

Then remove the RabbitMQ capture queue, DLX and DLQ (and the Kafka consumer group, if you want)
from your brokers, and delete the installation directory.
