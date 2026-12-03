class_name Stage
extends Node2D
## Root of every stage scene. Main instances it under World.
##
## Expected layout (see stage_01.tscn):
##   Stage (this)
##   ├── Background         static backdrop (no parallax, Art Direction 2.4)
##   ├── Camera2D           fixed camera; Behaviors/CameraFollow can make it follow
##   ├── Behaviors          stage-level behaviors (CameraFollow, ...)
##   ├── StageInspectable   Inspectable with is_stage_fallback = true (right-click empty space)
##   ├── Level              platforms / walls
##   ├── Entities           Player, enemies
##   ├── Objects            packs, checkpoints, exits
##   └── KillZone

@export var stage_title := "Stage"
@export var player: Player
@export var stage_inspectable: Inspectable
