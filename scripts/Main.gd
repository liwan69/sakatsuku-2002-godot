extends Node
class_name Main

## SEGA 創造球會特大號 2002 加強版 (Sakatsuku 2002 Tokudai-gou) — Godot 4.3 Root Orchestrator

var state: GameState
var audio: AudioSFX
var ui: MainUI
var match_view: Match3DView


func _ready() -> void:
	state = GameState.new()

	audio = AudioSFX.new()
	add_child(audio)

	ui = MainUI.new()
	add_child(ui)
	ui.setup(state, audio)
	match_view = ui.match_view
