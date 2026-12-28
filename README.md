# Son Cin — Adalar playtest

This Haxe/OpenFL build covers the first district (Adalar), including Çaylak and Uzman difficulty, the original menus, saved profiles, and the intro, fall and win cutscenes. Clearing Adalar banks the score and advances the saved profile to the next district; **Yeni Oyun** resets the run so you can replay Adalar.

## Play

- **Windows x64:** Extract `dist/SonCin-Adalar-Windows-x64.zip` and double-click `SonCin.exe` in the extracted folder. Keep the entire folder together. If you launch from PowerShell or create a shortcut, set the working directory to the folder containing `SonCin.exe` and `hlboot.dat`.
- **Browser:** Serve the contents of `dist/SonCin-Adalar-HTML5.zip` over HTTP, open `index.html` through that server, and click **Başlat**.
- Click or press **Esc** or **Enter** to skip the intro. Choose **Jenerik** in the main menu to replay it.
- Select **Başlat**, then **Oyna** (or press Enter twice from the main menu).
- Release **↑**, **←**, or **↓** to jump. Lit arrows show which moves are legal; the animation also determines when a move is accepted. **Space** uses a shield, **P** pauses, **S** toggles music, and **Esc** opens the exit prompt. **F3** shows the Director Score and input state.
- Double-click a player's name in the profile list to rename it. Saves are separate from LÖVE: the native build uses `menu-players.tsv` under Lime's per-user application storage directory in `soncin-haxe/`; the HTML5 build uses local storage on its current origin.

## Build

Use Haxe **4.3.7**, OpenFL **9.6.0**, Lime **8.4.0** (including HashLink **1.16.0**), Node.js and FFmpeg. The rules tests use utest **1.13.2**. From PowerShell at the repository root:

```powershell
haxelib install lime 8.4.0
haxelib install openfl 9.6.0
haxelib install utest 1.13.2
npm ci --prefix tools/matte-baker
.\tools\prepare-haxe-assets.ps1
.\tools\test-haxe.ps1
.\tools\package-haxe.ps1
```

Asset preparation reads the checked-in Director exports and original audio from `source-assets/`. See [asset provenance](ASSET-PROVENANCE.md) for their origin. `-SourceDir` can point to an alternate directory with the same layout. The script bakes sprite transparency and converts original music to Ogg Vorbis for native and MP3 for HTML5. It only writes to `haxe/assets/`.

The build copies five pre-encoded cutscenes from `source-assets/video/` to `assets/video/` as loose MP4s, so the browser loads each clip when it starts.

The Windows executable is also available directly in `haxe/export/hl/bin/`. For a local browser build:

```powershell
npx --yes http-server@14.1.1 haxe/export/html5/bin -a 127.0.0.1 -p 8085
```

Open `http://127.0.0.1:8085/`. The bundled Atkinson Hyperlegible font is licensed under the [SIL Open Font License](tools/fonts/OFL.txt).
