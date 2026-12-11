# Unsigned IPA builder

## Easiest on iPhone (one file)

1. Create a new public GitHub repository (public repos get free macOS build minutes).
2. In the repo, tap Add file, then Create new file. Name it `.github/workflows/build-ipa.yml` and paste the full contents of `all-in-one-build-ipa.yml`. Commit.
3. Optional: add your game by creating a `WebApp` folder with your `index.html`, JS, CSS and images. If you skip this, a placeholder page is used.
4. Open the Actions tab, choose "Build unsigned IPA", and tap Run workflow.
5. When it finishes (about 5 minutes), open the run and download the artifact `GameApp-unsigned-ipa`. Unzip it to get `GameApp-unsigned.ipa`.
6. Sign and install it with your own tool.

## Full project (from a computer)

Upload everything in this folder, including the hidden `.github` folder, to the repo root, then follow steps 4 to 6.

Your game lives in the `WebApp` folder. Keep the entry file named `index.html`.
The app name and bundle ID are set in `project.yml`.
If the build fails, copy the last error lines from the Actions log and send them to Claude.
