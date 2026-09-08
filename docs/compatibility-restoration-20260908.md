# Tested compatibility baseline restored on September 8, 2026

This branch restores the tracked project snapshot from `b37bb8db862c24821ac96f8c1e9e870d7636e042` (May 29) in a new commit after `3b12b6b68115a67aeaa873bb3aa4a4f9c259e01a`. No previous commits were removed or rewritten. The only additions to that snapshot are this note and the restoration notice in CLAUDE.md. The restored build inputs exactly match the independently built and tested source.

## Validation

A clean default-debug Quartus 17.0.2 build completed successfully with positive reported setup/hold slack. Each target passed two fresh MENU -> core/image reloads with actual gameplay:

| Game | CPU mode | Verified |
|---|---|---|
| Asterix and the Magic Cauldron | T65 | Start, movement, adjacent village screens |
| Wolf3D | SCPU | New Game, turning, walking, ammunition decrease |
| Doom | SCPU | New Game, turning, walking, ammunition decrease |

These are short gameplay checks, not whole-game, audio, physical power-cycle, or 20 MHz performance certification. Native games remain slow. Doom reached its title at the 300-second checkpoint in both clean runs. Wolf3D reached setup around 210 seconds, title at 300, and demo/menu by 420.

Tested RBF SHA-256: `06659c700ee5fdc49bda814692344ed085806984013e781ae41139b8c2d6014d` (3,826,236 bytes; MD5 `d32e783e11852d90aa8c18b4d0a645f3`). Rebuild with `.\build_c64.ps1 -UseWindowsQuartus`.

## Launch settings and current rig

The development rig is **192.168.50.131**; older documents/scripts in the restored snapshot may still refer to .130. Keep the shared-rig ownership checks and deploy C64 test builds only to `/media/fat/_Test/C64.rbf`.

Tests used PAL, 16 MiB REU, C128 turbo setting with 4x selection, and joystick swap enabled. On the tested physical 0810:e501 controller this routes to C64 port 2; fire is Linux button 289. Exact 16-byte C64.cfg values:

- Wolf3D/Doom: `08400000004062000000840000000000`
- Asterix: `08400000004062000000800000000000`

Use verified original REU images. Local `games/C64/wolf3d.reu` and `games/C64/doom.reu` were test-pattern data, not valid game images. Verified originals have SHA-256:

- Wolf3D: `b5cda89cfc4f97e42476c9a7955333d4d75ca48a6a1944f85c9a124cb33e3857`
- Doom: `402506c12d065c233b310a713e803a01d200e79940f7147ed75154fd3a92b7e5`
- Both original loader.prg files: `2ed98f8c8739f2a287097af937f3aeb1cf19d80cd9b185aa0d05030073a7f597`

## Preserved work and evidence

On the recovery machine, `C:\LLM\C64\MiSTerSuperCPU-recovery-20260908` contains the tested binary, source ZIP, original game files, launch driver, per-run manifests, screenshots, and detailed review. README.md explains reproduction; evidence.html provides the screenshot gallery.

The previous branch tip remains at `backup/pre-compatibility-restore-20260908`. Pre-restoration local changes are saved in root stash `065e24d1165649f9478ab5fdbb94b07571731ce2`; the nested `tools/kick-c64-dead-test` repository has stash `6a59f9ac5638d91eae269336953e8e1258c4a099`. Fresh patches, an untracked-file ZIP, and files exposed by the older ignore rules are preserved under `git-restore/` in that recovery directory. The separate 1541ultimate dependency checkout is retained in place and locally ignored.

The local generated C64.rbf outputs have been replaced with the tested binary; previous outputs are backed up. The MiSTer test slot already contains that same binary. The rig was released at MENU with its pre-test configuration restored, so use the settings above when reproducing gameplay.
