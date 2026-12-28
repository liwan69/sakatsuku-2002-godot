extends Node
class_name Main

## SEGA 創造球會特大號 2002 加強版 (Sakatsuku 2002 Tokudai-gou) — v2.0 Full-3D Widescreen Root

var state: GameState
var audio: AudioSFX
var world_3d: ClubWorld3D
var match_view: ClubWorld3D
var ui: MainUI


func _ready() -> void:
	state = GameState.new()

	audio = AudioSFX.new()
	add_child(audio)

	# Full-screen always-live 3D Club Complex, Training Ground, Formation Pitch & Stadium Match Engine
	world_3d = ClubWorld3D.new()
	add_child(world_3d)
	match_view = world_3d

	ui = MainUI.new()
	add_child(ui)
	ui.setup(state, audio, world_3d)
