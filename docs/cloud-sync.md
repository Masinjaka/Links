# Optional cloud sync

Open Settings → Cloud sync → Sign in and enter your email. Appwrite sends a
six-digit sign-in code. Submitting a valid code creates a session for that
address and merges the local library into its account. First-time users follow
the same flow. Returning users can resume a saved session. Signing out
keeps the library available locally and stops syncing. Offline use needs no
account. Use the same account on every device. Signing in with a different
account (or after switching Appwrite projects) merges the whole local library
into that account.

## Build configuration

The existing launch configurations supply public client configuration through
Dart defines:

- `APPWRITE_URL`: Appwrite HTTPS endpoint
- `APPWRITE_PROJECT_ID`: project ID
- `APPWRITE_DB_ID`: database ID
- `APPWRITE_SYNC_TABLE_ID`: optional, defaults to `sync_records`

Use the same defines in release builds. Never embed an Appwrite API key in a
client app. Builds without this configuration continue to work offline.

The connected Rohy project has a `sync_records` table in RohyDB. Its columns are
`ownerId` (varchar, 36), `entityKey` (text), and `payload` (mediumtext), all required,
with an index on `ownerId`. Table permissions grant only `create("users/verified")`.
Row security is enabled. Every row grants read, update and delete only to
`user:<account ID>/verified`. Register each app platform in Appwrite; register the real
web hostname when building the future website. Enable Email OTP under Auth methods.

## Shared protocol for the extension and website

See the [web and extension setup guide](../clients/README.md).

All clients use Appwrite's account sessions and TablesDB. Record IDs are the first
32 lowercase hex characters of SHA-256 of the UTF-8 string
`<account ID>\n<entityKey>` (a literal newline separates the fields).

Each row contains its account ID, entity key and a JSON-encoded payload string:

- `link:<URL>`: the Drift Link JSON fields, excluding local `id` and
  `offlineStatus`, plus sorted `tags` (tag names) and `collections` (collection
  titles). Dates use Drift's default JSON representation, milliseconds since
  epoch. Use the record’s exact `url` as its key and carry the normalized URL separately. Required/default fields are
  defined in `core/database/tables/bookmark_tables.dart`.
- `collection:<title>`: Collection JSON fields excluding the local `id`.
- `preference:theme`, `preference:accent`, `preference:language`: a JSON string
  containing the enum name used by the app's settings providers.
- The exact payload string `null` means a permanent deletion. Keep these rows so
  devices that have been offline can receive deletions.

Links retain notes, favorites, pinning, archive/trash state and metadata. Tags
and collection memberships resolve by name/title, never by device-local IDs.
Downloaded files, preview caches, background tasks and device-local IDs are not
transferred. Collection names currently act as identity; renaming is represented
as deleting the old record and adding the new record.

Sync runs after sign-in, on resume, two seconds after local changes, and every
minute while the app is running. It uploads only changed records and reads all
account records with cursor pagination. It does not run while the app is closed.
For very large libraries, add a server revision cursor before increasing polling
frequency. Tombstones and the local baseline currently grow with library history.

The local baseline is persisted in Drift preferences and never uploaded. An
unsynced local edit wins if both devices changed the same record. Otherwise the
remote version is applied. Changes made during network requests remain pending
for the next sync. Failures preserve local data and retry automatically. Sync is
per-record; other devices may briefly see a partially completed batch, which
converges on a later sync. This is not collaborative editing.

Erasing the local library while signed in propagates bookmark and collection
deletions on the next sync. Signing out first prevents that upload until you
sign in again. The original account binding is retained after local erasure.
