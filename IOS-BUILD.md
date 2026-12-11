# Dotcom Themes (unsigned IPA)

An iOS app that lets you pick a theme and saves matching wallpapers and icon packs to Photos, with a tab menu, a custom theme builder, and wallpaper and icon options. The Help screen in the app explains how to apply them with Shortcuts.

## Build the unsigned IPA

1. Open the repo's Actions tab, choose "Build unsigned IPA", and tap Run workflow. It also runs on every push to `main`.
2. When it finishes (about 5 minutes), open the run and download the artifact `DotcomThemes-build-NUMBER-ipa`. Unzip it to get `DotcomThemes-build-NUMBER.ipa`.
3. Sign and install it with your own tool.

## Customize

Themes (colors) and the icon symbols are at the top of `Sources/Theme.swift`. The app name and bundle ID are in `project.yml`.
If a build fails, copy the last error lines from the Actions log and send them to Claude.
