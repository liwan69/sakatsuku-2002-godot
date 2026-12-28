class_name Match3DView
extends Node3D

## SEGA 創造球會特大號 2002 — Real 3D J-League Stadium Live Match Engine
## Runs inside a SubViewport at 60fps on iPhone Xogot (1 DirectionalLight3D, no shadows).

signal score_changed(home_score: int, away_score: int, home_scorers: Array, away_scorers: Array)
signal clock_changed(minute: int, half_label: String)
signal commentary_posted(tag: String, text: String)
signal hikari_triggered(title: String, subtitle: String)
signal sfx_requested(sfx_name: String)
signal match_finished(summary: Dictionary)

const PITCH_W: float = 34.0
const PITCH_D: float = 22.0
const GOAL_X: float = 15.6
const GOAL_HALF_W: float = 2.15
const GOAL_H: float = 2.15
const GOAL_DEPTH: float = 1.45
const PLAY_Z_LIMIT: float = 9.6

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

# 3D Scene References
var _cam: Camera3D
var _cam_look_target: Vector3 = Vector3.ZERO
var _stadium_root: Node3D
var _players_root: Node3D
var _ball_node: Node3D
var _ball_mesh: MeshInstance3D
var _ball_shadow: MeshInstance3D
var _ball_sparks: CPUParticles3D
var _carrier_ring: MeshInstance3D
var _hikari_ring: MeshInstance3D
var _hikari_ring_mat: StandardMaterial3D
var _hikari_particles: CPUParticles3D

# Shared lightweight materials for 22 players
var _mat_home_kit: StandardMaterial3D
var _mat_home_gk: StandardMaterial3D
var _mat_home_shorts: StandardMaterial3D
var _mat_away_kit: StandardMaterial3D
var _mat_away_gk: StandardMaterial3D
var _mat_away_shorts: StandardMaterial3D
var _mat_skin: StandardMaterial3D
var _mat_hair: StandardMaterial3D
var _mat_socks_home: StandardMaterial3D
var _mat_socks_away: StandardMaterial3D
var _mat_shadow: StandardMaterial3D

# Match Runtime State
var _running: bool = false
var _finished: bool = false
var _speed: int = 2
var _mentality: String = "balanced"
var _minute: float = 0.0
var _last_emitted_min: int = -1
var _halftime_done: bool = false
var _phase_pause: float = 0.0
var _decision_cd: float = 0.0
var _commentary_cd: float = 0.0
var _hikari_cd: float = 6.0

# Hikari 3D Effect & Camera Focus State
var _hikari_timer: float = 0.0
var _hikari_focus_pos: Vector3 = Vector3.ZERO
var _goal_zoom_timer: float = 0.0
var _goal_focus_pos: Vector3 = Vector3.ZERO
var _kick_spark_timer: float = 0.0

# Match Info & Rosters
var _state_ref: GameState = null
var _fix_ref: Dictionary = {}
var _club_name: String = "我的球會"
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

# 22 3D Player Agents
var _agents: Array = []

# Ball Physics State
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


func _ensure_world_built() -> void:
	if _world_built:
		return
	_world_built = true

	_build_environment_and_sun()
	_build_stadium()
	_build_ball_and_fx()
	_build_camera()
	_init_shared_player_materials()
	_build_22_player_rigs()


func _build_environment_and_sun() -> void:
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky: Sky = Sky.new()
	var sky_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.14, 0.48, 0.88, 1.0)
	sky_mat.sky_horizon_color = Color(0.68, 0.86, 0.98, 1.0)
	sky_mat.ground_bottom_color = Color(0.12, 0.22, 0.14, 1.0)
	sky_mat.ground_horizon_color = Color(0.56, 0.72, 0.82, 1.0)
	sky_mat.sun_angle_max = 18.0
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.84, 0.90, 0.98, 1.0)
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC

	var we: WorldEnvironment = WorldEnvironment.new()
	we.name = "WorldEnv"
	we.environment = env
	add_child(we)

	# Single warm afternoon DirectionalLight3D, NO shadows for locked 60fps on iPhone Xogot
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.name = "SunLight"
	sun.light_color = Color(1.0, 0.97, 0.90, 1.0)
	sun.light_energy = 1.18
	sun.shadow_enabled = false
	sun.rotation_degrees = Vector3(-48.0, 32.0, 0.0)
	add_child(sun)


func _make_std_mat(col: Color, rough: float = 0.75, unshaded: bool = false) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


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


func _build_stadium() -> void:
	_stadium_root = Node3D.new()
	_stadium_root.name = "Stadium"
	add_child(_stadium_root)

	# Outer stadium athletics track / surround apron
	var track_mesh: PlaneMesh = PlaneMesh.new()
	track_mesh.size = Vector2(68.0, 48.0)
	var track_mi: MeshInstance3D = MeshInstance3D.new()
	track_mi.mesh = track_mesh
	track_mi.position = Vector3(0.0, -0.06, 0.0)
	track_mi.material_override = _make_std_mat(Color(0.58, 0.24, 0.18, 1.0), 0.92)
	_stadium_root.add_child(track_mi)

	# Grass apron surrounding pitch
	var apron_mesh: PlaneMesh = PlaneMesh.new()
	apron_mesh.size = Vector2(40.0, 27.0)
	var apron_mi: MeshInstance3D = MeshInstance3D.new()
	apron_mi.mesh = apron_mesh
	apron_mi.position = Vector3(0.0, -0.03, 0.0)
	apron_mi.material_override = _make_std_mat(Color(0.09, 0.36, 0.15, 1.0), 0.90)
	_stadium_root.add_child(apron_mi)

	# Main 3D Pitch (34 x 22) textured with res://assets/textures/pitch_grass.png
	var pitch_mesh: PlaneMesh = PlaneMesh.new()
	pitch_mesh.size = Vector2(PITCH_W, PITCH_D)
	var pitch_mat: StandardMaterial3D = StandardMaterial3D.new()
	pitch_mat.roughness = 0.88
	var tex_path: String = "res://assets/textures/pitch_grass.png"
	if ResourceLoader.exists(tex_path):
		var tex_res: Resource = ResourceLoader.load(tex_path)
		if tex_res is Texture2D:
			pitch_mat.albedo_texture = tex_res as Texture2D
		else:
			pitch_mat.albedo_color = Color(0.14, 0.52, 0.22, 1.0)
	else:
		pitch_mat.albedo_color = Color(0.14, 0.52, 0.22, 1.0)

	var pitch_mi: MeshInstance3D = MeshInstance3D.new()
	pitch_mi.name = "Pitch"
	pitch_mi.mesh = pitch_mesh
	pitch_mi.material_override = pitch_mat
	_stadium_root.add_child(pitch_mi)

	# 3D White Goal Frames & Translucent Nets at X = -15.6 and X = +15.6
	_build_goal(-GOAL_X, -1.0)
	_build_goal(GOAL_X, 1.0)

	# Stadium Ad Boards around North, West, and East perimeter
	_build_ad_boards()

	# Multi-tier Stadium Stands + Colorful Crowd Bands + Blue/White Roof Canopies
	_build_stands_and_canopies()

	# 4 Tall Floodlight Towers with Unshaded Glowing Lamp Heads
	_build_floodlight_towers()


func _build_goal(goal_x: float, outward_sign: float) -> void:
	var g_root: Node3D = Node3D.new()
	g_root.position = Vector3(goal_x, 0.0, 0.0)
	_stadium_root.add_child(g_root)

	var post_mat: StandardMaterial3D = _make_std_mat(Color(0.97, 0.98, 1.0, 1.0), 0.35)
	var net_mat: StandardMaterial3D = StandardMaterial3D.new()
	net_mat.albedo_color = Color(0.94, 0.97, 1.0, 0.34)
	net_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	net_mat.roughness = 0.85

	var post_r: float = 0.08
	var back_x: float = outward_sign * GOAL_DEPTH

	# Two vertical front posts
	for z_sign in [-1.0, 1.0]:
		var post: MeshInstance3D = MeshInstance3D.new()
		var cm: CylinderMesh = CylinderMesh.new()
		cm.top_radius = post_r
		cm.bottom_radius = post_r
		cm.height = GOAL_H
		cm.radial_segments = 8
		post.mesh = cm
		post.material_override = post_mat
		post.position = Vector3(0.0, GOAL_H * 0.5, z_sign * GOAL_HALF_W)
		g_root.add_child(post)

		# Back support post
		var bpost: MeshInstance3D = MeshInstance3D.new()
		var bcm: CylinderMesh = CylinderMesh.new()
		bcm.top_radius = 0.055
		bcm.bottom_radius = 0.055
		bcm.height = GOAL_H * 0.92
		bcm.radial_segments = 6
		bpost.mesh = bcm
		bpost.material_override = post_mat
		bpost.position = Vector3(back_x, GOAL_H * 0.46, z_sign * GOAL_HALF_W)
		g_root.add_child(bpost)

		# Top side bar
		_add_box(g_root, Vector3(GOAL_DEPTH, 0.09, 0.09), Vector3(back_x * 0.5, GOAL_H - 0.06, z_sign * GOAL_HALF_W), post_mat)
		# Bottom side bar
		_add_box(g_root, Vector3(GOAL_DEPTH, 0.07, 0.07), Vector3(back_x * 0.5, 0.04, z_sign * GOAL_HALF_W), post_mat)

	# Crossbar (along Z)
	var cross: MeshInstance3D = MeshInstance3D.new()
	var xcm: CylinderMesh = CylinderMesh.new()
	xcm.top_radius = post_r
	xcm.bottom_radius = post_r
	xcm.height = GOAL_HALF_W * 2.0 + post_r * 2.0
	xcm.radial_segments = 8
	cross.mesh = xcm
	cross.material_override = post_mat
	cross.position = Vector3(0.0, GOAL_H, 0.0)
	cross.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	g_root.add_child(cross)

	# Back crossbar & bottom bar
	_add_box(g_root, Vector3(0.08, 0.08, GOAL_HALF_W * 2.0), Vector3(back_x, GOAL_H * 0.92, 0.0), post_mat)
	_add_box(g_root, Vector3(0.08, 0.08, GOAL_HALF_W * 2.0), Vector3(back_x, 0.04, 0.0), post_mat)

	# Translucent net panels (back, top, left side, right side)
	_add_box(g_root, Vector3(0.03, GOAL_H * 0.92, GOAL_HALF_W * 2.0), Vector3(back_x, GOAL_H * 0.46, 0.0), net_mat)
	_add_box(g_root, Vector3(GOAL_DEPTH, 0.03, GOAL_HALF_W * 2.0), Vector3(back_x * 0.5, GOAL_H * 0.95, 0.0), net_mat)
	_add_box(g_root, Vector3(GOAL_DEPTH, GOAL_H * 0.92, 0.03), Vector3(back_x * 0.5, GOAL_H * 0.46, -GOAL_HALF_W), net_mat)
	_add_box(g_root, Vector3(GOAL_DEPTH, GOAL_H * 0.92, 0.03), Vector3(back_x * 0.5, GOAL_H * 0.46, GOAL_HALF_W), net_mat)


func _build_ad_boards() -> void:
	var ad_colors: Array[Color] = [
		Color(0.06, 0.36, 0.86, 1.0),
		Color(0.95, 0.78, 0.12, 1.0),
		Color(0.86, 0.16, 0.20, 1.0),
		Color(0.96, 0.97, 0.99, 1.0),
		Color(0.10, 0.66, 0.34, 1.0),
		Color(0.08, 0.22, 0.52, 1.0),
	]
	var ad_mats: Array[StandardMaterial3D] = []
	for c in ad_colors:
		ad_mats.append(_make_std_mat(c, 0.45))

	# North touchline ad boards (8 panels)
	var n_count: int = 8
	var seg_w: float = 34.4 / float(n_count)
	for i in range(n_count):
		var x_pos: float = -17.2 + seg_w * (float(i) + 0.5)
		_add_box(_stadium_root, Vector3(seg_w - 0.12, 0.85, 0.18), Vector3(x_pos, 0.42, -11.9), ad_mats[i % ad_mats.size()])

	# West & East behind-goal ad boards (5 panels each)
	var e_count: int = 5
	var seg_d: float = 22.0 / float(e_count)
	for i in range(e_count):
		var z_pos: float = -11.0 + seg_d * (float(i) + 0.5)
		_add_box(_stadium_root, Vector3(0.18, 0.85, seg_d - 0.12), Vector3(-18.2, 0.42, z_pos), ad_mats[(i + 1) % ad_mats.size()])
		_add_box(_stadium_root, Vector3(0.18, 0.85, seg_d - 0.12), Vector3(18.2, 0.42, z_pos), ad_mats[(i + 2) % ad_mats.size()])


func _build_stands_and_canopies() -> void:
	var concrete_mat: StandardMaterial3D = _make_std_mat(Color(0.76, 0.80, 0.84, 1.0), 0.88)
	var wall_mat: StandardMaterial3D = _make_std_mat(Color(0.12, 0.28, 0.56, 1.0), 0.72)
	var roof_blue: StandardMaterial3D = _make_std_mat(Color(0.10, 0.42, 0.82, 1.0), 0.50)
	var roof_white: StandardMaterial3D = _make_std_mat(Color(0.94, 0.96, 0.99, 1.0), 0.48)
	var pillar_mat: StandardMaterial3D = _make_std_mat(Color(0.84, 0.87, 0.91, 1.0), 0.55)

	var crowd_mats: Array[StandardMaterial3D] = [
		_make_std_mat(Color(0.16, 0.50, 0.90, 1.0), 0.85),
		_make_std_mat(Color(0.92, 0.24, 0.26, 1.0), 0.85),
		_make_std_mat(Color(0.96, 0.82, 0.18, 1.0), 0.85),
		_make_std_mat(Color(0.94, 0.95, 0.97, 1.0), 0.85),
		_make_std_mat(Color(0.18, 0.74, 0.40, 1.0), 0.85),
	]

	# --- NORTH MAIN STAND (5 stepped tiers + crowd bands + blue/white roof canopy) ---
	_add_box(_stadium_root, Vector3(42.0, 1.1, 0.6), Vector3(0.0, 0.55, -13.2), wall_mat)
	for t in range(5):
		var ty: float = 1.2 + float(t) * 1.05
		var tz: float = -14.2 - float(t) * 1.45
		_add_box(_stadium_root, Vector3(42.0, 0.95, 1.5), Vector3(0.0, ty - 0.35, tz), concrete_mat)
		# Colorful crowd bands across the tier
		for b in range(6):
			var bx: float = -17.5 + float(b) * 7.0
			_add_box(_stadium_root, Vector3(6.8, 0.55, 0.95), Vector3(bx, ty + 0.32, tz), crowd_mats[(t + b) % crowd_mats.size()])

	# North back wall & cantilevered blue/white J-League roof canopy
	_add_box(_stadium_root, Vector3(42.4, 9.2, 0.7), Vector3(0.0, 4.6, -21.2), wall_mat)
	_add_box(_stadium_root, Vector3(43.2, 0.45, 7.6), Vector3(0.0, 9.3, -17.6), roof_white, Vector3(8.0, 0.0, 0.0))
	_add_box(_stadium_root, Vector3(43.4, 0.48, 1.4), Vector3(0.0, 8.82, -13.9), roof_blue, Vector3(8.0, 0.0, 0.0))
	for px_val in [-19.5, -6.5, 6.5, 19.5]:
		_add_box(_stadium_root, Vector3(0.45, 9.2, 0.45), Vector3(px_val, 4.6, -20.6), pillar_mat)

	# --- WEST & EAST GOAL STANDS (4 stepped tiers + colorful crowd bands + roof canopies) ---
	for side_sign in [-1.0, 1.0]:
		var wall_x: float = side_sign * 19.6
		_add_box(_stadium_root, Vector3(0.6, 1.1, 25.0), Vector3(wall_x, 0.55, 0.0), wall_mat)
		for t in range(4):
			var ty: float = 1.15 + float(t) * 1.02
			var tx: float = side_sign * (20.6 + float(t) * 1.38)
			_add_box(_stadium_root, Vector3(1.42, 0.92, 25.0), Vector3(tx, ty - 0.35, 0.0), concrete_mat)
			for b in range(4):
				var bz: float = -9.0 + float(b) * 6.0
				_add_box(_stadium_root, Vector3(0.92, 0.52, 5.8), Vector3(tx, ty + 0.30, bz), crowd_mats[(t + b + (2 if side_sign > 0.0 else 0)) % crowd_mats.size()])
		# Back wall & roof canopy
		_add_box(_stadium_root, Vector3(0.7, 7.8, 25.6), Vector3(side_sign * 25.8, 3.9, 0.0), wall_mat)
		_add_box(_stadium_root, Vector3(6.4, 0.42, 26.2), Vector3(side_sign * 22.8, 8.0, 0.0), roof_white, Vector3(0.0, 0.0, -side_sign * 8.0))
		_add_box(_stadium_root, Vector3(1.2, 0.45, 26.4), Vector3(side_sign * 19.8, 7.62, 0.0), roof_blue, Vector3(0.0, 0.0, -side_sign * 8.0))

	# Low South sideline barrier (never blocks TV broadcast camera at Z = +16.5!)
	_add_box(_stadium_root, Vector3(40.0, 0.65, 0.4), Vector3(0.0, 0.32, 12.2), wall_mat)


func _build_floodlight_towers() -> void:
	var steel_mat: StandardMaterial3D = _make_std_mat(Color(0.68, 0.74, 0.80, 1.0), 0.55)
	var frame_mat: StandardMaterial3D = _make_std_mat(Color(0.16, 0.22, 0.32, 1.0), 0.50)
	var lamp_mat: StandardMaterial3D = _make_std_mat(Color(1.0, 0.97, 0.84, 1.0), 0.1, true)

	var corners: Array[Vector3] = [
		Vector3(-22.8, 0.0, -16.8),
		Vector3(22.8, 0.0, -16.8),
		Vector3(-23.2, 0.0, 14.2),
		Vector3(23.2, 0.0, 14.2),
	]
	for corner in corners:
		var tower: Node3D = Node3D.new()
		tower.position = corner
		_stadium_root.add_child(tower)

		# Tall steel mast
		var pole: MeshInstance3D = MeshInstance3D.new()
		var pcm: CylinderMesh = CylinderMesh.new()
		pcm.top_radius = 0.24
		pcm.bottom_radius = 0.42
		pcm.height = 16.5
		pcm.radial_segments = 8
		pole.mesh = pcm
		pole.material_override = steel_mat
		pole.position = Vector3(0.0, 8.25, 0.0)
		tower.add_child(pole)

		# Lamp head angled toward pitch center
		var head: Node3D = Node3D.new()
		head.position = Vector3(0.0, 16.4, 0.0)
		tower.add_child(head)
		var to_center: Vector3 = Vector3(-corner.x, -12.0, -corner.z).normalized()
		var yaw: float = atan2(to_center.x, to_center.z)
		head.rotation = Vector3(0.45, yaw, 0.0)

		_add_box(head, Vector3(3.4, 2.0, 0.32), Vector3.ZERO, frame_mat)
		# 6 glowing unshaded lamp modules
		for r in range(2):
			for c in range(3):
				var lx: float = -1.0 + float(c) * 1.0
				var ly: float = -0.42 + float(r) * 0.84
				_add_box(head, Vector3(0.76, 0.56, 0.14), Vector3(lx, ly, 0.20), lamp_mat)


func _build_ball_and_fx() -> void:
	_ball_node = Node3D.new()
	_ball_node.name = "SoccerBall"
	_ball_node.position = Vector3(0.0, 0.26, 0.0)
	add_child(_ball_node)

	# Crisp white soccer ball with classic dark panels
	_ball_mesh = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.26
	sm.height = 0.52
	sm.radial_segments = 14
	sm.rings = 8
	_ball_mesh.mesh = sm
	_ball_mesh.material_override = _make_std_mat(Color(0.98, 0.99, 1.0, 1.0), 0.35)
	_ball_node.add_child(_ball_mesh)

	# 4 dark panel dots on ball so spinning is clearly visible!
	var panel_mat: StandardMaterial3D = _make_std_mat(Color(0.10, 0.12, 0.18, 1.0), 0.4)
	var panel_dirs: Array[Vector3] = [
		Vector3(0.0, 0.22, 0.0),
		Vector3(0.0, -0.22, 0.0),
		Vector3(0.22, 0.0, 0.0),
		Vector3(-0.22, 0.0, 0.0),
		Vector3(0.0, 0.0, 0.22),
		Vector3(0.0, 0.0, -0.22),
	]
	var pm: BoxMesh = BoxMesh.new()
	pm.size = Vector3(0.13, 0.13, 0.13)
	for pd in panel_dirs:
		var pmi: MeshInstance3D = MeshInstance3D.new()
		pmi.mesh = pm
		pmi.material_override = panel_mat
		pmi.position = pd
		_ball_mesh.add_child(pmi)

	# Lightweight ball shadow disc on turf
	_ball_shadow = MeshInstance3D.new()
	var bsm: CylinderMesh = CylinderMesh.new()
	bsm.top_radius = 0.30
	bsm.bottom_radius = 0.30
	bsm.height = 0.02
	bsm.radial_segments = 12
	_ball_shadow.mesh = bsm
	var sh_mat: StandardMaterial3D = StandardMaterial3D.new()
	sh_mat.albedo_color = Color(0.0, 0.0, 0.0, 0.42)
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ball_shadow.material_override = sh_mat
	_ball_shadow.position = Vector3(0.0, 0.02, 0.0)
	add_child(_ball_shadow)

	# Glowing kick trail sparks attached to ball
	_ball_sparks = CPUParticles3D.new()
	_ball_sparks.name = "BallKickSparks"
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
	spark_mesh.material = _make_std_mat(Color(1.0, 0.90, 0.28, 1.0), 0.1, true)
	_ball_sparks.mesh = spark_mesh
	_ball_node.add_child(_ball_sparks)

	# Subtle turf ring under active ball carrier
	_carrier_ring = MeshInstance3D.new()
	var crm: TorusMesh = TorusMesh.new()
	crm.inner_radius = 0.44
	crm.outer_radius = 0.56
	crm.rings = 16
	crm.ring_segments = 8
	_carrier_ring.mesh = crm
	var cr_mat: StandardMaterial3D = StandardMaterial3D.new()
	cr_mat.albedo_color = Color(1.0, 0.92, 0.24, 0.88)
	cr_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cr_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_carrier_ring.material_override = cr_mat
	_carrier_ring.position = Vector3(0.0, 0.05, 0.0)
	_carrier_ring.visible = false
	add_child(_carrier_ring)

	# ICONIC ★ 光プレイ (FLASH SUPER-PLAY) Golden Ring + Golden CPUParticles3D Burst
	_hikari_ring = MeshInstance3D.new()
	var hrm: TorusMesh = TorusMesh.new()
	hrm.inner_radius = 0.65
	hrm.outer_radius = 0.95
	hrm.rings = 20
	hrm.ring_segments = 8
	_hikari_ring.mesh = hrm
	_hikari_ring_mat = StandardMaterial3D.new()
	_hikari_ring_mat.albedo_color = Color(1.0, 0.88, 0.18, 0.95)
	_hikari_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_hikari_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hikari_ring.material_override = _hikari_ring_mat
	_hikari_ring.visible = false
	add_child(_hikari_ring)

	_hikari_particles = CPUParticles3D.new()
	_hikari_particles.name = "HikariGoldenBurst"
	_hikari_particles.emitting = false
	_hikari_particles.one_shot = true
	_hikari_particles.explosiveness = 0.88
	_hikari_particles.amount = 28
	_hikari_particles.lifetime = 0.85
	_hikari_particles.direction = Vector3(0.0, 1.0, 0.0)
	_hikari_particles.spread = 78.0
	_hikari_particles.initial_velocity_min = 3.2
	_hikari_particles.initial_velocity_max = 6.8
	_hikari_particles.gravity = Vector3(0.0, -5.5, 0.0)
	var gold_mesh: BoxMesh = BoxMesh.new()
	gold_mesh.size = Vector3(0.22, 0.22, 0.22)
	gold_mesh.material = _make_std_mat(Color(1.0, 0.92, 0.30, 1.0), 0.1, true)
	_hikari_particles.mesh = gold_mesh
	add_child(_hikari_particles)


func _build_camera() -> void:
	_cam = Camera3D.new()
	_cam.name = "BroadcastCamera"
	_cam.fov = 42.0
	_cam.near = 0.5
	_cam.far = 140.0
	_cam.position = Vector3(0.0, 12.5, 16.5)
	add_child(_cam)
	_cam.current = true
	_cam_look_target = Vector3(0.0, 0.5, 0.0)
	_cam.look_at(_cam_look_target, Vector3.UP)


func _init_shared_player_materials() -> void:
	_mat_home_kit = _make_std_mat(Color(0.10, 0.38, 0.86, 1.0), 0.65)
	_mat_home_gk = _make_std_mat(Color(0.95, 0.78, 0.12, 1.0), 0.55)
	_mat_home_shorts = _make_std_mat(Color(0.96, 0.97, 0.99, 1.0), 0.72)

	_mat_away_kit = _make_std_mat(Color(0.84, 0.16, 0.20, 1.0), 0.65)
	_mat_away_gk = _make_std_mat(Color(0.22, 0.88, 0.36, 1.0), 0.55)
	_mat_away_shorts = _make_std_mat(Color(0.12, 0.16, 0.26, 1.0), 0.72)

	_mat_skin = _make_std_mat(Color(0.94, 0.76, 0.62, 1.0), 0.70)
	_mat_hair = _make_std_mat(Color(0.11, 0.10, 0.12, 1.0), 0.80)
	_mat_socks_home = _make_std_mat(Color(0.95, 0.96, 1.0, 1.0), 0.75)
	_mat_socks_away = _make_std_mat(Color(0.14, 0.16, 0.22, 1.0), 0.75)

	_mat_shadow = StandardMaterial3D.new()
	_mat_shadow.albedo_color = Color(0.0, 0.0, 0.0, 0.36)
	_mat_shadow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_shadow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED


func _build_22_player_rigs() -> void:
	_players_root = Node3D.new()
	_players_root.name = "Players"
	add_child(_players_root)

	# Shared lightweight primitive meshes across all 22 miniature footballers
	var shadow_mesh: CylinderMesh = CylinderMesh.new()
	shadow_mesh.top_radius = 0.40
	shadow_mesh.bottom_radius = 0.40
	shadow_mesh.height = 0.02
	shadow_mesh.radial_segments = 10

	var torso_mesh: BoxMesh = BoxMesh.new()
	torso_mesh.size = Vector3(0.46, 0.54, 0.28)

	var shorts_mesh: BoxMesh = BoxMesh.new()
	shorts_mesh.size = Vector3(0.44, 0.26, 0.27)

	var leg_mesh: BoxMesh = BoxMesh.new()
	leg_mesh.size = Vector3(0.16, 0.42, 0.16)

	var arm_mesh: BoxMesh = BoxMesh.new()
	arm_mesh.size = Vector3(0.13, 0.42, 0.13)

	var head_mesh: SphereMesh = SphereMesh.new()
	head_mesh.radius = 0.20
	head_mesh.height = 0.40
	head_mesh.radial_segments = 10
	head_mesh.rings = 6

	var hair_mesh: SphereMesh = SphereMesh.new()
	hair_mesh.radius = 0.205
	hair_mesh.height = 0.24
	hair_mesh.radial_segments = 10
	hair_mesh.rings = 4

	_agents.clear()
	for team in range(2):
		for slot in range(11):
			var root: Node3D = Node3D.new()
			root.name = "P_%d_%d" % [team, slot]
			_players_root.add_child(root)

			var sh: MeshInstance3D = MeshInstance3D.new()
			sh.mesh = shadow_mesh
			sh.material_override = _mat_shadow
			sh.position = Vector3(0.0, 0.02, 0.0)
			root.add_child(sh)

			var pivot: Node3D = Node3D.new()
			pivot.name = "BodyPivot"
			root.add_child(pivot)

			var is_gk: bool = (slot == 0)
			var kit_mat: StandardMaterial3D
			var short_mat: StandardMaterial3D
			var sock_mat: StandardMaterial3D
			if team == 0:
				kit_mat = _mat_home_gk if is_gk else _mat_home_kit
				short_mat = _mat_home_shorts
				sock_mat = _mat_socks_home
			else:
				kit_mat = _mat_away_gk if is_gk else _mat_away_kit
				short_mat = _mat_away_shorts
				sock_mat = _mat_socks_away

			# Left & right articulated legs
			var leg_l: Node3D = Node3D.new()
			leg_l.position = Vector3(-0.12, 0.46, 0.0)
			pivot.add_child(leg_l)
			var leg_l_m: MeshInstance3D = MeshInstance3D.new()
			leg_l_m.mesh = leg_mesh
			leg_l_m.material_override = sock_mat
			leg_l_m.position = Vector3(0.0, -0.21, 0.0)
			leg_l.add_child(leg_l_m)

			var leg_r: Node3D = Node3D.new()
			leg_r.position = Vector3(0.12, 0.46, 0.0)
			pivot.add_child(leg_r)
			var leg_r_m: MeshInstance3D = MeshInstance3D.new()
			leg_r_m.mesh = leg_mesh
			leg_r_m.material_override = sock_mat
			leg_r_m.position = Vector3(0.0, -0.21, 0.0)
			leg_r.add_child(leg_r_m)

			# Shorts
			var shorts_m: MeshInstance3D = MeshInstance3D.new()
			shorts_m.mesh = shorts_mesh
			shorts_m.material_override = short_mat
			shorts_m.position = Vector3(0.0, 0.56, 0.0)
			pivot.add_child(shorts_m)

			# Jersey Torso
			var torso_m: MeshInstance3D = MeshInstance3D.new()
			torso_m.mesh = torso_mesh
			torso_m.material_override = kit_mat
			torso_m.position = Vector3(0.0, 0.94, 0.0)
			pivot.add_child(torso_m)

			# Left & right arms
			var arm_l: Node3D = Node3D.new()
			arm_l.position = Vector3(-0.30, 1.12, 0.0)
			pivot.add_child(arm_l)
			var arm_l_m: MeshInstance3D = MeshInstance3D.new()
			arm_l_m.mesh = arm_mesh
			arm_l_m.material_override = kit_mat
			arm_l_m.position = Vector3(0.0, -0.18, 0.0)
			arm_l.add_child(arm_l_m)

			var arm_r: Node3D = Node3D.new()
			arm_r.position = Vector3(0.30, 1.12, 0.0)
			pivot.add_child(arm_r)
			var arm_r_m: MeshInstance3D = MeshInstance3D.new()
			arm_r_m.mesh = arm_mesh
			arm_r_m.material_override = kit_mat
			arm_r_m.position = Vector3(0.0, -0.18, 0.0)
			arm_r.add_child(arm_r_m)

			# Head + Hair cap
			var head_m: MeshInstance3D = MeshInstance3D.new()
			head_m.mesh = head_mesh
			head_m.material_override = _mat_skin
			head_m.position = Vector3(0.0, 1.40, 0.0)
			pivot.add_child(head_m)

			var hair_m: MeshInstance3D = MeshInstance3D.new()
			hair_m.mesh = hair_mesh
			hair_m.material_override = _mat_hair
			hair_m.position = Vector3(0.0, 1.48, -0.02)
			pivot.add_child(hair_m)

			_agents.append({
				"team": team,
				"slot": slot,
				"role": "GK" if is_gk else "MF",
				"player": {},
				"root": root,
				"pivot": pivot,
				"leg_l": leg_l,
				"leg_r": leg_r,
				"arm_l": arm_l,
				"arm_r": arm_r,
				"base_pos": Vector3.ZERO,
				"pos": Vector3.ZERO,
				"vel": Vector3.ZERO,
				"stamina": 100.0,
				"run_phase": _rng.randf_range(0.0, TAU),
				"cooldown": 0.0,
				"dive_timer": 0.0,
				"dive_dir": 0.0,
				"celebrate_timer": 0.0,
			})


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
	var stats_var: Variant = p.get("stats", null)
	if stats_var is Array:
		var arr: Array = stats_var as Array
		if not arr.is_empty():
			var total: float = 0.0
			for s in arr:
				total += float(s)
			return clampf(total / float(arr.size()), 10.0, 99.0)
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


func start_match(state: GameState, fix: Dictionary) -> void:
	_ensure_world_built()

	_state_ref = state
	_fix_ref = fix
	_club_name = String(state.club_name) if not String(state.club_name).is_empty() else "我的球會"
	_opp_name = String(fix.get("opp_name", "對手球會"))
	_opp_power = float(fix.get("opp_power", fix.get("opp_str", fix.get("strength", 56.0))))
	_mentality = String(state.mentality) if not String(state.mentality).is_empty() else "balanced"

	# Update home & away jersey colors
	var home_col: Color = _parse_color(state.get("kit_color"), Color(0.10, 0.38, 0.86, 1.0))
	_mat_home_kit.albedo_color = home_col

	var away_fallback: Color = Color(0.84, 0.16, 0.20, 1.0)
	if home_col.r > 0.65 and home_col.b < 0.35:
		away_fallback = Color(0.12, 0.36, 0.82, 1.0)
	var away_col: Color = _parse_color(fix.get("opp_color", fix.get("color", away_fallback)), away_fallback)
	if absf(away_col.r - home_col.r) + absf(away_col.g - home_col.g) + absf(away_col.b - home_col.b) < 0.45:
		away_col = Color(0.92, 0.46, 0.10, 1.0) if home_col.b > 0.5 else Color(0.14, 0.46, 0.86, 1.0)
	_mat_away_kit.albedo_color = away_col

	# Prepare starters (first 11) and bench (remaining squad)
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

	# Pad starters if squad somehow has fewer than 11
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
	_halftime_done = false
	_phase_pause = 0.65
	_decision_cd = 0.25
	_commentary_cd = 2.0
	_hikari_cd = _rng.randf_range(4.5, 8.5)
	_hikari_timer = 0.0
	_goal_zoom_timer = 0.0
	_kick_spark_timer = 0.0
	_hikari_ring.visible = false
	_ball_sparks.emitting = false

	_my_avg_chem = 35.0
	if state.has_method("get_avg_starter_chem"):
		_my_avg_chem = float(state.call("get_avg_starter_chem"))

	_attendance = _compute_attendance(state, fix)
	fix["last_attendance"] = _attendance

	# Assign players and formation home positions to the 22 3D agents
	var form_name: String = String(state.formation)
	var home_slots: Array = FORMATIONS_FALLBACK.get(form_name, FORMATIONS_FALLBACK["4-4-2"]) as Array
	var opp_slots: Array = FORMATIONS_FALLBACK["4-4-2"] as Array
	var opp_squad: Array = _build_opponent_squad(_opp_power)

	for i in range(11):
		var a_home: Dictionary = _agents[i] as Dictionary
		var h_slot: Dictionary = home_slots[i] as Dictionary
		a_home["role"] = String(h_slot.get("role", "MF"))
		a_home["player"] = _live_starters[i]
		a_home["base_pos"] = _formation_to_world(h_slot, 0)
		a_home["stamina"] = 100.0
		a_home["dive_timer"] = 0.0
		a_home["celebrate_timer"] = 0.0

		var a_away: Dictionary = _agents[11 + i] as Dictionary
		var o_slot: Dictionary = opp_slots[i] as Dictionary
		a_away["role"] = String(o_slot.get("role", "MF"))
		a_away["player"] = opp_squad[i]
		a_away["base_pos"] = _formation_to_world(o_slot, 1)
		a_away["stamina"] = 100.0
		a_away["dive_timer"] = 0.0
		a_away["celebrate_timer"] = 0.0

	_reset_kickoff(0)
	_sync_all_visuals(0.016)

	_running = true
	_finished = false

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
	if _hikari_ring != null:
		_hikari_ring.visible = false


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
		a["dive_timer"] = 0.0

	# Place center striker at center spot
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


func _process(delta: float) -> void:
	if not _world_built:
		return
	var dt: float = minf(delta, 0.05)

	if _running and not _finished:
		_step_match(dt, false)

	_sync_all_visuals(dt)
	_update_camera(dt)


func _step_match(raw_dt: float, fast_skip: bool) -> void:
	var spd_mult: float = 1.0 if fast_skip else (1.0 if _speed == 1 else (1.85 if _speed == 2 else 3.2))
	var sim_dt: float = raw_dt * (2.6 if fast_skip else spd_mult)

	# Advance match clock (1x ~ 2.0 min/s, 2x ~ 3.8 min/s, 4x ~ 7.5 min/s)
	var min_rate: float = 2.0 if _speed == 1 else (3.8 if _speed == 2 else 7.5)
	if fast_skip:
		min_rate = 6.5

	if _phase_pause > 0.0:
		_phase_pause = maxf(0.0, _phase_pause - (raw_dt * 3.0 if fast_skip else raw_dt))
		return

	_minute += raw_dt * min_rate

	# Half-time transition at 45'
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

	# Full-time at 90'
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

	# Find closest defending presser for each team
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
		a["dive_timer"] = maxf(0.0, float(a["dive_timer"]) - dt)
		a["celebrate_timer"] = maxf(0.0, float(a["celebrate_timer"]) - dt)
		a["stamina"] = maxf(32.0, float(a["stamina"]) - dt * (0.14 if _mentality == "attack" and team == 0 else 0.09))

		var spd_stat: float = _player_stat(p_dict, 4, 58.0)
		var move_speed: float = (5.2 + (spd_stat / 100.0) * 3.4) * (0.78 + 0.22 * (float(a["stamina"]) / 100.0))

		var target: Vector3 = base_p
		if slot == 0:
			# Goalkeeper tracks ball Z along goal line
			var gk_x: float = -14.45 if team == 0 else 14.45
			var gk_z: float = clampf(_ball_pos.z * 0.42, -GOAL_HALF_W * 0.88, GOAL_HALF_W * 0.88)
			target = Vector3(gk_x, 0.0, gk_z)
			move_speed = 7.4
		elif i == _ball_owner_idx:
			# Ball carrier drives toward opponent goal with slight weave
			var attack_dir: float = 1.0 if team == 0 else -1.0
			var goal_target_z: float = clampf(pos.z * 0.72 + sin(_minute * 0.8 + float(i)) * 1.6, -7.8, 7.8)
			target = Vector3(attack_dir * 13.8, 0.0, goal_target_z)
			move_speed *= 0.94
		elif i == presser_idx[team] and (_ball_owner_idx == -1 or int((_agents[_ball_owner_idx] as Dictionary)["team"]) != team):
			# Nearest player presses the ball / carrier
			target = Vector3(_ball_pos.x, 0.0, _ball_pos.z)
			move_speed *= 1.08
		else:
			# Tactical formation shift following the ball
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
		var hspeed: float = vel.length()
		if hspeed > 0.4:
			a["run_phase"] = float(a["run_phase"]) + dt * hspeed * 2.2

		# Tackle / Challenge if defending presser reaches ball carrier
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
		# Clean interception!
		_ball_owner_idx = def_idx
		_ball_last_team = int(def_a["team"])
		_ball_last_toucher_idx = def_idx
		_ball_assist_idx = -1
		att_a["cooldown"] = 1.0
		def_a["cooldown"] = 0.55
		if not fast_skip and _commentary_cd <= 0.0:
			_commentary_cd = 2.6
			commentary_posted.emit("實況", "%s 精準攔截搶回球權，立即策動反擊！" % String(def_p.get("name", "後衛")))
	else:
		# Attacker dribbles past!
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

	# Free-flying / rolling ball physics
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
		# Turf friction
		var drag: float = maxf(0.0, 1.0 - dt * 1.45)
		_ball_vel.x *= drag
		_ball_vel.z *= drag

	# Check Goal Line Crossing (X = ±GOAL_X)
	if absf(_ball_pos.x) >= GOAL_X:
		var scored_on_team: int = 1 if _ball_pos.x > 0.0 else 0
		var in_mouth: bool = absf(_ball_pos.z) <= GOAL_HALF_W and _ball_pos.y <= GOAL_H + 0.15
		if in_mouth and _ball_is_shot:
			_resolve_goal_mouth(scored_on_team, fast_skip)
			return
		else:
			# Out of bounds past endline -> goal kick to defending GK
			var gk_idx: int = 0 if scored_on_team == 0 else 11
			var gk_a: Dictionary = _agents[gk_idx] as Dictionary
			_ball_owner_idx = gk_idx
			_ball_last_team = scored_on_team
			_ball_last_toucher_idx = gk_idx
			_ball_assist_idx = -1
			_ball_is_shot = false
			_ball_vel = Vector3.ZERO
			_ball_pos = (gk_a["pos"] as Vector3) + Vector3(0.6 if scored_on_team == 0 else -0.6, 0.26, 0.0)
			if not fast_skip and _commentary_cd <= 0.0:
				_commentary_cd = 2.0
				commentary_posted.emit("實況", "射門稍稍偏出門柱！門將開出龍門球。")
			return

	# Bounce cleanly off touchlines
	if absf(_ball_pos.z) > PLAY_Z_LIMIT:
		_ball_pos.z = clampf(_ball_pos.z, -PLAY_Z_LIMIT, PLAY_Z_LIMIT)
		_ball_vel.z = -_ball_vel.z * 0.6

	# Check ball pickup / GK interception in flight
	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		if float(a["cooldown"]) > 0.0:
			continue
		var p: Vector3 = a["pos"] as Vector3
		var grab_r: float = 1.35 if int(a["slot"]) == 0 else 0.92
		var d2d: float = Vector2(p.x - _ball_pos.x, p.z - _ball_pos.z).length()
		if d2d < grab_r and _ball_pos.y < (2.1 if int(a["slot"]) == 0 else 1.4):
			if _ball_is_shot and int(a["slot"]) == 0 and int(a["team"]) != _ball_shot_team:
				# Goalkeeper save check!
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
				return


func _carrier_decision(idx: int, fast_skip: bool) -> void:
	var a: Dictionary = _agents[idx] as Dictionary
	var team: int = int(a["team"])
	var slot: int = int(a["slot"])
	var pos: Vector3 = a["pos"] as Vector3
	var p_dict: Dictionary = a["player"] as Dictionary
	var attack_x: float = pos.x if team == 0 else -pos.x

	# Goalkeeper immediately distributes forward
	if slot == 0:
		_pass_to_teammate(idx, fast_skip)
		return

	# Shoot if inside attacking third!
	var shoot_threshold: float = 5.4 if (team == 0 and _mentality == "attack") else 6.6
	if attack_x > shoot_threshold:
		var shoot_prob: float = 0.56 if attack_x > 9.5 else 0.34
		if team == 0 and _mentality == "attack":
			shoot_prob += 0.14
		if _rng.randf() < shoot_prob:
			_fire_shot(idx, fast_skip)
			return

	# Decide between passing or continuing dribble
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

	# Trigger Hikari golden chemistry through-ball!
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


func _fire_shot(shooter_idx: int, fast_skip: bool) -> void:
	var a: Dictionary = _agents[shooter_idx] as Dictionary
	var team: int = int(a["team"])
	var pos: Vector3 = a["pos"] as Vector3
	var p_dict: Dictionary = a["player"] as Dictionary

	var atk: float = _player_stat(p_dict, 0, 56.0)
	var tec: float = _player_stat(p_dict, 3, 56.0)
	var is_hikari: bool = false

	# Iconic ★ 光プレイ (FLASH SUPER-PLAY) super-shot trigger!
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

	# Trigger defending goalkeeper diving lunge!
	var def_gk_idx: int = 11 if team == 0 else 0
	var gk_a: Dictionary = _agents[def_gk_idx] as Dictionary
	var gk_pos: Vector3 = gk_a["pos"] as Vector3
	gk_a["dive_timer"] = 0.85
	gk_a["dive_dir"] = clampf(target_z - gk_pos.z, -1.0, 1.0)
	if absf(float(gk_a["dive_dir"])) < 0.25:
		gk_a["dive_dir"] = 1.0 if target_z >= 0.0 else -1.0

	if not fast_skip and not is_hikari:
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
		# Dramatic diving save!
		_ball_is_shot = false
		_ball_owner_idx = gk_idx
		_ball_last_team = int(gk_a["team"])
		_ball_last_toucher_idx = gk_idx
		_ball_assist_idx = -1
		_ball_vel = Vector3.ZERO
		gk_a["dive_timer"] = 0.55
		if int(gk_a["team"]) == 0 and not fast_skip and _hikari_cd <= 0.0 and _rng.randf() < 0.28:
			_trigger_hikari(gk_idx, "★ 光プレイ · 奇蹟神級撲救！", "%s 飛身單手將必入球托出底線！" % String(gk_p.get("name", "門將")))
		elif not fast_skip:
			commentary_posted.emit("實況", "漂亮撲救！門將 %s 飛身將射門穩穩沒收！" % String(gk_p.get("name", "門將")))
		return true
	return false


func _resolve_goal_mouth(conceding_team: int, fast_skip: bool) -> void:
	# Final chance for defending GK reflex save right on the line if ball wasn't touched earlier
	var gk_idx: int = 0 if conceding_team == 0 else 11
	if _try_gk_save(gk_idx, fast_skip):
		return

	# GOAL SCORED!
	var scoring_team: int = 1 - conceding_team
	var min_int: int = clampi(int(roundf(_minute)), 1, 90)
	var scorer_name: String = "隊員"
	var scorer_id: Variant = null
	if _ball_last_toucher_idx >= 0 and _ball_last_toucher_idx < _agents.size():
		var sa: Dictionary = _agents[_ball_last_toucher_idx] as Dictionary
		var sp: Dictionary = sa["player"] as Dictionary
		scorer_name = String(sp.get("name", "隊員"))
		scorer_id = sp.get("id", scorer_name)
		sa["celebrate_timer"] = 1.6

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
		_goal_zoom_timer = 1.35
		_goal_focus_pos = Vector3(clampf(_ball_pos.x, -GOAL_X, GOAL_X), 0.8, clampf(_ball_pos.z, -3.0, 3.0))
		_hikari_particles.position = _goal_focus_pos + Vector3(0.0, 0.5, 0.0)
		_hikari_particles.restart()
		_hikari_particles.emitting = true
		var team_label: String = _club_name if scoring_team == 0 else _opp_name
		commentary_posted.emit("進球", "GOAL！！第 %d 分鐘，%s 由 %s 破網得分！！目前 %d - %d！" % [min_int, team_label, scorer_name, _my_goals, _opp_goals])

	_reset_kickoff(conceding_team)
	_phase_pause = 0.25 if fast_skip else 1.25


func _trigger_hikari(agent_idx: int, title: String, subtitle: String) -> void:
	_hikari_cd = _rng.randf_range(7.5, 12.5)
	_hikari_timer = 1.65
	var pos: Vector3 = Vector3.ZERO
	if agent_idx >= 0 and agent_idx < _agents.size():
		pos = (_agents[agent_idx] as Dictionary)["pos"] as Vector3
	_hikari_focus_pos = pos
	_hikari_ring.position = Vector3(pos.x, 0.14, pos.z)
	_hikari_ring.scale = Vector3(0.7, 0.7, 0.7)
	_hikari_ring.visible = true

	_hikari_particles.position = Vector3(pos.x, 0.85, pos.z)
	_hikari_particles.restart()
	_hikari_particles.emitting = true

	sfx_requested.emit("hikari")
	hikari_triggered.emit(title, subtitle)
	commentary_posted.emit("光技", "%s — %s" % [title, subtitle])


func _finish_match() -> void:
	if _finished:
		return
	_finished = true
	_running = false
	_ball_sparks.emitting = false
	_hikari_ring.visible = false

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


func _sync_all_visuals(dt: float) -> void:
	# Update 22 articulated 3D players
	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		var root: Node3D = a["root"] as Node3D
		var pivot: Node3D = a["pivot"] as Node3D
		var leg_l: Node3D = a["leg_l"] as Node3D
		var leg_r: Node3D = a["leg_r"] as Node3D
		var arm_l: Node3D = a["arm_l"] as Node3D
		var arm_r: Node3D = a["arm_r"] as Node3D

		var pos: Vector3 = a["pos"] as Vector3
		var vel: Vector3 = a["vel"] as Vector3
		root.position = Vector3(pos.x, 0.0, pos.z)

		# Smooth facing direction
		var speed: float = vel.length()
		if speed > 0.35:
			var desired_yaw: float = atan2(vel.x, vel.z)
			root.rotation.y = lerp_angle(root.rotation.y, desired_yaw, clampf(dt * 10.0, 0.0, 1.0))
		else:
			var to_ball: Vector3 = _ball_pos - pos
			if to_ball.length() > 0.2:
				var ball_yaw: float = atan2(to_ball.x, to_ball.z)
				root.rotation.y = lerp_angle(root.rotation.y, ball_yaw, clampf(dt * 6.0, 0.0, 1.0))

		# Articulated run cycle + bobbing + GK diving lunge + goal jump
		var dive_t: float = float(a["dive_timer"])
		var celeb_t: float = float(a["celebrate_timer"])
		if dive_t > 0.0 and int(a["slot"]) == 0:
			var dive_fac: float = sin(clampf(dive_t / 0.85, 0.0, 1.0) * PI)
			var d_sign: float = 1.0 if float(a["dive_dir"]) >= 0.0 else -1.0
			pivot.position.y = dive_fac * 0.55
			pivot.rotation.z = d_sign * dive_fac * 1.25
			arm_l.rotation.z = -0.9 * dive_fac
			arm_r.rotation.z = 0.9 * dive_fac
		elif celeb_t > 0.0:
			pivot.position.y = absf(sin(celeb_t * 10.0)) * 0.52
			pivot.rotation.z = 0.0
			arm_l.rotation.x = -2.4
			arm_r.rotation.x = -2.4
			leg_l.rotation.x = 0.0
			leg_r.rotation.x = 0.0
		else:
			var phase: float = float(a["run_phase"])
			var swing_amp: float = clampf(speed / 6.5, 0.0, 1.0) * 0.72
			var bob: float = absf(sin(phase)) * 0.14 * clampf(speed / 5.0, 0.0, 1.0)
			pivot.position.y = bob
			pivot.rotation.z = lerpf(pivot.rotation.z, 0.0, clampf(dt * 10.0, 0.0, 1.0))
			leg_l.rotation.x = sin(phase) * swing_amp
			leg_r.rotation.x = -sin(phase) * swing_amp
			arm_l.rotation.x = -sin(phase) * swing_amp * 0.85
			arm_r.rotation.x = sin(phase) * swing_amp * 0.85
			arm_l.rotation.z = 0.0
			arm_r.rotation.z = 0.0

	# Update 3D spinning soccer ball + ground shadow + kick trail sparks
	_ball_node.position = _ball_pos
	var b_speed: float = Vector2(_ball_vel.x, _ball_vel.z).length()
	if b_speed > 0.15:
		_ball_mesh.rotate_z(-_ball_vel.x * dt * 2.2)
		_ball_mesh.rotate_x(_ball_vel.z * dt * 2.2)

	_ball_shadow.position = Vector3(_ball_pos.x, 0.02, _ball_pos.z)
	var sh_scale: float = clampf(1.0 - (_ball_pos.y - 0.26) * 0.14, 0.45, 1.0)
	_ball_shadow.scale = Vector3(sh_scale, 1.0, sh_scale)

	if _kick_spark_timer > 0.0:
		_kick_spark_timer = maxf(0.0, _kick_spark_timer - dt)
		_ball_sparks.emitting = _kick_spark_timer > 0.0
	else:
		_ball_sparks.emitting = false

	# Active carrier highlight ring
	if _ball_owner_idx >= 0 and _ball_owner_idx < _agents.size():
		var cpos: Vector3 = (_agents[_ball_owner_idx] as Dictionary)["pos"] as Vector3
		_carrier_ring.position = Vector3(cpos.x, 0.05, cpos.z)
		_carrier_ring.visible = true
	else:
		_carrier_ring.visible = false

	# Iconic ★ 光プレイ golden expanding ring
	if _hikari_timer > 0.0:
		_hikari_timer = maxf(0.0, _hikari_timer - dt)
		var progress: float = 1.0 - (_hikari_timer / 1.65)
		var ring_s: float = 0.8 + progress * 2.6
		_hikari_ring.scale = Vector3(ring_s, 1.0, ring_s)
		_hikari_ring.position.y = 0.14 + progress * 1.15
		_hikari_ring.rotate_y(dt * 4.5)
		_hikari_ring_mat.albedo_color = Color(1.0, 0.88, 0.18, clampf(1.0 - progress * 0.9, 0.0, 1.0))
		_hikari_ring.visible = _hikari_timer > 0.0
	else:
		_hikari_ring.visible = false

	if _goal_zoom_timer > 0.0:
		_goal_zoom_timer = maxf(0.0, _goal_zoom_timer - dt)


func _update_camera(dt: float) -> void:
	if _cam == null:
		return

	var desired_pos: Vector3
	var desired_look: Vector3

	if _hikari_timer > 0.25:
		# Dramatic zoom toward ★ 光プレイ star!
		desired_pos = Vector3(
			clampf(_hikari_focus_pos.x * 0.82, -13.0, 13.0),
			6.2,
			clampf(_hikari_focus_pos.z + 7.4, 2.5, 16.5)
		)
		desired_look = Vector3(_hikari_focus_pos.x, 0.95, _hikari_focus_pos.z)
	elif _goal_zoom_timer > 0.0:
		# Goal celebration camera zoom!
		desired_pos = Vector3(
			clampf(_goal_focus_pos.x * 0.72, -12.5, 12.5),
			7.2,
			clampf(_goal_focus_pos.z + 8.8, 4.0, 16.5)
		)
		desired_look = _goal_focus_pos
	else:
		# Classic TV Broadcast 3D camera elevated along South sideline (Y=12.5, Z=16.5)
		var pan_x: float = clampf(_ball_pos.x * 0.62, -9.5, 9.5)
		var pan_z: float = 16.5 + clampf(_ball_pos.z * 0.18, -1.6, 1.6)
		var cam_y: float = 12.5 - clampf(absf(_ball_pos.x) * 0.08, 0.0, 1.2)
		desired_pos = Vector3(pan_x, cam_y, pan_z)
		desired_look = Vector3(
			clampf(_ball_pos.x * 0.78, -13.5, 13.5),
			0.55,
			clampf(_ball_pos.z * 0.45, -5.5, 5.5)
		)

	var t: float = clampf(dt * 4.5, 0.0, 1.0)
	_cam.position = _cam.position.lerp(desired_pos, t)
	_cam_look_target = _cam_look_target.lerp(desired_look, clampf(dt * 6.5, 0.0, 1.0))
	_cam.look_at(_cam_look_target, Vector3.UP)
