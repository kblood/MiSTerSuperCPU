# C64 fork RBF build archive

| Built (UTC)        | Branch              | SHA        | MD5 (short) | Subject                                    | Dirty |
|--------------------|---------------------|------------|-------------|--------------------------------------------|-------|
| 20260905 071950 | milestone-b-cdc-rew | cc8c8ef258 | 16a65d5f    | debug(scpu): add SG: read-snoop on SuperRA | yes   |
| 20260828 000823 | milestone-b-cdc-rew | cc8c8ef258 | aec2df5c    | debug(scpu): add SG: read-snoop on SuperRA | yes   |
| 20260827 230717 | milestone-b-cdc-rew | 17c70c77ab | c2f05f0f    | test(wolf3d): VICE oracle peek at bank $00 | yes   |
| 20260827 222135 | milestone-b-cdc-rew | 902d949f6b | ded4a1b7    | test(wolf3d): VICE oracle peek at bank $00 | yes   |
| 20260827 214007 | milestone-b-cdc-rew | 94aeef4b6e | d0cff601    | debug(wolf3d): SD: 4-entry write-history r | yes   |
| 20260827 205937 | milestone-b-cdc-rew | 0c94e844e2 | e69dc373    | debug(wolf3d): SC: write-snoop on bank $00 | yes   |
| 20260827 203504 | milestone-b-cdc-rew | 4e27ef8fb5 | 36d227a2    | debug(wolf3d): SB: P-register + next-2-PC  | yes   |
| 20260827 200703 | milestone-b-cdc-rew | e0002c22b2 | 414b8199    | debug(wolf3d): VICE disasm of bank $80:$00 | yes   |
| 20260827 192236 | milestone-b-cdc-rew | 76280d01a0 | ee87aa69    | debug(wolf3d): add WB:/WB2: raw-byte instr | yes   |
| 20260827 182041 | milestone-b-cdc-rew | 8090d734e9 | 4a74d9ec    | test(scpu): add GHDL bench for dirty-D_IN  | yes   |
| 20260827 172247 | milestone-b-cdc-rew | 03a0da1899 | 4ac69286    | fix(tools): lorenz_run.py respects MISTER_ | yes   |
| 20260827 165944 | milestone-b-cdc-rew | 03a0da1899 | 27b93572    | fix(tools): lorenz_run.py respects MISTER_ | yes   |
| 20260827 143931 | milestone-b-cdc-rew | 5814d9022f | 11360e3a    | chore(builds): 45th-pass Wolf3D freeze bui | yes   |
| 20260826 192459 | milestone-b-cdc-rew | 6cf0532687 | 0a445f55    | debug(wolf3d): 45th-pass PE/P9 PC capture  | yes   |
| 20260826 185204 | milestone-b-cdc-rew | 30908e87c1 | 22200a6b    | debug(wolf3d): 44th-pass W3 write-bus snoo | yes   |
| 20260826 181943 | milestone-b-cdc-rew | f09041044c | 79b4b26d    | debug(wolf3d): 43rd-pass RB2/D2 snoops con | yes   |
| 20260826 162534 | milestone-b-cdc-rew | fe1b700eab | 047d7459    | debug(wolf3d): 41st-pass write-bus-gated s | yes   |
| 20260826 155227 | milestone-b-cdc-rew | ced62738f2 | 72301a2e    | debug(wolf3d): 40th-pass raw byte dump at  | yes   |
| 20260826 142604 | milestone-b-cdc-rew | cb9ded1f4e | dcecf7d5    | debug(wolf3d): 39th-pass UART snoop — IN | yes   |
| 20260826 132240 | milestone-b-cdc-rew | 71a009d9a1 | 689383b9    | debug(scpu): snoop Wolf3D freeze-loop STA  | yes   |
| 20260826 124622 | milestone-b-cdc-rew | 5faee26dcf | de0e3e2a    | debug(scpu): snoop Wolf3D freeze-loop comp | yes   |
| 20260826 084608 | milestone-b-cdc-rew | 3d65cd5102 | 0d36ee0c    | debug(scpu): snoop Wolf3D freeze-loop comp | yes   |
| 20260826 081405 | milestone-b-cdc-rew | 0e48c028d0 | b1ebe567    | debug(scpu): add always-live current-opcod | yes   |
| 20260826 073453 | milestone-b-cdc-rew | 1fb08c7b5c | 9b1ddfaf    | debug(scpu): latch JSR-ring snapshot at la | yes   |
| 20260826 064338 | milestone-b-cdc-rew | f0a8c57b65 | 3a9dc98c    | debug(scpu): extend Wolf3D trace ring to 4 | yes   |
| 20260825 144154 | milestone-b-cdc-rew | 44149e4187 | 2510cae5    | debug(scpu): add screen-RAM write observer | yes   |
| 20260825 140802 | milestone-b-cdc-rew | e40158ff88 | 7d220521    | debug(scpu): retarget Wolf3D trace-ring tr | yes   |
| 20260825 122412 | milestone-b-cdc-rew | ffb9cfac5e | f083798c    | debug(scpu): extend Wolf3D trace ring with | yes   |
| 20260825 115933 | milestone-b-cdc-rew | effeb35e6b | 297ad0e1    | chore(builds): archive build 54c56e9 (Wolf | yes   |
| 20260825 070708 | milestone-b-cdc-rew | 54c56e9467 | f37d560d    | debug(scpu): display bank nibble of trace- | yes   |
| 20260824 220551 | milestone-b-cdc-rew | 6ad4329543 | 9706e1fb    | debug(scpu): capture last-read $07B9 skip- | yes   |
| 20260824 190826 | milestone-b-cdc-rew | 766ea80a5b | 7122dadd    | debug(scpu): capture loader.prg's JML($04F | yes   |
| 20260824 184119 | milestone-b-cdc-rew | f4047c6ae5 | ebf11686    | debug(scpu): call_depth_maxabs + P65C816 v | yes   |
| 20260824 175426 | milestone-b-cdc-rew | b5281c996e | 31b238a0    | debug(overlay): add IV=## IRQ-vector-fetch | yes   |
| 20260824 165217 | milestone-b-cdc-rew | b5281c996e | 6ef9eab8    | debug(overlay): add IV=## IRQ-vector-fetch | yes   |
| 20260824 153838 | milestone-b-cdc-rew | b5281c996e | a00ffaaf    | debug(overlay): add IV=## IRQ-vector-fetch | yes   |
| 20260824 141829 | milestone-b-cdc-rew | b5281c996e | 38c70d87    | debug(overlay): add IV=## IRQ-vector-fetch | yes   |
| 20260824 133546 | milestone-b-cdc-rew | 0ba2e88f27 | d99e7379    | debug(overlay): Wolf3D wild-jump probe fie | yes   |
| 20260824 125057 | milestone-b-cdc-rew | 0ba2e88f27 | 08db60a5    | debug(overlay): Wolf3D wild-jump probe fie | yes   |
| 20260824 120832 | milestone-b-cdc-rew | a6d837511c | 1dbbb8d6    | debug(overlay): Wolf3D write-attribution b | yes   |
| 20260824 113536 | milestone-b-cdc-rew | a6d837511c | 4868f4cc    | debug(overlay): Wolf3D write-attribution b | yes   |
| 20260824 104840 | milestone-b-cdc-rew | f219567fd1 | f4723998    | docs(c64u): correct 65C816 core provenance | yes   |
| 20260824 094017 | milestone-b-cdc-rew | f219567fd1 | 4a8b73ba    | docs(c64u): correct 65C816 core provenance | yes   |
| 20260824 082359 | milestone-b-cdc-rew | f219567fd1 | 1b4f84fd    | docs(c64u): correct 65C816 core provenance | yes   |
| 20260824 063430 | milestone-b-cdc-rew | f219567fd1 | 19a971b2    | docs(c64u): correct 65C816 core provenance | yes   |
| 20260822 191915 | milestone-b-cdc-rew | f219567fd1 | b4f4709d    | docs(c64u): correct 65C816 core provenance | yes   |
| 20260822 190154 | milestone-b-cdc-rew | f219567fd1 | ca8a2158    | docs(c64u): correct 65C816 core provenance | yes   |
| 20260822 184356 | milestone-b-cdc-rew | f219567fd1 | 95ee3467    | docs(c64u): correct 65C816 core provenance | yes   |
| 20260822 175751 | milestone-b-cdc-rew | f219567fd1 | cdcd4043    | docs(c64u): correct 65C816 core provenance | yes   |
| 20260822 160552 | milestone-b-cdc-rew | f219567fd1 | c112b73f    | docs(c64u): correct 65C816 core provenance | yes   |
| 20260619 220140 | milestone-b-cdc-rew | 8658b796bb | de147ffc    | docs(session): iter-34 emu bank-$00 fast-f | yes   |
| 20260619 212532 | milestone-b-cdc-rew | 8658b796bb | eb49592e    | docs(session): iter-34 emu bank-$00 fast-f | yes   |
| 20260616 083028 | milestone-b-cdc-rew | 42a901da64 | f0e8be5b    | docs(session): iter-33c follow-up — Synt | yes   |
| 20260616 040858 | milestone-b-cdc-rew | fb8543fbd0 | 4c9cd300    | docs(scpu): CORRECT iter-33b emu-speed fin | yes   |
| 20260616 033739 | milestone-b-cdc-rew | fb8543fbd0 | 4a7b171b    | docs(scpu): CORRECT iter-33b emu-speed fin | yes   |
| 20260614 010740 | milestone-b-cdc-rew | 36a8d12c6a | 41944346    | perf(scpu): iter-31 authoritative bank-$00 | yes   |
| 20260613 233941 | milestone-b-cdc-rew | 36a8d12c6a | 03d9f2ee    | perf(scpu): iter-31 authoritative bank-$00 | yes   |
| 20260613 222213 | milestone-b-cdc-rew | bffd2e4590 | 476e1a5d    | perf(scpu): iter-31 BANKFRAC observer —  | yes   |
| 20260613 214500 | milestone-b-cdc-rew | 2ee3947c44 | 20520ae5    | docs(handoff): iter-31 — both funded spe | yes   |
| 20260613 205830 | milestone-b-cdc-rew | 09216b3a0b | 700af1f5    | docs: iter-30 correction banner — speed  | yes   |
| 20260613 195259 | milestone-b-cdc-rew | 4136f780ce | c7407490    | perf(scpu): iter-30 WRITEFRAC gate — pos | yes   |
| 20260613 183710 | milestone-b-cdc-rew | 5cd57fb7bd | b776750b    | perf(scpu): iter-29 page-hit GATE measured | yes   |
| 20260613 172946 | milestone-b-cdc-rew | 3bba79ff3f | 2d5c79f9    | docs(handoff): page-mode lever entry point | yes   |
| 20260613 170035 | milestone-b-cdc-rew | 3bba79ff3f | 42b6da7c    | docs(handoff): page-mode lever entry point | yes   |
| 20260609 142421 | milestone-b-cdc-rew | 51c3d6c848 | e0b4619c    | perf(scpu): iter-27 internal-cycle fast-fi | yes   |
| 20260609 130337 | milestone-b-cdc-rew | 2c34007e8a | 0675f71e    | test(sst): garbage-internal D_IN injection | yes   |
| 20260608 150337 | milestone-b-cdc-rew | 2164c224fd | 3698680a    | docs(handoff): iter-25 RTI cycle-exact shi | yes   |
| 20260605 062114 | milestone-b-cdc-rew | edf5daf391 | d387a4d5    | fix(65c816): iter-25 RTI cycle-exact — 4 | yes   |
| 20260605 014139 | milestone-b-cdc-rew | def0174e54 | ed351d66    | test(cache): iter-24 dual-clock GHDL harne | yes   |
| 20260604 135451 | milestone-b-cdc-rew | e6b3405333 | 404422c5    | fix(65c816): iter-21 MVN/MVP emu-mode bloc | yes   |
| 20260604 044358 | milestone-b-cdc-rew | 58b308a5bd | 4671ecfc    | fix(65c816): iter-20 emu-mode stack page-c | yes   |
| 20260604 001834 | milestone-b-cdc-rew | 27acd2d2f8 | 7dcc71e3    | docs(cache): iter-18 close — decisive A/ | yes   |
| 20260603 225945 | milestone-b-cdc-rew | 27acd2d2f8 | c0e941b0    | docs(cache): iter-18 close — decisive A/ | yes   |
| 20260603 212243 | milestone-b-cdc-rew | 2dd7f7a72a | 595008b1    | test(cache): iter-17 Build D HW-PROVEN — | yes   |
| 20260603 203130 | milestone-b-cdc-rew | 2dd7f7a72a | 394f476d    | test(cache): iter-17 Build D HW-PROVEN — | yes   |
| 20260603 185851 | milestone-b-cdc-rew | 2dd7f7a72a | f9f0a5c9    | test(cache): iter-17 Build D HW-PROVEN — | yes   |
| 20260603 134322 | milestone-b-cdc-rew | c3a070d4c5 | b6612ef2    | test(cache): iter-16 FILL_TXMATCH HW-FALSI | yes   |
| 20260603 110207 | milestone-b-cdc-rew | c3a070d4c5 | 4160e2ef    | test(cache): iter-16 FILL_TXMATCH HW-FALSI | yes   |
| 20260603 094616 | milestone-b-cdc-rew | c3a070d4c5 | a42ec7d7    | test(cache): iter-16 FILL_TXMATCH HW-FALSI | yes   |
| 20260603 090735 | milestone-b-cdc-rew | c3a070d4c5 | 48730a04    | test(cache): iter-16 FILL_TXMATCH HW-FALSI | yes   |
| 20260603 075530 | milestone-b-cdc-rew | 8ea2a8f733 | af834bf9    | sim(cache): iter-16 emergent Bug-2 skew be | yes   |
| 20260602 204453 | milestone-b-cdc-rew | 0deb09327d | 04b980a2    | feat(speed): iter-15 same-line 2x alt-fire | yes   |
| 20260602 201014 | milestone-b-cdc-rew | 0deb09327d | 38118b68    | feat(speed): iter-15 same-line 2x alt-fire | yes   |
| 20260602 191210 | milestone-b-cdc-rew | 0deb09327d | 9c809b0b    | feat(speed): iter-15 same-line 2x alt-fire | yes   |
| 20260602 184127 | milestone-b-cdc-rew | 0deb09327d | 26db604d    | feat(speed): iter-15 same-line 2x alt-fire | yes   |
| 20260602 175647 | milestone-b-cdc-rew | 0deb09327d | cb53ed8c    | feat(speed): iter-15 same-line 2x alt-fire | yes   |
| 20260602 135440 | milestone-b-cdc-rew | f431651380 | 6fe98f79    | sim(cache): iter-15 faithful registered-en | yes   |
| 20260602 070006 | milestone-b-cdc-rew | 8770a921a2 | f74736f6    | docs(speed): correct iter-10 speed-lever a | yes   |
| 20260602 063212 | milestone-b-cdc-rew | 8770a921a2 | 934f03f4    | docs(speed): correct iter-10 speed-lever a | yes   |
| 20260531 184342 | milestone-b-cdc-rew | 12309a0ffb | 7139db68    | fix(cache): iter-7e bank-switch coherency  | yes   |
| 20260531 181453 | milestone-b-cdc-rew | 12309a0ffb | f1d6bcfd    | fix(cache): iter-7e bank-switch coherency  | yes   |
| 20260531 172940 | milestone-b-cdc-rew | 5ab17f6425 | e9c36c3e    | fix(cache): iter-7d register the cpuDi cac | yes   |
| 20260531 160835 | milestone-b-cdc-rew | 5bbed4b2fd | 3514fc7d    | docs(turbo): iter-7c reframe — read-path | yes   |
| 20260531 080331 | milestone-b-cdc-rew | 497071bf28 | 0228d2b6    | fix(cache): gate read-path fill on miss-on | yes   |
| 20260530 230403 | milestone-b-cdc-rew | c4cf4cdb8b | e0e83e5c    | test(turbo): iter-7 RDY-handshake HW-FALSI | yes   |
| 20260530 223645 | milestone-b-cdc-rew | ee4be7fb1b | 12b93c5e    | docs(turbo): iter-7 Build 1 in flight —  | yes   |
| 20260530 205142 | milestone-b-cdc-rew | e087279c01 | 03ec86cf    | feat(cache): gated read-path wiring (cache | yes   |
| 20260530 152005 | milestone-b-cdc-rew | e7e3d3eabf | e5e899fc    | build(turbo): add cpu_cache.vhd to QSF for | yes   |
| 20260530 112029 | milestone-b-cdc-rew | 49262b1775 | 1a88abb8    | docs(milestone-b): clk48 HW-FALSIFIED —  | yes   |
| 20260530 095410 | milestone-b-cdc-rew | 84ddf8fa5d | abf8ff88    | revert(milestone-b): clk64 HW-FALSIFIED (L | yes   |
| 20260530 092839 | milestone-b-cdc-rew | 84ddf8fa5d | 0d284387    | revert(milestone-b): clk64 HW-FALSIFIED (L | yes   |
| 20260530 050832 | milestone-b-cdc-rew | 38c1d36592 | 00452c21    | sim(milestone-b): SuperRAM long store/load | yes   |
| 20260529 230500 | milestone-b-cdc-rew | 079882a523 | fc4e8176    | sim(turbo): two-domain throughput+correctn | yes   |
| 20260529 161117 | milestone-b-cdc-rew | 52d58d13f4 | 44c6f2f8    | test(scpu): SCPU-library compat harness +  | yes   |
| 20260529 054221 | milestone-b-cdc-rew | b37bb8db86 | 97392a1f    | docs(loop): iter4 findings — asterix ben | yes   |
| 20260529 004322 | milestone-b-cdc-rew | 32789a434d | ba9ec7b5    | perf(scpu): native-mode max-turbo (4x) by  | yes   |
| 20260528 235709 | milestone-b-cdc-rew | c258e2910f | 99289ecb    | test(sim): GHDL CPU compat sweep + fix REP | yes   |
| 20260528 232222 | milestone-b-cdc-rew | c258e2910f | 79cd45bd    | test(sim): GHDL CPU compat sweep + fix REP | yes   |
| 20260528 165438 | milestone-b-cdc-rew | 744ee44bb5 | 0ce20bf9    | feat(scpu): serve EPROM-patched KERNAL/BAS | yes   |
| 20260528 163353 | milestone-b-cdc-rew | 744ee44bb5 | 764613fc    | feat(scpu): serve EPROM-patched KERNAL/BAS | yes   |
| 20260528 144911 | milestone-b-cdc-rew | 744ee44bb5 | 12867108    | feat(scpu): serve EPROM-patched KERNAL/BAS | yes   |
| 20260528 133155 | milestone-b-cdc-rew | 744ee44bb5 | 8b70a6a5    | feat(scpu): serve EPROM-patched KERNAL/BAS | yes   |
| 20260528 130509 | milestone-b-cdc-rew | 744ee44bb5 | 22d7918b    | feat(scpu): serve EPROM-patched KERNAL/BAS | yes   |
| 20260528 120530 | milestone-b-cdc-rew | 744ee44bb5 | 6da64bfc    | feat(scpu): serve EPROM-patched KERNAL/BAS | yes   |
| 20260528 114333 | milestone-b-cdc-rew | 744ee44bb5 | dd13a427    | feat(scpu): serve EPROM-patched KERNAL/BAS | yes   |
| 20260528 111412 | milestone-b-cdc-rew | 744ee44bb5 | 864dda11    | feat(scpu): serve EPROM-patched KERNAL/BAS | yes   |
| 20260528 104934 | milestone-b-cdc-rew | 744ee44bb5 | 548e7abb    | feat(scpu): serve EPROM-patched KERNAL/BAS | yes   |
| 20260528 063206 | milestone-b-cdc-rew | 744ee44bb5 | d73010bc    | feat(scpu): serve EPROM-patched KERNAL/BAS | yes   |
| 20260528 045622 | milestone-b-cdc-rew | 2a130da4ce | 95db2dda    | fix(scpu): restore Doom MGL autoload on HE | yes   |
| 20260528 000139 | milestone-b-cdc-rew | 7f50486d56 | 74c9ff6d    | docs(feature_status): correct Doom autoloa | yes   |
| 20260527 233916 | milestone-b-cdc-rew | 7f50486d56 | a8bd0021    | docs(feature_status): correct Doom autoloa | yes   |
| 20260527 231902 | milestone-b-cdc-rew | 7f50486d56 | ec29dcb2    | docs(feature_status): correct Doom autoloa | yes   |
| 20260527 225938 | milestone-b-cdc-rew | 7f50486d56 | 4c44f973    | docs(feature_status): correct Doom autoloa | yes   |
| 20260527 224007 | milestone-b-cdc-rew | 7f50486d56 | f69d9c56    | docs(feature_status): correct Doom autoloa | yes   |
| 20260527 221121 | milestone-b-cdc-rew | 7f50486d56 | cc1412fa    | docs(feature_status): correct Doom autoloa | yes   |
| 20260527 202723 | milestone-b-cdc-rew | 7f50486d56 | 099e6403    | docs(feature_status): correct Doom autoloa | yes   |
| 20260527 190521 | milestone-b-cdc-rew | 7f50486d56 | a58656fe    | docs(feature_status): correct Doom autoloa | yes   |
| 20260527 060920 | milestone-b-cdc-rew | 617a5b3e40 | 46c9def9    | docs: session_handoff — Problem C shippe | yes   |
| 20260527 001651 | milestone-b-cdc-rew | bc883d44b2 | 0c253fb4    | Bug 3: writable SIMM-extent registers $D27 | yes   |
| 20260526 222503 | milestone-b-cdc-rew | bc883d44b2 | afa33677    | Bug 3: writable SIMM-extent registers $D27 | yes   |
| 20260526 215722 | milestone-b-cdc-rew | bc883d44b2 | 2683ed45    | Bug 3: writable SIMM-extent registers $D27 | yes   |
| 20260526 190850 | milestone-b-cdc-rew | 81af800f91 | 014d2bfb    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 184308 | milestone-b-cdc-rew | 81af800f91 | 0a8490a5    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 173418 | milestone-b-cdc-rew | 81af800f91 | d510d22f    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 164856 | milestone-b-cdc-rew | 81af800f91 | dd035c3d    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 160752 | milestone-b-cdc-rew | 81af800f91 | f2e1d163    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 155206 | milestone-b-cdc-rew | 81af800f91 | 2d062e8f    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 151031 | milestone-b-cdc-rew | 81af800f91 | 55255a48    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 144424 | milestone-b-cdc-rew | 81af800f91 | 3fa27008    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 142340 | milestone-b-cdc-rew | 81af800f91 | 91d39ca0    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 133658 | milestone-b-cdc-rew | 81af800f91 | 772dc8a9    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 053643 | milestone-b-cdc-rew | 81af800f91 | 128bcea4    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 020416 | milestone-b-cdc-rew | 81af800f91 | e1b26187    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 014031 | milestone-b-cdc-rew | 81af800f91 | 81af19a6    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 012056 | milestone-b-cdc-rew | 81af800f91 | e2a79944    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 004510 | milestone-b-cdc-rew | 81af800f91 | 04e39055    | v348: Phase 3 (Codex Fourth Option) SIMM-a | yes   |
| 20260526 001548 | milestone-b-cdc-rew | a3931ff94e | 904eb357    | docs: v347 Phase 2 handoff + READY screens | yes   |
| 20260525 232500 | milestone-b-cdc-rew | a3931ff94e | c5052bb0    | docs: v347 Phase 2 handoff + READY screens | yes   |
| 20260525 224627 | milestone-b-cdc-rew | bfbb2fd51c | cfcbf617    | docs: v346 Phase 1 handoff — three-bug s | yes   |
| 20260525 222241 | milestone-b-cdc-rew | bfbb2fd51c | 43b15925    | docs: v346 Phase 1 handoff — three-bug s | yes   |
| 20260525 200227 | milestone-b-cdc-rew | 17e94151f5 | 6c854d98    | docs: handoff §2.4 — MCP CIA2/IEC failu | yes   |
| 20260525 163655 | milestone-b-cdc-rew | b6a02076e9 | ef01bea6    | milestone-b: mb-probe-003 CIA1 Timer A int | yes   |
| 20260525 151755 | milestone-b-cdc-rew | aafa4a4417 | cd639f31    | milestone A: Option (a) PRECHARGE FSM in s | yes   |
| 20260525 121659 | milestone-b-cdc-rew | aafa4a4417 | 2cb70271    | milestone A: Option (a) PRECHARGE FSM in s | yes   |
| 20260525 101019 | milestone-b-cdc-rew | c2c87b7cdc | cf8d185b    | milestone-b: bridge-internal UART probes ( | yes   |
| 20260525 083258 | milestone-b-cdc-rew | c2c87b7cdc | b540c210    | milestone-b: bridge-internal UART probes ( | yes   |
| 20260525 082057 | milestone-b-cdc-rew | c2c87b7cdc | 3e9cccef    | milestone-b: bridge-internal UART probes ( | yes   |
| 20260525 080453 | milestone-b-cdc-rew | c2c87b7cdc | e43a695f    | milestone-b: bridge-internal UART probes ( | yes   |
| 20260525 074939 | milestone-b-cdc-rew | c2c87b7cdc | c6d75032    | milestone-b: bridge-internal UART probes ( | yes   |
| 20260525 073337 | milestone-b-cdc-rew | c2c87b7cdc | 515b1c53    | milestone-b: bridge-internal UART probes ( | yes   |
| 20260525 022301 | milestone-b-cdc-rew | 18167a5f00 | 8a7489ef    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260525 015018 | milestone-b-cdc-rew | 18167a5f00 | 10512bf2    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260525 010342 | milestone-b-cdc-rew | 18167a5f00 | 507f1318    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260525 002750 | milestone-b-cdc-rew | 18167a5f00 | 517f873e    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 232727 | milestone-b-cdc-rew | 18167a5f00 | 23a61377    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 222756 | milestone-b-cdc-rew | 18167a5f00 | 3bed921d    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 215631 | milestone-b-cdc-rew | 18167a5f00 | d8dc6d09    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 214007 | milestone-b-cdc-rew | 18167a5f00 | 9b4a9638    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 212457 | milestone-b-cdc-rew | 18167a5f00 | 184bc27f    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 210651 | milestone-b-cdc-rew | 18167a5f00 | 73342490    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 204758 | milestone-b-cdc-rew | 18167a5f00 | 43866c08    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 203548 | milestone-b-cdc-rew | 18167a5f00 | f6a81b75    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 201431 | milestone-b-cdc-rew | 18167a5f00 | a189ce5e    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 200215 | milestone-b-cdc-rew | 18167a5f00 | e2d9a54e    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 184917 | milestone-b-cdc-rew | 18167a5f00 | b2294fec    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 183709 | milestone-b-cdc-rew | 18167a5f00 | 8cd0d3c3    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 182052 | milestone-b-cdc-rew | 18167a5f00 | 162489d0    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 175037 | milestone-b-cdc-rew | 18167a5f00 | a1044686    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 170658 | milestone-b-cdc-rew | 18167a5f00 | a666a187    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 164916 | milestone-b-cdc-rew | 18167a5f00 | b4ded3f5    | sdram_pm: hoist reset decl + name main_clk | yes   |
| 20260524 120035 | milestone-b-cdc-rew | 0e0441681d | b1aceea1    | docs(handoff): IEC differential confirms b | yes   |
| 20260524 095320 | milestone-b-cdc-rew | 19140b1a81 | 0aa93cfd    | docs(plan): $D072/$D07A runtime throttle t | yes   |
| 20260524 064541 | milestone-b-cdc-rew | 9b0d4d0a4b | 78c83f2f    | bridge(F.3' Path B v3): CPU_POST_ACK_SETTL | yes   |
| 20260524 054900 | milestone-b-cdc-rew | cb5036e7e6 | fa0c8b36    | docs(handoff): REVISED 9 -- Path B v2 reac | yes   |
| 20260524 014754 | milestone-b-cdc-rew | 4116673dcc | 0af2d5b9    | bridge(F.3' Path B v2): sustain cpu_enable | yes   |
| 20260524 012558 | milestone-b-cdc-rew | c1c8d5c595 | c4499192    | bridge(F.3' Path B): cpu_enable_out aligne | yes   |
| 20260524 003635 | milestone-b-cdc-rew | 1cd6261831 | 036110c5    | docs(handoff): F.3' enable 6-build bisect  | yes   |
| 20260524 001651 | milestone-b-cdc-rew | 67451ff5da | 30831060    | bridge(F.3' enable rollback): document CPU | yes   |
| 20260524 000258 | milestone-b-cdc-rew | 67451ff5da | 41704714    | bridge(F.3' enable rollback): document CPU | yes   |
| 20260523 234614 | milestone-b-cdc-rew | 67451ff5da | a2af8007    | bridge(F.3' enable rollback): document CPU | yes   |
| 20260523 232845 | milestone-b-cdc-rew | 67451ff5da | d1daadc1    | bridge(F.3' enable rollback): document CPU | yes   |
| 20260523 230948 | milestone-b-cdc-rew | 67451ff5da | dcf30491    | bridge(F.3' enable rollback): document CPU | yes   |
| 20260523 222551 | milestone-b-cdc-rew | 6bf90dd72f | bcde5e56    | docs(handoff): F.3' two-stage FSM landed;  | yes   |
| 20260523 220442 | milestone-b-cdc-rew | 159bf8e0da | c61bfa77    | docs(handoff): F.1' checkpoint — Milesto | yes   |
| 20260523 210130 | milestone-b-cdc-rew | bc5f90f83a | 453a3380    | docs(handoff): F.2 done; next is bridge re | yes   |
| 20260523 080026 | milestone-a-build-c | ac151aa5ad | 108dd072    | bench: CPU-bound speed bench bypasses I/O  | yes   |
| 20260523 070827 | milestone-a-build-c | ac151aa5ad | 89f0a2d4    | bench: CPU-bound speed bench bypasses I/O  | yes   |
| 20260523 042946 | milestone-a-build-c | 83d7716e49 | 022076ba    | Milestone A scaffolding: Step 6 busy_count | yes   |
| 20260523 034153 | milestone-a-build-c | 83d7716e49 | 6386babc    | Milestone A scaffolding: Step 6 busy_count | yes   |
| 20260523 024611 | milestone-a-build-c | 83d7716e49 | a993d7b7    | Milestone A scaffolding: Step 6 busy_count | yes   |
| 20260523 020136 | milestone-a-build-c | 83d7716e49 | 1396cda3    | Milestone A scaffolding: Step 6 busy_count | yes   |
| 20260523 005709 | milestone-a-build-c | 83d7716e49 | 44acdecc    | Milestone A scaffolding: Step 6 busy_count | yes   |
| 20260523 003606 | milestone-a-build-c | 83d7716e49 | cc446069    | Milestone A scaffolding: Step 6 busy_count | yes   |
| 20260523 001619 | milestone-a-build-c | 83d7716e49 | 0a99b8d5    | Milestone A scaffolding: Step 6 busy_count | yes   |
| 20260523 000129 | milestone-a-build-c | 83d7716e49 | c09f4b60    | Milestone A scaffolding: Step 6 busy_count | yes   |
| 20260522 231317 | milestone-a-build-c | 83d7716e49 | 49e89abe    | Milestone A scaffolding: Step 6 busy_count | yes   |
| 20260522 203050 | milestone-a-build-c | 80dc8d70c7 | 7c4b3b11    | fix(bridge): restore baLoc stall path —  | no   |
| 20260522 190133 | milestone-a-build-c | 80dc8d70c7 | 300ba8ae    | fix(bridge): restore baLoc stall path —  | yes   |
| 20260522 183049 | async-cpu-bridge    | 80dc8d70c7 | 70e7ca02    | fix(bridge): restore baLoc stall path —  | yes   |
| 20260522 091632 | async-cpu-bridge    | 80dc8d70c7 | c7047160    | fix(bridge): restore baLoc stall path —  | yes   |
| 20260522 085456 | async-cpu-bridge    | 80dc8d70c7 | ace343c5    | fix(bridge): restore baLoc stall path —  | yes   |
| 20260522 083700 | async-cpu-bridge    | 80dc8d70c7 | fe594a55    | fix(bridge): restore baLoc stall path —  | yes   |
| 20260522 074416 | async-cpu-bridge    | 80dc8d70c7 | 21418c2e    | fix(bridge): restore baLoc stall path —  | yes   |
| 20260522 063721 | async-cpu-bridge    | 80dc8d70c7 | 3cf5aea4    | fix(bridge): restore baLoc stall path —  | yes   |
| 20260521 224957 | async-cpu-bridge    | 7f9dcedbd4 | 0e414443    | async-bridge Phase F.1-F.3 prep: MCP rewri | yes   |
| 20260521 221546 | async-cpu-bridge    | 7f9dcedbd4 | 64116f31    | async-bridge Phase F.1-F.3 prep: MCP rewri | yes   |
| 20260521 194317 | async-cpu-bridge    | cfa82048ce | 7aa73eb5    | bridge D4.2 retry: MLAB+flush-counter cach | yes   |
| 20260521 192641 | async-cpu-bridge    | cfa82048ce | a487558e    | bridge D4.2 retry: MLAB+flush-counter cach | yes   |
| 20260521 191015 | async-cpu-bridge    | cfa82048ce | c505f52a    | bridge D4.2 retry: MLAB+flush-counter cach | yes   |
| 20260521 182714 | async-cpu-bridge    | 5d97ac265c | 3929f892    | docs: session_handoff — D4 scaffolding c | yes   |
| 20260521 163955 | async-cpu-bridge    | 885ac7c299 | b0e29f58    | bridge D4.1: add cache valid bits so unwri | yes   |
| 20260521 155645 | async-cpu-bridge    | 885ac7c299 | 69b8ed81    | bridge D4.1: add cache valid bits so unwri | yes   |
| 20260521 150542 | async-cpu-bridge    | 885ac7c299 | 751a0c1b    | bridge D4.1: add cache valid bits so unwri | yes   |
| 20260521 055547 | step6-rdy-handshake | e42ee1e2ac | 003cc343    | feat: Step 6 Phase 6b — handshake gates  | yes   |
| 20260521 050900 | step6-rdy-handshake | e42ee1e2ac | 44417aeb    | feat: Step 6 Phase 6b — handshake gates  | yes   |
| 20260521 042757 | step6-rdy-handshake | e42ee1e2ac | 516369c2    | feat: Step 6 Phase 6b — handshake gates  | yes   |
| 20260521 040202 | step6-rdy-handshake | e42ee1e2ac | 5df91199    | feat: Step 6 Phase 6b — handshake gates  | yes   |
| 20260521 031441 | step6-rdy-handshake | e42ee1e2ac | b20a5b9c    | feat: Step 6 Phase 6b — handshake gates  | yes   |
| 20260521 022944 | step6-rdy-handshake | e42ee1e2ac | d2e676ae    | feat: Step 6 Phase 6b — handshake gates  | yes   |
| 20260521 015813 | step6-rdy-handshake | e42ee1e2ac | e3161dab    | feat: Step 6 Phase 6b — handshake gates  | yes   |
| 20260521 002054 | step6-rdy-handshake | e42ee1e2ac | 862e7b9f    | feat: Step 6 Phase 6b — handshake gates  | yes   |
| 20260520 222044 | step6-rdy-handshake | 8434077358 | 88963b9e    | feat: Step 6 Phase 6a — data_valid hands | yes   |
| 20260520 181757 | step5-build-c-altsl | 92d5be24aa | 619bb976    | fix: CONFLICT gate v4 — self-manage conf | yes   |
| 20260520 165616 | step5-build-c-altsl | 79b9c9fc24 | 12a28745    | fix: CONFLICT gate v2 — sync(0) + one-sh | yes   |
| 20260520 161051 | step5-build-c-altsl | d17dc20431 | 1bf3718f    | feat: Step 5 CONFLICT gate — extend busy | yes   |
| 20260520 151145 | step5-build-c-altsl | 72751d2e7d | 83d0ec3e    | draft: Build C — page-mode with baseline | yes   |
| 20260520 123744 | step5-altslot-regis | 0cee649fa2 | 3ba225b0    | feat: Step 2 — SDRAM-busy backpressure s | yes   |
| 20260520 095131 | perf-option-c-super | a65b3f7607 | 810ba5f8    | feat: Step 1 — Layer 2 sdram_ready synch | yes   |
| 20260520 092728 | perf-option-c-super | a65b3f7607 | 7fdd41b7    | feat: Step 1 — Layer 2 sdram_ready synch | yes   |
| 20260520 085304 | perf-option-c-super | a65b3f7607 | 829b0fa8    | feat: Step 1 — Layer 2 sdram_ready synch | yes   |
| 20260520 073923 | perf-option-c-super | 9f9e2c2a3d | ae2eb79c    | revert: sdram_pm.v back to Build B (page-m | yes   |
| 20260520 000153 | perf-option-c-super | 793fa12f12 | a915f2db    | fix: C64.sdc filter pattern — sdram_pm n | yes   |
| 20260519 231146 | perf-option-c-super | 50d8bd3718 | 33e5f2d5    | draft: Build C — page-mode with baseline | yes   |
| 20260519 223806 | perf-option-c-super | cc89d27dea | 88c085c4    |                                            | yes   |
| 20260519 211633 | perf-option-c-super | b46aad25cb | 6259d7a5    | fix: sdram_pm reset countdown was stuck � | no   |
| 20260519 184718 | perf-option-c-super | e5166e1d57 | 2bc3c00a    | perf: Option C iter 1 — SuperRAM fast-pa | no   |
| 20260519 181550 | perf-option-c-super | e5166e1d57 | 6812572a    | perf: Option C iter 1 — SuperRAM fast-pa | yes   |
| 20260519 165949 | perf-option-c-super | e5166e1d57 | 87873e50    | perf: Option C iter 1 — SuperRAM fast-pa | yes   |
| 20260519 045656 | vanilla-cpu-swap    | db149d6a92 | 19839ee7    | fix: v356 — universal IRQ ack via $FF00  | yes   |
| 20260519 032825 | vanilla-cpu-swap    | 5b557dab5c | d2687672    | fix: v351 — software-writeable native IR | yes   |
| 20260519 030804 | vanilla-cpu-swap    | 5b557dab5c | f0ca4094    | fix: v351 — software-writeable native IR | yes   |
| 20260519 022228 | vanilla-cpu-swap    | 5b557dab5c | ae0522b4    | fix: v351 — software-writeable native IR | yes   |
| 20260519 014141 | vanilla-cpu-swap    | 5b557dab5c | d01f8f30    | fix: v351 — software-writeable native IR | yes   |
| 20260519 011249 | vanilla-cpu-swap    | 5b557dab5c | 2a7e72a2    | fix: v351 — software-writeable native IR | yes   |
| 20260518 204550 | vanilla-cpu-swap    | d930a819cd | 575232ff    | doom MGL: use <setname> to load per-game S | yes   |
| 20260518 190125 | vanilla-cpu-swap    | d930a819cd | 81383262    | doom MGL: use <setname> to load per-game S | yes   |
| 20260518 182703 | vanilla-cpu-swap    | d930a819cd | 2b038ecd    | doom MGL: use <setname> to load per-game S | yes   |
| 20260517 111334 | vanilla-cpu-swap    | d930a819cd | 923a5f03    | doom MGL: use <setname> to load per-game S | yes   |
| 20260517 101742 | perf-experiments    | fa2930d400 | 4143cf5d    | fix(timing): close -4.65 ns clk_sys slack  | yes   |
