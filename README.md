# Monsterpatch Followers v0.14.3

Updated standalone split-runtime port from MMOnsterpatch AIO. The original AIO remains unchanged. Requires Monsterpatch, BepInEx 5, .NET SDK and .NET Framework 4.7.2 targeting pack. Do not install alongside the AIO or another copy of Followers.

## Build
Place game Managed DLLs and BepInEx core DLLs (including Mono.Cecil) in `lib` at the repository root. Run `build.bat`. Copy the contents of `release` into the game folder. Configuration is generated at runtime; the optional template is in `config_template`. Existing user configuration is not overwritten by the release. This port has not been compiled or tested in game.

## Historical documentation

# Monsterpatch Followers

A BepInEx split-runtime follower mod for **Monsterpatch**.

This mod adds a visible follower behind the player by using the player's lead monster and rendering it as an overworld-style battle sprite follower. The follower mirrors the player's movement, faces the correct travel direction, adjusts its render priority around the player, and supports configurable visual scale, sprite offset, and animation speed.

## What the mod does

- Spawns a follower based on the player's lead monster in slot 0.
- Uses the monster's existing battle sprite data instead of requiring custom follower sprite sheets.
- Supports shiny follower visuals when the lead monster is shiny.
- Moves the follower behind the player using a step-follow/mirror style behavior.
- Flips and faces the follower based on movement direction.
- Adjusts sorting order so the follower can appear behind or in front of the player depending on direction.
- Animates the follower sprite while idle, walking, running, or using broom/fast movement.
- Provides config options for sprite offset, scale, animation speed, and render priority.

## How it works

This mod is split into two DLLs:

### `Monsterpatch_Followers_Patcher.dll`

This is the BepInEx preloader patcher. It belongs in:

```text
BepInEx\patchers\
```

The patcher modifies `Assembly-CSharp.dll` at load time and injects a hook into `GameScript.Start`. That hook starts the follower runtime once the game scene is ready.

The patcher does not create the follower by itself. It only makes sure the runtime is called from the game.

### `Monsterpatch_Followers_Runtime.dll`

This is the BepInEx runtime plugin. It belongs in:

```text
BepInEx\plugins\
```

The runtime handles the actual follower system. It creates the follower object, reads the player's lead monster, applies the battle sprite visual, updates the follower position, handles facing, applies scale/offset config, and controls animation speed.

The runtime config file is:

```text
BepInEx\config\goose.monsterpatch.followersruntime.cfg
```

## Default behavior

The current source defaults are tuned to the provided config values:

```ini
[Visual]
VisualOffsetXTiles = 0
VisualOffsetYTiles = 0.6
VisualScale = 1
VisualScaleX = 1
VisualScaleY = 1
SortingOrderFacingLeftRightDownOffsetFromPlayer = -1
SortingOrderFacingUpOffsetFromPlayer = 1
UseAbsoluteTopOrderWhenFacingUp = true
AbsoluteSortingOrderWhenFacingUp = 20

[Animation]
BaseAnimationSecondsPerFrame = 0.28
IdleAnimationSpeedMultiplier = 0.75
WalkAnimationSpeedMultiplier = 1
RunAnimationSpeedMultiplier = 1.5
BroomAnimationSpeedMultiplier = 2
RunDetectionUnitsPerSecond = 0.35
BroomDetectionUnitsPerSecond = 1
AnimationSpeedDebugLogging = false
```

If an existing config file is already present, BepInEx will keep the user's existing values. To regenerate the config with the built-in defaults, delete the old config file and launch the game again.

## Installation

1. Install BepInEx 5 for Monsterpatch.
2. Build the source or download a release package.
3. Copy the files into the correct folders:

```text
Monsterpatch_Followers_Patcher.dll  ->  BepInEx\patchers\
Monsterpatch_Followers_Runtime.dll  ->  BepInEx\plugins\
goose.monsterpatch.followersruntime.cfg  ->  BepInEx\config\  optional
```

4. Remove any old or duplicate follower DLLs from both `BepInEx\patchers` and `BepInEx\plugins`.
5. Start the game.

## Building from source

Run:

```bat
build_all.bat
```

The build outputs are created here:

```text
Monsterpatch_Followers_Patcher\src\bin\Release\net472\Monsterpatch_Followers_Patcher.dll
Monsterpatch_Followers_Runtime\src\bin\Release\net472\Monsterpatch_Followers_Runtime.dll
```

You can also run:

```bat
install_to_game.bat
```

That script will ask for the Monsterpatch game folder, copy the built DLLs into the correct BepInEx folders, and create the config file from the included template if one does not already exist.

## Required build references

This source expects the required game/BepInEx reference DLLs to be available in a `lib` folder near the source tree.

Typical references include:

```text
Assembly-CSharp.dll
BepInEx.dll
Mono.Cecil.dll
UnityEngine.dll
UnityEngine.CoreModule.dll
UnityEngine.PhysicsModule.dll
UnityEngine.Physics2DModule.dll
UnityEngine.InputLegacyModule.dll
```

Do not commit extracted Monsterpatch game assemblies or assets to a public repository. Keep them local only.

## Config options

### Visual

| Setting | Purpose |
| --- | --- |
| `VisualOffsetXTiles` | Moves only the rendered follower sprite left/right in tile units. |
| `VisualOffsetYTiles` | Moves only the rendered follower sprite up/down in tile units. |
| `VisualScale` | Uniform follower sprite scale. |
| `VisualScaleX` | Extra width-only scale multiplier. |
| `VisualScaleY` | Extra height-only scale multiplier. |
| `SortingOrderFacingLeftRightDownOffsetFromPlayer` | Sorting order offset while the follower faces/moves left, right, or down. |
| `SortingOrderFacingUpOffsetFromPlayer` | Sorting order offset while the follower faces/moves up. |
| `UseAbsoluteTopOrderWhenFacingUp` | Uses an absolute top sorting order while moving/facing up. |
| `AbsoluteSortingOrderWhenFacingUp` | Absolute sorting order used when upward top-priority mode is enabled. |

### Animation

| Setting | Purpose |
| --- | --- |
| `BaseAnimationSecondsPerFrame` | Base battle-sprite frame time. Lower values animate faster. |
| `IdleAnimationSpeedMultiplier` | Animation speed while idle. |
| `WalkAnimationSpeedMultiplier` | Animation speed while walking. |
| `RunAnimationSpeedMultiplier` | Animation speed while running. |
| `BroomAnimationSpeedMultiplier` | Animation speed while using broom/fast movement. |
| `RunDetectionUnitsPerSecond` | Fallback speed threshold for run animation detection. |
| `BroomDetectionUnitsPerSecond` | Fallback speed threshold for broom animation detection. |
| `AnimationSpeedDebugLogging` | Enables temporary animation-tier logging for troubleshooting. |

## Troubleshooting

### The follower does not appear

Make sure both DLLs are installed:

```text
BepInEx\patchers\Monsterpatch_Followers_Patcher.dll
BepInEx\plugins\Monsterpatch_Followers_Runtime.dll
```

Also check that there are no old renamed follower DLLs still sitting in either folder.

### Config changes are not applying

BepInEx does not overwrite an existing config file when mod defaults change. Edit the existing file manually or delete:

```text
BepInEx\config\goose.monsterpatch.followersruntime.cfg
```

Then relaunch the game to regenerate it.

### Animation speed feels wrong

Try enabling:

```ini
AnimationSpeedDebugLogging = true
```

Then check `BepInEx\LogOutput.log` for the detected movement tier. Turn debug logging back off after testing.

### The follower renders in the wrong layer

Adjust the sorting settings in the `Visual` section of the config. The default behavior puts the follower behind the player while moving left, right, or down, and gives upward movement top priority.

## Repository safety notes

For a public GitHub source repository, include:

- Source code
- README
- LICENSE
- Build scripts
- Config template

Do not include:

- Extracted Monsterpatch assemblies
- Decompiled Monsterpatch source
- Extracted Monsterpatch assets
- Built release DLLs unless they are attached separately as GitHub Release assets
- Local BepInEx config files containing personal test settings

## License

Add your chosen license here before publishing the repository.
