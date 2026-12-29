# Configuration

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
