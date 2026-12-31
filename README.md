# QueueHunter Free

Search captured RabbitMQ and Apache Kafka messages in one read-only dashboard.
QueueHunter stores the messages on your own server.

[**Try the live demo**](https://queuehunter.com/demo/) · [Get a free license](https://queuehunter.com/#pricing) · [Download](https://github.com/herbalydigital/queuehunter-free/releases/latest) · [Quick start](#quick-start)

## A missing confirmation email

The customer paid for `order-1042`. Searching the sample data for that order ID finds
`payment.accepted` in Kafka and a confirmation request in RabbitMQ with an empty `email` field.

![Sample data in QueueHunter Free. The RabbitMQ confirmation request has an empty email address. The Kafka payment event has the same order ID.](docs/images/message-search.png)

[Investigate a missing invoice in your browser](https://queuehunter.com/#console) using sample data.

## What Free captures

| Source | How it works |
| --- | --- |
| RabbitMQ | A separate capture queue receives copies from the exchange. Your application keeps its own queue. |
| Kafka | QueueHunter uses its own consumer group and reads without committing offsets. |

Search the last **7 days** of captured messages by ID, payload or header. Open **Details**
to inspect broker metadata and up to 5 history events per message from the last 24 hours.

Free is **read-only**. It cannot edit, replay or delete messages on your brokers.
The live demo also shows features outside Free, including related messages, full history,
consumer group lag and queue health.

## Quick start

| [![Order 1042, sample data](docs/images/missing-email.jpg)](https://queuehunter.com/videos/introducing-queuehunter/) | [![QueueHunter Free on Linux](docs/images/free-setup.jpg)](https://queuehunter.com/videos/getting-started-free/) |
| --- | --- |
| [Trace an order · 1:07](https://queuehunter.com/videos/introducing-queuehunter/) | [Install Free · 3:40](https://queuehunter.com/videos/getting-started-free/) |

The setup video uses Free 0.1.62. Use the filenames below for the current release.

Requirements: Linux x86-64, Docker Engine with Docker Compose v2, outbound HTTPS for license
validation and network access to your brokers. See [system requirements](docs/SYSTEM-REQUIREMENTS.md).

1. [**Request a free license key**](https://queuehunter.com/#pricing) by email. The key is valid for one year.
   You can renew it by email at no cost. No payment details are required.
2. **Download** `queuehunter-free-0.1.66.tar.gz` and its `.sha256` from the
   [latest release](https://github.com/herbalydigital/queuehunter-free/releases/latest), then verify and extract it:
   ```sh
   sha256sum -c queuehunter-free-0.1.66.tar.gz.sha256
   mkdir -p /opt/queuehunter && tar -xzf queuehunter-free-0.1.66.tar.gz -C /opt/queuehunter
   cd /opt/queuehunter
   ```
3. **Create your private configuration** (the first run only creates `.env` and stops):
   ```sh
   ./install.sh
   ```
4. **Edit `.env`:** set `LICENSE_KEY` and the broker(s) you want to observe
   ([configuration guide](docs/CONFIGURATION.md)).
5. **Start QueueHunter:**
   ```sh
   ./install.sh
   ```
6. Open `http://<server>:5173/`. For access from other machines, put QueueHunter behind an HTTPS
   reverse proxy ([installation guide](docs/INSTALL.md#network-exposure-and-https)).

## Documentation

- [Installation](docs/INSTALL.md)
- [Configuration](docs/CONFIGURATION.md)
- [Upgrade and rollback](docs/UPGRADE.md)
- [Backup and restore](docs/BACKUP-AND-RESTORE.md)
- [Operations and health checks](docs/OPERATIONS.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [System requirements](docs/SYSTEM-REQUIREMENTS.md)
- [Network access and data handling](docs/NETWORK-AND-PRIVACY.md)
- [Changelog](CHANGELOG.md)

The [`package/`](package/) folder mirrors the installer scripts and Compose files of the current
release, so you can review them before downloading. Always install from the release archive,
which also contains the container images and the checksums.

## Support

- **Bugs and questions:** open an [issue](https://github.com/herbalydigital/queuehunter-free/issues/new/choose), or use the bug report
  form on [queuehunter.com](https://queuehunter.com/).
- **Security issues:** please do not open a public issue; see [SECURITY.md](SECURITY.md).
- Never include license keys, passwords, tokens, private keys or production message contents in
  issues, logs or screenshots.

See [SUPPORT.md](SUPPORT.md) for what to include in a report.

## License

QueueHunter Free is free of charge but proprietary, **not open source**. Use is governed by the
[QueueHunter Free License](LICENSE.md) (Hungarian governing text: [LICENSE.hu.md](LICENSE.hu.md)).
The source code is not published. The container images include third-party open-source
components under their own licenses; see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

QueueHunter is not affiliated with or endorsed by the RabbitMQ or Apache Kafka projects.
RabbitMQ is a trademark of Broadcom; Apache Kafka is a trademark of the Apache Software Foundation.
