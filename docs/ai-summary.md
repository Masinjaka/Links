# AI TL;DR

Link details can summarize a page with Gemini (`gemini-4-hydrogen`, free
tier, URL context tool). It is available only to signed-in users, needs a
connection, and stores the result with the link (`link_previews.ai_summary`)
so it is generated once and readable offline. Summaries follow the app
language.

## Build configuration

The key is injected at build time from Infisical (secret `GEMINI_API_KEY`):

```bash
brew install infisical/get-cli/infisical
infisical login
infisical init        # once, links the repo to the Infisical project
scripts/flutter_with_secrets.sh run -d <device>
scripts/flutter_with_secrets.sh build ipa --release
INFISICAL_ENV=prod scripts/flutter_with_secrets.sh build appbundle
```

The script passes the key through a private temporary
`--dart-define-from-file`, so it never appears on the command line. Optional
`GEMINI_MODEL` overrides the model. Builds without the key show "AI summaries
aren't available in this build" and everything else works.

## Security note

A `--dart-define` value is compiled into the app binary and can be extracted
from a released build. Restrict the key in Google Cloud (Generative Language
API only, iOS bundle ID / Android package + SHA-1 restrictions, quota caps).
For production, prefer calling Gemini from an Appwrite Function that checks
the user's session, so the key never ships in the client.
