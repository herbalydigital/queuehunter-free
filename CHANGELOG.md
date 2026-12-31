# Changelog

Only versions published in this repository are listed. Each entry links to its GitHub release,
which contains the package, its checksum and the software bill of materials.

## [0.1.66](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.66) — 2026-12-31

- Storage view: with a very large message database (measured with 1.5 million messages) the view failed to load, because
  counting the messages took longer than its three-second limit. It now opens and shows the file sizes and the free disk
  space. If the counts cannot be finished in time, the page says that they are incomplete and shows no numbers.
- Smaller databases show the same exact counts as before.
- Updated a package that is used only to build the web interface.
- Upgrades keep your settings and captured messages.

## [0.1.65](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.65) — 2026-12-29

- Check before you upgrade: the capture queue name in `RABBITMQ_MIRROR_QUEUE` (default `queuehunter-capture`) must differ
  from your source queue (`RABBITMQ_SOURCE_QUEUE` or an entry in `RABBITMQ_SOURCES`) and from the dead-letter queue in
  `RABBITMQ_DLQ`. If the capture queue has the same name as one of them, RabbitMQ capture stays off after the upgrade
  until you set a different capture queue name and restart QueueHunter.
- RabbitMQ capture: QueueHunter now refuses such a configuration in the single-queue settings too. Earlier it treated your
  application's queue as its own capture queue: it could take messages from it and try to delete it. The server log names
  the setting to change. Captured messages stay readable meanwhile and Kafka keeps working.
- Message search: if a new search ran out of time before it found its first match, the messages of the previous search
  stayed in the list. A new search now clears them. The page still tells you that the search is not finished and lets you
  continue it.
- Search: a zero byte in one Kafka header no longer hides the headers after it from search. This also works for messages
  captured before the upgrade.
- Upgrades keep your settings and captured messages.

## [0.1.62](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.62) — 2026-12-28

- RabbitMQ capture: after you change the source queue, exchange or routing key, messages of the earlier source are no
  longer stored under the new source's name. QueueHunter removes the old binding from its own copy queue and stores the
  copies still waiting there under the earlier source. Your own queues, exchanges and bindings are not changed.
- Before you upgrade: do not change RabbitMQ sources together with this update. Start the new version once with your
  current sources, then change them. At that first start QueueHunter cannot tell where the copies waiting in its queue
  came from. It stores them under the configured source and logs a warning with their number.
- `RABBITMQ_PREFETCH_COUNT` no longer has an effect: copies are now taken from the copy queue one at a time.
- Upgrades keep your settings and captured messages.

## [0.1.61](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.61) — 2026-12-27

- Search: a Kafka header value that is shown as readable text in the message details can now be found by that text, or by
  a part of it. This also works for messages captured before the upgrade. Earlier only the header name was found.
- Documentation: more detail on operation, log settings and removal, and a corrected offline period. If the license service
  cannot be reached, QueueHunter keeps working for up to 33 days after the last successful check (the guide said 3 days),
  but never past the expiry date of the license.
- No configuration changes are needed. Upgrades keep your settings and captured messages.

## [0.1.60](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.60) — 2026-12-25

- License renewal: when a license has expired or was refused, QueueHunter now checks it again within 15 minutes instead of
  24 hours. After you renew, access returns without restarting the API. A valid license is still checked once a day.
- No configuration changes are needed. Upgrades keep your settings and captured messages.

## [0.1.59](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.59) — 2026-12-24

- API: `GET /api/messages/<broker>` now returns the newest messages of the broker you ask for. Earlier the list could be
  empty when the other broker had more recent messages. The web interface was not affected. The Free history window still
  applies.
- No configuration changes are needed. Upgrades keep your settings and captured messages.

## [0.1.58](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.58) — 2026-12-24

- Kafka capture: a record is now stored once, even if saving its offset and stepping back both fail and the listener
  restarts, or the QueueHunter API restarts between storing the record and saving its offset. This applies to records
  captured after the upgrade. Equal content at another offset is still stored as a separate message.
- No configuration changes are needed. Upgrades keep your settings and captured messages.

## [0.1.57](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.57) — 2026-12-24

- Message details: a JSON message with a very wide array or object (measured with 150,000 items) no longer breaks the
  details view or removes the message list. If a message still cannot be displayed, the details view says so, and the
  list and the Close button keep working.
- No configuration changes are needed. Upgrades keep your settings and captured messages.

## [0.1.56](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.56) — 2026-12-23

- License and environment checks: an error page from a proxy or a wrong route no longer deactivates a valid license.
  QueueHunter treats such an answer as a connection failure: it keeps the license and the offline grace period, and
  checks again soon. Refusals sent by the license service still take effect immediately.
- Security (medium): the API and web images use glibc 2.44-r38 to fix CVE-2026-145112 and CVE-2026-146837. Upgrade both
  images with the included installer.
- No configuration changes are needed. Upgrades keep your settings and captured messages.

## [0.1.55](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.55) — 2026-12-22

- Capture: a message whose correlation or conversation identifier contains an invalid Unicode character no longer
  stops the capture of the messages after it. The message is saved with its original content, without the unusable
  identifier, and shows a warning.
- No configuration changes are needed. Upgrades keep your settings and captured messages.

## [0.1.54](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.54) — 2026-12-20

- The API and web images use glibc 2.44-r34 to fix CVE-2026-136270. Upgrade both images with the included installer.

## [0.1.53](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.53) — 2026-12-17

- Security: the web build uses Vite 8.3.7, which fixes the critical advisory GHSA-p4f5-76q4-ffq7 (Vite 8.3.0 to
  8.3.6).
- The package now includes the current installation guide (`INSTALL.md`), with the version it was built for.
- No configuration changes are needed. Upgrades keep your settings and captured messages.

## [0.1.52](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.52) — 2026-12-14

- RabbitMQ: when the acknowledgement to the broker fails after a message was saved, the message is no longer saved a
  second time. The failure is logged as an acknowledgement failure, not as a database error. Only a failed save is
  retried.
- Message list: when a search reaches its time limit and returns only part of the newest messages, the messages
  between that part and the rows already loaded are no longer skipped. They are still offered for loading.
- The RabbitMQ fix was released as 0.1.51, which was not published here separately.
- Upgrade: `install.sh` now stops the API and backs up its data volumes into `backup-<time>/` in the package
  directory before the new version starts. If the backup fails, the previous version keeps running. Set
  `QH_BACKUP=0` to skip it if you made your own backup. `docs/UPGRADE.md` describes restoring this backup when you
  roll back past a data-format change.
- No configuration changes are needed. Upgrades keep your settings and captured messages.

## [0.1.50](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.50) — 2026-12-13

- Kafka: when a topic is deleted and created again, a quarantined record at the same partition and offset as an
  earlier quarantined record is no longer lost. Both records are kept and can be found. A record that is read again
  is still stored once.
- Message list: with older pages loaded, more than one page of new matching messages between two refreshes no
  longer leaves a gap in the list. The messages in between are loaded. After a burst of more than ten pages, the
  Load older button reaches the rest.
- Also contains the fix of 0.1.49, which was not published here separately.
- No configuration changes are needed. Upgrades keep your settings and captured messages. This release changes how
  quarantined records are stored: to go back to an earlier version, restore the backup you took before upgrading.

## [0.1.48](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.48) — 2026-12-12

- Kafka: a tombstone (a record with a key and no value, for example from a compacted topic or a change-data-capture
  connector) no longer stops capture on its partition. It is stored as a message marked as a tombstone, with its
  topic, partition, offset and key. A key over the metadata limit (256 KiB) is stored as its size and SHA-256.
- Kafka: when only the offset commit fails after a record was saved, the record is no longer stored a second time.
  A record read again after a rebalance, a partition loss or a restart can still be stored twice (Kafka
  at-least-once delivery).
- No configuration changes are needed. Upgrades keep your settings and captured messages, including messages
  stored twice before this release.

## [0.1.44](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.44) — 2026-12-11

- License checks now go only to the QueueHunter license service. The code for the earlier third-party license
  provider has been removed from the application. Installations on 0.1.28 or later keep their license; no new
  activation is needed.
- `KEYGEN_ACCOUNT_ID` and `KEYGEN_ENVIRONMENT` lines left in `.env` are ignored. You can delete them or leave them.
- No other configuration changes are needed. Upgrades keep your settings and captured messages.

## [0.1.43](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.43) — 2026-12-10

- Search runs on the server instead of over the newest 100 messages in the browser. It matches the message
  ID, queue, body, correlation ID, trace ID and headers of every message captured in the last seven days.
  "Load older messages" fetches the next page of results.
- MassTransit: QueueHunter recognises the MassTransit envelope. The trace ID comes from `MT-Activity-Id`,
  the correlation ID from the `CorrelationId` header and the conversation ID from the `ConversationId` header
  or the envelope; the message type is shown as the event label.
- Fix: messages published by .NET RabbitMQ clients, MassTransit included, lost their headers and AMQP
  properties in the message details ("metadata incomplete"). Messages captured from now on keep them.
- No configuration changes are needed. Upgrades keep your settings and captured messages.

## [0.1.41](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.41) — 2026-12-08

- QueueHunter Free is now an annual license instead of a 30-day trial. A new key is valid for one year and
  can be renewed by email at no cost, one year at a time, on the [renewal page](https://queuehunter.com/free-renew.html). An existing key
  can be renewed there too. The license text ([LICENSE.hu.md](LICENSE.hu.md), English translation
  [LICENSE.md](LICENSE.md)) changed accordingly.
- From 30 days before the key expires, the dashboard shows the expiry date with a link to the renewal page.
  The header badge reads "FREE · READ ONLY".
- Messages that said "Free trial" now say "QueueHunter Free". Nothing else changes; upgrades keep your
  settings and captured messages.

## [0.1.40](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.40) — 2026-12-07

- The RabbitMQ capture queue is now limited by default. A newly created capture queue drops its oldest
  copies past 1 GiB (`RABBITMQ_CAPTURE_MAX_MB`), and RabbitMQ deletes it after 7 days without QueueHunter
  consuming (`RABBITMQ_CAPTURE_EXPIRES_HOURS`), so a stopped or removed QueueHunter no longer fills your
  broker. Your publishers are never refused or nacked because of these limits.
- Existing installations: a capture queue created by an earlier version keeps working unchanged and has no
  limits; the log and the RabbitMQ health panel warn about it. Delete it once in RabbitMQ while QueueHunter
  runs to apply the limits ([capture queue limits](docs/CONFIGURATION.md#capture-queue-limits)).
- If the capture queue is deleted while QueueHunter runs, QueueHunter now recreates it and keeps capturing.
- Kafka capture is unchanged. Upgrades keep your existing settings and captured messages.

## [0.1.38](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.38) — 2026-12-05

- Security (high): `cross-spawn` 7.1.1 in the web build (GHSA-w3gc-668g-rf8f).
- Security (low): `minimatch` 11.0.10 in the web build (GHSA-3924-r96c-gp9w).
- No configuration changes are needed. Upgrades keep your existing settings and captured messages.

## [0.1.35](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.35) — 2026-12-03

- Security (critical): `cross-spawn` in the web build (GHSA-ghv9-86vm-4v8m).
- Security (high/medium): `minimatch` 11.0.8 in the web build (GHSA-cf2h-pxjq-68xw, GHSA-c859-jr93-m5j4)
  and OpenSSL 4.0.4 in the application images (CVE-2026-107494, CVE-2026-124709).
- No configuration changes are needed. Upgrades keep your existing settings and captured messages.

## [0.1.29](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.29) — 2026-11-30

- Licensing behind a proxy: the license check uses `HTTPS_PROXY` and `NO_PROXY` again (set them in
  `.env`). Installations that reach the internet only through a proxy can upgrade. Without a proxy
  setting the check connects directly, as in 0.1.28. Only the proxy setting is taken from the
  environment: certificate verification, timeouts and error codes are unchanged; an unreachable
  proxy is handled like an unreachable licensing service (offline grace). Broker connections never
  use the proxy.
- No other configuration changes are needed. Upgrades keep your existing settings and captured
  messages.

## [0.1.28](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.28) — 2026-11-30

- Licensing: the license is now checked with the QueueHunter licensing service at `queuehunter.com`
  instead of a third-party provider. Your existing license key keeps working. The check needs a
  direct outbound HTTPS connection to `queuehunter.com` (it does not use `HTTPS_PROXY` in this
  release); if your firewall only allowed `api.keygen.sh`, allow `queuehunter.com` before upgrading.
  Free stays read-only.
- Message details: Expand all and Collapse all now show when there is nothing left to change.
- Security (medium/low): glibc in the application images (CVE-2026-115819, CVE-2026-100290).
- Apart from the firewall note above, no configuration changes are needed. Upgrades keep your
  existing settings and captured messages.

## [0.1.26](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.26) — 2026-11-26

- Licensing: Free does not register environments with the licensing service. This release ships the
  same licensing code as the Team and Enterprise editions (which now register on start, on broker
  cluster changes and at regular intervals instead of every minute) and keeps Free from ever
  registering.
- Security (medium): libexpat 2.11.0 in the application images (CVE-2026-124317, CVE-2026-128241).
- No configuration changes are needed. Upgrades keep your existing settings and captured messages.

## [0.1.25](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.25) — 2026-11-24

- Fixed: Collapse all in the Message details Payload tree left the top-level object open, so for a
  flat payload the button seemed to do nothing. Collapse all now closes every node, including the
  top level, and it stays collapsed while the dashboard refreshes. Expand all opens every node again.

## [0.1.24](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.24) — 2026-11-24

- Fixed: while the Message details dialog was open, every dashboard refresh added another copy of
  the Payload section and reset the Tree/Text view and expanded nodes. The dialog now shows exactly
  one Payload section, and your view settings stay as you left them while the dashboard refreshes.

## [0.1.23](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.23) — 2026-11-23

- No changes to the Free edition. This release adds the online environment check of the Team and
  Enterprise editions; Free installations do not contact the licensing service for it and need no
  broker plugin.

## [0.1.22](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.22) — 2026-11-23

- Message details are easier to read: the payload comes first, with a collapsible tree view
  (Expand all / Collapse all), a plain text view and one-click copy.
- Broker headers and properties are shown decoded: readable text instead of Base64 where the bytes
  are text, with the raw values still available.

## [0.1.21](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.21) — 2026-11-23

- Fixed: a Kafka or RabbitMQ message that is not valid JSON (binary data or broken UTF-8) no longer
  stops capturing. QueueHunter keeps its original bytes in the new **Capture quarantine** list (up
  to 256 KiB per message, with its size and SHA-256) and continues with the next message.
- The quarantine list shows the broker coordinates, reason and content of each entry. Replaying a
  quarantined message with its original bytes is a write action and needs Team or Enterprise.
- Fixed: any valid JSON value is captured, including very large numbers and deeply nested
  documents.

## [0.1.20](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.20) — 2026-11-23

Includes the Free changes of 0.1.16-tagline.1 to 0.1.19, which were not published separately here.

**Before you upgrade:** if you open QueueHunter through an IP address or host name that is not
listed in `CORS_ORIGINS`, add it to `QUEUEHUNTER_ALLOWED_HOSTS` in your `.env` (comma-separated, no
scheme or port), for example `QUEUEHUNTER_ALLOWED_HOSTS=192.0.2.10,queuehunter.internal`.
Otherwise the page loads but the API answers "Host is not allowed". `localhost` and `127.0.0.1`
always work. Once this setting is present, it replaces the host names taken from `CORS_ORIGINS`,
so list every name you use.

- Security: the web image uses nginx 1.31.9, which fixes the critical nginx vulnerability known as
  "nginx2root". Upgrading is strongly recommended.
- Security: with authentication turned off, the app rejects requests from other sites or through a
  foreign host name (cross-site request and DNS-rebinding protection).
- Security: the web image no longer ships the unused stock nginx configuration, nginx no longer
  reports its version, and the base images were updated to fix known medium-severity issues in
  system libraries.
- Fixed: Kafka broker health no longer stops the API on a new Kafka cluster where no consumer group
  has committed yet; lag that cannot be determined yet is shown as unknown. The API also answers
  the `/readyz` readiness check.
- Improved: scrollbars in message details, payload views, dialogs and tables match the dark
  interface in all major browsers.
- Changed: the app uses the "Message debugging" tagline; the install guide explains that
  `KAFKA_GROUP_ID` must be QueueHunter's own consumer group.
- Third-party notices: each release now lists every GPL, LGPL and MPL component with the public
  location of its source (`queuehunter-free-0.1.20-sources.md`).

## [0.1.16-package-text.1](https://github.com/herbalydigital/queuehunter-free/releases/tag/v0.1.16-package-text.1) — 2026-11-14

First public release of QueueHunter Free.

- Self-hosted RabbitMQ and Kafka message capture, search and payload/header inspection.
- Read-only 30-day trial; recent message history limited to the last 24 hours and 5 events per
  message.
- Non-intrusive capture: a separate RabbitMQ capture queue and an independent Kafka consumer group
  without offset commits.
- Hardened containers: digest-pinned base images, read-only root file systems, non-root API user.
- Installer with checksum verification, private `.env` creation and preserving upgrades with
  rollback image overrides.
