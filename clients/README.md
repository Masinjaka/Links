# Rohy on the web

Run the Next.js app with Node.js from the repository root:

```sh
npm ci --prefix clients/web
npm run dev --prefix clients/web
```

Open http://localhost:3000. The TypeScript Next.js app opens a local library that
works without an account. Use Links, Collections, Settings and Profile to manage
the library. Sign in with the same email address as mobile to upload local
changes and merge the account's library. In Flutter, Settings → Cloud sync →
Sync now refreshes immediately.

The web app includes link editing, notes, tags, favorites, pins, collections
and collection membership, multi-selection, archive, trash, restore, permanent
deletion, undo for bulk link changes, search, advanced filters and sorting,
CSV export/import, tag management, profile metrics, and appearance/language
preferences. English, French and Malagasy follow the app's existing strings.
The UI uses the app's Nunito/Oswald fonts and accent colors.

IndexedDB stores the library and pending changes. A service worker caches the
application shell so an installation that has loaded online can reopen offline.
Offline copies use extracted article text stored on this browser. Save offline
from link details to download a copy. Browser storage can be cleared by the user
or evicted by the browser, so account sync and CSV export provide backups.

The small Next.js preview endpoint fetches public HTTP/HTTPS pages, extracts
preview metadata and readable text, and bounds redirects, time and page size.
It pins DNS-resolved public addresses for requests and rejects local/private
network targets. JavaScript-rendered or protected pages may not expose article
text to this endpoint. The remaining account and database calls use Appwrite.

The defaults use Rohy's existing Appwrite project. For a different environment,
set `NEXT_PUBLIC_APPWRITE_URL`, `NEXT_PUBLIC_APPWRITE_PROJECT_ID`,
`NEXT_PUBLIC_APPWRITE_DB_ID`, and optionally
`NEXT_PUBLIC_APPWRITE_SYNC_TABLE_ID` in `clients/web/.env.local`. Register the
web hostname in Appwrite and enable Email OTP. In production, use an Appwrite
API domain under the same parent domain as the website for session cookies.
Only Appwrite's public project configuration ships to the browser. The user's
session and row permissions authorize access to their bookmarks.

## Load the extension

- **Chrome, Edge, Brave:** Open the browser's extensions page, enable developer
  mode, and use **Load unpacked** to select `clients/extension`.
- **Firefox:** Open `about:debugging#/runtime/this-firefox`, choose **Load
  Temporary Add-on**, and select `clients/extension/manifest.json`.
- **Safari:** Use Xcode's Safari Web Extension converter to package
  `clients/extension` in the Safari app wrapper. Build and enable it in Safari
  settings for local testing. Signing and distribution are separate steps.

Set the web app URL in the extension settings when using a hosted URL. Open a
web page, click the extension, then choose **Open in Rohy**. Confirm with
**Save bookmark** in Rohy. The extension needs temporary access to the
current tab and stores only the configured website address. The selected
page URL and title are passed in the destination URL fragment and saved
through the web app's signed-in session.

The Next.js app uses Appwrite directly. Appwrite Functions can host Node.js
logic later for jobs that need secrets or server-side access, such as fetching
and processing link previews. See the [shared mobile sync protocol](../docs/cloud-sync.md).

## Verification

```sh
npm run typecheck --prefix clients/web
npm test --prefix clients/web
npm run build --prefix clients/web
cd clients/web
npx playwright install chromium
npm run test:e2e
```

Browser tests run an isolated preview on port 3100 and simulate Appwrite
responses. They cover guest persistence, collections, notes, bulk actions and
undo, CSV, preferences, email-code sign-in upload, sign-out, offline reopening,
and offline reading. Shared bookmark fixtures also have a Flutter import test.
The web and mobile sync implementations use the same keys and tombstones.
Unsynced local changes win a record conflict. A local library stays bound to
the first account used for sync.
