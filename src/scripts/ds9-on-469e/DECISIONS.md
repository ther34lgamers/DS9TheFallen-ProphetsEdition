# Merge decisions: The Fallen's base packages on OldUnreal 469e

This tree is `tools/merge_scripts.py` output (ours = `../original`, base = UT 436, theirs = the packages shipped with 469e) for Core, Engine, Fire, IpDrv, UWindow and UBrowser, with the edits listed here. State on 2026-11-26: **Core, Engine and Fire compile** with 469e's UCC (`scripts/build-scripts.sh`: 0 errors, 148 warnings). IpDrv, UWindow and UBrowser are merged but do not build yet, because UCC crashes on native `Actor` subclasses once `Actor` has grown (see "Layout" below and `docs/GATE3_DESIGN.md`).

Edits made for this target are marked `DS9-on-469e` in the sources.

## Conflicts (93 hunks in 25 classes)

* 30 hunks where the game's side was blank: 469e taken (`conflicts.py auto-empty`; the UT 436 base is newer than the game's fork point).
* **UWindow, UBrowser** (20 hunks): 469e taken throughout. The game's copies are an older UWindow; its own UI is UMenu.
* **Engine**, hunk by hunk: the game's authored changes kept (`Ammo`, `Decoration`, `Mover`, `Pawn`, `Weapon`, `Actor` variables, the kill-message removal in `GameInfo`), 469e taken for code the game did not author (`StatLog`, `Spectator`, replication lists and admin code in `PlayerPawn`, server query code in `GameInfo`); both sides where they add different things (`Canvas` natives, `Console` and `GameInfo` variables, `Decoration` functions). `Trigger`, `Weapon` and `PlayerPawn.SwitchWeapon` combine the two by hand.
* `TriggerLight`: the game rewrote the class; its file is used as it is.
* `PlayerPawn` network movement (`ReplicateMove`, `ServerMove`, `ClientUpdatePosition`, `ClientAdjustPosition`) and `Spectator.Say`: 469e's whole functions (`tools/take_func.py`); a hunk-wise mix of two generations does not compile, and the game is single-player.

## Repairs after the merge

`fix_var_layout.py` (32 classes: 469e's variable order, game-only variables last), `missing_funcs.py` (54 functions the game's older base lacks), `restore_locals.py` (11), `restore_exec.py` (1), `dedupe_locals.py` (1), `override_sigs.py` (one stub in `CTVE_PlayerPawn` whose base signature 469e changed).

`fix_var_layout.py` keeps 469e's declaration text for variables both sides have. Two checks were added for what that silently undoes:

* `tools/var_types.py`: 26 variables differ in type. 25 are 469e's (`pointer` types, larger arrays) and stay. One is the game's: **`Actor.Instigator` is an `Actor`, not a `Pawn`.** Kept as `Actor` (same slot). 469e script that needs a pawn casts it (one place so far, `Dispatcher`). 469e's C++ still believes it is a pawn: a non-pawn instigator reaching native code is a risk to watch.
* `tools/enum_diff.py`: enum values the game appended are restored (`ERenderStyle` +3, `ELightEffect` +1, `EMoverEncroachType` +1, `EBumpType` +1, `ETriggerType` +1).

## Enums

* **`EPhysics`**: the game has 55 values (469e: 12) and inserted `PHYS_CTVE_Interpolating` at 9. Here 469e's twelve keep 469e's numbers, because the engine switches on them, and the game's 43 follow from 12. Source compiles either way, but **the game's compiled packages and maps number four values differently** (9 → 12, 10 → 9, 11 → 10, 12 → 11): bytecode constants and stored `Physics` properties need remapping, or the packages recompiling. The 43 added modes are native code in the game's engine (particles, sparks, beams, fish, explosions, climbing, hanging).
* `EInputKey`: 469e names five formerly unknown keys (mouse buttons 4 to 8); same numbers. 469e's list kept.
* `ETextureFormat`: the lists differ (the game: P8, RGB32, RGB64, DXT1, RGB24). 469e's kept; a texture converter has to map the format byte.

## Class tree

* **`Pickup`**: the game has `Inventory → CTVE_Inventory → Pickup`. `Pickup` is native in 469e and UCC insists on `Inventory` as its superclass. For now `Pickup` extends `Inventory` and carries a copy of `CTVE_Inventory`'s two variables and five functions; `CTVE_Inventory` remains as a sibling class. The game's packages import `Engine.CTVE_Inventory` members and cast to it, so the tree has to be put back after loading (GATE3_DESIGN.md).
* `C3DMESHSTATE`, `C3DFLIC`: classes that exist only in the game's C++; declared here as plain classes.
* 29 classes are `native` in the game and unknown to 469e (27 `CTVE_*`, `FliTexture`, `TimeDemo`); `Effects`, `SpecialEvent` and `TriggerLight` are native in the game but not in 469e; `Ammo` and `Pickup` the other way round.

## TimeDemo

The game's `Console` drives a `TimeDemo` actor; 469e's has the timedemo built in under the same name. 469e's is used: the `Console.TimeDemo` variable is gone (no game package imports it), `PlayerPawn.TimeDemo` forwards to the console, and the `TimeDemo` class still compiles but is unused.

## Assets (`build-scripts.sh` handles these in the sandbox copy, not in this tree)

* 65 texture and sound imports and 45 font imports point at files exported from the original's `Engine.u` (`tools/uepkg_assets.py`; a font is re-imported from its page texture).
* The two C3D meshes (`CTVE_Quad`, `CTVE_QuadXY`) are imported as stock meshes through `tools/c3d_to_3d.py` (exact: they are vertex-animated).
* The three FLIC textures (`CTVE_Bubbles1..3`) are imported as placeholder `Texture`s so that literals compile; `CTVE_Bubbles` looks them up at run time where it needs the `FliTexture` class. The real objects have to be put into the compiled `Engine.u` afterwards.

## After the experiments (2026-11-26)

* **UWindow and UBrowser are not merged.** The three-way merge of the game's UI packages with 469e's never compiled (duplicate and unbalanced functions: the game's UWindow is older than the merge base). The original's UWindow, UBrowser and UMenu sources (`../original`) compile unchanged against the merged Engine, so those are used and the merged copies were removed. Lost: 469e's UI improvements. Revisit if the menus need them.
* **`Pickup` is back under `CTVE_Inventory`**, as in the game; `CTVE_Inventory` is declared `native` (the compiler wants a native class's superclass native). The layout library and `tools/patch_ucc_superclass.py` make that possible (`docs/GATE3_DESIGN.md` section 8). The copy of `CTVE_Inventory`'s members in `Pickup` is gone.
* **Class defaults**: every class that exists in 469e carries 469e's `defaultproperties` (from a UCC export of the shipped packages) with the game's changes merged in by `tools/defaults_merge.py` (game / UT 436 / 469e). Packages built from `../original` get whole blocks decoded from the game's packages at build time, in the sandbox.
* **Gameplay packages** are built from `../original`; a file that has to differ for 469e goes to `../ds9-overrides/<Pkg>/Classes` (whole file, edits marked `DS9-on-469e`). So far: `ARD_Arachnid`, `ARD_ArachnidPath`.
* **Assets of the gameplay packages are not re-imported**: they come whole from asset packages the engine writes from the game's packages (`docs/GATE3_DESIGN.md` section 9); the asset `#exec` lines are switched off in the sandbox copy. `DS9_REIMPORT=1` selects the old route (pictures and models exported and imported again).
* `Engine.PerformanceAlarms` and `Engine.bFastForward` (class `Engine`) are not carried over: the engine object exists before any package is read, so its class cannot grow, and no script uses them.
* The three natives declared without an index (`TimeDemo`) are marked `/*DS9-native*/` and compile as stubs.

## Layout: not solved in this tree

Game-only variables are appended to each class, as for NAB. That is only safe for a class without native subclasses. Here 26 engine classes carry 303 game-only variables, `Actor` 67 of them, and `Actor` has 47 native subclasses in 469e, so 63 of 88 native classes end up with shifted offsets (`tools/layout_offsets.py compare`). Loaded as it is, the compiled `Engine.u` is good for linking tests only; loaded under the link-hook library the layout is right. See `docs/BINARY_PACKAGE_TEST.md` and `docs/GATE3_DESIGN.md`.
