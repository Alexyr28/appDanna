# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A Flutter app (`memories_for_her`, titled "Para Danna") — a personal gift built as a scrapbook for someone named Danna: a home cover page dedicated to her ("Bailarina del sur": her name, a photo, her own phrase, quick links to each section), her gallery (a graffiti street wall: her dance art, "tu otra tú", and a chest of shared memories), Spotify playlist links, a letter, and an International Women's Day tribute screen. All in-app copy is in Spanish. This is a personal/sentimental project, not a product — changes should preserve the tone and content of the existing text unless the user explicitly asks to change the message itself.

## Commands

Standard Flutter workflow (no custom scripts/Makefile):

```
flutter pub get                 # install dependencies
flutter run -d chrome           # run locally (web is the deployed target)
flutter run                     # run on a connected device/emulator
flutter analyze                 # static analysis (uses analysis_options.yaml + flutter_lints)
flutter test                    # run tests
flutter test test/widget_test.dart   # run a single test file
flutter build web                # production web build, outputs to build/web
```

Note: `test/widget_test.dart` is still the default Flutter counter-app template and does not match `MyApp`'s actual UI (it looks for a `+` icon and numeric counter that don't exist) — it will fail if run as-is. Treat it as unmigrated boilerplate rather than a spec of real behavior.

## Deployment

The git repo root is the parent folder (`D:/Alexyr/appDanna`), not this Flutter project; CI workflows under the repo root use `working-directory: memories_for_her`.

- **GitHub Pages (primary CI deploy):** `../.github/workflows/deploy-gh-pages.yml` runs on push to `main` and builds with Flutter 3.35.5 using `flutter build web --release --base-href "/<repo-name>/"`. `web/index.html` must keep `<base href="$FLUTTER_BASE_HREF" />` so that flag can replace it. Don't hardcode a base href there.
- Firebase Hosting, project `memoriesforher-7d411` (`.firebaserc`), serving the Flutter web build.
- `firebase.json` serves `build/web` as a single-page app (all routes rewrite to `/index.html`).
- `memories_for_her/.github/workflows/firebase-hosting-pull-request.yml` sits below the git root, so GitHub Actions never picks it up. It is effectively inert. It would deploy a preview channel on PRs via `FirebaseExtended/action-hosting-deploy`, and its build step (`run build`) is a placeholder from the Firebase CLI generator, not an actual Flutter build command — a real deploy needs `flutter build web` to run first.
- Deploy manually with `firebase deploy` after `flutter build web` if needed.

## Architecture

```
lib/
  main.dart              # MyApp + MainScreen shell (theme wiring, tab switching, nav bar)
  constants.dart         # AppColors, AppTexts, GalleryPhoto/TimelineItem/SongLink — all content & color tokens
  theme/
    app_theme.dart       # AppTheme.light() ThemeData + headingFont/scriptFont/body/caption styles
    app_motion.dart       # shared animation durations/curves (AppMotion.*)
    app_spacing.dart      # AppSpacing (gutters, radii, nav-bar clearance) + PageColumn
  letters/               # letter_crypto.dart (encrypt/decrypt) + encrypted letter constants
  screens/                # one file per bottom-nav tab
    home_screen.dart
    gallery_screen.dart     # wall + Tu arte / Tu otra tú / El baúl
    playlists_screen.dart
    letter_screen.dart
    women_day_screen.dart
  widgets/                # shared building blocks reused across screens
    decorative_header.dart   # plain large-title area; gradient banner when gradientColors given
    section_title.dart       # iOS-style large title: icon tile + title + secondary subtitle
    decorative_accent_row.dart  # hairline/heart accent row + HeartDivider
    content_card.dart        # white card, soft two-layer shadow, no border by default
    shimmer_image.dart       # shimmer placeholder + tap-to-fullscreen photo (FullScreenPhoto.open)
    andean_pattern_divider.dart # CustomPainter row of chakana-style stepped diamonds (Andean accent)
    graffiti_accents.dart    # BrushUnderline (marker stroke) + SpraySplatter (spray dust) painters
    tag_signature.dart       # TagSignature: her graffiti tag as a small signature at the end of sections
    animated_nav_bar.dart    # AnimatedNavBar (dark concrete strip, spray on active tab) + NavBarItemData
    wall_background.dart     # blue-grey concrete wall painter (gallery backdrop)
    paste_up_photo.dart      # photo pasted up like a street poster: tilt, tape, spray outline + drips
    vault_chest.dart         # "El baúl": drawn chest whose lid swings open to reveal the memories
    cassette_tape.dart       # Music section as a cassette taped to the wall (tap: reels spin, list unfolds)
    song_list_reveal.dart    # SongSectionReveal: heading + cassette + unfolding title list (opens Spotify)
    wall_heading.dart        # WallHeading: marker section heading for the wall screens
```

- **`lib/constants.dart`** is the single source of truth for content and color tokens: `AppColors` (**blue only** — it's Danna's favorite color; every screen uses blues plus the iOS neutrals `cream`/`surface`/`darkText`/`secondaryText`/`separator`. Don't introduce other hues; the one deliberate exception is the lilac `dannaAmor*.png` illustrations on Women's Day, shown as-is as paste-ups), `AppTexts` (every string shown in the UI), and the data models `GalleryPhoto` / `TimelineItem` / `SongLink`. **When asked to edit any visible text, color, add a memory/timeline entry, or add a song, edit this file** — not the screen widgets.
- **`lib/theme/app_theme.dart`** builds the real `ThemeData` (`ColorScheme` seeded from `AppColors.accentBlue`, `textTheme` via `google_fonts`). The visual style is iOS-like ("Apple, con cariño"): Inter everywhere (`AppTheme.headingFont`, `.body`, `.caption`), and `AppTheme.scriptFont` (Dancing Script) only for tender accents (e.g. the chest's intro note). Screens do `AppTheme.headingFont.copyWith(...)` rather than raw `fontFamily` strings (fonts are loaded at runtime via the `google_fonts` package, not bundled `.ttf` files or an HTML `<link>` tag — this works uniformly across web/Android/iOS/desktop).
- **`lib/theme/app_motion.dart`** holds shared animation timing (`AppMotion.fast/base/slow`, `.curve`, `.staggerStep`) — reuse these instead of introducing new magic-number durations when adding animations.
- Animations use the `flutter_animate` package (`.animate().fadeIn().slideY(...)` etc.) for entrance/staggered effects.

Key patterns to follow when extending this app:
- Screens are added as entries in `MainScreen._screens` in `main.dart` plus a matching `NavBarItemData` in `_navItems` and `AppTexts.nav*` label. `HomeScreen` gets `onNavigate` to switch tabs from its quick-link list — keep its tab indices in sync if you reorder screens.
- The app title (`AppTexts.appTitle`) also lives in `web/index.html` (`<title>`, meta tags) and `web/manifest.json`; change all three together.
- Photo assets live in `assets/images/` and must be declared under `flutter: assets:` in `pubspec.yaml` (already globbed as `assets/images/`) — adding new files to that folder doesn't require a pubspec change, but referencing them does (`Image.asset('assets/images/...')`).
- Gallery content: `AppTexts.artPhotos` (her dancing) and `AppTexts.otherSelfPhotos` are `GalleryPhoto(image, caption)`; the chest's memories are chronological `TimelineItem`s in `AppTexts.vaultItems`. Captions must not name third parties or their @handles. New photos go straight into `assets/images/` (the pubspec glob isn't recursive), EXIF-transposed and downscaled to ~1600 px long side (camera originals are 2–3 MB); the SDC camera's EXIF clock is wrong (2013), so don't trust it for dates; songs are `SongLink(title, spotifyUrl)` — title only, no emoji or description — in two Music sections: `AppTexts.memorySongs` ("Recuerdos de ti") and `AppTexts.danceSongs` ("Para bailar"); each section is one cassette that unfolds its title list (both start closed); a section with no songs is hidden. Opened via `url_launcher`.
- New headers/cards should reuse `DecorativeHeader`/`SectionTitle`/`ContentCard`/`DecorativeAccentRow` from `lib/widgets/` rather than hand-rolling another gradient `Container` — that duplication is exactly what those widgets were extracted to eliminate.
- `ShimmerImage` provides the loading shimmer, keeps the photo's natural aspect ratio, and opens it full-screen on tap — reuse it for any new image display rather than a raw `Image.asset`.
- The `Scaffold` uses `extendBody: true` under a translucent `AnimatedNavBar`, so every scrollable screen must end with `AppSpacing.navBarClearance` of bottom padding and wrap content in `PageColumn` (responsive gutters + centered max width).
- Colors: `brightBlue` is the warm accent (hearts, script text), `softBlue`/`iceBlue` are soft fills, `accentBlue`/`deepBlue`/`lightBlue` the core tones. Use `.withValues(alpha:)`, not the deprecated `.withOpacity`.
- In `flutter_animate` chains, don't name a widget field `animate` — it shadows the `.animate()` extension.
- Graffiti touches (she loves graffiti) sit on top of the clean iOS base — keep them as accents, not a full graffiti theme: `AppTheme.graffitiFont` (Permanent Marker) is for titles only (`SectionTitle` applies it with `BrushUnderline` + `SpraySplatter` unless given a custom `titleStyle` or `graffiti: false`). Every tab (Home, Gallery, Music, Letter, Women's Day) sits on `WallBackground` — Home shows her photo as a `PasteUpPhoto` and the section links as taped stickers — and `AnimatedNavBar` is a dark `deepBlue` concrete strip with a spray glow and marker label on the active tab; the Letter is "written on the wall" — title/signature in `graffitiFont`, body in `AppTheme.handFont` (Caveat), never Permanent Marker for long text. Women's Day follows the same wall style: illustrations as `PasteUpPhoto`s, the message in `handFont` with `SprayHeart`, no intro overlay. The Letter is behind a sentimental password (`AppTexts.letterPassword`, compared ignoring case/whitespace); the unlock flag is a file-level `ValueNotifier` in `letter_screen.dart` because `MainScreen` rebuilds screens on each tab switch, so it survives tab changes but resets on reload. It's not real security — the value ships in the public JS bundle.
- The Letter tab shows envelopes ("Tus cartas"), newest first; each letter has its own lock and `_letters` in `letter_screen.dart` lists them. Letter 2 ("Perdón y gracias") is **really encrypted**: `lib/letters/letter_two.dart` holds only AES-256-GCM ciphertext (PBKDF2-SHA256 key from the normalized password, see `lib/letters/letter_crypto.dart`); its password and plaintext are in no file. To add or regenerate an encrypted letter, write the text to a file **outside the repo**, run `dart run tool/encrypt_letter.dart <file> <password> <constName> > lib/letters/<name>.dart`, then delete the text file. Never commit the plaintext, and never put words of an encrypted letter in code (highlight/sign-off paragraphs are picked by position from the end for that reason).
- Her tag (reads "Urqu", her artist name — use that as its semantic label) is a blue `#1B3A5F` transparent PNG in **two places**: `assets/images/tag_urqu.png` (Flutter: Home title, `TagSignature`) and `web/tag_urqu.png` (the HTML loading screen in `web/index.html`, shown before Flutter assets exist). Regenerate both together if it changes.
