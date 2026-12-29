class_name ClubWorld3D
extends Node3D

## SEGA 創造球會特大號 2002 加強版 — v3.0 Authentic Full-Screen 3D World
## Includes:
## - 3D President's Office ("office", default start view) with Tokyo skyline window & animated 3D Secretary
## - Realistic 3D J-League Stadium (4 tiers) with crowd_stands.jpg & pitch_grass.png
## - 3D Clubhouse & Facilities Plaza + Live 3D Practice Pitch (3 turf tiers + 8 animated footballers)
## - Pre-Match 3D Waving Dual Club Flags ("prematch")
## - 45-degree 3D Formation Stage ("formation") with vertical 3D stat bars, blue ZONE band & chemistry beams
## - Low-angle Full-Screen 3D Live Stadium Match Engine ("match") with carrier_changed signal

signal score_changed(home_score: int, away_score: int, home_scorers: Array, away_scorers: Array)
signal clock_changed(minute: int, half_label: String)
signal commentary_posted(tag: String, text: String)
signal hikari_triggered(title: String, subtitle: String)
signal sfx_requested(sfx_name: String)
signal match_finished(summary: Dictionary)
signal carrier_changed(pos_code: String, jersey_num: int, player_name: String, is_mine: bool)

# Stadium Pitch Dimensions (centered at X=0, Z=0)
const PITCH_W: float = 34.0
const PITCH_D: float = 22.0
const GOAL_X: float = 15.6
const GOAL_HALF_W: float = 2.15
const GOAL_H: float = 2.15
const GOAL_DEPTH: float = 1.45
const PLAY_Z_LIMIT: float = 9.6

# Complex Anchor Coordinates
const OFFICE_CENTER: Vector3 = Vector3(0.0, 0.0, 120.0)
const CLUBHOUSE_CENTER: Vector3 = Vector3(-22.0, 0.0, 24.0)
const PRACTICE_CENTER: Vector3 = Vector3(10.0, 0.0, 24.0)
const CHEM_NEIGHBOR_DIST: float = 36.0

const FORMATIONS_FALLBACK: Dictionary = {
	"4-4-2": [
		{"role": "GK", "x": 50.0, "y": 89.0},
		{"role": "DF", "x": 18.0, "y": 72.0},
		{"role": "DF", "x": 39.0, "y": 74.0},
		{"role": "DF", "x": 61.0, "y": 74.0},
		{"role": "DF", "x": 82.0, "y": 72.0},
		{"role": "MF", "x": 18.0, "y": 48.0},
		{"role": "MF", "x": 39.0, "y": 50.0},
		{"role": "MF", "x": 61.0, "y": 50.0},
		{"role": "MF", "x": 82.0, "y": 48.0},
		{"role": "FW", "x": 37.0, "y": 22.0},
		{"role": "FW", "x": 63.0, "y": 22.0},
	],
	"3-5-2": [
		{"role": "GK", "x": 50.0, "y": 89.0},
		{"role": "DF", "x": 25.0, "y": 74.0},
		{"role": "DF", "x": 50.0, "y": 76.0},
		{"role": "DF", "x": 75.0, "y": 74.0},
		{"role": "MF", "x": 14.0, "y": 50.0},
		{"role": "MF", "x": 34.0, "y": 54.0},
		{"role": "MF", "x": 50.0, "y": 44.0},
		{"role": "MF", "x": 66.0, "y": 54.0},
		{"role": "MF", "x": 86.0, "y": 50.0},
		{"role": "FW", "x": 37.0, "y": 21.0},
		{"role": "FW", "x": 63.0, "y": 21.0},
	],
	"4-3-3": [
		{"role": "GK", "x": 50.0, "y": 89.0},
		{"role": "DF", "x": 18.0, "y": 72.0},
		{"role": "DF", "x": 39.0, "y": 74.0},
		{"role": "DF", "x": 61.0, "y": 74.0},
		{"role": "DF", "x": 82.0, "y": 72.0},
		{"role": "MF", "x": 28.0, "y": 50.0},
		{"role": "MF", "x": 50.0, "y": 52.0},
		{"role": "MF", "x": 72.0, "y": 50.0},
		{"role": "FW", "x": 22.0, "y": 23.0},
		{"role": "FW", "x": 50.0, "y": 19.0},
		{"role": "FW", "x": 78.0, "y": 23.0},
	],
	"4-5-1": [
		{"role": "GK", "x": 50.0, "y": 89.0},
		{"role": "DF", "x": 18.0, "y": 72.0},
		{"role": "DF", "x": 39.0, "y": 74.0},
		{"role": "DF", "x": 61.0, "y": 74.0},
		{"role": "DF", "x": 82.0, "y": 72.0},
		{"role": "MF", "x": 15.0, "y": 46.0},
		{"role": "MF", "x": 33.0, "y": 54.0},
		{"role": "MF", "x": 50.0, "y": 44.0},
		{"role": "MF", "x": 67.0, "y": 54.0},
		{"role": "MF", "x": 85.0, "y": 46.0},
		{"role": "FW", "x": 50.0, "y": 20.0},
	],
}

const OPP_SURNAMES: Array[String] = [
	"佐藤", "鈴木", "高橋", "田中", "渡邊", "伊藤", "山本", "中村",
	"小林", "加藤", "吉田", "山田", "佐佐木", "山口", "松本", "井上",
]
const OPP_GIVENS: Array[String] = [
	"翔", "健太", "拓海", "大輝", "翼", "蓮", "陸", "陽斗",
	"慎司", "圭佑", "長友", "誠", "勇人", "直樹", "悠馬", "駿",
]

var _world_built: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _world_time: float = 0.0

# Camera & Scenic View Mode (DEFAULT: "office" President's Office!)
var _cam: Camera3D
var _cam_look_target: Vector3 = OFFICE_CENTER + Vector3(-0.3, 1.35, -2.0)
var _camera_mode: String = "office"

# Loaded Realistic Textures
var _tex_pitch: Texture2D = null
var _tex_crowd: Texture2D = null
var _tex_city_window: Texture2D = null

# Shared World Materials
var _mat_club_accent: StandardMaterial3D
var _mat_club_dark: StandardMaterial3D
var _mat_away_flag: StandardMaterial3D
var _mat_pitch_tex: StandardMaterial3D
var _mat_concrete: StandardMaterial3D
var _mat_white: StandardMaterial3D
var _mat_glass: StandardMaterial3D
var _mat_wood: StandardMaterial3D
var _mat_steel: StandardMaterial3D
var _mat_gold_unshaded: StandardMaterial3D
var _mat_red_cross: StandardMaterial3D
var _mat_ball_white: StandardMaterial3D
var _mat_ball_dark: StandardMaterial3D
var _mat_shadow_disc: StandardMaterial3D

# Ambient Animated World Props
var _clouds: Array[Node3D] = []
var _waving_flags: Array[MeshInstance3D] = []

# 0. President's 3D Office ("office" at Vector3(0, 0, 120))
var _office_root: Node3D
var _office_secretary: Node3D
var _office_sec_head: Node3D
var _office_sec_body: Node3D

# A. Stadium (4 visual upgrade tiers: lv 0..3 with crowd_stands.jpg)
var _stadium_root: Node3D
var _stadium_tiers: Array[Node3D] = []
var _fireworks_west: CPUParticles3D
var _fireworks_east: CPUParticles3D

# B. Clubhouse & Side Facilities Plaza
var _clubhouse_root: Node3D
var _clubhouse_tiers: Array[Node3D] = []
var _gym_tiers: Array[Node3D] = []
var _medical_tiers: Array[Node3D] = []
var _youth_tiers: Array[Node3D] = []
var _shop_tiers: Array[Node3D] = []

# C. Live 3D Practice Pitch (3 turf tiers + 8 live training Player3DActors)
var _practice_root: Node3D
var _practice_turf_tiers: Array[Node3D] = []
var _train_actors: Array[Player3DActor] = []
var _train_ball_node: Node3D
var _train_ball_mesh: MeshInstance3D
var _train_ball_pos: Vector3 = Vector3(10.0, 0.25, 24.0)
var _train_ball_vel: Vector3 = Vector3.ZERO
var _train_pass_idx: int = 1
var _train_pass_timer: float = 1.4
var _train_pass_count: int = 0
var _train_rondo_spots: Array[Vector3] = []

# C2. Pre-Match 3D Waving Dual Club Flags ("prematch")
var _prematch_flags_root: Node3D
var _prematch_home_segs: Array[MeshInstance3D] = []
var _prematch_away_segs: Array[MeshInstance3D] = []

# D. 3D Formation & Glowing Chemistry Beams & Blue Tactical ZONE Band
var _formation_root: Node3D
var _formation_actors: Array[Player3DActor] = []
var _formation_zone_band: Node3D
var _chem_beams_root: Node3D
var _chem_pulse_mats: Array[StandardMaterial3D] = []
var _selected_formation_slot: int = -1
var _show_chem_beams: bool = true
var _world_env: Environment = null

# E. Match Engine 3D Nodes & Agents
var _match_root: Node3D
var _ball_node: Node3D
var _ball_mesh: MeshInstance3D
var _ball_shadow: MeshInstance3D
var _ball_sparks: CPUParticles3D
var _carrier_ring: MeshInstance3D
var _agents: Array = []

# Match Simulation State
var _running: bool = false
var _finished: bool = false
var _speed: int = 2
var _mentality: String = "balanced"
var _minute: float = 0.0
var _last_emitted_min: int = -1
var _last_emitted_carrier_idx: int = -2
var _halftime_done: bool = false
var _phase_pause: float = 0.0
var _decision_cd: float = 0.0
var _commentary_cd: float = 0.0
var _hikari_cd: float = 6.0

# Match Camera & VFX State
var _hikari_timer: float = 0.0
var _hikari_focus_pos: Vector3 = Vector3.ZERO
var _hikari_orbit_phase: float = 0.0
var _goal_zoom_timer: float = 0.0
var _goal_focus_pos: Vector3 = Vector3.ZERO
var _kick_spark_timer: float = 0.0

# Cached Club & Match Rosters
var _state_ref: GameState = null
var _fix_ref: Dictionary = {}
var _club_kit_color: Color = Color(0.06, 0.36, 0.84, 1.0)
var _away_kit_color: Color = Color(0.84, 0.16, 0.20, 1.0)
var _club_name: String = "九龍FC"
var _opp_name: String = "對手球會"
var _opp_power: float = 58.0
var _my_avg_chem: float = 40.0
var _attendance: int = 12000

var _live_starters: Array = []
var _live_bench: Array = []
var _subs_left: int = 3
var _starters_used_ids: Dictionary = {}
var _starters_used_list: Array = []

var _my_goals: int = 0
var _opp_goals: int = 0
var _my_scorers_display: Array = []
var _opp_scorers_display: Array = []
var _goal_scorers_ids: Array = []
var _assisters_ids: Array = []

# Match Ball Physics State
var _ball_pos: Vector3 = Vector3(0.0, 0.26, 0.0)
var _ball_vel: Vector3 = Vector3.ZERO
var _ball_owner_idx: int = -1
var _ball_last_team: int = 0
var _ball_last_toucher_idx: int = -1
var _ball_assist_idx: int = -1
var _ball_is_shot: bool = false
var _ball_shot_power: float = 0.0
var _ball_shot_hikari: bool = false
var _ball_shot_team: int = 0


func _ready() -> void:
	_rng.randomize()
	_ensure_world_built()
	_safe_camera_look_at()


func _ensure_world_built() -> void:
	if _world_built:
		return
	_world_built = true

	_load_textures()
	_init_shared_materials()
	_build_environment_and_sun()
	_build_office_interior()
	_build_parklands_and_clouds()
	_build_stadium_complex()
	_build_clubhouse_and_facilities()
	_build_practice_pitch_and_squad()
	_build_prematch_flags_stage()
	_build_formation_stage()
	_build_match_stage()
	_build_camera()

	_apply_facility_tiers({
		"stadium": 0,
		"turf": 0,
		"clubhouse": 0,
		"gym": 0,
		"medical": 0,
		"youth": 0,
		"shop": 0,
	})
	_update_stage_visibility()


func _load_tex_safe(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var res: Resource = ResourceLoader.load(path)
		if res is Texture2D:
			return res as Texture2D
	return null


func _load_textures() -> void:
	_tex_pitch = _load_tex_safe("res://assets/textures/pitch_grass.png")
	_tex_crowd = _load_tex_safe("res://assets/textures/crowd_stands.jpg")
	_tex_city_window = _load_tex_safe("res://assets/textures/city_window.jpg")


func _make_std_mat(col: Color, rough: float = 0.78, unshaded: bool = false) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _make_crowd_ramp_mat(uv_scale: Vector3) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.roughness = 0.85
	if _tex_crowd != null:
		m.albedo_texture = _tex_crowd
		m.uv1_scale = uv_scale
	else:
		m.albedo_color = Color(0.32, 0.44, 0.64, 1.0)
	return m


func _init_shared_materials() -> void:
	_mat_club_accent = _make_std_mat(_club_kit_color, 0.50)
	_mat_club_dark = _make_std_mat(_club_kit_color.darkened(0.45), 0.65)
	_mat_away_flag = _make_std_mat(_away_kit_color, 0.50)
	_mat_concrete = _make_std_mat(Color(0.80, 0.83, 0.87, 1.0), 0.86)
	_mat_white = _make_std_mat(Color(0.96, 0.97, 0.99, 1.0), 0.55)
	_mat_glass = _make_std_mat(Color(0.42, 0.78, 0.96, 1.0), 0.22)
	_mat_wood = _make_std_mat(Color(0.62, 0.44, 0.28, 1.0), 0.84)
	_mat_steel = _make_std_mat(Color(0.66, 0.72, 0.78, 1.0), 0.48)
	_mat_gold_unshaded = _make_std_mat(Color(1.0, 0.90, 0.26, 1.0), 0.15, true)
	_mat_red_cross = _make_std_mat(Color(0.92, 0.14, 0.16, 1.0), 0.35, true)
	_mat_ball_white = _make_std_mat(Color(0.98, 0.99, 1.0, 1.0), 0.35)
	_mat_ball_dark = _make_std_mat(Color(0.10, 0.12, 0.18, 1.0), 0.42)

	_mat_shadow_disc = StandardMaterial3D.new()
	_mat_shadow_disc.albedo_color = Color(0.03, 0.08, 0.03, 0.46)
	_mat_shadow_disc.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_shadow_disc.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_mat_pitch_tex = StandardMaterial3D.new()
	_mat_pitch_tex.roughness = 0.88
	if _tex_pitch != null:
		_mat_pitch_tex.albedo_texture = _tex_pitch
	else:
		_mat_pitch_tex.albedo_color = Color(0.14, 0.52, 0.22, 1.0)


func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	if rot_deg != Vector3.ZERO:
		mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_cyl(parent: Node3D, top_r: float, bot_r: float, h: float, pos: Vector3, mat: Material, segs: int = 8, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	if rot_deg != Vector3.ZERO:
		mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_sphere(parent: Node3D, r: float, pos: Vector3, mat: Material, segs: int = 10, rings: int = 6, sc: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = segs
	sm.rings = rings
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	if sc != Vector3.ONE:
		mi.scale = sc
	parent.add_child(mi)
	return mi


func _add_crowd_slope(parent: Node3D, w: float, slope_len: float, pos: Vector3, rot_deg: Vector3, uv_scale: Vector3) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(w, slope_len)
	mi.mesh = pm
	mi.material_override = _make_crowd_ramp_mat(uv_scale)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _build_environment_and_sun() -> void:
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky: Sky = Sky.new()
	var sky_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.08, 0.44, 0.92, 1.0)
	sky_mat.sky_horizon_color = Color(0.64, 0.86, 1.0, 1.0)
	sky_mat.ground_bottom_color = Color(0.16, 0.34, 0.18, 1.0)
	sky_mat.ground_horizon_color = Color(0.56, 0.78, 0.88, 1.0)
	sky_mat.sun_angle_max = 16.0
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.84, 0.89, 0.96, 1.0)
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	_world_env = env

	var we: WorldEnvironment = WorldEnvironment.new()
	we.name = "WorldEnv"
	we.environment = env
	add_child(we)

	# Single warm afternoon DirectionalLight3D, shadowless for locked 60fps on iPhone Xogot
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.name = "SunLight"
	sun.light_color = Color(1.0, 0.95, 0.86, 1.0)
	sun.light_energy = 1.28
	sun.shadow_enabled = false
	sun.rotation_degrees = Vector3(-44.0, 36.0, 0.0)
	add_child(sun)


# ==============================================================================
# 0. AUTHENTIC 3D PRESIDENT'S OFFICE ("office" at Vector3(0, 0, 120))
#    Matches original Sakatsuku 2002 PC President's Office with Tokyo skyline
# ==============================================================================
func _build_office_interior() -> void:
	_office_root = Node3D.new()
	_office_root.name = "PresidentOffice3D"
	_office_root.position = OFFICE_CENTER
	add_child(_office_root)

	var floor_wood: StandardMaterial3D = _make_std_mat(Color(0.58, 0.38, 0.21, 1.0), 0.46)
	var floor_plank: StandardMaterial3D = _make_std_mat(Color(0.50, 0.32, 0.17, 1.0), 0.50)
	var wall_cream: StandardMaterial3D = _make_std_mat(Color(0.94, 0.91, 0.84, 1.0), 0.86)
	var ceiling_mat: StandardMaterial3D = _make_std_mat(Color(0.96, 0.95, 0.92, 1.0), 0.90)
	var baseboard_wood: StandardMaterial3D = _make_std_mat(Color(0.42, 0.26, 0.14, 1.0), 0.65)
	var door_oak: StandardMaterial3D = _make_std_mat(Color(0.48, 0.29, 0.15, 1.0), 0.58)
	var hallway_glow: StandardMaterial3D = _make_std_mat(Color(1.0, 0.94, 0.80, 1.0), 0.2, true)
	var marble_top: StandardMaterial3D = _make_std_mat(Color(0.92, 0.91, 0.89, 1.0), 0.24)
	var desk_mahogany: StandardMaterial3D = _make_std_mat(Color(0.36, 0.20, 0.12, 1.0), 0.52)
	var curtain_red: StandardMaterial3D = _make_std_mat(Color(0.58, 0.10, 0.14, 1.0), 0.88)
	var curtain_plaid: StandardMaterial3D = _make_std_mat(Color(0.38, 0.06, 0.09, 1.0), 0.88)
	var curtain_gold: StandardMaterial3D = _make_std_mat(Color(0.84, 0.68, 0.28, 1.0), 0.42)
	var chair_purple: StandardMaterial3D = _make_std_mat(Color(0.40, 0.18, 0.56, 1.0), 0.68)
	var crt_silver: StandardMaterial3D = _make_std_mat(Color(0.80, 0.81, 0.78, 1.0), 0.45)
	var crt_screen: StandardMaterial3D = _make_std_mat(Color(0.38, 0.72, 0.96, 1.0), 0.12, true)
	var copier_grey: StandardMaterial3D = _make_std_mat(Color(0.84, 0.85, 0.87, 1.0), 0.55)
	var dark_trim: StandardMaterial3D = _make_std_mat(Color(0.16, 0.18, 0.22, 1.0), 0.50)
	var lamp_glow: StandardMaterial3D = _make_std_mat(Color(1.0, 0.90, 0.48, 1.0), 0.15, true)
	var plant_leaf: StandardMaterial3D = _make_std_mat(Color(0.14, 0.48, 0.20, 1.0), 0.78)
	var pot_clay: StandardMaterial3D = _make_std_mat(Color(0.68, 0.36, 0.22, 1.0), 0.80)

	# --- 1. WARM HARDWOOD FLOOR & CLASSIC PATTERNED PERSIAN RUG ---
	_add_box(_office_root, Vector3(10.0, 0.14, 8.2), Vector3(0.0, -0.07, 0.0), floor_wood)
	for px in range(-4, 5):
		_add_box(_office_root, Vector3(0.04, 0.01, 8.0), Vector3(float(px) * 1.05, 0.004, 0.0), floor_plank)

	var rug_crimson: StandardMaterial3D = _make_std_mat(Color(0.56, 0.12, 0.15, 1.0), 0.92)
	var rug_navy: StandardMaterial3D = _make_std_mat(Color(0.14, 0.20, 0.40, 1.0), 0.92)
	var rug_cream: StandardMaterial3D = _make_std_mat(Color(0.92, 0.88, 0.76, 1.0), 0.92)
	_add_box(_office_root, Vector3(4.3, 0.018, 3.1), Vector3(-0.2, 0.009, 0.15), rug_cream)
	_add_box(_office_root, Vector3(3.9, 0.022, 2.85), Vector3(-0.2, 0.011, 0.15), curtain_gold)
	_add_box(_office_root, Vector3(3.5, 0.026, 2.45), Vector3(-0.2, 0.013, 0.15), rug_crimson)
	_add_box(_office_root, Vector3(1.65, 0.030, 1.15), Vector3(-0.2, 0.015, 0.15), rug_navy)
	_add_box(_office_root, Vector3(0.92, 0.033, 0.62), Vector3(-0.2, 0.017, 0.15), curtain_gold)

	# --- 2. CREAM WALLS + WOOD BASEBOARDS + CEILING + RECESSED LIGHT PANELS ---
	# Ceiling
	_add_box(_office_root, Vector3(10.0, 0.16, 8.2), Vector3(0.0, 3.88, 0.0), ceiling_mat)
	_add_box(_office_root, Vector3(1.8, 0.04, 0.9), Vector3(-1.4, 3.79, -0.4), hallway_glow)
	_add_box(_office_root, Vector3(1.8, 0.04, 0.9), Vector3(1.6, 3.79, -0.4), hallway_glow)

	# Right East Wall + Wood Baseboard
	_add_box(_office_root, Vector3(0.20, 3.85, 8.2), Vector3(4.85, 1.92, 0.0), wall_cream)
	_add_box(_office_root, Vector3(0.24, 0.20, 8.2), Vector3(4.82, 0.10, 0.0), baseboard_wood)

	# Left West Wall with Half-Open Wooden Doorway Cutout (z = 0.0..1.5)
	_add_box(_office_root, Vector3(0.20, 3.85, 3.9), Vector3(-4.75, 1.92, -2.05), wall_cream)
	_add_box(_office_root, Vector3(0.20, 3.85, 2.5), Vector3(-4.75, 1.92, 2.85), wall_cream)
	_add_box(_office_root, Vector3(0.20, 1.35, 1.7), Vector3(-4.75, 3.18, 0.75), wall_cream)
	_add_box(_office_root, Vector3(0.24, 0.20, 3.9), Vector3(-4.72, 0.10, -2.05), baseboard_wood)
	_add_box(_office_root, Vector3(0.24, 0.20, 2.5), Vector3(-4.72, 0.10, 2.85), baseboard_wood)

	# Glowing sunlit hallway behind left doorway + Half-open wooden door leaf
	_add_box(_office_root, Vector3(0.12, 2.60, 1.85), Vector3(-5.35, 1.30, 0.75), hallway_glow)
	_add_box(_office_root, Vector3(0.24, 2.55, 0.10), Vector3(-4.70, 1.28, -0.08), baseboard_wood)
	_add_box(_office_root, Vector3(0.24, 2.55, 0.10), Vector3(-4.70, 1.28, 1.58), baseboard_wood)
	_add_box(_office_root, Vector3(0.24, 0.12, 1.76), Vector3(-4.70, 2.52, 0.75), baseboard_wood)
	var door_pivot: Node3D = Node3D.new()
	door_pivot.position = Vector3(-4.62, 0.0, -0.02)
	door_pivot.rotation_degrees = Vector3(0.0, 42.0, 0.0)
	_office_root.add_child(door_pivot)
	_add_box(door_pivot, Vector3(0.09, 2.45, 1.48), Vector3(0.0, 1.225, 0.74), door_oak)
	_add_sphere(door_pivot, 0.06, Vector3(0.09, 1.12, 1.32), curtain_gold, 8, 5)

	# --- 3. NORTH REAR WALL WITH TWO TALL FLOOR-TO-CEILING WINDOWS + TOKYO SKYLINE ---
	# Pillars between/around two wide tall windows (Window L: x=-3.3..-0.35, Window R: x=+0.35..+3.3)
	_add_box(_office_root, Vector3(1.5, 3.85, 0.24), Vector3(-4.10, 1.92, -3.75), wall_cream)
	_add_box(_office_root, Vector3(0.75, 3.85, 0.24), Vector3(0.0, 1.92, -3.75), wall_cream)
	_add_box(_office_root, Vector3(1.5, 3.85, 0.24), Vector3(4.10, 1.92, -3.75), wall_cream)
	_add_box(_office_root, Vector3(9.8, 0.42, 0.24), Vector3(0.0, 3.64, -3.75), wall_cream)
	_add_box(_office_root, Vector3(9.8, 0.34, 0.26), Vector3(0.0, 0.17, -3.75), wall_cream)
	_add_box(_office_root, Vector3(9.8, 0.18, 0.30), Vector3(0.0, 0.09, -3.68), baseboard_wood)

	# Window Mullion Frames + Subtle Translucent Glass Panes
	var win_glass: StandardMaterial3D = StandardMaterial3D.new()
	win_glass.albedo_color = Color(0.84, 0.94, 1.0, 0.12)
	win_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	win_glass.roughness = 0.1
	for wx in [-1.85, 1.85]:
		_add_box(_office_root, Vector3(2.96, 3.12, 0.04), Vector3(wx, 1.88, -3.75), win_glass)
		_add_box(_office_root, Vector3(0.07, 3.12, 0.12), Vector3(wx, 1.88, -3.72), _mat_white)
		_add_box(_office_root, Vector3(2.96, 0.07, 0.12), Vector3(wx, 1.55, -3.72), _mat_white)
		# Brass Curtain Rod
		_add_cyl(_office_root, 0.03, 0.03, 3.55, Vector3(wx, 3.44, -3.52), curtain_gold, 8, Vector3(0.0, 0.0, 90.0))
		# Deep Crimson Checkered/Plaid Curtains flanking each window
		for side in [-1.0, 1.0]:
			var cx: float = wx + side * 1.38
			_add_box(_office_root, Vector3(0.46, 3.24, 0.14), Vector3(cx, 1.80, -3.52), curtain_red)
			_add_box(_office_root, Vector3(0.14, 3.24, 0.16), Vector3(cx - 0.10, 1.80, -3.50), curtain_plaid)
			_add_box(_office_root, Vector3(0.12, 3.24, 0.16), Vector3(cx + 0.12, 1.80, -3.50), curtain_plaid)
			for hy in [0.65, 1.35, 2.05, 2.75]:
				_add_box(_office_root, Vector3(0.47, 0.07, 0.16), Vector3(cx, hy, -3.50), curtain_plaid)

	# Sunny Tokyo Skyline Backdrop outside windows (city_window.jpg!)
	var city_plane: MeshInstance3D = MeshInstance3D.new()
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(11.6, 6.2)
	city_plane.mesh = qm
	var city_mat: StandardMaterial3D = StandardMaterial3D.new()
	city_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if _tex_city_window != null:
		city_mat.albedo_texture = _tex_city_window
	else:
		city_mat.albedo_color = Color(0.45, 0.78, 0.98, 1.0)
	city_plane.material_override = city_mat
	city_plane.position = Vector3(0.0, 2.15, -5.1)
	_office_root.add_child(city_plane)

	# --- 4. CURVED MARBLE EXECUTIVE DESK + 2 CRT MONITORS + LAPTOP + DESK LAMP ---
	var desk_root: Node3D = Node3D.new()
	desk_root.position = Vector3(0.75, 0.0, -0.85)
	_office_root.add_child(desk_root)

	# 3-segment curved marble desktop + mahogany modesty panels
	_add_box(desk_root, Vector3(2.25, 0.09, 0.96), Vector3(0.0, 0.80, 0.0), marble_top)
	_add_box(desk_root, Vector3(2.15, 0.76, 0.84), Vector3(0.0, 0.38, 0.0), desk_mahogany)
	_add_box(desk_root, Vector3(1.10, 0.09, 0.88), Vector3(-1.35, 0.80, 0.28), marble_top, Vector3(0.0, 26.0, 0.0))
	_add_box(desk_root, Vector3(1.02, 0.76, 0.78), Vector3(-1.35, 0.38, 0.28), desk_mahogany, Vector3(0.0, 26.0, 0.0))
	_add_box(desk_root, Vector3(1.10, 0.09, 0.88), Vector3(1.35, 0.80, 0.28), marble_top, Vector3(0.0, -26.0, 0.0))
	_add_box(desk_root, Vector3(1.02, 0.76, 0.78), Vector3(1.35, 0.38, 0.28), desk_mahogany, Vector3(0.0, -26.0, 0.0))

	# Two 2002-era Silver-Grey CRT Monitors (slightly angled on desk)
	for m_cfg in [[Vector3(-0.75, 0.85, -0.05), 18.0], [Vector3(0.95, 0.85, 0.02), -24.0]]:
		var m_node: Node3D = Node3D.new()
		m_node.position = m_cfg[0] as Vector3
		m_node.rotation_degrees = Vector3(0.0, float(m_cfg[1]), 0.0)
		desk_root.add_child(m_node)
		_add_box(m_node, Vector3(0.32, 0.06, 0.28), Vector3(0.0, 0.03, 0.0), crt_silver)
		_add_box(m_node, Vector3(0.46, 0.40, 0.34), Vector3(0.0, 0.26, 0.0), crt_silver)
		_add_box(m_node, Vector3(0.30, 0.26, 0.22), Vector3(0.0, 0.26, -0.20), crt_silver)
		_add_box(m_node, Vector3(0.38, 0.30, 0.02), Vector3(0.0, 0.27, 0.175), crt_screen)
		_add_box(m_node, Vector3(0.42, 0.03, 0.15), Vector3(0.0, 0.015, 0.30), crt_silver)

	# Silver Laptop centered on executive desk
	var lap: Node3D = Node3D.new()
	lap.position = Vector3(0.08, 0.85, 0.12)
	lap.rotation_degrees = Vector3(0.0, -8.0, 0.0)
	desk_root.add_child(lap)
	_add_box(lap, Vector3(0.38, 0.03, 0.28), Vector3(0.0, 0.015, 0.0), crt_silver)
	_add_box(lap, Vector3(0.38, 0.26, 0.025), Vector3(0.0, 0.14, -0.14), crt_silver, Vector3(-16.0, 0.0, 0.0))
	_add_box(lap, Vector3(0.33, 0.21, 0.01), Vector3(0.0, 0.14, -0.122), crt_screen, Vector3(-16.0, 0.0, 0.0))

	# Warm Yellow Executive Desk Lamp
	_add_cyl(desk_root, 0.10, 0.13, 0.05, Vector3(-1.42, 0.87, 0.12), curtain_gold, 10)
	_add_cyl(desk_root, 0.025, 0.025, 0.34, Vector3(-1.42, 1.05, 0.12), curtain_gold, 8)
	_add_cyl(desk_root, 0.11, 0.20, 0.22, Vector3(-1.42, 1.26, 0.12), lamp_glow, 10)

	# --- 5. PURPLE HIGH-BACK ROLLING EXECUTIVE CHAIR ---
	var chair: Node3D = Node3D.new()
	chair.position = Vector3(0.75, 0.0, -1.85)
	chair.rotation_degrees = Vector3(0.0, 12.0, 0.0)
	_office_root.add_child(chair)
	_add_cyl(chair, 0.05, 0.05, 0.44, Vector3(0.0, 0.26, 0.0), _mat_steel, 8)
	for leg_ang in [0.0, 72.0, 144.0, 216.0, 288.0]:
		var rad: float = deg_to_rad(leg_ang)
		_add_box(chair, Vector3(0.36, 0.05, 0.06), Vector3(cos(rad) * 0.18, 0.08, sin(rad) * 0.18), dark_trim, Vector3(0.0, -leg_ang, 0.0))
		_add_sphere(chair, 0.045, Vector3(cos(rad) * 0.34, 0.045, sin(rad) * 0.34), dark_trim, 6, 4)
	_add_box(chair, Vector3(0.62, 0.12, 0.58), Vector3(0.0, 0.52, 0.0), chair_purple)
	_add_box(chair, Vector3(0.58, 0.88, 0.13), Vector3(0.0, 0.98, -0.25), chair_purple, Vector3(-6.0, 0.0, 0.0))
	_add_box(chair, Vector3(0.38, 0.22, 0.14), Vector3(0.0, 1.46, -0.28), chair_purple)
	_add_box(chair, Vector3(0.08, 0.24, 0.42), Vector3(-0.34, 0.68, 0.0), dark_trim)
	_add_box(chair, Vector3(0.08, 0.24, 0.42), Vector3(0.34, 0.68, 0.0), dark_trim)

	# --- 6. LEFT WALL OFFICE PHOTOCOPIER + POTTED PLANTS + TROPHY CABINET ---
	var copier: Node3D = Node3D.new()
	copier.position = Vector3(-3.85, 0.0, -1.75)
	_office_root.add_child(copier)
	_add_box(copier, Vector3(0.95, 1.05, 0.82), Vector3(0.0, 0.525, 0.0), copier_grey)
	_add_box(copier, Vector3(0.98, 0.10, 0.85), Vector3(0.0, 1.10, 0.0), _mat_white)
	_add_box(copier, Vector3(0.04, 0.22, 0.62), Vector3(0.48, 0.32, 0.0), dark_trim)
	_add_box(copier, Vector3(0.04, 0.22, 0.62), Vector3(0.48, 0.64, 0.0), dark_trim)
	_add_box(copier, Vector3(0.18, 0.06, 0.28), Vector3(0.38, 1.06, 0.20), dark_trim)
	var led_green: StandardMaterial3D = _make_std_mat(Color(0.22, 0.96, 0.36, 1.0), 0.1, true)
	_add_box(copier, Vector3(0.05, 0.04, 0.06), Vector3(0.44, 1.08, 0.20), led_green)

	# Two Lush Potted Green Office Plants framing the sunlit windows
	for p_pos in [Vector3(-3.85, 0.0, -3.05), Vector3(3.75, 0.0, -2.95)]:
		var pl: Node3D = Node3D.new()
		pl.position = p_pos
		_office_root.add_child(pl)
		_add_cyl(pl, 0.30, 0.22, 0.54, Vector3(0.0, 0.27, 0.0), pot_clay, 10)
		_add_cyl(pl, 0.05, 0.07, 1.15, Vector3(0.0, 0.95, 0.0), baseboard_wood, 6)
		_add_sphere(pl, 0.54, Vector3(0.0, 1.65, 0.0), plant_leaf, 8, 5, Vector3(1.1, 0.88, 1.1))
		_add_sphere(pl, 0.42, Vector3(-0.34, 1.35, 0.22), plant_leaf, 8, 5)
		_add_sphere(pl, 0.42, Vector3(0.32, 1.42, -0.18), plant_leaf, 8, 5)

	# Side Trophy & Binder Shelf on right wall
	_add_box(_office_root, Vector3(0.55, 2.1, 1.8), Vector3(4.35, 1.05, -0.4), desk_mahogany)
	_add_cyl(_office_root, 0.14, 0.08, 0.34, Vector3(4.15, 2.28, -0.6), curtain_gold, 10)
	_add_cyl(_office_root, 0.12, 0.07, 0.28, Vector3(4.15, 2.25, -0.1), _mat_steel, 10)

	# --- 7. ANIMATED 3D SECRETARY CHARACTER STANDING BESIDE DESK ---
	_build_office_secretary()


func _build_office_secretary() -> void:
	_office_secretary = Node3D.new()
	_office_secretary.name = "OfficeSecretary3D"
	_office_secretary.position = Vector3(-1.55, 0.0, -0.35)
	_office_secretary.rotation_degrees = Vector3(0.0, 26.0, 0.0)
	_office_root.add_child(_office_secretary)

	var blazer_navy: StandardMaterial3D = _make_std_mat(Color(0.14, 0.24, 0.48, 1.0), 0.65)
	var skirt_navy: StandardMaterial3D = _make_std_mat(Color(0.11, 0.19, 0.38, 1.0), 0.68)
	var blouse_white: StandardMaterial3D = _make_std_mat(Color(0.98, 0.98, 1.0, 1.0), 0.60)
	var skin_mat: StandardMaterial3D = _make_std_mat(Color(0.97, 0.82, 0.72, 1.0), 0.65)
	var hair_brown: StandardMaterial3D = _make_std_mat(Color(0.20, 0.12, 0.08, 1.0), 0.72)
	var shoe_mat: StandardMaterial3D = _make_std_mat(Color(0.12, 0.12, 0.16, 1.0), 0.42)
	var board_mat: StandardMaterial3D = _make_std_mat(Color(0.42, 0.26, 0.15, 1.0), 0.65)

	# Contact floor shadow
	_add_cyl(_office_secretary, 0.36, 0.36, 0.015, Vector3(0.0, 0.01, 0.0), _mat_shadow_disc, 12)

	# Legs & heels
	for lx in [-0.10, 0.10]:
		_add_cyl(_office_secretary, 0.06, 0.05, 0.64, Vector3(lx, 0.36, 0.0), skin_mat, 8)
		_add_box(_office_secretary, Vector3(0.11, 0.08, 0.20), Vector3(lx, 0.04, 0.03), shoe_mat)

	# Upper body pivot for gentle breathing animation
	_office_sec_body = Node3D.new()
	_office_sec_body.position = Vector3(0.0, 0.66, 0.0)
	_office_secretary.add_child(_office_sec_body)

	# Pencil skirt & tailored blazer + white blouse V-collar
	_add_cyl(_office_sec_body, 0.18, 0.22, 0.42, Vector3(0.0, 0.12, 0.0), skirt_navy, 10)
	_add_box(_office_sec_body, Vector3(0.36, 0.46, 0.22), Vector3(0.0, 0.52, 0.0), blazer_navy)
	_add_box(_office_sec_body, Vector3(0.14, 0.22, 0.23), Vector3(0.0, 0.62, 0.01), blouse_white)

	# Arms gently holding wooden clipboard with schedule sheet
	_add_box(_office_sec_body, Vector3(0.11, 0.38, 0.11), Vector3(-0.23, 0.50, 0.08), blazer_navy, Vector3(-36.0, 0.0, 10.0))
	_add_box(_office_sec_body, Vector3(0.11, 0.38, 0.11), Vector3(0.23, 0.50, 0.08), blazer_navy, Vector3(-36.0, 0.0, -10.0))
	_add_box(_office_sec_body, Vector3(0.26, 0.34, 0.025), Vector3(0.0, 0.46, 0.24), board_mat, Vector3(-28.0, 0.0, 0.0))
	_add_box(_office_sec_body, Vector3(0.21, 0.27, 0.03), Vector3(0.0, 0.46, 0.248), blouse_white, Vector3(-28.0, 0.0, 0.0))

	# Neck & animated Head with neat bobbed hair
	_add_cyl(_office_sec_body, 0.055, 0.06, 0.10, Vector3(0.0, 0.79, 0.0), skin_mat, 8)
	_office_sec_head = Node3D.new()
	_office_sec_head.position = Vector3(0.0, 0.94, 0.0)
	_office_sec_body.add_child(_office_sec_head)
	_add_sphere(_office_sec_head, 0.155, Vector3.ZERO, skin_mat, 12, 6)
	_add_sphere(_office_sec_head, 0.168, Vector3(0.0, 0.04, -0.02), hair_brown, 12, 6, Vector3(1.04, 1.02, 1.06))
	_add_box(_office_sec_head, Vector3(0.32, 0.18, 0.16), Vector3(0.0, -0.08, -0.06), hair_brown)


func _build_parklands_and_clouds() -> void:
	var land_root: Node3D = Node3D.new()
	land_root.name = "Parklands"
	add_child(land_root)

	# Wide lush Japanese sports park ground plane (stops well before Office at Z=120)
	var ground_mesh: PlaneMesh = PlaneMesh.new()
	ground_mesh.size = Vector2(220.0, 150.0)
	var ground_mi: MeshInstance3D = MeshInstance3D.new()
	ground_mi.mesh = ground_mesh
	ground_mi.position = Vector3(0.0, -0.14, 10.0)
	ground_mi.material_override = _make_std_mat(Color(0.20, 0.54, 0.24, 1.0), 0.94)
	land_root.add_child(ground_mi)

	# Paved walkways connecting Stadium, Clubhouse Plaza, Practice Pitch, and Youth Pitch
	var path_mat: StandardMaterial3D = _make_std_mat(Color(0.76, 0.78, 0.80, 1.0), 0.90)
	var curb_mat: StandardMaterial3D = _make_std_mat(Color(0.88, 0.89, 0.91, 1.0), 0.82)
	_add_box(land_root, Vector3(58.0, 0.12, 4.2), Vector3(-6.0, -0.07, 15.2), path_mat)
	_add_box(land_root, Vector3(4.6, 0.12, 14.0), Vector3(-16.0, -0.07, 20.0), path_mat)
	_add_box(land_root, Vector3(24.0, 0.12, 3.6), Vector3(-6.0, -0.07, 24.5), path_mat)
	_add_box(land_root, Vector3(26.0, 0.14, 18.0), Vector3(-23.5, -0.06, 24.5), curb_mat)

	# Distant rolling Japanese hillside silhouettes & pastel city skyline along far horizon
	var hill_mat: StandardMaterial3D = _make_std_mat(Color(0.18, 0.48, 0.28, 1.0), 0.95)
	var hill_positions: Array[Vector3] = [
		Vector3(-68.0, -4.0, -56.0),
		Vector3(-24.0, -5.0, -64.0),
		Vector3(28.0, -4.5, -62.0),
		Vector3(72.0, -4.0, -52.0),
		Vector3(-82.0, -4.5, 6.0),
		Vector3(76.0, -4.5, 14.0),
	]
	for hp in hill_positions:
		_add_sphere(land_root, 24.0, hp, hill_mat, 10, 6, Vector3(1.5, 0.55, 1.1))

	var bldg_mat_a: StandardMaterial3D = _make_std_mat(Color(0.76, 0.83, 0.92, 1.0), 0.80)
	var bldg_mat_b: StandardMaterial3D = _make_std_mat(Color(0.84, 0.88, 0.94, 1.0), 0.80)
	for i in range(12):
		var bx: float = -54.0 + float(i) * 10.0
		var bh: float = 8.0 + float((i * 7) % 13)
		var bz: float = -54.0 - float((i * 3) % 7)
		_add_box(land_root, Vector3(5.2, bh, 5.0), Vector3(bx, bh * 0.5 - 0.14, bz), bldg_mat_a if (i % 2 == 0) else bldg_mat_b)

	# Fluffy floating 3D Sega clouds drifting in the blue sky
	var cloud_mat: StandardMaterial3D = _make_std_mat(Color(0.98, 0.99, 1.0, 1.0), 0.95, true)
	var cloud_coords: Array[Vector3] = [
		Vector3(-44.0, 26.0, -34.0),
		Vector3(-12.0, 29.0, -42.0),
		Vector3(24.0, 25.0, -36.0),
		Vector3(52.0, 28.0, -20.0),
		Vector3(-52.0, 27.0, 8.0),
		Vector3(38.0, 30.0, 10.0),
		Vector3(-4.0, 27.5, -18.0),
	]
	_clouds.clear()
	for idx in range(cloud_coords.size()):
		var cl: Node3D = Node3D.new()
		cl.name = "Cloud_%d" % idx
		cl.position = cloud_coords[idx]
		land_root.add_child(cl)
		_add_sphere(cl, 3.2, Vector3.ZERO, cloud_mat, 8, 5, Vector3(1.4, 0.68, 0.9))
		_add_sphere(cl, 2.5, Vector3(-2.8, -0.3, 0.3), cloud_mat, 8, 5, Vector3(1.2, 0.65, 0.9))
		_add_sphere(cl, 2.7, Vector3(2.9, -0.2, -0.2), cloud_mat, 8, 5, Vector3(1.3, 0.68, 0.9))
		_add_sphere(cl, 2.1, Vector3(0.4, 1.2, 0.1), cloud_mat, 8, 5, Vector3(1.2, 0.72, 0.85))
		_clouds.append(cl)

	# Japanese Cherry Blossom Trees (Sakura) + Park Pine Trees
	var sakura_coords: Array[Vector3] = [
		Vector3(-15.5, 0.0, 14.5),
		Vector3(-6.5, 0.0, 14.2),
		Vector3(4.0, 0.0, 14.5),
		Vector3(16.0, 0.0, 14.2),
		Vector3(-28.0, 0.0, 14.5),
		Vector3(-37.5, 0.0, 24.0),
		Vector3(-24.5, 0.0, 35.5),
		Vector3(-3.0, 0.0, 22.0),
		Vector3(-2.5, 0.0, 31.5),
		Vector3(23.5, 0.0, 19.0),
		Vector3(23.5, 0.0, 30.0),
		Vector3(10.0, 0.0, 34.5),
		Vector3(-27.0, 0.0, 34.5),
		Vector3(26.0, 0.0, 11.5),
	]
	for sc in sakura_coords:
		_build_sakura_tree(land_root, sc)

	var pine_coords: Array[Vector3] = [
		Vector3(-32.0, 0.0, -16.0),
		Vector3(-34.0, 0.0, 4.0),
		Vector3(32.0, 0.0, -14.0),
		Vector3(34.0, 0.0, 6.0),
		Vector3(-42.0, 0.0, 16.0),
		Vector3(-42.0, 0.0, 33.0),
		Vector3(30.0, 0.0, 25.0),
		Vector3(22.0, 0.0, 37.0),
	]
	for pc in pine_coords:
		_build_pine_tree(land_root, pc)


func _build_sakura_tree(parent: Node3D, pos: Vector3) -> void:
	var t_root: Node3D = Node3D.new()
	t_root.position = pos
	parent.add_child(t_root)

	var trunk_mat: StandardMaterial3D = _make_std_mat(Color(0.42, 0.28, 0.18, 1.0), 0.90)
	var pink_a: StandardMaterial3D = _make_std_mat(Color(0.99, 0.72, 0.82, 1.0), 0.85)
	var pink_b: StandardMaterial3D = _make_std_mat(Color(1.0, 0.84, 0.90, 1.0), 0.85)

	_add_cyl(t_root, 0.18, 0.28, 2.1, Vector3(0.0, 1.05, 0.0), trunk_mat, 6)
	_add_sphere(t_root, 1.35, Vector3(0.0, 2.75, 0.0), pink_a, 8, 5, Vector3(1.1, 0.82, 1.1))
	_add_sphere(t_root, 1.05, Vector3(-0.85, 2.35, 0.45), pink_b, 8, 5, Vector3(1.0, 0.82, 1.0))
	_add_sphere(t_root, 1.05, Vector3(0.82, 2.42, -0.35), pink_a, 8, 5, Vector3(1.0, 0.80, 1.0))
	_add_sphere(t_root, 0.92, Vector3(0.15, 3.35, 0.22), pink_b, 8, 5)


func _build_pine_tree(parent: Node3D, pos: Vector3) -> void:
	var t_root: Node3D = Node3D.new()
	t_root.position = pos
	parent.add_child(t_root)

	var trunk_mat: StandardMaterial3D = _make_std_mat(Color(0.38, 0.25, 0.16, 1.0), 0.90)
	var leaf_mat: StandardMaterial3D = _make_std_mat(Color(0.12, 0.42, 0.20, 1.0), 0.88)

	_add_cyl(t_root, 0.20, 0.30, 1.8, Vector3(0.0, 0.9, 0.0), trunk_mat, 6)
	_add_cyl(t_root, 0.25, 1.55, 2.2, Vector3(0.0, 2.4, 0.0), leaf_mat, 7)
	_add_cyl(t_root, 0.10, 1.15, 1.9, Vector3(0.0, 3.8, 0.0), leaf_mat, 7)


# ==============================================================================
# A. CENTER-NORTH (X=0, Z=0): 3D J-LEAGUE STADIUM (4 TIERS + crowd_stands.jpg)
# ==============================================================================
func _build_stadium_complex() -> void:
	_stadium_root = Node3D.new()
	_stadium_root.name = "StadiumComplex"
	add_child(_stadium_root)

	# Outer stadium athletics track apron
	var track_mesh: PlaneMesh = PlaneMesh.new()
	track_mesh.size = Vector2(64.0, 44.0)
	var track_mi: MeshInstance3D = MeshInstance3D.new()
	track_mi.mesh = track_mesh
	track_mi.position = Vector3(0.0, -0.07, 0.0)
	track_mi.material_override = _make_std_mat(Color(0.58, 0.25, 0.18, 1.0), 0.92)
	_stadium_root.add_child(track_mi)

	# Lush grass apron surrounding main pitch
	var apron_mesh: PlaneMesh = PlaneMesh.new()
	apron_mesh.size = Vector2(40.0, 27.0)
	var apron_mi: MeshInstance3D = MeshInstance3D.new()
	apron_mi.mesh = apron_mesh
	apron_mi.position = Vector3(0.0, -0.03, 0.0)
	apron_mi.material_override = _make_std_mat(Color(0.12, 0.42, 0.16, 1.0), 0.90)
	_stadium_root.add_child(apron_mi)

	# Main 34x22 3D Pitch textured with res://assets/textures/pitch_grass.png
	var pitch_mesh: PlaneMesh = PlaneMesh.new()
	pitch_mesh.size = Vector2(PITCH_W, PITCH_D)
	var pitch_mi: MeshInstance3D = MeshInstance3D.new()
	pitch_mi.name = "MainPitch"
	pitch_mi.mesh = pitch_mesh
	pitch_mi.material_override = _mat_pitch_tex
	_stadium_root.add_child(pitch_mi)

	# 3D White Goal Frames & Translucent Nets at X = -15.6 and X = +15.6
	_build_goal(_stadium_root, Vector3(-GOAL_X, 0.0, 0.0), -1.0, GOAL_HALF_W, GOAL_H, GOAL_DEPTH)
	_build_goal(_stadium_root, Vector3(GOAL_X, 0.0, 0.0), 1.0, GOAL_HALF_W, GOAL_H, GOAL_DEPTH)

	# Perimeter ad boards + Colorful behind-goal supporter banners + Low South barrier
	_build_stadium_ad_boards(_stadium_root)
	_build_supporter_banners(_stadium_root)
	_add_box(_stadium_root, Vector3(38.0, 0.55, 0.35), Vector3(0.0, 0.28, 12.1), _mat_club_dark)

	# 4 Tall Corner Floodlight Towers visible across all stadium tiers
	_build_floodlight_towers(_stadium_root)

	# 4 Toggleable 3D Stadium Upgrade Tiers (Lv 0..3) using realistic crowd_stands.jpg!
	_stadium_tiers.clear()
	for lv in range(4):
		var t_node: Node3D = Node3D.new()
		t_node.name = "StadiumTier_%d" % lv
		_stadium_root.add_child(t_node)
		_stadium_tiers.append(t_node)

	_build_stadium_tier0(_stadium_tiers[0])
	_build_stadium_tier1(_stadium_tiers[1])
	_build_stadium_tier2(_stadium_tiers[2])
	_build_stadium_tier3(_stadium_tiers[3])

	# Stadium Goal Celebration Fireworks Emitters
	_fireworks_west = _make_fireworks_emitter("FireworksWest", Vector3(-16.5, 5.5, -5.0))
	_fireworks_east = _make_fireworks_emitter("FireworksEast", Vector3(16.5, 5.5, -5.0))
	_stadium_root.add_child(_fireworks_west)
	_stadium_root.add_child(_fireworks_east)


func _build_supporter_banners(parent: Node3D) -> void:
	var banner_cols: Array[Color] = [
		Color(0.96, 0.78, 0.12, 1.0),
		Color(0.88, 0.16, 0.22, 1.0),
		Color(0.10, 0.44, 0.90, 1.0),
		Color(0.96, 0.97, 0.99, 1.0),
		Color(0.14, 0.68, 0.34, 1.0),
	]
	for side_sign in [-1.0, 1.0]:
		for i in range(5):
			var bz: float = -9.2 + float(i) * 4.6
			var bm: StandardMaterial3D = _make_std_mat(banner_cols[(i + (2 if side_sign > 0.0 else 0)) % banner_cols.size()], 0.52)
			_add_box(parent, Vector3(0.14, 1.05, 4.1), Vector3(side_sign * 19.35, 1.38, bz), bm)
	for i in range(8):
		var bx: float = -15.4 + float(i) * 4.4
		var bm_n: StandardMaterial3D = _make_std_mat(banner_cols[i % banner_cols.size()], 0.52)
		_add_box(parent, Vector3(3.9, 0.98, 0.14), Vector3(bx, 1.34, -13.05), bm_n)


func _build_floodlight_towers(parent: Node3D) -> void:
	var frame_mat: StandardMaterial3D = _make_std_mat(Color(0.16, 0.22, 0.32, 1.0), 0.50)
	var lamp_mat: StandardMaterial3D = _make_std_mat(Color(1.0, 0.97, 0.84, 1.0), 0.1, true)
	var corners: Array[Vector3] = [
		Vector3(-24.2, 0.0, -18.2),
		Vector3(24.2, 0.0, -18.2),
		Vector3(-24.2, 0.0, 14.5),
		Vector3(24.2, 0.0, 14.5),
	]
	for corner in corners:
		var tower: Node3D = Node3D.new()
		tower.position = corner
		parent.add_child(tower)
		_add_cyl(tower, 0.26, 0.46, 18.5, Vector3(0.0, 9.25, 0.0), _mat_steel, 8)
		var head: Node3D = Node3D.new()
		head.position = Vector3(0.0, 18.4, 0.0)
		tower.add_child(head)
		var to_center: Vector3 = Vector3(-corner.x, -12.0, -corner.z).normalized()
		var yaw: float = atan2(to_center.x, to_center.z)
		head.rotation = Vector3(0.45, yaw, 0.0)
		_add_box(head, Vector3(3.8, 2.2, 0.34), Vector3.ZERO, frame_mat)
		for r in range(2):
			for c in range(4):
				_add_box(head, Vector3(0.72, 0.62, 0.14), Vector3(-1.26 + float(c) * 0.84, -0.44 + float(r) * 0.88, 0.20), lamp_mat)


func _make_fireworks_emitter(e_name: String, pos: Vector3) -> CPUParticles3D:
	var p: CPUParticles3D = CPUParticles3D.new()
	p.name = e_name
	p.position = pos
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = 32
	p.lifetime = 1.15
	p.direction = Vector3(0.0, 1.0, 0.0)
	p.spread = 85.0
	p.initial_velocity_min = 4.5
	p.initial_velocity_max = 10.5
	p.gravity = Vector3(0.0, -6.5, 0.0)
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.6
	var fm: BoxMesh = BoxMesh.new()
	fm.size = Vector3(0.28, 0.28, 0.28)
	fm.material = _mat_gold_unshaded
	p.mesh = fm
	return p


func _build_goal(parent: Node3D, g_pos: Vector3, outward_sign: float, half_w: float, goal_h: float, depth: float) -> void:
	var g_root: Node3D = Node3D.new()
	g_root.position = g_pos
	parent.add_child(g_root)

	var net_mat: StandardMaterial3D = StandardMaterial3D.new()
	net_mat.albedo_color = Color(0.95, 0.98, 1.0, 0.34)
	net_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	net_mat.roughness = 0.85

	var post_r: float = 0.08
	var back_x: float = outward_sign * depth

	for z_sign in [-1.0, 1.0]:
		_add_cyl(g_root, post_r, post_r, goal_h, Vector3(0.0, goal_h * 0.5, z_sign * half_w), _mat_white, 8)
		_add_cyl(g_root, 0.055, 0.055, goal_h * 0.92, Vector3(back_x, goal_h * 0.46, z_sign * half_w), _mat_white, 6)
		_add_box(g_root, Vector3(depth, 0.09, 0.09), Vector3(back_x * 0.5, goal_h - 0.05, z_sign * half_w), _mat_white)
		_add_box(g_root, Vector3(depth, 0.07, 0.07), Vector3(back_x * 0.5, 0.04, z_sign * half_w), _mat_white)

	_add_cyl(g_root, post_r, post_r, half_w * 2.0 + post_r * 2.0, Vector3(0.0, goal_h, 0.0), _mat_white, 8, Vector3(90.0, 0.0, 0.0))
	_add_box(g_root, Vector3(0.08, 0.08, half_w * 2.0), Vector3(back_x, goal_h * 0.92, 0.0), _mat_white)
	_add_box(g_root, Vector3(0.08, 0.08, half_w * 2.0), Vector3(back_x, 0.04, 0.0), _mat_white)

	_add_box(g_root, Vector3(0.03, goal_h * 0.92, half_w * 2.0), Vector3(back_x, goal_h * 0.46, 0.0), net_mat)
	_add_box(g_root, Vector3(depth, 0.03, half_w * 2.0), Vector3(back_x * 0.5, goal_h * 0.95, 0.0), net_mat)
	_add_box(g_root, Vector3(depth, goal_h * 0.92, 0.03), Vector3(back_x * 0.5, goal_h * 0.46, -half_w), net_mat)
	_add_box(g_root, Vector3(depth, goal_h * 0.92, 0.03), Vector3(back_x * 0.5, goal_h * 0.46, half_w), net_mat)


func _build_stadium_ad_boards(parent: Node3D) -> void:
	var ad_colors: Array[Color] = [
		Color(0.06, 0.38, 0.88, 1.0),
		Color(0.96, 0.80, 0.14, 1.0),
		Color(0.88, 0.16, 0.22, 1.0),
		Color(0.96, 0.97, 0.99, 1.0),
		Color(0.10, 0.66, 0.34, 1.0),
		Color(0.08, 0.22, 0.52, 1.0),
	]
	var ad_mats: Array[StandardMaterial3D] = []
	for c in ad_colors:
		ad_mats.append(_make_std_mat(c, 0.48))

	var n_count: int = 8
	var seg_w: float = 34.4 / float(n_count)
	for i in range(n_count):
		var x_pos: float = -17.2 + seg_w * (float(i) + 0.5)
		_add_box(parent, Vector3(seg_w - 0.12, 0.82, 0.18), Vector3(x_pos, 0.41, -11.9), ad_mats[i % ad_mats.size()])

	var e_count: int = 5
	var seg_d: float = 22.0 / float(e_count)
	for i in range(e_count):
		var z_pos: float = -11.0 + seg_d * (float(i) + 0.5)
		_add_box(parent, Vector3(0.18, 0.82, seg_d - 0.12), Vector3(-18.2, 0.41, z_pos), ad_mats[(i + 1) % ad_mats.size()])
		_add_box(parent, Vector3(0.18, 0.82, seg_d - 0.12), Vector3(18.2, 0.41, z_pos), ad_mats[(i + 2) % ad_mats.size()])


# Stadium Lv 0 (1萬人): Realistic crowd_stands.jpg main stand + grassy side embankments
func _build_stadium_tier0(parent: Node3D) -> void:
	var grass_bank: StandardMaterial3D = _make_std_mat(Color(0.18, 0.50, 0.22, 1.0), 0.92)

	# North Main Stand concrete base + realistic tiled crowd_stands.jpg slope
	_add_box(parent, Vector3(38.0, 1.0, 0.5), Vector3(0.0, 0.50, -13.2), _mat_concrete)
	_add_crowd_slope(parent, 38.0, 5.4, Vector3(0.0, 2.45, -15.6), Vector3(32.0, 0.0, 0.0), Vector3(3.6, 0.72, 1.0))
	_add_box(parent, Vector3(38.4, 4.1, 0.6), Vector3(0.0, 2.05, -18.0), _mat_concrete)

	# Central club canopy over VIP section
	_add_box(parent, Vector3(16.0, 0.30, 5.4), Vector3(0.0, 5.6, -16.0), _mat_club_accent, Vector3(6.0, 0.0, 0.0))
	for px_val in [-7.4, 0.0, 7.4]:
		_add_box(parent, Vector3(0.28, 5.6, 0.28), Vector3(px_val, 2.8, -17.8), _mat_steel)

	# Sloped grassy embankments + lower crowd strips on West & East ends
	for side_sign in [-1.0, 1.0]:
		_add_box(parent, Vector3(0.5, 0.9, 24.4), Vector3(side_sign * 19.4, 0.45, 0.0), _mat_concrete)
		_add_crowd_slope(
			parent,
			24.4,
			4.6,
			Vector3(side_sign * 21.5, 2.0, 0.0),
			Vector3(28.0, -90.0 if side_sign > 0.0 else 90.0, 0.0),
			Vector3(2.4, 0.65, 1.0)
		)
		_add_box(parent, Vector3(1.6, 2.8, 24.4), Vector3(side_sign * 23.8, 1.4, 0.0), grass_bank)


# Stadium Lv 1 (2.2萬人): Full 4-sided realistic crowd_stands.jpg concrete bowl
func _build_stadium_tier1(parent: Node3D) -> void:
	# North Main Stand (wide packed realistic crowd slope)
	_add_box(parent, Vector3(44.0, 1.15, 0.6), Vector3(0.0, 0.58, -13.2), _mat_club_dark)
	_add_crowd_slope(parent, 44.0, 9.2, Vector3(0.0, 3.65, -17.2), Vector3(34.0, 0.0, 0.0), Vector3(4.2, 1.25, 1.0))
	_add_box(parent, Vector3(44.4, 6.8, 0.7), Vector3(0.0, 3.4, -21.2), _mat_club_dark)

	# West & East Behind-Goal Stands (packed realistic crowd slopes)
	for side_sign in [-1.0, 1.0]:
		_add_box(parent, Vector3(0.6, 1.15, 26.0), Vector3(side_sign * 19.6, 0.58, 0.0), _mat_club_dark)
		_add_crowd_slope(
			parent,
			26.0,
			8.0,
			Vector3(side_sign * 23.0, 3.25, 0.0),
			Vector3(33.0, -90.0 if side_sign > 0.0 else 90.0, 0.0),
			Vector3(2.8, 1.1, 1.0)
		)
		_add_box(parent, Vector3(0.7, 5.8, 26.4), Vector3(side_sign * 26.4, 2.9, 0.0), _mat_club_dark)

	# Low South Sideline Crowd Terrace (below camera line!)
	_add_crowd_slope(parent, 38.0, 3.2, Vector3(0.0, 1.25, 13.8), Vector3(26.0, 180.0, 0.0), Vector3(3.6, 0.45, 1.0))


# Stadium Lv 2 (3.8萬人): Upper double-tier crowd_stands.jpg decks + cantilevered roofs + scoreboard
func _build_stadium_tier2(parent: Node3D) -> void:
	# Upper North Deck with realistic crowd_stands.jpg
	_add_box(parent, Vector3(44.8, 0.85, 0.6), Vector3(0.0, 6.7, -21.0), _mat_concrete)
	_add_crowd_slope(parent, 44.8, 6.2, Vector3(0.0, 8.75, -23.6), Vector3(36.0, 0.0, 0.0), Vector3(4.4, 0.88, 1.0))
	_add_box(parent, Vector3(45.2, 11.2, 0.75), Vector3(0.0, 5.6, -26.2), _mat_club_dark)

	# Cantilevered White + Club-Color Roof Canopy over North Stand
	_add_box(parent, Vector3(46.0, 0.48, 11.4), Vector3(0.0, 12.1, -20.6), _mat_white, Vector3(7.0, 0.0, 0.0))
	_add_box(parent, Vector3(46.2, 0.52, 1.9), Vector3(0.0, 11.35, -15.0), _mat_club_accent, Vector3(7.0, 0.0, 0.0))
	for px_val in [-20.5, -6.8, 6.8, 20.5]:
		_add_box(parent, Vector3(0.48, 11.8, 0.48), Vector3(px_val, 5.9, -25.4), _mat_steel)

	# Upper West & East Decks + Roof Canopies
	for side_sign in [-1.0, 1.0]:
		_add_box(parent, Vector3(0.55, 0.75, 26.8), Vector3(side_sign * 26.2, 5.9, 0.0), _mat_concrete)
		_add_crowd_slope(
			parent,
			26.8,
			5.0,
			Vector3(side_sign * 28.4, 7.55, 0.0),
			Vector3(35.0, -90.0 if side_sign > 0.0 else 90.0, 0.0),
			Vector3(2.9, 0.72, 1.0)
		)
		_add_box(parent, Vector3(0.70, 9.8, 27.4), Vector3(side_sign * 30.6, 4.9, 0.0), _mat_club_dark)
		_add_box(parent, Vector3(9.4, 0.44, 28.0), Vector3(side_sign * 25.4, 10.3, 0.0), _mat_white, Vector3(0.0, 0.0, -side_sign * 7.5))
		_add_box(parent, Vector3(1.5, 0.48, 28.2), Vector3(side_sign * 20.8, 9.65, 0.0), _mat_club_accent, Vector3(0.0, 0.0, -side_sign * 7.5))

	# Glowing 3D Stadium Scoreboard Monolith on North-East Corner
	var sb_root: Node3D = Node3D.new()
	sb_root.position = Vector3(25.2, 0.0, -20.2)
	sb_root.rotation_degrees = Vector3(0.0, -34.0, 0.0)
	parent.add_child(sb_root)
	var sb_body: StandardMaterial3D = _make_std_mat(Color(0.09, 0.12, 0.18, 1.0), 0.45)
	var sb_cyan: StandardMaterial3D = _make_std_mat(Color(0.24, 0.88, 1.0, 1.0), 0.1, true)
	_add_box(sb_root, Vector3(0.7, 12.2, 0.7), Vector3(-2.6, 6.1, 0.0), _mat_steel)
	_add_box(sb_root, Vector3(0.7, 12.2, 0.7), Vector3(2.6, 6.1, 0.0), _mat_steel)
	_add_box(sb_root, Vector3(9.6, 5.0, 0.85), Vector3(0.0, 12.8, 0.0), sb_body)
	_add_box(sb_root, Vector3(8.8, 0.55, 0.18), Vector3(0.0, 14.3, 0.46), _mat_club_accent)
	_add_box(sb_root, Vector3(8.0, 2.3, 0.14), Vector3(0.0, 12.6, 0.45), sb_cyan)
	_add_box(sb_root, Vector3(4.8, 0.72, 0.18), Vector3(0.0, 11.0, 0.46), _mat_gold_unshaded)


# Stadium Lv 3 (6萬人 九龍巨蛋): Monumental arched dome ribs + mega floodlight rings + packed banners
func _build_stadium_tier3(parent: Node3D) -> void:
	var dome_rib_mat: StandardMaterial3D = _make_std_mat(Color(0.95, 0.97, 1.0, 1.0), 0.35)
	var halo_lamp_mat: StandardMaterial3D = _make_std_mat(Color(1.0, 0.96, 0.78, 1.0), 0.1, true)

	for rx in [-18.5, -6.2, 6.2, 18.5]:
		_add_box(parent, Vector3(1.15, 17.5, 1.15), Vector3(rx, 8.75, -28.0), dome_rib_mat, Vector3(14.0, 0.0, 0.0))
		_add_box(parent, Vector3(1.05, 1.15, 16.0), Vector3(rx, 18.6, -20.5), dome_rib_mat, Vector3(22.0, 0.0, 0.0))
		_add_box(parent, Vector3(1.05, 1.05, 12.0), Vector3(rx, 21.5, -8.5), dome_rib_mat, Vector3(5.0, 0.0, 0.0))

	_add_box(parent, Vector3(58.0, 1.25, 2.2), Vector3(0.0, 21.8, -8.5), dome_rib_mat)
	_add_box(parent, Vector3(58.4, 0.72, 2.4), Vector3(0.0, 20.9, -8.5), _mat_club_accent)

	for side_sign in [-1.0, 1.0]:
		_add_box(parent, Vector3(1.3, 18.5, 1.3), Vector3(side_sign * 32.0, 9.25, -14.0), dome_rib_mat, Vector3(0.0, 0.0, side_sign * 16.0))
		_add_box(parent, Vector3(1.3, 18.5, 1.3), Vector3(side_sign * 32.0, 9.25, 12.0), dome_rib_mat, Vector3(0.0, 0.0, side_sign * 16.0))
		_add_box(parent, Vector3(1.4, 1.3, 30.0), Vector3(side_sign * 28.5, 17.4, -1.0), dome_rib_mat)
		_add_box(parent, Vector3(1.5, 0.7, 30.2), Vector3(side_sign * 27.7, 16.5, -1.0), _mat_club_accent)

	for lx in [-16.0, -5.5, 5.5, 16.0]:
		_add_box(parent, Vector3(4.2, 0.55, 0.9), Vector3(lx, 20.4, -8.1), halo_lamp_mat)

	for bx in [-14.0, 0.0, 14.0]:
		var banner: MeshInstance3D = _add_box(parent, Vector3(3.2, 4.6, 0.16), Vector3(bx, 14.2, -14.4), _mat_club_accent)
		_waving_flags.append(banner)


# ==============================================================================
# B. SOUTH-WEST (X=-22, Z=+24): 3D CLUBHOUSE & SIDE FACILITIES PLAZA
# ==============================================================================
func _build_clubhouse_and_facilities() -> void:
	_clubhouse_root = Node3D.new()
	_clubhouse_root.name = "ClubhousePlaza"
	add_child(_clubhouse_root)

	_clubhouse_tiers.clear()
	for lv in range(4):
		var n: Node3D = Node3D.new()
		n.name = "ClubhouseLv%d" % lv
		n.position = CLUBHOUSE_CENTER
		_clubhouse_root.add_child(n)
		_clubhouse_tiers.append(n)

	# Clubhouse Lv 0
	var ch0: Node3D = _clubhouse_tiers[0]
	_add_box(ch0, Vector3(7.4, 2.8, 5.2), Vector3(0.0, 1.4, 0.0), _mat_white)
	_add_box(ch0, Vector3(8.0, 0.42, 5.8), Vector3(0.0, 2.95, 0.0), _mat_club_accent, Vector3(4.0, 0.0, 0.0))
	_add_box(ch0, Vector3(2.4, 1.8, 0.15), Vector3(0.0, 0.9, 2.65), _mat_glass)
	_add_box(ch0, Vector3(3.2, 0.35, 1.2), Vector3(0.0, 2.1, 3.1), _mat_club_dark)

	# Clubhouse Lv 1
	var ch1: Node3D = _clubhouse_tiers[1]
	_add_box(ch1, Vector3(10.5, 5.4, 6.8), Vector3(0.0, 2.7, 0.0), _mat_white)
	_add_box(ch1, Vector3(10.8, 0.75, 7.1), Vector3(0.0, 2.9, 0.0), _mat_club_accent)
	_add_box(ch1, Vector3(11.2, 0.55, 7.5), Vector3(0.0, 5.65, 0.0), _mat_club_dark)
	_add_box(ch1, Vector3(3.8, 2.2, 0.2), Vector3(0.0, 1.1, 3.45), _mat_glass)
	_add_box(ch1, Vector3(8.4, 1.3, 0.2), Vector3(0.0, 4.1, 3.45), _mat_glass)
	_add_box(ch1, Vector3(4.2, 0.22, 1.5), Vector3(0.0, 2.5, 4.1), _mat_concrete)

	# Clubhouse Lv 2
	var ch2: Node3D = _clubhouse_tiers[2]
	_add_box(ch2, Vector3(12.6, 8.2, 8.0), Vector3(0.0, 4.1, 0.0), _mat_white)
	_add_box(ch2, Vector3(10.6, 6.4, 0.28), Vector3(0.0, 4.2, 4.05), _mat_glass)
	_add_box(ch2, Vector3(13.2, 0.72, 8.8), Vector3(0.0, 8.4, 0.2), _mat_club_accent)
	_add_box(ch2, Vector3(5.6, 0.45, 2.4), Vector3(0.0, 3.1, 4.9), _mat_club_dark)
	for fx in [-5.4, 5.4]:
		_add_cyl(ch2, 0.07, 0.09, 6.2, Vector3(fx, 3.1, 5.2), _mat_steel, 6)
		var fl: MeshInstance3D = _add_box(ch2, Vector3(1.5, 0.9, 0.08), Vector3(fx + 0.75, 5.6, 5.2), _mat_club_accent)
		_waving_flags.append(fl)

	# Clubhouse Lv 3
	var ch3: Node3D = _clubhouse_tiers[3]
	_add_box(ch3, Vector3(14.0, 11.2, 8.6), Vector3(0.0, 5.6, -0.6), _mat_white)
	_add_box(ch3, Vector3(11.8, 9.2, 0.35), Vector3(0.0, 5.6, 3.78), _mat_glass)
	_add_box(ch3, Vector3(14.6, 0.88, 9.4), Vector3(0.0, 11.4, -0.4), _mat_club_accent)
	_add_box(ch3, Vector3(8.4, 1.8, 6.2), Vector3(0.0, 12.6, -0.6), _mat_club_dark)
	_add_box(ch3, Vector3(5.8, 0.75, 0.25), Vector3(0.0, 12.6, 2.58), _mat_gold_unshaded)
	for fx in [-4.5, 0.0, 4.5]:
		_add_cyl(ch3, 0.08, 0.11, 7.6, Vector3(fx, 3.8, 6.0), _mat_steel, 6)
		var fl3: MeshInstance3D = _add_box(ch3, Vector3(1.85, 1.1, 0.09), Vector3(fx + 0.92, 7.0, 6.0), _mat_club_accent)
		_waving_flags.append(fl3)
	var bus: Node3D = Node3D.new()
	bus.position = Vector3(4.5, 0.0, 7.2)
	bus.rotation_degrees = Vector3(0.0, -18.0, 0.0)
	ch3.add_child(bus)
	var tire_mat: StandardMaterial3D = _make_std_mat(Color(0.12, 0.13, 0.15, 1.0), 0.75)
	_add_box(bus, Vector3(5.8, 1.95, 2.05), Vector3(0.0, 1.38, 0.0), _mat_club_accent)
	_add_box(bus, Vector3(5.86, 0.32, 2.08), Vector3(0.0, 1.05, 0.0), _mat_white)
	_add_box(bus, Vector3(4.9, 0.78, 2.10), Vector3(-0.1, 1.72, 0.0), _mat_glass)
	_add_box(bus, Vector3(0.14, 0.32, 0.38), Vector3(2.92, 0.88, -0.65), _mat_gold_unshaded)
	_add_box(bus, Vector3(0.14, 0.32, 0.38), Vector3(2.92, 0.88, 0.65), _mat_gold_unshaded)
	for wx in [-1.85, 1.85]:
		for wz in [-0.95, 0.95]:
			_add_cyl(bus, 0.42, 0.42, 0.28, Vector3(wx, 0.42, wz), tire_mat, 10, Vector3(90.0, 0.0, 0.0))

	# Gym (lv 0..2)
	_gym_tiers = _create_tier_nodes(_clubhouse_root, "Gym", Vector3(-32.5, 0.0, 18.5), 3)
	_add_box(_gym_tiers[0], Vector3(4.4, 0.22, 3.2), Vector3(0.0, 2.4, 0.0), _mat_club_dark)
	for gx in [-1.9, 1.9]:
		for gz in [-1.3, 1.3]:
			_add_cyl(_gym_tiers[0], 0.08, 0.08, 2.4, Vector3(gx, 1.2, gz), _mat_steel, 6)
	var gym_wall: StandardMaterial3D = _make_std_mat(Color(0.84, 0.64, 0.50, 1.0), 0.85)
	_add_box(_gym_tiers[1], Vector3(7.2, 3.8, 5.4), Vector3(0.0, 1.9, 0.0), gym_wall)
	_add_box(_gym_tiers[1], Vector3(7.6, 0.55, 5.8), Vector3(0.0, 4.0, 0.0), _mat_club_accent)
	_add_box(_gym_tiers[1], Vector3(5.2, 1.6, 0.16), Vector3(0.0, 2.2, 2.75), _mat_glass)
	_add_box(_gym_tiers[2], Vector3(8.4, 5.0, 6.2), Vector3(0.0, 2.5, 0.0), _mat_white)
	_add_box(_gym_tiers[2], Vector3(7.0, 2.6, 0.2), Vector3(0.0, 2.8, 3.15), _mat_glass)
	_add_sphere(_gym_tiers[2], 3.4, Vector3(0.0, 4.9, 0.0), _mat_glass, 10, 6, Vector3(1.15, 0.52, 0.88))

	# Medical Clinic (lv 0..2)
	_medical_tiers = _create_tier_nodes(_clubhouse_root, "Medical", Vector3(-32.5, 0.0, 29.5), 3)
	_add_box(_medical_tiers[0], Vector3(4.2, 2.4, 3.6), Vector3(0.0, 1.2, 0.0), _mat_white)
	_add_box(_medical_tiers[0], Vector3(0.9, 0.25, 0.12), Vector3(0.0, 1.7, 1.85), _mat_red_cross)
	_add_box(_medical_tiers[0], Vector3(0.25, 0.9, 0.12), Vector3(0.0, 1.7, 1.85), _mat_red_cross)
	_add_box(_medical_tiers[1], Vector3(6.8, 4.6, 5.4), Vector3(0.0, 2.3, 0.0), _mat_white)
	_add_box(_medical_tiers[1], Vector3(7.1, 0.38, 5.7), Vector3(0.0, 4.7, 0.0), _mat_concrete)
	_add_box(_medical_tiers[1], Vector3(2.2, 0.55, 0.22), Vector3(0.0, 3.3, 2.75), _mat_red_cross)
	_add_box(_medical_tiers[1], Vector3(0.55, 2.2, 0.22), Vector3(0.0, 3.3, 2.75), _mat_red_cross)
	_add_box(_medical_tiers[1], Vector3(2.4, 0.20, 0.65), Vector3(0.0, 4.98, 0.0), _mat_red_cross)
	_add_box(_medical_tiers[1], Vector3(0.65, 0.20, 2.4), Vector3(0.0, 4.98, 0.0), _mat_red_cross)
	_add_box(_medical_tiers[2], Vector3(8.2, 5.8, 6.2), Vector3(0.0, 2.9, 0.0), _mat_white)
	_add_box(_medical_tiers[2], Vector3(6.2, 2.2, 0.2), Vector3(0.0, 1.6, 3.15), _mat_glass)
	_add_box(_medical_tiers[2], Vector3(2.4, 0.62, 0.24), Vector3(0.0, 4.4, 3.16), _mat_red_cross)
	_add_box(_medical_tiers[2], Vector3(0.62, 2.4, 0.24), Vector3(0.0, 4.4, 3.16), _mat_red_cross)
	_add_box(_medical_tiers[2], Vector3(2.8, 0.24, 0.72), Vector3(0.0, 6.02, 0.0), _mat_red_cross)
	_add_box(_medical_tiers[2], Vector3(0.72, 0.24, 2.8), Vector3(0.0, 6.02, 0.0), _mat_red_cross)

	# Youth Academy (lv 0..2)
	_youth_tiers = _create_tier_nodes(_clubhouse_root, "Youth", Vector3(-12.5, 0.0, 35.0), 3)
	var youth_dirt: StandardMaterial3D = _make_std_mat(Color(0.56, 0.45, 0.30, 1.0), 0.94)
	var youth_grass: StandardMaterial3D = _make_std_mat(Color(0.18, 0.58, 0.26, 1.0), 0.88)
	_add_box(_youth_tiers[0], Vector3(9.6, 0.06, 6.2), Vector3(0.0, -0.05, 0.0), youth_dirt)
	_build_goal(_youth_tiers[0], Vector3(-4.3, 0.0, 0.0), -1.0, 0.95, 1.15, 0.75)
	_build_goal(_youth_tiers[0], Vector3(4.3, 0.0, 0.0), 1.0, 0.95, 1.15, 0.75)
	_add_box(_youth_tiers[1], Vector3(11.4, 0.08, 7.2), Vector3(0.0, -0.04, 0.0), youth_grass)
	_add_box(_youth_tiers[1], Vector3(0.12, 0.09, 6.8), Vector3(0.0, -0.03, 0.0), _mat_white)
	_build_goal(_youth_tiers[1], Vector3(-5.1, 0.0, 0.0), -1.0, 1.10, 1.30, 0.85)
	_build_goal(_youth_tiers[1], Vector3(5.1, 0.0, 0.0), 1.0, 1.10, 1.30, 0.85)
	_add_box(_youth_tiers[1], Vector3(4.6, 3.2, 3.6), Vector3(-7.6, 1.6, -2.2), _mat_white)
	_add_box(_youth_tiers[1], Vector3(5.0, 0.42, 4.0), Vector3(-7.6, 3.35, -2.2), _mat_club_accent)
	_add_box(_youth_tiers[2], Vector3(12.2, 0.09, 7.8), Vector3(0.0, -0.03, 0.0), _mat_pitch_tex)
	_build_goal(_youth_tiers[2], Vector3(-5.5, 0.0, 0.0), -1.0, 1.20, 1.38, 0.90)
	_build_goal(_youth_tiers[2], Vector3(5.5, 0.0, 0.0), 1.0, 1.20, 1.38, 0.90)
	_add_box(_youth_tiers[2], Vector3(5.8, 4.6, 4.2), Vector3(-8.2, 2.3, -2.0), _mat_white)
	_add_box(_youth_tiers[2], Vector3(6.2, 0.55, 4.6), Vector3(-8.2, 4.8, -2.0), _mat_club_accent)
	for lx in [-5.8, 5.8]:
		_add_cyl(_youth_tiers[2], 0.08, 0.11, 5.4, Vector3(lx, 2.7, -4.4), _mat_steel, 6)
		_add_box(_youth_tiers[2], Vector3(1.1, 0.45, 0.35), Vector3(lx, 5.4, -4.3), _mat_gold_unshaded)

	# Fan Shop (lv 0..2)
	_shop_tiers = _create_tier_nodes(_clubhouse_root, "FanShop", Vector3(-10.5, 0.0, 17.5), 3)
	_add_box(_shop_tiers[0], Vector3(3.4, 1.15, 2.2), Vector3(0.0, 0.58, 0.0), _mat_wood)
	_add_box(_shop_tiers[0], Vector3(3.8, 0.32, 2.8), Vector3(0.0, 2.45, 0.0), _mat_club_accent, Vector3(10.0, 0.0, 0.0))
	for kx in [-1.5, 1.5]:
		_add_cyl(_shop_tiers[0], 0.07, 0.07, 2.4, Vector3(kx, 1.2, -0.9), _mat_white, 6)
		_add_cyl(_shop_tiers[0], 0.07, 0.07, 2.4, Vector3(kx, 1.2, 0.9), _mat_white, 6)
	_add_box(_shop_tiers[1], Vector3(5.4, 3.2, 4.0), Vector3(0.0, 1.6, 0.0), _mat_white)
	_add_box(_shop_tiers[1], Vector3(5.8, 0.52, 4.4), Vector3(0.0, 3.4, 0.0), _mat_club_accent)
	_add_box(_shop_tiers[1], Vector3(4.0, 1.6, 0.18), Vector3(0.0, 1.25, 2.04), _mat_glass)
	_add_box(_shop_tiers[1], Vector3(4.8, 0.32, 1.1), Vector3(0.0, 2.3, 2.5), _mat_club_accent, Vector3(18.0, 0.0, 0.0))
	_add_box(_shop_tiers[2], Vector3(7.0, 4.8, 4.8), Vector3(0.0, 2.4, 0.0), _mat_white)
	_add_box(_shop_tiers[2], Vector3(5.8, 3.2, 0.20), Vector3(0.0, 2.2, 2.45), _mat_glass)
	_add_box(_shop_tiers[2], Vector3(7.4, 0.65, 5.2), Vector3(0.0, 5.0, 0.0), _mat_club_accent)
	_add_box(_shop_tiers[2], Vector3(4.8, 1.1, 0.35), Vector3(0.0, 5.85, 1.2), _mat_gold_unshaded)


func _create_tier_nodes(parent: Node3D, base_name: String, pos: Vector3, count: int) -> Array[Node3D]:
	var arr: Array[Node3D] = []
	for i in range(count):
		var n: Node3D = Node3D.new()
		n.name = "%s_Lv%d" % [base_name, i]
		n.position = pos
		parent.add_child(n)
		arr.append(n)
	return arr


# ==============================================================================
# C. SOUTH-EAST (X=+10, Z=+24): LIVE 3D PRACTICE PITCH + 8 TRAINING PLAYERS
# ==============================================================================
func _build_practice_pitch_and_squad() -> void:
	_practice_root = Node3D.new()
	_practice_root.name = "PracticePitchComplex"
	_practice_root.position = PRACTICE_CENTER
	add_child(_practice_root)

	_practice_turf_tiers.clear()
	for lv in range(3):
		var tn: Node3D = Node3D.new()
		tn.name = "TurfTier_%d" % lv
		_practice_root.add_child(tn)
		_practice_turf_tiers.append(tn)

	# Turf Lv 0: Dusty dirt pitch
	var dirt_mat: StandardMaterial3D = _make_std_mat(Color(0.62, 0.48, 0.32, 1.0), 0.96)
	var chalk_mat: StandardMaterial3D = _make_std_mat(Color(0.92, 0.90, 0.84, 1.0), 0.90)
	_add_box(_practice_turf_tiers[0], Vector3(20.6, 0.08, 14.6), Vector3(0.0, -0.06, 0.0), dirt_mat)
	_add_box(_practice_turf_tiers[0], Vector3(19.2, 0.09, 0.14), Vector3(0.0, -0.05, -6.4), chalk_mat)
	_add_box(_practice_turf_tiers[0], Vector3(19.2, 0.09, 0.14), Vector3(0.0, -0.05, 6.4), chalk_mat)
	_add_box(_practice_turf_tiers[0], Vector3(0.14, 0.09, 12.8), Vector3(0.0, -0.05, 0.0), chalk_mat)

	# Turf Lv 1: Natural grass pitch
	var nat_grass: StandardMaterial3D = _make_std_mat(Color(0.18, 0.56, 0.24, 1.0), 0.88)
	_add_box(_practice_turf_tiers[1], Vector3(20.8, 0.08, 14.8), Vector3(0.0, -0.06, 0.0), nat_grass)
	_add_box(_practice_turf_tiers[1], Vector3(19.4, 0.09, 0.16), Vector3(0.0, -0.05, -6.5), _mat_white)
	_add_box(_practice_turf_tiers[1], Vector3(19.4, 0.09, 0.16), Vector3(0.0, -0.05, 6.5), _mat_white)
	_add_box(_practice_turf_tiers[1], Vector3(0.16, 0.09, 13.0), Vector3(0.0, -0.05, 0.0), _mat_white)

	# Turf Lv 2: Lush striped heated emerald turf (pitch_grass.png)
	var prem_plane: MeshInstance3D = MeshInstance3D.new()
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(20.8, 14.8)
	prem_plane.mesh = pm
	prem_plane.position = Vector3(0.0, -0.01, 0.0)
	prem_plane.material_override = _mat_pitch_tex
	_practice_turf_tiers[2].add_child(prem_plane)
	_add_box(_practice_turf_tiers[2], Vector3(21.6, 0.10, 0.25), Vector3(0.0, 0.0, -7.5), _mat_club_accent)
	_add_box(_practice_turf_tiers[2], Vector3(21.6, 0.10, 0.25), Vector3(0.0, 0.0, 7.5), _mat_club_accent)

	for fx in [-10.0, -5.0, 0.0, 5.0, 10.0]:
		_add_cyl(_practice_root, 0.06, 0.06, 1.1, Vector3(fx, 0.55, -7.6), _mat_white, 6)
	_add_box(_practice_root, Vector3(20.4, 0.09, 0.09), Vector3(0.0, 1.0, -7.6), _mat_white)

	_build_goal(_practice_root, Vector3(8.8, 0.0, -0.8), 1.0, 1.85, 1.95, 1.25)

	var cone_mat: StandardMaterial3D = _make_std_mat(Color(1.0, 0.44, 0.06, 1.0), 0.45)
	for c in range(5):
		var cx: float = -6.5 + float(c) * 2.5
		_add_cyl(_practice_root, 0.04, 0.24, 0.52, Vector3(cx, 0.26, 3.8), cone_mat, 8)

	_train_rondo_spots = [
		Vector3(7.6, 0.0, -0.8),
		Vector3(-5.8, 0.0, -3.5),
		Vector3(-0.8, 0.0, -4.4),
		Vector3(-4.2, 0.0, 0.8),
		Vector3(2.4, 0.0, -0.8),
	]

	_train_actors.clear()
	for i in range(8):
		var act: Player3DActor = Player3DActor.new()
		act.name = "TrainActor_%d" % i
		var is_gk: bool = (i == 0)
		var j_col: Color = Color(0.95, 0.78, 0.12, 1.0) if is_gk else _club_kit_color
		act.configure(j_col, Color(0.96, 0.97, 0.99, 1.0), is_gk, "練習生%d" % i, false)
		if i < _train_rondo_spots.size():
			act.position = _train_rondo_spots[i]
		else:
			act.position = Vector3(-6.5 + float(i - 5) * 3.5, 0.0, 3.8)
		_practice_root.add_child(act)
		_train_actors.append(act)

	_train_ball_node = Node3D.new()
	_train_ball_node.name = "TrainingBall"
	_train_ball_mesh = _create_soccer_ball_mesh()
	_train_ball_node.add_child(_train_ball_mesh)
	_practice_root.add_child(_train_ball_node)
	_train_ball_pos = _train_rondo_spots[1] + Vector3(0.4, 0.25, 0.0)
	_train_ball_node.position = _train_ball_pos


# ==============================================================================
# C2. PRE-MATCH 3D WAVING DUAL CLUB FLAGS ("prematch", matches photo-3.png)
# ==============================================================================
func _build_prematch_flags_stage() -> void:
	_prematch_flags_root = Node3D.new()
	_prematch_flags_root.name = "PreMatchFlags3D"
	_prematch_flags_root.visible = false
	add_child(_prematch_flags_root)

	_prematch_home_segs.clear()
	_prematch_away_segs.clear()

	# Left giant home club flag (X = -5.6, pole rising from pitch)
	var home_pole: Node3D = Node3D.new()
	home_pole.position = Vector3(-5.6, 0.0, -2.5)
	_prematch_flags_root.add_child(home_pole)
	_add_cyl(home_pole, 0.09, 0.11, 5.6, Vector3(0.0, 2.8, 0.0), _mat_steel, 8)
	_add_sphere(home_pole, 0.16, Vector3(0.0, 5.68, 0.0), _mat_gold_unshaded, 8, 5)

	# Right giant away club flag (X = +5.6, pole rising from pitch)
	var away_pole: Node3D = Node3D.new()
	away_pole.position = Vector3(5.6, 0.0, -2.5)
	_prematch_flags_root.add_child(away_pole)
	_add_cyl(away_pole, 0.09, 0.11, 5.6, Vector3(0.0, 2.8, 0.0), _mat_steel, 8)
	_add_sphere(away_pole, 0.16, Vector3(0.0, 5.68, 0.0), _mat_gold_unshaded, 8, 5)

	var seg_count: int = 8
	var seg_w: float = 0.56
	var flag_h: float = 2.65
	for i in range(seg_count):
		var h_mat: Material = _mat_white if (i == 3 or i == 4) else _mat_club_accent
		var h_seg: MeshInstance3D = _add_box(home_pole, Vector3(seg_w + 0.03, flag_h, 0.07), Vector3(0.32 + float(i) * seg_w, 4.15, 0.0), h_mat)
		_prematch_home_segs.append(h_seg)

		var a_mat: Material = _mat_white if (i == 3 or i == 4) else _mat_away_flag
		var a_seg: MeshInstance3D = _add_box(away_pole, Vector3(seg_w + 0.03, flag_h, 0.07), Vector3(-0.32 - float(i) * seg_w, 4.15, 0.0), a_mat)
		_prematch_away_segs.append(a_seg)


func _update_prematch_flags() -> void:
	if _prematch_flags_root == null or not _prematch_flags_root.visible:
		return
	for i in range(_prematch_home_segs.size()):
		var t: float = float(i + 1) / float(_prematch_home_segs.size())
		var phase_h: float = _world_time * 5.2 - float(i) * 0.65
		var h_seg: MeshInstance3D = _prematch_home_segs[i]
		h_seg.position.z = sin(phase_h) * 0.42 * t
		h_seg.rotation.y = cos(phase_h) * 0.24 * t

		var phase_a: float = _world_time * 5.0 - float(i) * 0.65 + 1.4
		var a_seg: MeshInstance3D = _prematch_away_segs[i]
		a_seg.position.z = sin(phase_a) * 0.42 * t
		a_seg.rotation.y = -cos(phase_a) * 0.24 * t


func _create_soccer_ball_mesh() -> MeshInstance3D:
	var ball_mi: MeshInstance3D = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.26
	sm.height = 0.52
	sm.radial_segments = 14
	sm.rings = 8
	ball_mi.mesh = sm
	ball_mi.material_override = _mat_ball_white

	var pm: BoxMesh = BoxMesh.new()
	pm.size = Vector3(0.13, 0.13, 0.13)
	var dirs: Array[Vector3] = [
		Vector3(0.0, 0.22, 0.0),
		Vector3(0.0, -0.22, 0.0),
		Vector3(0.22, 0.0, 0.0),
		Vector3(-0.22, 0.0, 0.0),
		Vector3(0.0, 0.0, 0.22),
		Vector3(0.0, 0.0, -0.22),
	]
	for d in dirs:
		var dot_mi: MeshInstance3D = MeshInstance3D.new()
		dot_mi.mesh = pm
		dot_mi.material_override = _mat_ball_dark
		dot_mi.position = d
		ball_mi.add_child(dot_mi)
	return ball_mi


func _update_training_drill(dt: float) -> void:
	if _train_actors.size() < 8:
		return

	for k in range(3):
		var a_idx: int = 5 + k
		var actor: Player3DActor = _train_actors[a_idx]
		var cycle: float = fmod(_world_time * 0.58 + float(k) * 2.1, 6.28318)
		var x_pos: float = sin(cycle) * 5.8 - 1.5
		var z_pos: float = 3.8 + sin(cycle * 3.0) * 1.35
		var target_pos: Vector3 = Vector3(x_pos, 0.0, z_pos)
		var diff: Vector3 = target_pos - actor.position
		diff.y = 0.0
		var d_len: float = diff.length()
		if d_len > 0.02:
			actor.position = actor.position.lerp(target_pos, clampf(dt * 4.5, 0.0, 1.0))
			var yaw: float = atan2(diff.x, diff.z)
			actor.rotation.y = lerp_angle(actor.rotation.y, yaw, clampf(dt * 9.0, 0.0, 1.0))
			actor.animate_move(dt, clampf(d_len * 2.2, 0.45, 1.1))
		else:
			actor.animate_move(dt, 0.2)

	for r_i in range(1, 5):
		var act: Player3DActor = _train_actors[r_i]
		var base_spot: Vector3 = _train_rondo_spots[r_i]
		var sway: Vector3 = Vector3(sin(_world_time * 1.6 + float(r_i) * 1.4) * 0.55, 0.0, cos(_world_time * 1.3 + float(r_i)) * 0.45)
		var dst: Vector3 = base_spot + sway
		act.position = act.position.lerp(dst, clampf(dt * 3.5, 0.0, 1.0))
		var look_d: Vector3 = _train_ball_pos - act.position
		if look_d.length() > 0.15:
			act.rotation.y = lerp_angle(act.rotation.y, atan2(look_d.x, look_d.z), clampf(dt * 8.0, 0.0, 1.0))
		act.animate_move(dt, 0.35)

	var gk_act: Player3DActor = _train_actors[0]
	var gk_target: Vector3 = Vector3(7.6, 0.0, clampf(_train_ball_pos.z * 0.45 - 0.5, -2.2, 0.7))
	var gk_diff: Vector3 = gk_target - gk_act.position
	gk_act.position = gk_act.position.lerp(gk_target, clampf(dt * 4.5, 0.0, 1.0))
	gk_act.rotation.y = lerp_angle(gk_act.rotation.y, -PI * 0.5, clampf(dt * 8.0, 0.0, 1.0))
	gk_act.animate_move(dt, clampf(gk_diff.length() * 2.0, 0.0, 0.8))

	_train_ball_pos += _train_ball_vel * dt
	if _train_ball_pos.y > 0.25 or _train_ball_vel.y > 0.0:
		_train_ball_vel.y -= 12.0 * dt
		if _train_ball_pos.y <= 0.25:
			_train_ball_pos.y = 0.25
			_train_ball_vel.y = absf(_train_ball_vel.y) * 0.35
			if _train_ball_vel.y < 0.6:
				_train_ball_vel.y = 0.0
	else:
		_train_ball_pos.y = 0.25
		var tdrag: float = maxf(0.0, 1.0 - dt * 1.9)
		_train_ball_vel.x *= tdrag
		_train_ball_vel.z *= tdrag

	_train_ball_pos.x = clampf(_train_ball_pos.x, -8.8, 8.6)
	_train_ball_pos.z = clampf(_train_ball_pos.z, -6.0, 5.5)
	_train_ball_node.position = _train_ball_pos
	var tb_spd: float = Vector2(_train_ball_vel.x, _train_ball_vel.z).length()
	if tb_spd > 0.15:
		_train_ball_mesh.rotate_z(-_train_ball_vel.x * dt * 2.2)
		_train_ball_mesh.rotate_x(_train_ball_vel.z * dt * 2.2)

	_train_pass_timer -= dt
	if _train_pass_timer <= 0.0:
		var from_actor: Player3DActor = _train_actors[_train_pass_idx]
		from_actor.trigger_kick()
		_train_ball_pos = from_actor.position + Vector3(0.0, 0.25, 0.0)
		_train_pass_count += 1

		var next_idx: int
		if _train_pass_idx == 0:
			next_idx = 1
			_train_pass_timer = 1.45
		elif _train_pass_idx == 4 and (_train_pass_count % 3 == 0):
			next_idx = 0
			var shot_z: float = _rng.randf_range(-1.9, 0.3)
			var dir_shot: Vector3 = (Vector3(8.2, 0.0, shot_z) - _train_ball_pos).normalized()
			_train_ball_vel = Vector3(dir_shot.x * 13.5, 2.4, dir_shot.z * 13.5)
			gk_act.trigger_dive(shot_z - gk_act.position.z)
			_train_pass_idx = 0
			_train_pass_timer = 1.55
			return
		else:
			next_idx = 1 + (_train_pass_idx % 4)
			_train_pass_timer = 1.25

		var to_pos: Vector3 = _train_actors[next_idx].position
		var p_diff: Vector3 = to_pos - _train_ball_pos
		p_diff.y = 0.0
		var p_dist: float = maxf(p_diff.length(), 1.0)
		var p_dir: Vector3 = p_diff / p_dist
		var p_spd: float = clampf(p_dist * 1.45, 6.5, 12.5)
		_train_ball_vel = Vector3(p_dir.x * p_spd, 0.8, p_dir.z * p_spd)
		_train_pass_idx = next_idx


# ==============================================================================
# D. 3D FORMATION STAGE ("formation", matches photo-2.png)
#    45-deg angled tactical view + Blue ZONE band + Vertical 3D stat bars + Chem beams
# ==============================================================================
func _build_formation_stage() -> void:
	_formation_root = Node3D.new()
	_formation_root.name = "FormationStage3D"
	_formation_root.visible = false
	add_child(_formation_root)

	# Iconic Sakatsuku translucent blue tactical ZONE band across midfield
	_formation_zone_band = Node3D.new()
	_formation_zone_band.name = "TacticalZoneBand"
	_formation_zone_band.position = Vector3(0.0, 0.06, 0.0)
	_formation_root.add_child(_formation_zone_band)

	var zone_fill_mat: StandardMaterial3D = StandardMaterial3D.new()
	zone_fill_mat.albedo_color = Color(0.10, 0.48, 1.0, 0.30)
	zone_fill_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	zone_fill_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var zone_edge_mat: StandardMaterial3D = StandardMaterial3D.new()
	zone_edge_mat.albedo_color = Color(0.40, 0.84, 1.0, 0.82)
	zone_edge_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	zone_edge_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_add_box(_formation_zone_band, Vector3(11.6, 0.02, 21.6), Vector3.ZERO, zone_fill_mat)
	_add_box(_formation_zone_band, Vector3(0.18, 0.03, 21.6), Vector3(-5.8, 0.01, 0.0), zone_edge_mat)
	_add_box(_formation_zone_band, Vector3(0.18, 0.03, 21.6), Vector3(5.8, 0.01, 0.0), zone_edge_mat)

	_chem_beams_root = Node3D.new()
	_chem_beams_root.name = "ChemistryBeams3D"
	_formation_root.add_child(_chem_beams_root)

	_formation_actors.clear()
	for i in range(11):
		var fa: Player3DActor = Player3DActor.new()
		fa.name = "FormActor_%d" % i
		fa.configure(_club_kit_color, Color(0.96, 0.97, 0.99, 1.0), i == 0, "", true)
		_formation_root.add_child(fa)
		_formation_actors.append(fa)


func _formation_slot_to_display_world(slot: Dictionary) -> Vector3:
	var fx: float = float(slot.get("x", 50.0))
	var fy: float = float(slot.get("y", 50.0))
	var role: String = String(slot.get("role", "MF"))
	var wx: float = ((100.0 - fy) / 100.0) * 25.0 - 12.5
	if role == "GK":
		wx = -13.4
	var wz: float = ((fx - 50.0) / 50.0) * 8.2
	return Vector3(wx, 0.0, wz)


func _lookup_pair_chem(p_a: Dictionary, p_b: Dictionary) -> float:
	var id_a: Variant = p_a.get("id", -1)
	var id_b: Variant = p_b.get("id", -1)
	var val_ab: float = 20.0
	var val_ba: float = 20.0
	var found_ab: bool = false
	var found_ba: bool = false

	var chem_a_var: Variant = p_a.get("chem", null)
	if chem_a_var is Dictionary:
		var chem_a: Dictionary = chem_a_var as Dictionary
		var kb: String = str(id_b)
		if chem_a.has(kb):
			val_ab = float(chem_a.get(kb, 20))
			found_ab = true
		elif chem_a.has(id_b):
			val_ab = float(chem_a.get(id_b, 20))
			found_ab = true

	var chem_b_var: Variant = p_b.get("chem", null)
	if chem_b_var is Dictionary:
		var chem_b: Dictionary = chem_b_var as Dictionary
		var ka: String = str(id_a)
		if chem_b.has(ka):
			val_ba = float(chem_b.get(ka, 20))
			found_ba = true
		elif chem_b.has(id_a):
			val_ba = float(chem_b.get(id_a, 20))
			found_ba = true

	if found_ab and found_ba:
		return (val_ab + val_ba) * 0.5
	if found_ab:
		return val_ab
	if found_ba:
		return val_ba
	return 20.0


func _rebuild_formation_display(state: GameState) -> void:
	if state == null or _formation_actors.size() < 11:
		return

	var form_key: String = String(state.formation)
	var slots: Array = FORMATIONS_FALLBACK.get(form_key, FORMATIONS_FALLBACK["4-4-2"]) as Array
	var starters: Array = []
	for i in range(mini(11, state.squad.size())):
		starters.append(state.squad[i])

	# Shift translucent blue ZONE band subtly with team mentality
	if _formation_zone_band != null:
		var m_str: String = String(state.mentality)
		var zone_x: float = 2.6 if m_str == "attack" else (-2.6 if m_str == "defend" else 0.0)
		_formation_zone_band.position = Vector3(zone_x, 0.06, 0.0)

	var home_col: Color = _parse_color(state.get("kit_color"), _club_kit_color)
	var gk_col: Color = Color(0.95, 0.78, 0.12, 1.0)
	var shorts_col: Color = Color(0.96, 0.97, 0.99, 1.0)

	var slot_positions: Array[Vector3] = []
	for i in range(11):
		var sd: Dictionary = slots[i] as Dictionary
		var wpos: Vector3 = _formation_slot_to_display_world(sd)
		slot_positions.append(wpos)

		var actor: Player3DActor = _formation_actors[i]
		actor.position = wpos
		# Face East (+X) along attacking direction (matches 45-deg behind-goal camera!)
		actor.rotation = Vector3(0.0, PI * 0.5, 0.0)

		var p_dict: Dictionary = {}
		if i < starters.size() and starters[i] is Dictionary:
			p_dict = starters[i] as Dictionary

		var role_str: String = String(sd.get("role", "MF"))
		var pos_str: String = String(p_dict.get("pos", role_str))
		var p_name: String = String(p_dict.get("name", role_str))
		var ovr_val: int = int(roundf(_player_ovr(p_dict)))
		var tag_str: String = "[%s] %s 戰%d" % [pos_str, p_name, ovr_val]

		var is_gk: bool = (i == 0)
		actor.configure(gk_col if is_gk else home_col, shorts_col, is_gk, p_name, true, false)
		actor.set_formation_role_tint(role_str)
		actor.set_label_text(tag_str, true)
		actor.show_stat_bar(clampf(float(ovr_val) / 99.0, 0.14, 1.0))
		actor.set_selected(i == _selected_formation_slot)

	# Rebuild glowing 3D CylinderMesh Chemistry Beams hovering 0.25m above grass
	_chem_beams_root.visible = _show_chem_beams
	for child in _chem_beams_root.get_children():
		child.queue_free()
	_chem_pulse_mats.clear()

	for i in range(1, slots.size()):
		var sa: Dictionary = slots[i] as Dictionary
		var va: Vector2 = Vector2(float(sa.get("x", 50.0)), float(sa.get("y", 50.0)))
		for j in range(i + 1, slots.size()):
			var sb: Dictionary = slots[j] as Dictionary
			var vb: Vector2 = Vector2(float(sb.get("x", 50.0)), float(sb.get("y", 50.0)))
			if va.distance_to(vb) >= CHEM_NEIGHBOR_DIST:
				continue

			var chem_val: float = 20.0
			if i < starters.size() and j < starters.size():
				if starters[i] is Dictionary and starters[j] is Dictionary:
					chem_val = _lookup_pair_chem(starters[i] as Dictionary, starters[j] as Dictionary)

			var p1: Vector3 = Vector3(slot_positions[i].x, 0.25, slot_positions[i].z)
			var p2: Vector3 = Vector3(slot_positions[j].x, 0.25, slot_positions[j].z)
			var diff: Vector3 = p2 - p1
			var dist: float = diff.length()
			if dist < 0.2:
				continue

			var beam_col: Color
			var beam_r: float
			var is_crimson: bool = false
			if chem_val >= 75.0:
				beam_col = Color(1.0, 0.14, 0.22, 0.96)
				beam_r = 0.165
				is_crimson = true
			elif chem_val >= 55.0:
				beam_col = Color(1.0, 0.56, 0.10, 0.92)
				beam_r = 0.115
			elif chem_val >= 38.0:
				beam_col = Color(0.98, 0.88, 0.20, 0.86)
				beam_r = 0.085
			else:
				beam_col = Color(0.84, 0.88, 0.92, 0.48)
				beam_r = 0.055

			var beam_mi: MeshInstance3D = MeshInstance3D.new()
			var cm: CylinderMesh = CylinderMesh.new()
			cm.top_radius = beam_r
			cm.bottom_radius = beam_r
			cm.height = dist
			cm.radial_segments = 8
			beam_mi.mesh = cm

			var b_mat: StandardMaterial3D = StandardMaterial3D.new()
			b_mat.albedo_color = beam_col
			b_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			b_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			beam_mi.material_override = b_mat
			if is_crimson:
				_chem_pulse_mats.append(b_mat)

			var y_axis: Vector3 = diff / dist
			var x_axis: Vector3 = Vector3.UP
			var z_axis: Vector3 = x_axis.cross(y_axis).normalized()
			beam_mi.position = (p1 + p2) * 0.5
			beam_mi.basis = Basis(x_axis, y_axis, z_axis)
			_chem_beams_root.add_child(beam_mi)


# ==============================================================================
# E. FULL-SCREEN 3D STADIUM MATCH ENGINE (22 Player3DActors + Low-Angle TV Cam)
# ==============================================================================
func _build_match_stage() -> void:
	_match_root = Node3D.new()
	_match_root.name = "MatchStage3D"
	_match_root.visible = false
	add_child(_match_root)

	_ball_node = Node3D.new()
	_ball_node.name = "MatchBall"
	_ball_node.position = Vector3(0.0, 0.26, 0.0)
	_match_root.add_child(_ball_node)

	_ball_mesh = _create_soccer_ball_mesh()
	_ball_node.add_child(_ball_mesh)

	# Grounded turf shadow disc under soccer ball
	_ball_shadow = MeshInstance3D.new()
	var bsm: CylinderMesh = CylinderMesh.new()
	bsm.top_radius = 0.32
	bsm.bottom_radius = 0.32
	bsm.height = 0.018
	bsm.radial_segments = 12
	_ball_shadow.mesh = bsm
	_ball_shadow.material_override = _mat_shadow_disc
	_ball_shadow.position = Vector3(0.0, 0.02, 0.0)
	_match_root.add_child(_ball_shadow)

	_ball_sparks = CPUParticles3D.new()
	_ball_sparks.name = "BallKickTrail"
	_ball_sparks.emitting = false
	_ball_sparks.amount = 18
	_ball_sparks.lifetime = 0.35
	_ball_sparks.local_coords = false
	_ball_sparks.direction = Vector3(0.0, 0.4, 0.0)
	_ball_sparks.spread = 45.0
	_ball_sparks.initial_velocity_min = 0.8
	_ball_sparks.initial_velocity_max = 2.2
	_ball_sparks.gravity = Vector3(0.0, -2.5, 0.0)
	_ball_sparks.scale_amount_min = 0.6
	_ball_sparks.scale_amount_max = 1.2
	var spark_mesh: BoxMesh = BoxMesh.new()
	spark_mesh.size = Vector3(0.14, 0.14, 0.14)
	spark_mesh.material = _mat_gold_unshaded
	_ball_sparks.mesh = spark_mesh
	_ball_node.add_child(_ball_sparks)

	_carrier_ring = MeshInstance3D.new()
	var crm: TorusMesh = TorusMesh.new()
	crm.inner_radius = 0.48
	crm.outer_radius = 0.62
	crm.rings = 16
	crm.ring_segments = 8
	_carrier_ring.mesh = crm
	var cr_mat: StandardMaterial3D = StandardMaterial3D.new()
	cr_mat.albedo_color = Color(1.0, 0.92, 0.24, 0.90)
	cr_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cr_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_carrier_ring.material_override = cr_mat
	_carrier_ring.position = Vector3(0.0, 0.05, 0.0)
	_carrier_ring.visible = false
	_match_root.add_child(_carrier_ring)

	_agents.clear()
	for team in range(2):
		for slot in range(11):
			var actor: Player3DActor = Player3DActor.new()
			actor.name = "MatchActor_%d_%d" % [team, slot]
			var is_gk: bool = (slot == 0)
			var kit_c: Color = (_club_kit_color if team == 0 else _away_kit_color)
			if is_gk:
				kit_c = Color(0.95, 0.78, 0.12, 1.0) if team == 0 else Color(0.22, 0.86, 0.36, 1.0)
			var shorts_c: Color = Color(0.96, 0.97, 0.99, 1.0) if team == 0 else Color(0.12, 0.16, 0.26, 1.0)
			actor.configure(kit_c, shorts_c, is_gk, "", false, team == 1)
			actor.hide_stat_bar()
			_match_root.add_child(actor)

			_agents.append({
				"team": team,
				"slot": slot,
				"role": "GK" if is_gk else "MF",
				"player": {},
				"actor": actor,
				"base_pos": Vector3.ZERO,
				"pos": Vector3.ZERO,
				"vel": Vector3.ZERO,
				"stamina": 100.0,
				"cooldown": 0.0,
			})


func _build_camera() -> void:
	_cam = Camera3D.new()
	_cam.name = "ClubWorldCamera"
	_cam.fov = 46.0
	_cam.near = 0.25
	_cam.far = 220.0
	# Default startup position inside the 3D President's Office ("office")!
	_cam.position = OFFICE_CENTER + Vector3(0.45, 2.05, 3.35)
	add_child(_cam)
	_cam.current = true
	_cam_look_target = OFFICE_CENTER + Vector3(-0.30, 1.35, -2.0)
	_safe_camera_look_at()


func _safe_camera_look_at() -> void:
	if _cam == null or not _cam.is_inside_tree():
		return
	if not _cam.global_position.is_equal_approx(_cam_look_target):
		_cam.look_at(_cam_look_target, Vector3.UP)


# ==============================================================================
# PUBLIC API — CLUB VISUALS, CAMERA MODES, FORMATION & MATCH CONTRACT
# ==============================================================================
func sync_club_visuals(state: GameState) -> void:
	_ensure_world_built()
	if state == null:
		return
	_state_ref = state
	_club_name = String(state.club_name) if not String(state.club_name).is_empty() else "九龍FC"

	_club_kit_color = _parse_color(state.get("kit_color"), Color(0.06, 0.36, 0.84, 1.0))
	_mat_club_accent.albedo_color = _club_kit_color
	_mat_club_dark.albedo_color = _club_kit_color.darkened(0.42)

	# Keep away pre-match flag color contrasting cleanly with home club kit
	var away_c: Color = Color(0.86, 0.16, 0.20, 1.0)
	if _club_kit_color.r > 0.65 and _club_kit_color.b < 0.35:
		away_c = Color(0.10, 0.42, 0.88, 1.0)
	_away_kit_color = away_c
	_mat_away_flag.albedo_color = _away_kit_color

	for i in range(_train_actors.size()):
		var act: Player3DActor = _train_actors[i]
		var is_gk: bool = (i == 0)
		var p_name: String = "練習生%d" % i
		if i < state.squad.size():
			p_name = String((state.squad[i] as Dictionary).get("name", p_name))
		var j_col: Color = Color(0.95, 0.78, 0.12, 1.0) if is_gk else _club_kit_color
		act.configure(j_col, Color(0.96, 0.97, 0.99, 1.0), is_gk, p_name, false)

	var fac_var: Variant = state.get("facilities")
	if fac_var is Dictionary:
		_apply_facility_tiers(fac_var as Dictionary)

	_rebuild_formation_display(state)


func _apply_facility_tiers(fac: Dictionary) -> void:
	var stad_lv: int = clampi(int(fac.get("stadium", 0)), 0, 3)
	if _stadium_tiers.size() >= 4:
		_stadium_tiers[0].visible = (stad_lv == 0)
		_stadium_tiers[1].visible = (stad_lv >= 1)
		_stadium_tiers[2].visible = (stad_lv >= 2)
		_stadium_tiers[3].visible = (stad_lv >= 3)

	var ch_lv: int = clampi(int(fac.get("clubhouse", 0)), 0, 3)
	for i in range(_clubhouse_tiers.size()):
		_clubhouse_tiers[i].visible = (i == ch_lv)

	var turf_lv: int = clampi(int(fac.get("turf", 0)), 0, 2)
	for i in range(_practice_turf_tiers.size()):
		_practice_turf_tiers[i].visible = (i == turf_lv)

	_set_exclusive_tier(_gym_tiers, clampi(int(fac.get("gym", 0)), 0, 2))
	_set_exclusive_tier(_medical_tiers, clampi(int(fac.get("medical", 0)), 0, 2))
	_set_exclusive_tier(_youth_tiers, clampi(int(fac.get("youth", 0)), 0, 2))
	_set_exclusive_tier(_shop_tiers, clampi(int(fac.get("shop", 0)), 0, 2))


func _set_exclusive_tier(nodes: Array[Node3D], active_lv: int) -> void:
	for i in range(nodes.size()):
		nodes[i].visible = (i == active_lv)


func set_camera_mode(mode: String) -> void:
	_ensure_world_built()
	var prev_mode: String = _camera_mode
	if mode in ["office", "hub", "training", "formation", "stadium", "prematch", "match"]:
		_camera_mode = mode
	else:
		_camera_mode = "office"

	if _camera_mode == "formation" and _state_ref != null:
		_rebuild_formation_display(_state_ref)
	_update_stage_visibility()

	# Clean cut when transitioning between indoor President's Office (Z=120) and outdoor Stadium/Complex!
	var crossed_indoor_outdoor: bool = (prev_mode == "office") != (_camera_mode == "office")
	if crossed_indoor_outdoor and _cam != null:
		var snap: Array = _compute_camera_target()
		_cam.position = snap[0] as Vector3
		_cam_look_target = snap[1] as Vector3
		_safe_camera_look_at()


func _update_stage_visibility() -> void:
	if _formation_root != null:
		_formation_root.visible = (_camera_mode == "formation" and not _running)
	if _prematch_flags_root != null:
		_prematch_flags_root.visible = (_camera_mode == "prematch" and not _running)
	if _match_root != null:
		_match_root.visible = (_camera_mode == "match" or _running)


func set_formation_highlight(slot_idx: int) -> void:
	_ensure_world_built()
	_selected_formation_slot = slot_idx
	for i in range(_formation_actors.size()):
		_formation_actors[i].set_selected(i == slot_idx)


func set_show_chem_beams(show: bool) -> void:
	_ensure_world_built()
	_show_chem_beams = show
	if _chem_beams_root != null:
		_chem_beams_root.visible = _show_chem_beams


func _parse_color(raw: Variant, fallback: Color) -> Color:
	if raw is Color:
		return raw as Color
	if raw is String:
		var s: String = String(raw)
		if not s.is_empty():
			return Color.from_string(s, fallback)
	return fallback


func _player_stat(p: Dictionary, idx: int, fallback: float = 55.0) -> float:
	var stats_var: Variant = p.get("stats", null)
	if stats_var is Array:
		var arr: Array = stats_var as Array
		if idx >= 0 and idx < arr.size():
			return clampf(float(arr[idx]), 10.0, 99.0)
	return fallback


func _player_ovr(p: Dictionary) -> float:
	if p.has("ovr"):
		return clampf(float(p.get("ovr", 55.0)), 10.0, 99.0)
	if p.has("stats") and p["stats"] is Array:
		return float(GameState.calc_overall(p))
	return 55.0


func _build_opponent_squad(power: float) -> Array:
	var slots: Array = FORMATIONS_FALLBACK["4-4-2"] as Array
	var squad: Array = []
	for i in range(11):
		var sd: Dictionary = slots[i] as Dictionary
		var role: String = String(sd.get("role", "MF"))
		var s_name: String = OPP_SURNAMES[_rng.randi_range(0, OPP_SURNAMES.size() - 1)]
		var g_name: String = OPP_GIVENS[_rng.randi_range(0, OPP_GIVENS.size() - 1)]
		var atk: float = clampf(power + (6.0 if role == "FW" else (-18.0 if role == "GK" else -2.0)) + _rng.randf_range(-5.0, 5.0), 22.0, 96.0)
		var def_v: float = clampf(power + (6.0 if (role == "DF" or role == "GK") else (-14.0 if role == "FW" else 0.0)) + _rng.randf_range(-5.0, 5.0), 22.0, 96.0)
		var sta: float = clampf(power + _rng.randf_range(-4.0, 6.0), 35.0, 95.0)
		var tec: float = clampf(power + (3.0 if role == "MF" else 0.0) + _rng.randf_range(-5.0, 5.0), 28.0, 96.0)
		var spd: float = clampf(power + _rng.randf_range(-5.0, 6.0), 30.0, 96.0)
		var tac: float = clampf(power + _rng.randf_range(-5.0, 5.0), 30.0, 95.0)
		squad.append({
			"id": "opp_%d" % i,
			"name": s_name + g_name,
			"pos": role,
			"jersey_num": i + 1,
			"stats": [int(atk), int(def_v), int(sta), int(tec), int(spd), int(tac)],
			"ovr": int(roundf((atk + def_v + sta + tec + spd + tac) / 6.0)),
		})
	return squad


func _formation_to_world(slot: Dictionary, team: int) -> Vector3:
	var fx: float = float(slot.get("x", 50.0))
	var fy: float = float(slot.get("y", 50.0))
	var role: String = String(slot.get("role", "MF"))
	var wx: float = ((100.0 - fy) / 100.0) * 26.0 - 13.0
	if role == "GK":
		wx = -14.3
	var wz: float = ((fx - 50.0) / 50.0) * 7.8
	if team == 1:
		wx = -wx
		wz = -wz
	return Vector3(wx, 0.0, wz)


func _compute_attendance(state: GameState, fix: Dictionary) -> int:
	var base_fans: int = maxi(1500, int(state.fans))
	var is_home: bool = bool(fix.get("is_home", fix.get("home", true)))
	var cap: int = 10000
	if state.has_method("get_stadium_capacity"):
		cap = int(state.call("get_stadium_capacity"))
	else:
		var fac_var: Variant = state.get("facilities")
		if fac_var is Dictionary:
			var stad_lv: int = int((fac_var as Dictionary).get("stadium", 0))
			cap = 10000 + stad_lv * 14000
	var fill_factor: float = _rng.randf_range(0.85, 1.32) if is_home else _rng.randf_range(0.70, 1.05)
	return clampi(int(roundf(float(base_fans) * fill_factor)), 1200, maxi(1200, cap))


func _emit_carrier_if_changed(force: bool = false) -> void:
	if _ball_owner_idx < 0 or _ball_owner_idx >= _agents.size():
		return
	if not force and _ball_owner_idx == _last_emitted_carrier_idx:
		return
	_last_emitted_carrier_idx = _ball_owner_idx
	var a: Dictionary = _agents[_ball_owner_idx] as Dictionary
	var p: Dictionary = a["player"] as Dictionary
	var pos_code: String = String(p.get("pos", a.get("role", "MF")))
	var slot_i: int = int(a.get("slot", 0))
	var jersey_num: int = int(p.get("jersey_num", slot_i + 1))
	var p_name: String = String(p.get("name", "隊員"))
	var is_mine: bool = (int(a.get("team", 0)) == 0)
	carrier_changed.emit(pos_code, jersey_num, p_name, is_mine)


func start_match(state: GameState, fix: Dictionary) -> void:
	_ensure_world_built()
	sync_club_visuals(state)

	_state_ref = state
	_fix_ref = fix
	_club_name = String(state.club_name) if not String(state.club_name).is_empty() else "九龍FC"
	_opp_name = String(fix.get("opp_name", "對手球會"))
	_opp_power = float(fix.get("opp_power", fix.get("opp_str", fix.get("strength", 56.0))))
	_mentality = String(state.mentality) if not String(state.mentality).is_empty() else "balanced"

	var home_col: Color = _parse_color(state.get("kit_color"), Color(0.10, 0.38, 0.86, 1.0))
	var away_fallback: Color = Color(0.84, 0.16, 0.20, 1.0)
	if home_col.r > 0.65 and home_col.b < 0.35:
		away_fallback = Color(0.12, 0.36, 0.82, 1.0)
	var away_col: Color = _parse_color(fix.get("opp_color", fix.get("color", away_fallback)), away_fallback)
	if absf(away_col.r - home_col.r) + absf(away_col.g - home_col.g) + absf(away_col.b - home_col.b) < 0.45:
		away_col = Color(0.92, 0.46, 0.10, 1.0) if home_col.b > 0.5 else Color(0.14, 0.46, 0.86, 1.0)
	_away_kit_color = away_col
	_mat_away_flag.albedo_color = _away_kit_color

	_live_starters.clear()
	_live_bench.clear()
	_starters_used_ids.clear()
	_starters_used_list.clear()

	var all_squad: Array = state.squad
	for i in range(all_squad.size()):
		var p_var: Variant = all_squad[i]
		if not (p_var is Dictionary):
			continue
		var p_dict: Dictionary = p_var as Dictionary
		if _live_starters.size() < 11:
			_live_starters.append(p_dict)
			var pid: Variant = p_dict.get("id", p_dict.get("name", i))
			_starters_used_ids[str(pid)] = true
			_starters_used_list.append(pid)
		else:
			if int(p_dict.get("study_left", 0)) == 0 and int(p_dict.get("injured_left", 0)) == 0:
				_live_bench.append(p_dict)

	while _live_starters.size() < 11:
		var pad_idx: int = _live_starters.size()
		_live_starters.append({
			"id": "youth_%d" % pad_idx,
			"name": "青訓隊員%d" % (pad_idx + 1),
			"pos": "GK" if pad_idx == 0 else "MF",
			"stats": [48, 48, 55, 48, 50, 48],
			"ovr": 49,
		})

	_subs_left = 3
	_my_goals = 0
	_opp_goals = 0
	_my_scorers_display.clear()
	_opp_scorers_display.clear()
	_goal_scorers_ids.clear()
	_assisters_ids.clear()

	_minute = 0.0
	_last_emitted_min = -1
	_last_emitted_carrier_idx = -2
	_halftime_done = false
	_phase_pause = 0.65
	_decision_cd = 0.25
	_commentary_cd = 2.0
	_hikari_cd = _rng.randf_range(4.5, 8.5)
	_hikari_timer = 0.0
	_hikari_orbit_phase = 0.0
	_goal_zoom_timer = 0.0
	_kick_spark_timer = 0.0
	_ball_sparks.emitting = false

	_my_avg_chem = 35.0
	if state.has_method("get_avg_starter_chem"):
		_my_avg_chem = float(state.call("get_avg_starter_chem"))

	_attendance = _compute_attendance(state, fix)
	fix["last_attendance"] = _attendance

	var form_name: String = String(state.formation)
	var home_slots: Array = FORMATIONS_FALLBACK.get(form_name, FORMATIONS_FALLBACK["4-4-2"]) as Array
	var opp_slots: Array = FORMATIONS_FALLBACK["4-4-2"] as Array
	var opp_squad: Array = _build_opponent_squad(_opp_power)

	var home_gk_col: Color = Color(0.95, 0.78, 0.12, 1.0)
	var away_gk_col: Color = Color(0.22, 0.86, 0.36, 1.0)
	var home_shorts: Color = Color(0.96, 0.97, 0.99, 1.0)
	var away_shorts: Color = Color(0.12, 0.16, 0.26, 1.0)

	for i in range(11):
		var a_home: Dictionary = _agents[i] as Dictionary
		var h_slot: Dictionary = home_slots[i] as Dictionary
		var hp: Dictionary = _live_starters[i] as Dictionary
		a_home["role"] = String(h_slot.get("role", "MF"))
		a_home["player"] = hp
		a_home["base_pos"] = _formation_to_world(h_slot, 0)
		a_home["stamina"] = 100.0
		var h_actor: Player3DActor = a_home["actor"] as Player3DActor
		h_actor.configure(home_gk_col if i == 0 else home_col, home_shorts, i == 0, String(hp.get("name", "")), false, false)
		h_actor.hide_stat_bar()

		var a_away: Dictionary = _agents[11 + i] as Dictionary
		var o_slot: Dictionary = opp_slots[i] as Dictionary
		var op: Dictionary = opp_squad[i] as Dictionary
		a_away["role"] = String(o_slot.get("role", "MF"))
		a_away["player"] = op
		a_away["base_pos"] = _formation_to_world(o_slot, 1)
		a_away["stamina"] = 100.0
		var o_actor: Player3DActor = a_away["actor"] as Player3DActor
		o_actor.configure(away_gk_col if i == 0 else away_col, away_shorts, i == 0, String(op.get("name", "")), false, true)
		o_actor.hide_stat_bar()

	_reset_kickoff(0)
	_running = true
	_finished = false
	set_camera_mode("match")
	_sync_match_visuals(0.016)
	_emit_carrier_if_changed(true)

	clock_changed.emit(0, "前半")
	score_changed.emit(0, 0, [], [])
	sfx_requested.emit("whistle")
	commentary_posted.emit("實況", "八塚實況：晴空萬里的 J 聯賽大球場！%s 對 %s 正式開波！！" % [_club_name, _opp_name])


func set_speed(spd: int) -> void:
	_speed = clampi(spd, 1, 4)


func set_mentality(ment: String) -> void:
	_mentality = ment
	if _running and not _finished:
		var label: String = "平衡"
		if ment == "attack":
			label = "全力進攻"
		elif ment == "defend":
			label = "死守反擊"
		commentary_posted.emit("戰術", "監督於場邊指示改採【%s】戰術陣型！" % label)


func make_substitution(starter_slot: int, bench_idx: int) -> Dictionary:
	if _subs_left <= 0:
		return {"ok": false, "subs_left": 0, "msg": "本場 3 個換人名額已用完！"}
	if starter_slot < 0 or starter_slot >= _live_starters.size():
		return {"ok": false, "subs_left": _subs_left, "msg": "換出球員無效。"}
	if bench_idx < 0 or bench_idx >= _live_bench.size():
		return {"ok": false, "subs_left": _subs_left, "msg": "後備球員無效。"}

	var out_p: Dictionary = _live_starters[starter_slot] as Dictionary
	var in_p: Dictionary = _live_bench[bench_idx] as Dictionary

	_live_starters[starter_slot] = in_p
	_live_bench.remove_at(bench_idx)
	_subs_left -= 1

	var in_id: Variant = in_p.get("id", in_p.get("name", starter_slot))
	if not _starters_used_ids.has(str(in_id)):
		_starters_used_ids[str(in_id)] = true
		_starters_used_list.append(in_id)

	if starter_slot < _agents.size():
		var agent: Dictionary = _agents[starter_slot] as Dictionary
		agent["player"] = in_p
		agent["stamina"] = 100.0
		agent["cooldown"] = 0.0
		var actor: Player3DActor = agent["actor"] as Player3DActor
		var is_gk: bool = (starter_slot == 0)
		actor.configure(Color(0.95, 0.78, 0.12, 1.0) if is_gk else _club_kit_color, Color(0.96, 0.97, 0.99, 1.0), is_gk, String(in_p.get("name", "")), false, false)
		actor.hide_stat_bar()

	var msg: String = "換人（%d'）：%s 退場，%s 披掛上陣！" % [int(_minute), String(out_p.get("name", "隊員")), String(in_p.get("name", "後備"))]
	commentary_posted.emit("換人", msg)
	return {"ok": true, "subs_left": _subs_left, "msg": msg}


func get_live_starters() -> Array:
	return _live_starters.duplicate()


func get_live_bench() -> Array:
	return _live_bench.duplicate()


func get_subs_left() -> int:
	return _subs_left


func skip_to_fulltime() -> void:
	if _finished or not _running:
		return
	var guard: int = 0
	while not _finished and guard < 2400:
		guard += 1
		_step_match(0.08, true)
	if not _finished:
		_finish_match()


func stop_match() -> void:
	_running = false
	_hikari_timer = 0.0
	_goal_zoom_timer = 0.0
	if _ball_sparks != null:
		_ball_sparks.emitting = false
	if _fireworks_west != null:
		_fireworks_west.emitting = false
	if _fireworks_east != null:
		_fireworks_east.emitting = false
	_update_stage_visibility()


# ==============================================================================
# MAIN LOOP & MATCH SIMULATION ENGINE
# ==============================================================================
func _process(delta: float) -> void:
	if not _world_built:
		return
	var dt: float = minf(delta, 0.05)
	_world_time += dt

	# Gentle animated 3D Secretary inside President's Office
	if _office_secretary != null and _camera_mode == "office":
		_office_sec_body.position.y = 0.66 + sin(_world_time * 2.1) * 0.012
		_office_sec_head.rotation.y = sin(_world_time * 0.65) * 0.18
		_office_sec_head.rotation.x = sin(_world_time * 0.95) * 0.05

	# Ambient sky clouds & waving club flags
	for i in range(_clouds.size()):
		var cl: Node3D = _clouds[i]
		cl.position.x += dt * (0.45 + float(i % 3) * 0.18)
		if cl.position.x > 68.0:
			cl.position.x = -68.0

	for i in range(_waving_flags.size()):
		var fl: MeshInstance3D = _waving_flags[i]
		if fl != null and fl.is_visible_in_tree():
			fl.rotation.y = sin(_world_time * 3.8 + float(i) * 1.1) * 0.24

	# Pre-match billowing dual club flags
	_update_prematch_flags()

	# Always-alive 3D Practice Pitch training squad
	_update_training_drill(dt)

	# Formation view idle breathing & crimson chemistry beam glow pulse
	if _formation_root != null and _formation_root.visible:
		for fa in _formation_actors:
			fa.animate_move(dt, 0.0)
		var pulse: float = 0.78 + 0.22 * sin(_world_time * 4.5)
		for cm in _chem_pulse_mats:
			cm.albedo_color = Color(1.0, 0.14 * pulse + 0.08, 0.22, 0.88 + 0.12 * pulse)

	# Active 3D Stadium Match Simulation
	if _running and not _finished:
		var slow_factor: float = 0.42 if _hikari_timer > 0.85 else 1.0
		_step_match(dt * slow_factor, false)
		_sync_match_visuals(dt)

	_update_camera(dt)


func _reset_kickoff(kickoff_team: int) -> void:
	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		var bp: Vector3 = a["base_pos"] as Vector3
		var pos: Vector3 = bp
		if int(a["team"]) == 0:
			pos.x = minf(-1.2, bp.x * 0.85)
		else:
			pos.x = maxf(1.2, bp.x * 0.85)
		a["pos"] = pos
		a["vel"] = Vector3.ZERO
		a["cooldown"] = 0.25

	var kicker_idx: int = 9 if kickoff_team == 0 else 20
	if kicker_idx < _agents.size():
		var ka: Dictionary = _agents[kicker_idx] as Dictionary
		ka["pos"] = Vector3(-0.45 if kickoff_team == 0 else 0.45, 0.0, 0.0)
		_ball_owner_idx = kicker_idx
		_ball_last_toucher_idx = kicker_idx
	else:
		_ball_owner_idx = -1

	_ball_pos = Vector3(0.0, 0.26, 0.0)
	_ball_vel = Vector3.ZERO
	_ball_last_team = kickoff_team
	_ball_assist_idx = -1
	_ball_is_shot = false
	_ball_shot_power = 0.0
	_ball_shot_hikari = false
	_phase_pause = 0.6
	_emit_carrier_if_changed(true)


func _step_match(raw_dt: float, fast_skip: bool) -> void:
	var spd_mult: float = 1.0 if fast_skip else (1.0 if _speed == 1 else (1.85 if _speed == 2 else 3.2))
	var sim_dt: float = raw_dt * (2.6 if fast_skip else spd_mult)

	var min_rate: float = 2.0 if _speed == 1 else (3.8 if _speed == 2 else 7.5)
	if fast_skip:
		min_rate = 6.5

	if _phase_pause > 0.0:
		_phase_pause = maxf(0.0, _phase_pause - (raw_dt * 3.0 if fast_skip else raw_dt))
		return

	_minute += raw_dt * min_rate

	if not _halftime_done and _minute >= 45.0:
		_halftime_done = true
		_minute = 45.0
		_last_emitted_min = 45
		clock_changed.emit(45, "後半")
		if not fast_skip:
			sfx_requested.emit("whistle")
			commentary_posted.emit("半場", "上半場結束！目前比數 %s %d - %d %s，下半場即將開始！" % [_club_name, _my_goals, _opp_goals, _opp_name])
		_reset_kickoff(1)
		_phase_pause = 0.2 if fast_skip else 0.75
		return

	if _minute >= 90.0:
		_minute = 90.0
		_finish_match()
		return

	var cur_min_int: int = int(floorf(_minute))
	if cur_min_int != _last_emitted_min:
		_last_emitted_min = cur_min_int
		var half_lbl: String = "前半" if cur_min_int <= 45 else "後半"
		clock_changed.emit(cur_min_int, half_lbl)

	if not fast_skip:
		_hikari_cd = maxf(0.0, _hikari_cd - raw_dt)
		_commentary_cd = maxf(0.0, _commentary_cd - raw_dt)

	_update_agents_ai(sim_dt, fast_skip)
	_update_ball_sim(sim_dt, fast_skip)


func _update_agents_ai(dt: float, fast_skip: bool) -> void:
	var ment_shift: float = 0.0
	if _mentality == "attack":
		ment_shift = 3.2
	elif _mentality == "defend":
		ment_shift = -3.0

	var presser_idx: Array[int] = [-1, -1]
	var best_d: Array[float] = [999.0, 999.0]
	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		if int(a["slot"]) == 0:
			continue
		var t: int = int(a["team"])
		var p: Vector3 = a["pos"] as Vector3
		var d: float = Vector2(p.x - _ball_pos.x, p.z - _ball_pos.z).length()
		if d < best_d[t]:
			best_d[t] = d
			presser_idx[t] = i

	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		var team: int = int(a["team"])
		var slot: int = int(a["slot"])
		var pos: Vector3 = a["pos"] as Vector3
		var base_p: Vector3 = a["base_pos"] as Vector3
		var p_dict: Dictionary = a["player"] as Dictionary

		a["cooldown"] = maxf(0.0, float(a["cooldown"]) - dt)
		a["stamina"] = maxf(32.0, float(a["stamina"]) - dt * (0.14 if _mentality == "attack" and team == 0 else 0.09))

		var spd_stat: float = _player_stat(p_dict, 4, 58.0)
		var move_speed: float = (5.2 + (spd_stat / 100.0) * 3.4) * (0.78 + 0.22 * (float(a["stamina"]) / 100.0))

		var target: Vector3 = base_p
		if slot == 0:
			var gk_x: float = -14.45 if team == 0 else 14.45
			var gk_z: float = clampf(_ball_pos.z * 0.42, -GOAL_HALF_W * 0.88, GOAL_HALF_W * 0.88)
			target = Vector3(gk_x, 0.0, gk_z)
			move_speed = 7.4
		elif i == _ball_owner_idx:
			var attack_dir: float = 1.0 if team == 0 else -1.0
			var goal_target_z: float = clampf(pos.z * 0.72 + sin(_minute * 0.8 + float(i)) * 1.6, -7.8, 7.8)
			target = Vector3(attack_dir * 13.8, 0.0, goal_target_z)
			move_speed *= 0.94
		elif i == presser_idx[team] and (_ball_owner_idx == -1 or int((_agents[_ball_owner_idx] as Dictionary)["team"]) != team):
			target = Vector3(_ball_pos.x, 0.0, _ball_pos.z)
			move_speed *= 1.08
		else:
			var shift_x: float = _ball_pos.x * 0.46
			if team == 0:
				shift_x += ment_shift
				if _ball_last_team == 0:
					shift_x += 1.8
			else:
				if _ball_last_team == 1:
					shift_x -= 1.8
			var shift_z: float = _ball_pos.z * 0.34
			target = Vector3(
				clampf(base_p.x + shift_x, -13.6, 13.6),
				0.0,
				clampf(base_p.z + shift_z, -PLAY_Z_LIMIT + 0.5, PLAY_Z_LIMIT - 0.5)
			)

		var diff: Vector3 = target - pos
		diff.y = 0.0
		var dist: float = diff.length()
		var vel: Vector3 = Vector3.ZERO
		if dist > 0.15:
			vel = (diff / dist) * minf(move_speed, dist / maxf(dt, 0.001))
			pos += vel * dt
			pos.x = clampf(pos.x, -GOAL_X + 0.5, GOAL_X - 0.5)
			pos.z = clampf(pos.z, -PLAY_Z_LIMIT, PLAY_Z_LIMIT)

		a["pos"] = pos
		a["vel"] = vel

		if _ball_owner_idx >= 0 and _ball_owner_idx != i and slot != 0 and float(a["cooldown"]) <= 0.0:
			var owner_a: Dictionary = _agents[_ball_owner_idx] as Dictionary
			if int(owner_a["team"]) != team:
				var o_pos: Vector3 = owner_a["pos"] as Vector3
				if pos.distance_to(o_pos) < 1.15:
					_attempt_tackle(i, _ball_owner_idx, fast_skip)


func _attempt_tackle(def_idx: int, att_idx: int, fast_skip: bool) -> void:
	var def_a: Dictionary = _agents[def_idx] as Dictionary
	var att_a: Dictionary = _agents[att_idx] as Dictionary
	var def_p: Dictionary = def_a["player"] as Dictionary
	var att_p: Dictionary = att_a["player"] as Dictionary

	var def_score: float = _player_stat(def_p, 1, 55.0) * 0.65 + _player_stat(def_p, 5, 55.0) * 0.35 + _rng.randf_range(-16.0, 16.0)
	var att_score: float = _player_stat(att_p, 3, 55.0) * 0.65 + _player_stat(att_p, 4, 55.0) * 0.35 + _rng.randf_range(-16.0, 16.0)
	if int(att_a["team"]) == 0:
		att_score += (_my_avg_chem - 35.0) * 0.18
	if int(def_a["team"]) == 0 and _mentality == "defend":
		def_score += 7.0

	if def_score > att_score:
		_ball_owner_idx = def_idx
		_ball_last_team = int(def_a["team"])
		_ball_last_toucher_idx = def_idx
		_ball_assist_idx = -1
		att_a["cooldown"] = 1.0
		def_a["cooldown"] = 0.55
		_emit_carrier_if_changed()
		if not fast_skip:
			(def_a["actor"] as Player3DActor).trigger_kick()
			if _commentary_cd <= 0.0:
				_commentary_cd = 2.6
				commentary_posted.emit("實況", "%s 精準攔截搶回球權，立即策動反擊！" % String(def_p.get("name", "後衛")))
	else:
		def_a["cooldown"] = 1.25
		if int(att_a["team"]) == 0 and not fast_skip and _hikari_cd <= 0.0 and _rng.randf() < 0.24:
			_trigger_hikari(att_idx, "★ 光プレイ · 幻影盤帶過人！", "%s 華麗假動作甩開防守！" % String(att_p.get("name", "王牌")))


func _update_ball_sim(dt: float, fast_skip: bool) -> void:
	if _ball_owner_idx >= 0 and _ball_owner_idx < _agents.size():
		var owner_a: Dictionary = _agents[_ball_owner_idx] as Dictionary
		var opos: Vector3 = owner_a["pos"] as Vector3
		var ovel: Vector3 = owner_a["vel"] as Vector3
		var forward_dir: Vector3 = ovel.normalized() if ovel.length() > 0.2 else Vector3(1.0 if int(owner_a["team"]) == 0 else -1.0, 0.0, 0.0)
		_ball_pos = Vector3(opos.x + forward_dir.x * 0.58, 0.26, opos.z + forward_dir.z * 0.58)
		_ball_vel = ovel

		_decision_cd -= dt
		if _decision_cd <= 0.0:
			_decision_cd = _rng.randf_range(0.42, 0.88)
			_carrier_decision(_ball_owner_idx, fast_skip)
		return

	_ball_pos += _ball_vel * dt
	if _ball_pos.y > 0.26 or _ball_vel.y > 0.0:
		_ball_vel.y -= 13.5 * dt
		if _ball_pos.y <= 0.26:
			_ball_pos.y = 0.26
			_ball_vel.y = absf(_ball_vel.y) * 0.42
			if _ball_vel.y < 0.8:
				_ball_vel.y = 0.0
	else:
		_ball_pos.y = 0.26
		var drag: float = maxf(0.0, 1.0 - dt * 1.45)
		_ball_vel.x *= drag
		_ball_vel.z *= drag

	if absf(_ball_pos.x) >= GOAL_X:
		var scored_on_team: int = 1 if _ball_pos.x > 0.0 else 0
		var in_mouth: bool = absf(_ball_pos.z) <= GOAL_HALF_W and _ball_pos.y <= GOAL_H + 0.15
		if in_mouth and _ball_is_shot:
			_resolve_goal_mouth(scored_on_team, fast_skip)
			return
		else:
			var gk_idx: int = 0 if scored_on_team == 0 else 11
			var gk_a: Dictionary = _agents[gk_idx] as Dictionary
			_ball_owner_idx = gk_idx
			_ball_last_team = scored_on_team
			_ball_last_toucher_idx = gk_idx
			_ball_assist_idx = -1
			_ball_is_shot = false
			_ball_vel = Vector3.ZERO
			_ball_pos = (gk_a["pos"] as Vector3) + Vector3(0.6 if scored_on_team == 0 else -0.6, 0.26, 0.0)
			_emit_carrier_if_changed()
			if not fast_skip and _commentary_cd <= 0.0:
				_commentary_cd = 2.0
				commentary_posted.emit("實況", "射門稍稍偏出門柱！門將開出龍門球。")
			return

	if absf(_ball_pos.z) > PLAY_Z_LIMIT:
		_ball_pos.z = clampf(_ball_pos.z, -PLAY_Z_LIMIT, PLAY_Z_LIMIT)
		_ball_vel.z = -_ball_vel.z * 0.6

	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		if float(a["cooldown"]) > 0.0:
			continue
		var p: Vector3 = a["pos"] as Vector3
		var grab_r: float = 1.35 if int(a["slot"]) == 0 else 0.92
		var d2d: float = Vector2(p.x - _ball_pos.x, p.z - _ball_pos.z).length()
		if d2d < grab_r and _ball_pos.y < (2.1 if int(a["slot"]) == 0 else 1.4):
			if _ball_is_shot and int(a["slot"]) == 0 and int(a["team"]) != _ball_shot_team:
				if _try_gk_save(i, fast_skip):
					return
			else:
				_ball_owner_idx = i
				_ball_is_shot = false
				if int(a["team"]) == _ball_last_team and _ball_last_toucher_idx != i:
					_ball_assist_idx = _ball_last_toucher_idx
				else:
					_ball_assist_idx = -1
				_ball_last_team = int(a["team"])
				_ball_last_toucher_idx = i
				_decision_cd = 0.28
				_emit_carrier_if_changed()
				return


func _carrier_decision(idx: int, fast_skip: bool) -> void:
	var a: Dictionary = _agents[idx] as Dictionary
	var team: int = int(a["team"])
	var slot: int = int(a["slot"])
	var pos: Vector3 = a["pos"] as Vector3
	var attack_x: float = pos.x if team == 0 else -pos.x

	if slot == 0:
		_pass_to_teammate(idx, fast_skip)
		return

	var shoot_threshold: float = 5.4 if (team == 0 and _mentality == "attack") else 6.6
	if attack_x > shoot_threshold:
		var shoot_prob: float = 0.56 if attack_x > 9.5 else 0.34
		if team == 0 and _mentality == "attack":
			shoot_prob += 0.14
		if _rng.randf() < shoot_prob:
			_fire_shot(idx, fast_skip)
			return

	var pass_prob: float = 0.62 if attack_x < 4.0 else 0.48
	if _rng.randf() < pass_prob:
		_pass_to_teammate(idx, fast_skip)


func _pass_to_teammate(from_idx: int, fast_skip: bool) -> void:
	var from_a: Dictionary = _agents[from_idx] as Dictionary
	var team: int = int(from_a["team"])
	var fpos: Vector3 = from_a["pos"] as Vector3
	var fp: Dictionary = from_a["player"] as Dictionary

	var start_i: int = 1 if team == 0 else 12
	var end_i: int = 11 if team == 0 else 22
	var best_idx: int = -1
	var best_score: float = -999.0

	for i in range(start_i, end_i):
		if i == from_idx:
			continue
		var ta: Dictionary = _agents[i] as Dictionary
		var tpos: Vector3 = ta["pos"] as Vector3
		var dist: float = fpos.distance_to(tpos)
		if dist < 2.2 or dist > 18.0:
			continue
		var forward_gain: float = (tpos.x - fpos.x) if team == 0 else (fpos.x - tpos.x)
		var sc: float = forward_gain * 1.4 - absf(dist - 8.5) * 0.35 + _rng.randf_range(-3.0, 4.5)
		if sc > best_score:
			best_score = sc
			best_idx = i

	if best_idx < 0:
		return

	var to_a: Dictionary = _agents[best_idx] as Dictionary
	var target_pos: Vector3 = (to_a["pos"] as Vector3) + (to_a["vel"] as Vector3) * 0.32
	var dir: Vector3 = target_pos - fpos
	dir.y = 0.0
	var dist_len: float = maxf(dir.length(), 0.5)
	dir /= dist_len

	var is_hikari_pass: bool = false
	if team == 0 and not fast_skip and _hikari_cd <= 0.0 and dist_len > 6.5 and _rng.randf() < (0.14 + _my_avg_chem * 0.002):
		is_hikari_pass = true
		var to_name: String = String((to_a["player"] as Dictionary).get("name", "隊友"))
		_trigger_hikari(from_idx, "★ 光プレイ · 黃金連攜直塞！", "%s 撕裂防線妙傳予 %s！" % [String(fp.get("name", "中場")), to_name])

	var pass_spd: float = clampf(dist_len * 1.65, 9.5, 16.5)
	_ball_owner_idx = -1
	_ball_is_shot = false
	_ball_assist_idx = from_idx
	_ball_last_team = team
	_ball_last_toucher_idx = from_idx
	_ball_vel = Vector3(dir.x * pass_spd, 2.2 if dist_len > 11.0 else 0.4, dir.z * pass_spd)
	from_a["cooldown"] = 0.45
	_kick_spark_timer = 0.45 if is_hikari_pass else 0.16
	if not fast_skip:
		(from_a["actor"] as Player3DActor).trigger_kick()
		sfx_requested.emit("kick")


func _fire_shot(shooter_idx: int, fast_skip: bool) -> void:
	var a: Dictionary = _agents[shooter_idx] as Dictionary
	var team: int = int(a["team"])
	var pos: Vector3 = a["pos"] as Vector3
	var p_dict: Dictionary = a["player"] as Dictionary

	var atk: float = _player_stat(p_dict, 0, 56.0)
	var tec: float = _player_stat(p_dict, 3, 56.0)
	var is_hikari: bool = false

	var hikari_chance: float = 0.26 + (_my_avg_chem * 0.0025 if team == 0 else 0.0)
	if team == 0 and not fast_skip and _hikari_cd <= 0.0 and _rng.randf() < hikari_chance:
		is_hikari = true
		var h_titles: Array[String] = [
			"★ 光プレイ · 雷霆凌空勁射！",
			"★ 光プレイ · 黃金弧線世界波！",
			"★ 光プレイ · 必殺抽射轟門！",
		]
		var chosen_t: String = h_titles[_rng.randi_range(0, h_titles.size() - 1)]
		_trigger_hikari(shooter_idx, chosen_t, "%s 爆發超級光芒起腳怒射！！" % String(p_dict.get("name", "王牌前鋒")))

	var target_x: float = GOAL_X + 0.6 if team == 0 else -GOAL_X - 0.6
	var accuracy_spread: float = 1.65 if is_hikari else (2.55 - (tec / 100.0) * 0.85)
	var target_z: float = _rng.randf_range(-accuracy_spread, accuracy_spread)
	var dir: Vector3 = Vector3(target_x - pos.x, 0.0, target_z - pos.z).normalized()

	var shot_spd: float = (21.5 if is_hikari else 17.5) + (atk / 100.0) * 4.5
	var loft: float = _rng.randf_range(2.0, 4.2)

	_ball_owner_idx = -1
	_ball_is_shot = true
	_ball_shot_team = team
	_ball_shot_hikari = is_hikari
	_ball_shot_power = atk * 0.65 + tec * 0.35 + (20.0 if is_hikari else 0.0)
	_ball_last_team = team
	_ball_last_toucher_idx = shooter_idx
	_ball_vel = Vector3(dir.x * shot_spd, loft, dir.z * shot_spd)
	a["cooldown"] = 0.65
	_kick_spark_timer = 0.85 if is_hikari else 0.42

	if not fast_skip:
		(a["actor"] as Player3DActor).trigger_kick()
		sfx_requested.emit("kick")
		var def_gk_idx: int = 11 if team == 0 else 0
		var gk_a: Dictionary = _agents[def_gk_idx] as Dictionary
		var gk_pos: Vector3 = gk_a["pos"] as Vector3
		var dive_d: float = clampf(target_z - gk_pos.z, -1.0, 1.0)
		if absf(dive_d) < 0.25:
			dive_d = 1.0 if target_z >= 0.0 else -1.0
		(gk_a["actor"] as Player3DActor).trigger_dive(dive_d)
		if not is_hikari:
			commentary_posted.emit("實況", "%s 禁區外起腳勁射！！" % String(p_dict.get("name", "前鋒")))


func _try_gk_save(gk_idx: int, fast_skip: bool) -> bool:
	var gk_a: Dictionary = _agents[gk_idx] as Dictionary
	var gk_p: Dictionary = gk_a["player"] as Dictionary
	var gk_def: float = _player_stat(gk_p, 1, 56.0) * 0.7 + _player_stat(gk_p, 5, 55.0) * 0.3
	var save_roll: float = gk_def + _rng.randf_range(-14.0, 18.0)
	var shot_roll: float = _ball_shot_power + _rng.randf_range(-12.0, 14.0)
	if int(gk_a["team"]) == 0 and _mentality == "defend":
		save_roll += 6.0
	if _ball_shot_hikari:
		shot_roll += 14.0

	if save_roll >= shot_roll:
		_ball_is_shot = false
		_ball_owner_idx = gk_idx
		_ball_last_team = int(gk_a["team"])
		_ball_last_toucher_idx = gk_idx
		_ball_assist_idx = -1
		_ball_vel = Vector3.ZERO
		_emit_carrier_if_changed()
		if not fast_skip:
			(gk_a["actor"] as Player3DActor).trigger_dive(1.0 if _ball_pos.z >= 0.0 else -1.0)
			if int(gk_a["team"]) == 0 and _hikari_cd <= 0.0 and _rng.randf() < 0.28:
				_trigger_hikari(gk_idx, "★ 光プレイ · 奇蹟神級撲救！", "%s 飛身單手將必入球托出底線！" % String(gk_p.get("name", "門將")))
			else:
				commentary_posted.emit("實況", "漂亮撲救！門將 %s 飛身將射門穩穩沒收！" % String(gk_p.get("name", "門將")))
		return true
	return false


func _resolve_goal_mouth(conceding_team: int, fast_skip: bool) -> void:
	var gk_idx: int = 0 if conceding_team == 0 else 11
	if _try_gk_save(gk_idx, fast_skip):
		return

	var scoring_team: int = 1 - conceding_team
	var min_int: int = clampi(int(roundf(_minute)), 1, 90)
	var scorer_name: String = "隊員"
	var scorer_id: Variant = null
	var celeb_pos: Vector3 = Vector3(clampf(_ball_pos.x, -GOAL_X, GOAL_X), 0.9, clampf(_ball_pos.z, -3.0, 3.0))
	if _ball_last_toucher_idx >= 0 and _ball_last_toucher_idx < _agents.size():
		var sa: Dictionary = _agents[_ball_last_toucher_idx] as Dictionary
		var sp: Dictionary = sa["player"] as Dictionary
		scorer_name = String(sp.get("name", "隊員"))
		scorer_id = sp.get("id", scorer_name)
		if not fast_skip:
			var sc_pos: Vector3 = sa["pos"] as Vector3
			celeb_pos = Vector3(clampf(sc_pos.x, -GOAL_X + 1.5, GOAL_X - 1.5), 1.05, clampf(sc_pos.z, -7.5, 7.5))
			(sa["actor"] as Player3DActor).trigger_celebrate()

	if scoring_team == 0:
		_my_goals += 1
		_my_scorers_display.append("%s %d'" % [scorer_name, min_int])
		if scorer_id != null:
			_goal_scorers_ids.append(scorer_id)
		if _ball_assist_idx >= 0 and _ball_assist_idx < _agents.size() and _ball_assist_idx != _ball_last_toucher_idx:
			var aa: Dictionary = _agents[_ball_assist_idx] as Dictionary
			if int(aa["team"]) == 0:
				var ap: Dictionary = aa["player"] as Dictionary
				_assisters_ids.append(ap.get("id", String(ap.get("name", ""))))
	else:
		_opp_goals += 1
		_opp_scorers_display.append("%s %d'" % [scorer_name, min_int])

	score_changed.emit(_my_goals, _opp_goals, _my_scorers_display.duplicate(), _opp_scorers_display.duplicate())

	if not fast_skip:
		sfx_requested.emit("goal")
		sfx_requested.emit("crowd_roar")
		_goal_zoom_timer = 1.95
		_goal_focus_pos = celeb_pos
		if _fireworks_east != null and _fireworks_west != null and _fireworks_east.is_inside_tree():
			if scoring_team == 0:
				_fireworks_east.restart()
				_fireworks_east.emitting = true
				_fireworks_west.restart()
				_fireworks_west.emitting = true
			else:
				_fireworks_west.restart()
				_fireworks_west.emitting = true
		var team_label: String = _club_name if scoring_team == 0 else _opp_name
		commentary_posted.emit("進球", "GOAL！！第 %d 分鐘，%s 由 %s 破網得分！！目前 %d - %d！" % [min_int, team_label, scorer_name, _my_goals, _opp_goals])

	_reset_kickoff(conceding_team)
	_phase_pause = 0.25 if fast_skip else 1.55


func _trigger_hikari(agent_idx: int, title: String, subtitle: String) -> void:
	_hikari_cd = _rng.randf_range(7.5, 12.5)
	_hikari_timer = 1.90
	_hikari_orbit_phase = 0.0
	var pos: Vector3 = Vector3.ZERO
	if agent_idx >= 0 and agent_idx < _agents.size():
		var ag: Dictionary = _agents[agent_idx] as Dictionary
		pos = ag["pos"] as Vector3
		(ag["actor"] as Player3DActor).trigger_hikari_aura()
	_hikari_focus_pos = pos

	if _world_env != null:
		_world_env.tonemap_exposure = 0.56
	sfx_requested.emit("heartbeat")
	sfx_requested.emit("hikari")
	hikari_triggered.emit(title, subtitle)
	commentary_posted.emit("光技", "%s — %s" % [title, subtitle])


func _finish_match() -> void:
	if _finished:
		return
	_finished = true
	_running = false
	_ball_sparks.emitting = false
	if _world_env != null:
		_world_env.tonemap_exposure = 1.0

	clock_changed.emit(90, "完場")
	sfx_requested.emit("whistle")
	var verdict: String = "大勝對手！" if _my_goals > _opp_goals else ("握手言和。" if _my_goals == _opp_goals else "惜敗收場。")
	commentary_posted.emit("完場", "全場比賽結束！%s %d - %d %s — %s" % [_club_name, _my_goals, _opp_goals, _opp_name, verdict])

	var summary: Dictionary = {
		"my_goals": _my_goals,
		"opp_goals": _opp_goals,
		"attendance": _attendance,
		"goal_scorers": _goal_scorers_ids.duplicate(),
		"assisters": _assisters_ids.duplicate(),
		"starters_used": _starters_used_list.duplicate(),
	}
	match_finished.emit(summary)


func _sync_match_visuals(dt: float) -> void:
	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		var actor: Player3DActor = a["actor"] as Player3DActor
		var pos: Vector3 = a["pos"] as Vector3
		var vel: Vector3 = a["vel"] as Vector3
		actor.position = Vector3(pos.x, 0.0, pos.z)

		var speed: float = vel.length()
		if speed > 0.35:
			var desired_yaw: float = atan2(vel.x, vel.z)
			actor.rotation.y = lerp_angle(actor.rotation.y, desired_yaw, clampf(dt * 10.0, 0.0, 1.0))
		else:
			var to_ball: Vector3 = _ball_pos - pos
			if to_ball.length() > 0.2:
				var ball_yaw: float = atan2(to_ball.x, to_ball.z)
				actor.rotation.y = lerp_angle(actor.rotation.y, ball_yaw, clampf(dt * 6.0, 0.0, 1.0))

		actor.animate_move(dt, clampf(speed / 6.5, 0.0, 1.35))

		# Original photo-4.jpg black-box overhead nameplates on ball carrier & nearby challengers!
		var d_ball: float = Vector2(pos.x - _ball_pos.x, pos.z - _ball_pos.z).length()
		var show_tag: bool = (i == _ball_owner_idx) or (d_ball < 6.8)
		var p_dict: Dictionary = a["player"] as Dictionary
		var p_name: String = String(p_dict.get("name", ""))
		if p_name.length() > 4:
			p_name = p_name.substr(0, 4)
		actor.set_label_text(p_name, show_tag)

	_ball_node.position = _ball_pos
	var b_speed: float = Vector2(_ball_vel.x, _ball_vel.z).length()
	if b_speed > 0.15:
		_ball_mesh.rotate_z(-_ball_vel.x * dt * 2.2)
		_ball_mesh.rotate_x(_ball_vel.z * dt * 2.2)

	_ball_shadow.position = Vector3(_ball_pos.x, 0.025, _ball_pos.z)
	var sh_scale: float = clampf(1.12 - (_ball_pos.y - 0.26) * 0.15, 0.45, 1.15)
	_ball_shadow.scale = Vector3(sh_scale, 1.0, sh_scale)

	if _kick_spark_timer > 0.0:
		_kick_spark_timer = maxf(0.0, _kick_spark_timer - dt)
		_ball_sparks.emitting = _kick_spark_timer > 0.0
	else:
		_ball_sparks.emitting = false

	if _ball_owner_idx >= 0 and _ball_owner_idx < _agents.size():
		var cpos: Vector3 = (_agents[_ball_owner_idx] as Dictionary)["pos"] as Vector3
		_carrier_ring.position = Vector3(cpos.x, 0.05, cpos.z)
		_carrier_ring.visible = true
	else:
		_carrier_ring.visible = false

	if _hikari_timer > 0.0:
		_hikari_timer = maxf(0.0, _hikari_timer - dt)
		_hikari_orbit_phase += dt * 1.65
		if _world_env != null:
			var target_exp: float = 0.56 if _hikari_timer > 0.45 else 1.0
			_world_env.tonemap_exposure = lerpf(_world_env.tonemap_exposure, target_exp, clampf(dt * 5.0, 0.0, 1.0))
	elif _world_env != null and absf(_world_env.tonemap_exposure - 1.0) > 0.01:
		_world_env.tonemap_exposure = lerpf(_world_env.tonemap_exposure, 1.0, clampf(dt * 4.5, 0.0, 1.0))

	if _goal_zoom_timer > 0.0:
		_goal_zoom_timer = maxf(0.0, _goal_zoom_timer - dt)


# ==============================================================================
# DYNAMIC CINEMATIC 3D CAMERA CONTROLLER (7 SCENIC VIEWPOINTS)
# ==============================================================================
func _compute_camera_target() -> Array:
	var desired_pos: Vector3
	var desired_look: Vector3
	var lerp_spd: float = 3.8

	if _camera_mode == "office":
		lerp_spd = 3.0
		var sw_x: float = sin(_world_time * 0.34) * 0.22
		var sw_y: float = sin(_world_time * 0.48) * 0.06
		desired_pos = OFFICE_CENTER + Vector3(0.45 + sw_x, 2.05 + sw_y, 3.35)
		desired_look = OFFICE_CENTER + Vector3(-0.30, 1.35, -2.0)
	elif _camera_mode == "prematch":
		lerp_spd = 4.2
		var sway_p: float = sin(_world_time * 0.45) * 0.9
		desired_pos = Vector3(sway_p, 2.8, 9.8)
		desired_look = Vector3(0.0, 3.4, -5.0)
	elif _camera_mode == "match":
		lerp_spd = 5.4
		if _hikari_timer > 0.25:
			# Console-grade heroic front close-up swoop around the glowing star player!
			lerp_spd = 7.2
			var ox: float = sin(_hikari_orbit_phase) * 2.2
			var oz: float = cos(_hikari_orbit_phase) * 1.1
			desired_pos = Vector3(
				clampf(_hikari_focus_pos.x + 2.4 + ox, -14.5, 14.5),
				2.35,
				clampf(_hikari_focus_pos.z + 4.4 + oz, 1.5, 14.0)
			)
			desired_look = Vector3(_hikari_focus_pos.x, 1.15, _hikari_focus_pos.z)
		elif _goal_zoom_timer > 0.0:
			# Low dramatic goal celebration sweep framing scorer + packed stands + fireworks!
			lerp_spd = 5.6
			var sweep_x: float = sin((1.95 - _goal_zoom_timer) * 1.8) * 2.4
			desired_pos = Vector3(
				clampf(_goal_focus_pos.x * 0.78 + sweep_x, -13.5, 13.5),
				3.4,
				clampf(_goal_focus_pos.z + 6.4, 2.5, 15.0)
			)
			desired_look = Vector3(_goal_focus_pos.x, 1.25, _goal_focus_pos.z)
		else:
			# Original low-angle Sakatsuku 2002 live TV follow camera (photo-1.png & photo-4.jpg)!
			var pan_x: float = clampf(_ball_pos.x * 0.82, -13.0, 13.0)
			var atk_zoom: float = clampf(absf(_ball_pos.x) * 0.09, 0.0, 1.4)
			var pan_z: float = 14.4 - atk_zoom + clampf(_ball_pos.z * 0.28, -2.0, 2.2)
			var cam_y: float = 7.4 - atk_zoom * 0.65
			desired_pos = Vector3(pan_x, cam_y, pan_z)
			desired_look = Vector3(
				clampf(_ball_pos.x * 0.90, -14.5, 14.5),
				0.85,
				clampf(_ball_pos.z * 0.52, -5.8, 5.8)
			)
	elif _camera_mode == "formation":
		# Original photo-2.png symmetric 45-degree tactical pitch behind our goal looking toward attack!
		lerp_spd = 4.6
		desired_pos = Vector3(-22.8, 15.8, 1.6)
		desired_look = Vector3(1.2, 0.4, 0.0)
	elif _camera_mode == "training":
		lerp_spd = 4.0
		var sway_x: float = sin(_world_time * 0.30) * 2.4
		desired_pos = Vector3(PRACTICE_CENTER.x + sway_x, 9.6, PRACTICE_CENTER.z + 15.8)
		desired_look = Vector3(PRACTICE_CENTER.x + 0.5, 0.9, PRACTICE_CENTER.z - 0.5)
	elif _camera_mode == "stadium":
		lerp_spd = 3.8
		var orb_x: float = sin(_world_time * 0.24) * 5.8
		var orb_z: float = cos(_world_time * 0.24) * 3.0
		desired_pos = Vector3(-22.0 + orb_x, 18.0, 36.5 + orb_z)
		desired_look = Vector3(-7.0, 3.2, 10.0)
	else:
		# "hub": Gentle scenic breathing orbit overlooking the entire 3D club complex
		lerp_spd = 3.2
		var bx: float = sin(_world_time * 0.22) * 5.5
		var by: float = sin(_world_time * 0.36) * 1.2
		var bz: float = cos(_world_time * 0.22) * 2.8
		desired_pos = Vector3(-5.5 + bx, 22.0 + by, 48.0 + bz)
		desired_look = Vector3(-4.0, 2.0, 14.0)

	return [desired_pos, desired_look, lerp_spd]


func _update_camera(dt: float) -> void:
	if _cam == null:
		return
	var target_data: Array = _compute_camera_target()
	var desired_pos: Vector3 = target_data[0] as Vector3
	var desired_look: Vector3 = target_data[1] as Vector3
	var lerp_spd: float = float(target_data[2])

	var t_pos: float = clampf(dt * lerp_spd, 0.0, 1.0)
	var t_look: float = clampf(dt * (lerp_spd + 1.8), 0.0, 1.0)
	_cam.position = _cam.position.lerp(desired_pos, t_pos)
	_cam_look_target = _cam_look_target.lerp(desired_look, t_look)
	_safe_camera_look_at()
