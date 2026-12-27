# Troubleshooting

Start with `docker compose -p "${QH_PROJECT:-queuehunter-onprem}" -f compose.prebuilt.yaml ps` and `docker compose -p "${QH_PROJECT:-queuehunter-onprem}" -f compose.prebuilt.yaml logs --tail=100 api frontend` for a fresh installation. On an upgrade, use the deployed project's original Compose arguments. Redact secrets, URLs containing credentials and message bodies before sharing logs.

| Symptom | Check | Action |
| --- | --- | --- |
| Installer stops after creating `.env` | This is the first run | Set the license key and broker settings in the private file and run the same installer again |
| UI unreachable | Port conflict, firewall, DNS or proxy binding | Verify the published port and open `/healthz` on the same address |
| HTTP 400 for the UI host | `QUEUEHUNTER_ALLOWED_HOSTS` | Add the browser's hostname without scheme or port and recreate the containers |
| RabbitMQ connection is up but no capture | Vhost, source name, account permissions and, on licensed environment editions, plugin identity | Correct the source and verify the broker identity on each node |
| Kafka can connect to bootstrap but not consume | Advertised listeners or topic/group ACLs | Check DNS, TLS trust and ACLs for every broker and the dedicated group |
| License is inactive | Edition, expiry and HTTPS reachability | Check the license status in the UI and use the renewal instructions for your edition |
| API container restarts right after a change in `.env` | API log and the changed setting | Correct the value, for example a `LOG_LEVEL` that is not in capitals, and run `up -d` again |
