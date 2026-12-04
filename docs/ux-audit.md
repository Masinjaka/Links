# UX audit — December 2026

Exploratory pass over the mobile app (iPhone 17 Pro Max simulator, signed
out and signed in) and the web client. Each finding lists what a user hit,
the cause, and what changed.

| # | Finding | Cause | Status |
|---|---------|-------|--------|
| 1 | Outline drawn over the sign-in code boxes | The login page's focused input border painted on the hidden code field | Fixed: the hidden field has no decoration |
| 2 | "This library belongs to another account" after signing in | The device refused any account other than its first owner | Fixed: a new account adopts the local library and merges it |
| 3 | Signing in left the user on the code screen | No navigation after verification | Fixed: returns to Settings |
| 4 | Blank screen for seconds when scrolling long lists fast | Per-item entrance animations started late; no skeleton while loading | Fixed: lists are a lazily built carousel with no entrance delay, and a shimmer skeleton while loading |
| 5 | Pinned links and collections not at the top | Sort ignored the pin | Fixed: pinned items always come first (no section labels) |
| 6 | Gibberish descriptions (`Ã©`, `&#8217;`, JSON, script text) | Bodies decoded as UTF-8 regardless of charset; regex meta parsing picked up scripts; entities not decoded | Fixed: charset-aware decoding, real attribute parsing scoped to `<head>`, entity and noise cleanup, display-time cleanup for stored rows |
| 7 | YouTube links saved without title or picture | YouTube serves a consent page to page fetches | Fixed: oEmbed title plus static thumbnail |
| 8 | Adding a link to a video file stalled | Metadata fetch downloaded the whole file | Fixed: only HTML is read, capped at 768 KB |
| 9 | Focused cards showed an empty white box while previews loaded | Plain icon fallback | Fixed: tinted cover with the site icon and domain |
| 10 | Videos could only be opened outside the app | No player | Fixed: YouTube/Vimeo play inline (privacy-enhanced embeds), direct files with the native player |
| 11 | Editing needed ⋯ → Edit → another sheet | Details were read-only | Fixed: title, address, tags and collection are edited in place by tapping the text (no edit icons); ⋯ moved onto the picture |
| 12 | Large, inconsistent buttons | Each screen styled its own | Fixed: one reusable `CompactPillButton` (primary, ink, surface, outline) on every screen; the old `VelocityButton` is removed |
| 13 | No quick way to know what a page says | — | Added: AI TL;DR (Gemini) for signed-in, online users |
| 14 | Android build failed | Core library desugaring missing | Fixed in `android/app/build.gradle.kts` |

## List design

Links and Collections use Flutter's `CarouselView.weightedBuilder` in
vertical mode: native scroll physics with snapping, items built lazily, the
focused card expanded in the middle of the visible area (above the floating
navigation bar) and pills around it. Slot sizes come from
`FocusCarouselLayout`, so the layout adapts to the screen height. Tapping a
pill brings it into focus; tapping the focused card opens it.

Pills get smaller (narrower, fainter, smaller title) the further they are
from the focused card, and the list fades out at its top and bottom. The
focused card's picture colour (`DominantColorCache`, a 20×20 decode,
ignoring black, white and grey) tints that card, reflects on the side of
its two neighbours that faces it, and shades the top and bottom of the
list. Pictures without real colour keep the theme's look.

Bottom sheets have no close button: they close by dragging the handle or
any non-scrolling area down, by pulling a list down past its top
(`SheetPullToDismiss`), or by tapping outside. Link details shows one
summary: the AI TL;DR once generated, the page description until then.

The web client uses the same pattern, horizontally.

## Still open

- The "ROHY" / "COLLECTIONS" headers take about a quarter of the screen; a
  compact header would give the focused card more room.
- Flutter web build fails (`drift` needs its `web` parameter); the web client
  in `clients/web` is unaffected.
- Malagasy strings added in this pass need a native-speaker review.
- Profile "Terminate session" has no action wired (it now shows as
  disabled rather than looking tappable).
