# Rohy

## Pre-commit checks

From the repository root, enable the tracked Git hook once per clone:

```sh
git config --local core.hooksPath .githooks
```

Run `.githooks/pre-commit` manually to perform the same checks. It checks
staged whitespace and Dart formatting, then analyzes and tests the local
Flutter project using the FVM version in `.fvmrc`.

## Android release signing

Use the upload key registered for Rohy in Play Console. For a new Play app,
generate a private upload key:

```sh
keytool -genkeypair -v \
  -keystore android/upload-keystore.jks \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias upload
```

Copy the signing properties template:

```sh
cp android/key.properties.example android/key.properties
```

Replace the placeholder passwords in `android/key.properties`, then build:

```sh
fvm flutter build appbundle --release
```

The keystore and populated properties file are ignored by Git. Back up the
upload keystore and its credentials securely because future updates must use
the same key.

## Google Play closed testing

The [release workflow](.github/workflows/play-closed-test.yml) runs on pushes
to `main`. It analyzes and tests the Flutter app, signs the Android App Bundle,
and uses Fastlane to publish `com.masinjaka.rohy` to the closed track. Google
Play review and Managed publishing settings control when testers receive it.

1. In Play Console, create or open Rohy and configure Play App Signing. Set
   up a closed testing track and select its countries and testers. If the app
   is new, upload the first signed bundle manually and submit the first
   closed-test release from Play Console. See [Fastlane's first upload requirement](https://docs.fastlane.tools/actions/upload_to_play_store/#quick-start) and the [Play closed testing guide](https://support.google.com/googleplay/android-developer/answer/9845334).
2. Enable the Google Play Android Developer API in Google Cloud. Create a
   service account and download its JSON key. In Play Console under **Users
   and permissions**, grant the service account app access to Rohy with
   **View app information (read-only)** and **Release apps to testing tracks**.
   See the [Google Play Developer API setup guide](https://developers.google.com/android-publisher/getting_started).
3. In GitHub under **Settings → Environments**, create
   `play-closed-testing`. Set its deployment branch to `main` and add the
   environment secrets and variables below. Once configured, push to `main`.
   See [GitHub deployment environments](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments).

### GitHub environment secrets

| Secret | Value |
| --- | --- |
| `PLAY_SERVICE_ACCOUNT_JSON` | Full contents of the Google service account JSON key |
| `ANDROID_KEYSTORE_BASE64` | Base64 of the JKS matching Rohy's Play upload certificate |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password from `android/key.properties` |
| `ANDROID_KEY_ALIAS` | Key alias from `android/key.properties` |
| `ANDROID_KEY_PASSWORD` | Key password from `android/key.properties` |
| `GEMINI_API_KEY` | Optional. The test app's Gemini API key, for AI summaries |

On macOS, `base64 < android/upload-keystore.jks | tr -d '\n' | pbcopy` copies
the encoded keystore for pasting into GitHub. Flutter compiles Gemini defines
into the bundle. Use a test key with appropriate restrictions and quotas.
See [Gemini build configuration](docs/ai-summary.md).

### GitHub environment variables

| Variable | Value |
| --- | --- |
| `PLAY_CLOSED_TRACK` | Optional. Defaults to `alpha`, the standard closed track. For a custom closed track, use its API track ID. |
| `PLAY_VERSION_CODE_BASE` | Optional. Defaults to `0`. If Play already has builds, set this to the highest version code ever uploaded across tracks, as shown under **App bundle explorer**. |
| `APPWRITE_URL`, `APPWRITE_PROJECT_ID`, `APPWRITE_DB_ID` | Optional overrides. The build defaults to the current Rohy Appwrite backend. |
| `APPWRITE_SYNC_TABLE_ID` | Optional override. Defaults to `sync_records`. |
| `GEMINI_MODEL` | Optional override of the app's default Gemini model. |

The Android version code is the base plus 100 times the GitHub workflow run
number plus the attempt number. A retry of the latest run gets a fresh code.
CI keeps the version name from `pubspec.yaml`. After a newer run has deployed,
push a new commit to publish another build. If a manual upload consumes a
higher code, update the base before the next CI deployment.

For local Fastlane use, install the locked gems with Ruby 4.0 and Bundler:

```sh
bundle config set --local path vendor/bundle
bundle install
bundle exec fastlane list
```
