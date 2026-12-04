# Back to Basic (prototype)

Puzzle platformer: the game is broken, and the player repairs it by inspecting
entities and putting the right **Functional Logic Blocks** into their
**Behavior Placeholders**. Built from `PROGRAMMER GDD - Section 01 Game Mechanic`.
Visuals are placeholders: simple shapes plus the old rig and box sprites. The art
direction is not applied yet.

Godot 4.7 · GDScript · GL Compatibility · 1280x720

## Run it

Open the project in Godot and press F5. `res://scenes/main/main.tscn` is the main scene.
To skip the title screen while testing, select `Main` and untick **Show Title Screen**. To start on a later
stage, change **Start Stage Index**.

| Input | Action |
|---|---|
| A / D, arrow keys | Move (once `Input_Read()` is cemented) |
| Space / W / Up | Jump (once `Jump()` is cemented) |
| Right mouse | Inspect what's under the cursor (empty space inspects the Stage) |
| Tab | Inspect the Player |
| Esc | Close the Inspect panel |
| F1 / F2 / F5 | Debug builds only: claim all packs in stage / +1 Undo / restart stage |

### Playing and debugging on a phone

The `TouchControls` autoload (`scenes/ui/touch_controls/`) shows on-screen buttons
on any touchscreen device, e.g. when running the game from the Godot Android editor.
They appear only while a stage is being played and no panel is open.

| Button | Same as |
|---|---|
| ◀ ▶ (hold, slide between them) | A / D |
| JUMP | Space |
| INSPECT, then tap a target | Right-click on it (empty space = Stage) |
| PLAYER | Tab |
| F1 / F2 / F5 (top right, debug builds only) | The debug keys |
| Android Back | Cancel INSPECT aim, otherwise Esc (close panel) |

Several fingers work at once (move + jump). The Back button no longer quits the
game (`application/config/quit_on_go_back = false`). To try the buttons on desktop,
tick **Force Show On Desktop** on `touch_controls.tscn`: mouse clicks then act as
touches. **Button Scale** makes the buttons bigger on small screens.

## Folder layout

```
res://
├── autoload/            Global singletons
│   ├── events.gd          Events: signal bus (pack_collected, stage_exit_reached, toast...)
│   └── game_state.gd      GameState: block library, claimed packs, Undo charges
├── data/                Content as .tres (edit in the Inspector, no code)
│   ├── blocks/            BlockData: one per Functional Logic Block
│   └── packs/             BehaviorPackData: blocks + question + challenge sandbox
├── scripts/             Reusable classes (no scene of their own)
│   ├── resources/         BlockData, BehaviorPackData, QuestionData
│   ├── components/        BehaviorBody, Inspectable, BehaviorSlot
│   └── behaviors/         Behavior base + Move, Jump, Gravity, Collision, TurnAround,
│                          Hurtbox, Oscillate, CameraFollow
├── scenes/              Every scene sits next to its own script
│   ├── main/              main.tscn (game root) + ReconstructionController
│   ├── entities/          player/, enemy/, platform/ (static + moving)
│   ├── objects/           pack_pickup/, checkpoint/, scene_exit/, kill_zone/
│   ├── stages/            stage.gd + stage_01.tscn, stage_02.tscn
│   ├── challenges/        Learning Challenge sandboxes + test dummy
│   └── ui/                hud/, inspect/, library/, quiz/, challenge/, screens/, common/
├── assets/sprites/placeholder/   Placeholder art (player rig, props)
└── addons/godot_ai/     Editor MCP plugin (local tool, git-ignored)
```

Rules: scenes and their scripts go together in `scenes/<area>/<thing>/`.
Anything used by several scenes goes in `scripts/`. Content (blocks, packs,
questions) goes in `data/` and never in code. Files are `snake_case`, classes
are `PascalCase` with `class_name`.

## How it fits together

```
Entity scene (e.g. player.tscn)
├── Behaviors/            one Behavior node per function: Move, Jump, Gravity, Collision
│   └── Move              block = input_read.tres, installed = false/true
└── Inspectable           right-click area (physics layer 8)
    └── Slots/
        └── MovementSlot  BehaviorSlot -> behavior = ../../../Behaviors/Move
```

- **Behavior** (`scripts/behaviors/behavior.gd`): one function of an entity.
  `installed` turns it on or off, and `block` is the block that restores it,
  which makes it the correct answer for its slot. While the game runs, toggle
  `installed` in the Remote tree to debug any behavior.
- **BehaviorBody**: a CharacterBody2D that moves only through its behaviors.
  With nothing installed it floats in place. The Player, the Enemy and the
  sandbox Dummy all extend it.
- **BehaviorSlot**: a Behavior Placeholder. It is cemented when its behavior is
  installed, and it remembers which blocks were rejected *in this slot only*.
- **Inspectable**: what right-click finds. It lists properties and slots, and
  plays the glitch and cement effects.
- **ReconstructionController**: inspect → place → **Test** → cement (consumes
  the block, slot locks grey) *or* reject (glitch, Player rewound to where they
  stood when Inspect opened, slot empties, block marked `[NOT THE RIGHT PLACE]`
  for that slot). Undo spends a checkpoint charge and returns the block to the library.
- **Main**: loads stages into `World`, disables `World` while a panel is open
  (so the challenge sandbox can keep running), and runs the pack flow:
  question → wrong → Learning Challenge → same question again → claim.
- **Starting state per stage**: instanced entities expose a
  *Starting Behaviors* group on their root (for example `Player.gravity_installed`).
  Stage-level behaviors (CameraFollow) are set directly on the node.

Physics layers: 1 world, 2 player, 3 enemy, 4 trigger, 8 inspect.

## Common tasks

**New block**: duplicate a file in `data/blocks/`, then give it a unique `id`,
a `display_name` and a `category`.

**New behavior**: extend `Behavior` in `scripts/behaviors/`. Body behaviors
override `tick()`, `tick_uninstalled()` and `post_tick()`. Other behaviors use
`_physics_process` and check `installed`. Add the node under the entity's
`Behaviors`, set its `block`, then add a `BehaviorSlot` under `Inspectable/Slots`
that points at it.

**New pack**: duplicate a file in `data/packs/`, then set its blocks, question
and (optionally) `challenge_scene`. To place it, instance
`scenes/objects/pack_pickup/pack_pickup.tscn` in a stage and assign `pack`.

**New challenge sandbox**: copy `scenes/challenges/sandbox_physics.tscn`, then
move the floor and goal, set the dummy's starting behaviors and list the
toggleable behavior paths. If a pack has no sandbox, it uses the text-only
"read every block" challenge.

**New stage**: duplicate `scenes/stages/stage_01.tscn` and keep its node
layout (see the comment in `stage.gd`). Then add it to `Main > Stages`. Platforms
use their top-left corner as the origin. Set **Size** in the Inspector, and the
platform previews in the editor.

## Status

Playable from start to end: title → Stage 01 (4 player behaviors, broken bridge,
camera, exit) → Stage 02 (moving platform, optional enemy repair, final exit)
→ end screen.

Not done yet: final art, audio, save/load, a full "practical" challenge level
(the sandboxes cover practical, logic and experimental in small form), and the
Interaction category (it has a tab but no blocks yet).
