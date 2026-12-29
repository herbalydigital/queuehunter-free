# Install QueueHunter Free

Verified for: Free 0.1.65 (2026-12-29)

Free uses an annual license, valid for one year, renewable by email. Request it from [QueueHunter](https://queuehunter.com/) and follow the email confirmation to obtain the package and key. Free is read-only. You can inspect captured messages and the last 24 hours of history (up to five events per message). There is no sign-in. Renew using the link in your license email before the expiry date so broker capture can continue.

## Before you start

Use a 64-bit x86 Linux host with a supported Docker Engine and the Compose v2 plugin. The installation validation host runs Docker Engine 28.1.1 and Compose 2.35.1. The installer uses `docker compose` and needs an account that can access the Docker daemon. Root access is needed on broker hosts only if you install packages or the RabbitMQ plugin there. Check the client, server and Compose versions with `docker version` and `docker compose version`.

Allow at least 2 vCPUs, 4 GiB RAM and 10 GiB of free disk for a small deployment. These are starting allocations. Size the data volume separately for the message rate, payload size and retention window you expect. Docker needs space for the extracted archive and the previous images during an upgrade.

Allow the API to reach the configured RabbitMQ AMQP listener (usually 5672 or 5671 with TLS), the management API when used (usually 15672 or 15671), or the advertised Apache Kafka listeners (commonly 9092). Allow HTTPS egress to the QueueHunter licensing service and your identity provider where applicable. Users reach the local UI port (default 5173), or the HTTPS proxy on 443. Keep the API container's port 8000 private. Check DNS and firewall rules from the Docker network as well as the host.

Use a dedicated broker account. For RabbitMQ, create the application exchange and source queue before starting QueueHunter. In the RabbitMQ management UI, choose the correct virtual host, create the exchange under Exchanges and the source under Queues, then bind the queue with the intended routing key. Set the same exchange, queue and routing key in QueueHunter. It verifies the exchange and source and creates its own bound copy queue. Grant configure permissions for capture queues and bindings, read permissions for the captures and their source, and write permissions for replay destinations where replay is enabled. Limit the permissions to the intended virtual host and resources. Use the `management` tag only if QueueHunter uses the management HTTP API. For Kafka, grant topic read/describe and group read for a dedicated group. Grant write only for an edition and topic on which you intend to replay. Configure the broker as described in the [Kafka guide](#apache-kafka).

## Download and verify the archive

Download the release and its `.sha256` file. Keep both in the same directory. With the published version substituted in the filenames, run the following commands.

```sh
archive=queuehunter-free-0.1.65.tar.gz
sha256sum -c "$archive.sha256"
mkdir queuehunter-free-0.1.65
tar -xzf "$archive" -C queuehunter-free-0.1.65
cd queuehunter-free-0.1.65
sha256sum -c SHA256SUMS
```

Stop if either checksum fails. The archive has the image bundle `images.tar`, the release manifest `qh-release.json`, `env.example`, the scripts `install.sh` and `setup.sh`, `compose.prebuilt.yaml` for a new installation and `compose.release.yaml` for upgrades. Keep the extracted directory in a permanent location so future updates can find the original Compose files. Store optional broker TLS material under `certs/` and allow only the necessary accounts to read it, including API UID 10001. Keep `.env` private (mode `0600`).

## Configure and start

1. Run `./install.sh` once. It creates `.env` from `env.example` with private file permissions and stops for configuration.
2. Edit `.env` locally. Set `LICENSE_KEY` to your own key, enable at least one broker and fill its connection and source settings. Keep the key and any passwords out of command history. Restrict `PORT` and `QUEUEHUNTER_ALLOWED_HOSTS` before starting.
3. Run `./install.sh` again. It verifies the package files and loads and starts the included API and frontend images. Startup depends on the image load, hardware and broker and license reachability. Wait for healthy containers before opening the UI.
4. Check `docker compose -p "${QH_PROJECT:-queuehunter-onprem}" -f compose.prebuilt.yaml ps`. Open `http://localhost:5173/healthz` and then `http://localhost:5173/` on the host if you kept the default port. Check the license status and capture one synthetic message from each configured source.

## Environment settings

The installer uses the sample assigned to your selected profile. The defaults column below shows the value in that sample. Blank entries usually require a value only when their broker or sign-in provider is enabled. Keep credentials and key files private. A sample path inside the container is relative to the mount described in `certs/README.md`.

| Variable | Required | Default | Purpose | Example |
| --- | --- | --- | --- | --- |
| `APP_ENV` | Keep default | `production` | Runtime mode for the API | `production` |
| `API_PORT` | Keep default | `8000` | Internal API listener. Compose uses 8000 | `8000` |
| `PORT` | Optional | `5173` | Published UI port, optionally with a local bind address | `127.0.0.1:5173` |
| `QUEUEHUNTER_ALLOWED_HOSTS` | For external hostnames | `localhost,127.0.0.1` | Host header allowlist without scheme or port | `queuehunter.example.com` |
| `POLL_INTERVAL_SECONDS` | Optional | `2` | Interval between source health polls | `15` |
| `CORS_ORIGINS` | For an external browser origin | `http://localhost:5173` | Browser origins allowed to call the API | `https://queuehunter.example.com` |
| `QUEUEHUNTER_DB_PATH` | Keep default | `./data/messages.db` | Message database path within the API container | `/var/lib/queuehunter/messages.db` |
| `LICENSE_KEY` | Yes | (blank) | Key supplied by QueueHunter | `<license-key>` |
| `LICENSE_DATA_DIR` | Keep default | `./data` | Persistent license and state directory | `/var/lib/queuehunter` |
| `RABBITMQ_URL` | For RabbitMQ | (blank) | AMQP connection URI including the encoded virtual host | `amqps://<user>:<password>@rabbit.example.com:5671/%2F` |
| `RABBITMQ_SOURCE_QUEUE` | For one RabbitMQ source | (blank) | Queue selected for inspection | `orders.dead-letter` |
| `RABBITMQ_DECLARE_SOURCE_QUEUE` | Optional | `false` | Allows QueueHunter to declare a missing source queue | `false` |
| `RABBITMQ_MIRROR_QUEUE` | Optional | `queuehunter-capture` | Name of the queue used for mirrored capture | `queuehunter-capture` |
| `RABBITMQ_CAPTURE_EXCHANGE` | Optional | `customer-existing-exchange` | Exchange feeding the capture queue | `orders.events` |
| `RABBITMQ_CAPTURE_EXCHANGE_TYPE` | Optional | `fanout` | Type of the existing exchange used for capture | `topic` |
| `RABBITMQ_CAPTURE_ROUTING_KEY` | Optional | (blank) | Routing key or pattern for the capture binding | `orders.#` |
| `RABBITMQ_DLX` | Optional | `queuehunter.capture.dlx` | Dead-letter exchange for the capture configuration | `orders.dlx` |
| `RABBITMQ_DLQ` | Optional | `queuehunter-capture-dlq` | Queue used with the dead-letter configuration | `orders.dlq` |
| `RABBITMQ_PREFETCH_COUNT` | Optional | `10` | Maximum unacknowledged deliveries per consumer. Free ignores it and takes one copy at a time | `50` |
| `DB_RETRY_ATTEMPTS` | Optional | `3` | Number of retry attempts on transient database writes | `5` |
| `DB_RETRY_DELAY_SECONDS` | Optional | `1` | Delay between database write retries | `0.2` |
| `KAFKA_BOOTSTRAP_SERVERS` | For Kafka | (blank) | Comma-separated bootstrap host and port pairs | `kafka.example.com:9092` |
| `KAFKA_TOPIC` | For one Kafka source | (blank) | Topic to capture | `orders.events` |
| `KAFKA_GROUP_ID` | Optional | (blank) | Dedicated consumer group for QueueHunter | `queuehunter-inspect` |
| `KAFKA_SECURITY_PROTOCOL` | With TLS or SASL | `PLAINTEXT` | Security protocol accepted by the listener | `SASL_SSL` |
| `KAFKA_SASL_MECHANISM` | With SASL | (blank) | Broker-supported SASL mechanism | `SCRAM-SHA-256` |
| `KAFKA_SASL_USERNAME` | With password-based SASL | (blank) | Kafka principal | `queuehunter-reader` |
| `KAFKA_SASL_PASSWORD` | With password-based SASL | (blank) | Kafka principal password | `<broker-password>` |
| `KAFKA_SSL_CA_LOCATION` | With private broker CA | (blank) | Path of the Kafka CA bundle inside the API container | `/run/certs/kafka-ca.pem` |
| `RABBITMQ_ENABLED` | For RabbitMQ | `true` | Enable RabbitMQ capture | `true` |
| `KAFKA_ENABLED` | For Kafka | `true` | Enable Kafka capture | `true` |
| `RABBITMQ_DOCKER_URL` | Optional | (blank) | Override for the RabbitMQ URI as seen from Compose | `amqp://<user>:<password>@rabbit.example.com:5672/%2F` |
| `KAFKA_DOCKER_BOOTSTRAP_SERVERS` | Optional | (blank) | Alternate bootstrap list inside Compose | `kafka.example.com:9092` |
| `RABBITMQ_CAPTURE_MAX_MB` | Optional | `1024` | Disk cap per capture queue in MiB. Zero disables the limit | `1024` |
| `RABBITMQ_CAPTURE_EXPIRES_HOURS` | Optional | `168` | Idle lifetime of an unused capture queue in hours. Zero disables expiry | `168` |
| `LOG_LEVEL` | Optional | `INFO` | API log detail in capitals: `DEBUG`, `INFO`, `WARNING` or `ERROR` | `INFO` |

## Apache Kafka

QueueHunter staging coverage includes Kafka 3.7 and 3.9.1. Test against the broker and security protocol you intend to use before promoting a new configuration.

1. Get the broker bootstrap addresses, network access and trust roots from your Kafka administrator. Set `KAFKA_ENABLED=true` and list the bootstrap addresses in `KAFKA_BOOTSTRAP_SERVERS`. Set broker retention on the broker and choose a separate storage retention policy in QueueHunter. Check that every hostname advertised by Kafka can be resolved and reached from the QueueHunter API container.
2. Select a topic with `KAFKA_TOPIC` or use `KAFKA_TOPICS` when your edition exposes it. Assign QueueHunter its own group with `KAFKA_GROUP_ID` or leave the setting empty for a dedicated generated group. Keep your capture isolated and never reuse an application's consumer group.
3. For an encrypted connection use `KAFKA_SECURITY_PROTOCOL=SSL`, or `SASL_SSL` with `KAFKA_SASL_MECHANISM`, `KAFKA_SASL_USERNAME` and `KAFKA_SASL_PASSWORD`. For example, choose `SCRAM-SHA-256` only when your broker is configured for it, put `queuehunter-reader` in the username field and set the password from your secret store. Place the CA under `certs/` and use the CA field named in the environment table. PLAINTEXT is appropriate only for a trusted test network.
4. Allow the principal to read and describe the topic and read its own consumer group. If you enable replay, grant write on the designated destination. Send one synthetic message and confirm it is visible in QueueHunter. Apache Kafka's `kafka-consumer-groups.sh --bootstrap-server kafka.example.com:9092 --describe --group queuehunter-capture --command-config client.properties` shows broker-reported lag when that group has committed offsets. Lag is the difference between the partition's latest offset and the group's committed offset. QueueHunter's capture may leave offsets uncommitted, so use its source status and message counts to verify capture.

See the [Apache Kafka ACL reference](https://kafka.apache.org/44/security/authorization-and-acls/) for assigning these permissions.

## Network exposure and HTTPS

Set `PORT=127.0.0.1:5173` in `.env` when the proxy runs on the same host. Set `QUEUEHUNTER_ALLOWED_HOSTS` to the names that users type and `CORS_ORIGINS` to the allowed browser origins, with scheme and port where needed. Restrict access to the intended network at the proxy or firewall. Never expose it directly to the internet. An installation with sign-in disabled gives anyone who can reach the UI the edition's available message actions. Use an authenticated proxy or a private network for these installations.

Example Nginx server on the same host as QueueHunter. Replace the example hostname and certificate paths with your own.

```nginx
server {
    listen 443 ssl;
    server_name queuehunter.example.com;
    ssl_certificate /etc/ssl/queuehunter/fullchain.pem;
    ssl_certificate_key /etc/ssl/queuehunter/privkey.pem;
    location / {
        proxy_pass http://127.0.0.1:5173;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto https;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

Validate the proxy syntax with `nginx -t`, reload it and open the HTTPS URL. Confirm that the UI and `/healthz` respond through the proxy. Use `AUTH_COOKIE_SECURE=true` when sign-in is enabled and served through HTTPS.

## RabbitMQ capture queue limits

QueueHunter's capture queue keeps collecting copies while QueueHunter does not consume them
(stopped, removed, or without a valid license). Each newly created capture queue is therefore
limited: at `RABBITMQ_CAPTURE_MAX_MB` (default 1024) the oldest copies are dropped, without
refusing or nacking your publishers and without dead-lettering them; after
`RABBITMQ_CAPTURE_EXPIRES_HOURS` (default 168) without a QueueHunter consumer, RabbitMQ deletes
the queue and QueueHunter creates it again at start. With several queues each one has its own limit.

A capture queue created by an earlier version is used unchanged and may have no limit; the log
and the RabbitMQ health panel warn about it. After upgrading, delete it once in RabbitMQ while
QueueHunter runs (for example `rabbitmqctl delete_queue queuehunter-capture`, and each
`queuehunter-capture.<queue>` with several queues); QueueHunter recreates it with the limits
within seconds. Copies still waiting in it are lost; captured messages already stored stay.

## Operations and health checks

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

### Health endpoints

- `GET /healthz`: the web proxy is running.
- `GET /api/license/status`: license state (`active`, `offline_grace`, `inactive` = expired or refused, `invalid`, `unavailable`, `unconfigured`), edition and expiry. Share only the fields needed to diagnose the problem.
- `GET /api/config`: which brokers are configured and enabled.

Both containers have Docker health checks. The web container starts after the API is healthy.

### License checks

The API checks the license at start and then once a day. If the license service cannot be reached, QueueHunter retries every 15 minutes and keeps working from its last successful check for up to 33 days, but never past the expiry date of the license.

A Free license key is valid for one year. From 30 days before it expires the UI shows a notice with a link to the [renewal page](https://queuehunter.com/free-renew.html), and you receive a reminder email 10 days and 1 day before. Renewal is free and keeps the same key. The installation picks up the new expiry date at its next daily check, or at once when you restart the API. After the expiry date capture stops and messages are not shown until you renew. An installation with an expired key checks again every 15 minutes, so a renewal takes effect without a restart.

### Uninstall

Make a [backup](#backup-and-restore-commands) first if you may need the captured messages again. The second command deletes them permanently.

```sh
docker compose -p "${QH_PROJECT:-queuehunter-onprem}" -f compose.prebuilt.yaml down
docker volume rm "${QH_PROJECT:-queuehunter-onprem}_queuehunter-data"
```

Then delete the capture queue in RabbitMQ (`queuehunter-capture` unless you changed `RABBITMQ_MIRROR_QUEUE`, plus each `queuehunter-capture.<queue>` with several sources) and the Kafka consumer group used only by QueueHunter. Delete the exchange and queue named in `RABBITMQ_DLX` and `RABBITMQ_DLQ` only if no other application uses them. Finally remove the installation directory, which holds your license key and broker credentials in `.env`.

## Upgrade, backup and rollback

1. Verify and extract the new archive into its own permanent directory. Record the original Compose project name and the paths to its configuration files and private `.env`. Save the Compose files, `.env`, TLS files and a copy of the licensing/data backup in a restricted location.
2. Before upgrading, add `QUEUEHUNTER_ALLOWED_HOSTS` to existing configurations that do not already set it. Run `QH_PROJECT=your-project ./install.sh` from the new archive using the existing project name. The installer finds the original Compose and env files, loads the new images, stops the API and writes each API volume to `backup-<time>/<volume>.tar.gz`. After backup it starts the API and frontend with the new image override. Schedule an interruption while the API is stopped. Use `QH_BACKUP=0` only after taking a consistent backup yourself.
3. Verify `docker compose ps` with the original project and Compose files plus the new `compose.release.yaml`. Open the UI, confirm the license and check capture on each configured source with a sample message. Retain the old release directory and backups until the new release is accepted.
4. `install.sh` records the starting images and the data backup once per upgrade in the project's `.queuehunter-upgrade/` directory. If an upgrade is interrupted, run the same package again: it keeps the original rollback point and backup. Another package, or containers that match neither version, stop the upgrade until the recorded one is finished or rolled back.
5. To roll back, use the same project, env and Compose arguments with `rollback.images.yaml` last, after all image overrides. If the upgrade migrated data, stop the API and frontend and restore the old volume backups before bringing up the old images. Restore to a new volume first and inspect the archive and ownership, then point the Compose project to the restored volume. Keep the post-upgrade volume until the restored instance is checked. Do not remove application volumes during an upgrade.

The Kafka quarantine storage change shipped in Free 0.1.49, Team 0.1.43, Business 0.1.51 and Enterprise 0.1.53. Use the backup from before crossing one of these versions if rolling back across it.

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

## Troubleshooting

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
