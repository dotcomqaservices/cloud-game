# Dotcom Themes

An iOS theme studio for creating coordinated wallpapers, icon packs, and a small Home Screen and Lock Screen companion pet.

## Features

- Browse and search 31 built-in art-directed themes across warm, cool, floral, cosmic, desert, pastel, and geometric collections, or make and save a custom theme.
- Preview and save matching Lock Screen and Home Screen wallpapers.
- Browse icon collections, choose individual symbols, and save a coordinated icon pack to Photos.
- Follow the in-app setup guide to assign custom icons with Apple Shortcuts.
- Name, feed, and play with Theme Pet. Add its WidgetKit widget to the Home Screen or Lock Screen.
- Use the Dotcom.qa orbital mark as the app icon.

## Build

The `Build unsigned IPA` GitHub Actions workflow generates the Xcode project with XcodeGen, builds the app and widget extension, and uploads an unsigned IPA artifact.

## Signing before device or App Store use

The repository uses placeholder bundle identifiers and the App Group `group.com.example.dotcomthemes`. Replace these with identifiers registered to your Apple Developer team in `project.yml`, `Sources/Shared/AppSnapshot.swift`, and both files in `Config/`. Enable the same App Group for the app and widget targets, then sign both targets with that team. The Actions artifact is unsigned and is not App Store-ready.

## iOS behavior

iOS does not let third-party apps replace system icons or wallpapers directly. Dotcom Themes creates the images; users apply wallpapers in Photos and custom app icons through Apple Shortcuts.
