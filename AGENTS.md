# Son Cin contributor guide

## Scope and reference

- This repository is the Haxe/OpenFL port of all seven Son Cin districts. Use the checked-in Director exports in `source-assets/` for authored behavior. See [asset provenance](ASSET-PROVENANCE.md) for their origin.
- Keep the checked-in source assets unchanged during build and test runs.
- Preserve authored Score timing, key-release controls, asset registration points, and F3 trace values. Use the original Director game for side-by-side comparisons when available.

## Code and generated files

- `haxe/src/game/` contains platform-independent rules and models. Keep OpenFL, Lime, and platform conditionals out of it. Use enums for closed sets; preserve the existing Turkish TSV save values and score columns at the storage boundary.
- `haxe/src/Main.hx` is the maintained application entry point. `haxe/src/host/` handles media and storage; `haxe/src/view/` renders state without deciding gameplay rules. Keep native code shared between HashLink and hxcpp unless a backend actually requires different behavior.
- Never edit or commit `haxe/export/`, including Lime's generated `ApplicationMain.hx`. `haxe/assets/` and `dist/` are also generated. Change the maintained source, `haxe/project.xml`, or the scripts in `tools/` instead.
- Install `format` 3.8.0 and run `.\tools\prepare-haxe-assets.ps1` to prepare the checked-in Director exports and WAVs. Builds copy the checked-in cutscenes as loose MP4s.

## Build and verify

- Use the versions in `README.md`: Haxe 4.3.7, OpenFL 9.6.0, Lime 8.4.0, bundled HashLink 1.16.0, and utest 1.13.2.
- Always format Haxe before committing. Install formatter 1.18.0 (`haxelib install formatter 1.18.0`), then run `haxelib run formatter -s haxe` from the repo root. Run `haxelib run formatter -s tools` when changing Haxe build tools. `hxformat.json` excludes generated `haxe/export/` files.
- Run `.\tools\test-haxe.ps1` for rules, profile, and Lingo course checks.
- Use `.\tools\package-haxe.ps1` for the default Windows x64 HashLink and HTML5 packages. `-Target WindowsHxcpp` builds the separate Windows C++ package with MSVC. Run the Windows executable from its extracted folder with the rest of the build files.
- For gameplay, media, or progression integration changes, use the shared campaign driver in `haxe/tests/integration/CampaignSmoke.hx`. Run `.\tools\test-native-campaign.ps1` (HashLink) or add `-Backend Hxcpp`. For the browser, install the Haxe server dependencies in `README.md`, run `.\tools\test-html5-campaign.ps1`, open `http://127.0.0.1:8087/`, and press Enter or click **Başlat** once to unlock media. Keep the test tab visible.
- Campaign runs take several minutes. Report a pass only after the native script exits successfully or the browser reports `data-result="pass"`. Test builds and profiles are isolated from the normal playtest builds and saves. Leave user-stopped servers stopped unless asked to restart them.
- Commit frequently in small, focused changes. Keep unrelated work out of each commit.

## Publishing to GitHub Pages

- GitHub Pages is served from the root of the orphan `pages` branch, not from `master`. Keep generated build output off `master`; the `pages` branch is the exception that holds the deployed HTML5 files directly.
- Rebuild with `.\tools\package-haxe.ps1 -Target HTML5`. Publish the contents of `haxe/export/html5/bin/` (not `dist/SonCin-HTML5.zip` or a nested folder) so `index.html`, `SonCin.js`, and `assets/` sit at the branch root. Add an empty `.nojekyll` file.
- Build the branch in a temporary directory so the working tree stays on `master`: run `git init -b pages`, copy in the build files, commit, and push to `origin`'s URL (`git remote get-url origin`) with `git push <origin-url> pages:pages`. Delete the temporary directory afterward.
- In GitHub, enable publishing under **Settings → Pages → Build and deployment**: choose **Deploy from a branch** and select `pages` / `/ (root)`. The site is published at `https://akgvn.github.io/SonCinHaxe/`.
