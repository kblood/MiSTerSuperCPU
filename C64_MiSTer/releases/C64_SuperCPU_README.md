# SuperCPU release builds

Files matching `C64_SuperCPU_*.rbf` in this folder are builds of the
**SuperCPU-enabled fork** of the MiSTer C64 core (65C816/SuperCPU support
always on), from this repository — NOT the vanilla upstream MiSTer C64
core. The other files in this folder (`C64_20*.rbf`, ROMs, disk images,
filter presets) are unmodified upstream MiSTer release assets kept here
as build/test dependencies.

Deploy SuperCPU builds to `/media/fat/_Test/C64.rbf` only. Never copy
them into `/media/fat/_Computer/` — that folder must stay vanilla-only
(see project `CLAUDE.md`).

## C64_SuperCPU_20260908_tested.rbf

- Source: tested May 29 compatibility baseline, restored on 2026-09-08
  (commit `b8f1dd3`, see `docs/compatibility-restoration-20260908.md`).
- SHA-256: `06659c700ee5fdc49bda814692344ed085806984013e781ae41139b8c2d6014d`
- MD5: `d32e783e11852d90aa8c18b4d0a645f3`
- Size: 3,826,236 bytes
- Verified via actual gameplay: Asterix and the Magic Cauldron (T65),
  Wolf3D (SCPU), Doom (SCPU). Short gameplay checks only — not full-game,
  audio, or 20MHz-performance certified. See the doc above for launch
  settings and evidence.
