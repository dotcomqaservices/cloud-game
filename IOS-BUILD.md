# Dotcom Themes (unsigned IPA)

An iOS app that lets you browse themes, create matching wallpapers and icon packs, and care for a small digital pet. It includes a WidgetKit extension for Home Screen and Lock Screen widgets.

## Build the unsigned IPA

1. Open the repo's Actions tab, choose "Build unsigned IPA", and tap Run workflow. It also runs on every push to `main`.
2. When it finishes (about 5 minutes), open the run and download the artifact `DotcomThemes-build-NUMBER-ipa`. Unzip it to get `DotcomThemes-build-NUMBER.ipa`.
3. The artifact is unsigned. Sign the app and widget extension with your Apple Developer team before installing on a device or submitting to the App Store.

## Customize

Themes (colors) and icon collections are in `Sources/Theme.swift`. The app name and bundle IDs are in `project.yml`.

## App Group and signing

The app and widget share the pet and theme preview through an App Group. Before signing, replace `group.com.example.dotcomthemes` consistently in `Sources/Shared/AppSnapshot.swift`, `Config/GameApp.entitlements`, and `Config/DotcomThemesWidget.entitlements` with an App Group registered to your team. Replace the placeholder bundle IDs in `project.yml` as well, and enable the same App Group for both targets in your Apple Developer account.

The app generates and saves custom icon images but cannot assign them directly to other apps. Use the in-app Icon setup guide and Apple Shortcuts.
If a build fails, copy the last error lines from the Actions log and send them to Claude.
