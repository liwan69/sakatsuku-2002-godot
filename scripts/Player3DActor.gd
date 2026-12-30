class_name Player3DActor
extends Node3D

## High-craft articulated 3D Sega Sakatsuku 2002 footballer (~1.82m athletic proportions).
## Features realistic grounded turf shadow disc, optional vertical stripe kit, sock trim,
## authentic Sakatsuku black-box white-border overhead nameplate, vertical 3D formation stat bar,
## and shared static meshes for locked 60fps on iPhone Xogot mobile GPUs.

const FONT_PATH: String = "res://assets/fonts/hk_arcade_bold.otf"
const HAIR_PALETTE: Array[Color] = [
	Color(0.09, 0.08, 0.10, 1.0), # Jet black
	Color(0.20, 0.13, 0.08, 1.0), # Dark espresso brown
	Color(0.34, 0.21, 0.11, 1.0), # Warm chestnut brown
	Color(0.76, 0.58, 0.22, 1.0), # Golden blonde
]

# Shared static meshes across all Player3DActor instances
static var _shared_ready: bool = false
static var _shared_font: Font = null
static var _mesh_shadow: CylinderMesh
static var _mesh_torso: CylinderMesh
static var _mesh_shoulder: SphereMesh
static var _mesh_stripe_horiz: CylinderMesh
static var _mesh_stripe_vert: CapsuleMesh
static var _mesh_collar: TorusMesh
static var _mesh_shorts: CylinderMesh
static var _mesh_short_leg: CylinderMesh
static var _mesh_neck: CylinderMesh
static var _mesh_head: SphereMesh
static var _mesh_hair: SphereMesh
static var _mesh_sleeve: CapsuleMesh
static var _mesh_forearm: CapsuleMesh
static var _mesh_hand: SphereMesh
static var _mesh_glove: SphereMesh
static var _mesh_thigh: CylinderMesh
static var _mesh_sock_cuff: CylinderMesh
static var _mesh_sock: CylinderMesh
static var _mesh_boot: CapsuleMesh
static var _mesh_select_ring: TorusMesh
static var _mesh_hikari_ring: TorusMesh
static var _mesh_spark: BoxMesh
static var _mesh_label_quad: QuadMesh
static var _mesh_bar_frame: BoxMesh
static var _mesh_bar_bg: BoxMesh
static var _mesh_bar_fill: BoxMesh

static var _mat_shadow_shared: StandardMaterial3D
static var _mat_skin_shared: StandardMaterial3D
static var _mat_white_shared: StandardMaterial3D
static var _mat_boot_shared: StandardMaterial3D
static var _mat_glove_shared: StandardMaterial3D
static var _mat_spark_shared: StandardMaterial3D
static var _mat_label_border_shared: StandardMaterial3D
static var _mat_label_bg_shared: StandardMaterial3D
static var _mat_bar_frame_shared: StandardMaterial3D
static var _mat_bar_bg_shared: StandardMaterial3D

var _built: bool = false

# Articulated 3D hierarchy (Hip -> Pelvis/Legs+Knees, Waist -> UpperBody/Arms+Elbows/Head)
var _shadow_disc: MeshInstance3D
var _body_root: Node3D
var _upper_body: Node3D
var _head_node: Node3D
var _l_arm: Node3D
var _r_arm: Node3D
var _l_elbow: Node3D
var _r_elbow: Node3D
var _l_leg: Node3D
var _r_leg: Node3D
var _l_knee: Node3D
var _r_knee: Node3D

# Re-colorable mesh instances & per-actor materials
var _torso_mi: MeshInstance3D
var _stripe_horiz_mi: MeshInstance3D
var _stripe_vert_l_mi: MeshInstance3D
var _stripe_vert_r_mi: MeshInstance3D
var _shorts_mi: MeshInstance3D
var _l_sleeve_mi: MeshInstance3D
var _r_sleeve_mi: MeshInstance3D
var _l_glove_mi: MeshInstance3D
var _r_glove_mi: MeshInstance3D
var _l_sock_cuff_mi: MeshInstance3D
var _r_sock_cuff_mi: MeshInstance3D
var _l_boot_mi: MeshInstance3D
var _r_boot_mi: MeshInstance3D
var _captain_band_mi: MeshInstance3D
var _back_num_label: Label3D
var _head_mi: MeshInstance3D
var _hair_mi: MeshInstance3D

static var _kit_tex_cache: Dictionary = {}

var _mat_jersey: StandardMaterial3D
var _mat_stripe: StandardMaterial3D
var _mat_shorts: StandardMaterial3D
var _mat_boot: StandardMaterial3D
var _mat_face: StandardMaterial3D
var _mat_skin: StandardMaterial3D
var _mat_hair: StandardMaterial3D
var _mat_select_ring: StandardMaterial3D
var _mat_hikari_ring: StandardMaterial3D
var _mat_bar_fill: StandardMaterial3D
var _mat_bar_def_fill: StandardMaterial3D

# VFX, Selection, Overhead Nameplate & Vertical Formation Dual Stat Pillars (攻/守兩條柱體)
var _select_ring: MeshInstance3D
var _hikari_ring: MeshInstance3D
var _hikari_particles: CPUParticles3D
var _name_label: Label3D
var _label_border_mi: MeshInstance3D
var _label_bg_mi: MeshInstance3D
var _stamina_bg_mi: MeshInstance3D
var _stamina_fill_mi: MeshInstance3D
var _mat_stamina_fill: StandardMaterial3D
var _card_badge_mi: MeshInstance3D
var _mat_card_badge: StandardMaterial3D
var _stat_bar_root: Node3D
var _stat_bar_fill: MeshInstance3D
var _stat_bar_def_fill: MeshInstance3D

# Animation runtime state
var _is_selected: bool = false
var _is_gk_actor: bool = false
var _select_phase: float = 0.0
var _run_phase: float = 0.0
var _idle_phase: float = 0.0
var _smooth_spd: float = 0.0
var _prev_yaw: float = 0.0
var _turn_bank: float = 0.0
var _kick_timer: float = 0.0
var _kick_duration: float = 0.42
var _dive_timer: float = 0.0
var _dive_duration: float = 0.90
var _dive_dir: float = 1.0
var _celebrate_timer: float = 0.0
var _celebrate_duration: float = 1.85
var _celebrate_style: int = 0
var _hikari_timer: float = 0.0
var _hikari_duration: float = 1.55
var _action_type: String = ""
var _action_timer: float = 0.0
var _action_duration: float = 0.65
var _overhead_ui_scale: float = 1.0


static func _ensure_shared_resources() -> void:
	if _shared_ready:
		return
	_shared_ready = true

	if ResourceLoader.exists(FONT_PATH):
		var f_res: Resource = ResourceLoader.load(FONT_PATH)
		if f_res is Font:
			_shared_font = f_res as Font

	# Realistic grounded shadow oval disc on grass
	_mesh_shadow = CylinderMesh.new()
	_mesh_shadow.top_radius = 0.44
	_mesh_shadow.bottom_radius = 0.44
	_mesh_shadow.height = 0.018
	_mesh_shadow.radial_segments = 14

	# ★ Realistic Anatomical Human Footballer Meshes (~1.82m, ZERO BoxMesh!)
	_mesh_torso = CylinderMesh.new()
	_mesh_torso.top_radius = 0.215
	_mesh_torso.bottom_radius = 0.158
	_mesh_torso.height = 0.50
	_mesh_torso.radial_segments = 16

	_mesh_shoulder = SphereMesh.new()
	_mesh_shoulder.radius = 0.095
	_mesh_shoulder.height = 0.19
	_mesh_shoulder.radial_segments = 12
	_mesh_shoulder.rings = 8

	_mesh_stripe_horiz = CylinderMesh.new()
	_mesh_stripe_horiz.top_radius = 0.205
	_mesh_stripe_horiz.bottom_radius = 0.192
	_mesh_stripe_horiz.height = 0.12
	_mesh_stripe_horiz.radial_segments = 16

	_mesh_stripe_vert = CapsuleMesh.new()
	_mesh_stripe_vert.radius = 0.045
	_mesh_stripe_vert.height = 0.50
	_mesh_stripe_vert.radial_segments = 8
	_mesh_stripe_vert.rings = 4

	_mesh_collar = TorusMesh.new()
	_mesh_collar.inner_radius = 0.068
	_mesh_collar.outer_radius = 0.105
	_mesh_collar.rings = 14
	_mesh_collar.ring_segments = 8

	_mesh_shorts = CylinderMesh.new()
	_mesh_shorts.top_radius = 0.165
	_mesh_shorts.bottom_radius = 0.192
	_mesh_shorts.height = 0.22
	_mesh_shorts.radial_segments = 14

	_mesh_short_leg = CylinderMesh.new()
	_mesh_short_leg.top_radius = 0.098
	_mesh_short_leg.bottom_radius = 0.090
	_mesh_short_leg.height = 0.20
	_mesh_short_leg.radial_segments = 12

	_mesh_neck = CylinderMesh.new()
	_mesh_neck.top_radius = 0.056
	_mesh_neck.bottom_radius = 0.066
	_mesh_neck.height = 0.13
	_mesh_neck.radial_segments = 12

	_mesh_head = SphereMesh.new()
	_mesh_head.radius = 0.15
	_mesh_head.height = 0.30
	_mesh_head.radial_segments = 12
	_mesh_head.rings = 6

	_mesh_hair = SphereMesh.new()
	_mesh_hair.radius = 0.155
	_mesh_hair.height = 0.19
	_mesh_hair.radial_segments = 12
	_mesh_hair.rings = 5

	_mesh_sleeve = CapsuleMesh.new()
	_mesh_sleeve.radius = 0.064
	_mesh_sleeve.height = 0.25
	_mesh_sleeve.radial_segments = 10
	_mesh_sleeve.rings = 6

	_mesh_forearm = CapsuleMesh.new()
	_mesh_forearm.radius = 0.046
	_mesh_forearm.height = 0.29
	_mesh_forearm.radial_segments = 10
	_mesh_forearm.rings = 6

	_mesh_hand = SphereMesh.new()
	_mesh_hand.radius = 0.044
	_mesh_hand.height = 0.088
	_mesh_hand.radial_segments = 10
	_mesh_hand.rings = 6

	_mesh_glove = SphereMesh.new()
	_mesh_glove.radius = 0.062
	_mesh_glove.height = 0.13
	_mesh_glove.radial_segments = 10
	_mesh_glove.rings = 6

	# Tapered athletic human legs (quads -> knee -> calf -> ankle -> sleek football boot)
	_mesh_thigh = CylinderMesh.new()
	_mesh_thigh.top_radius = 0.082
	_mesh_thigh.bottom_radius = 0.062
	_mesh_thigh.height = 0.28
	_mesh_thigh.radial_segments = 12

	_mesh_sock_cuff = CylinderMesh.new()
	_mesh_sock_cuff.top_radius = 0.066
	_mesh_sock_cuff.bottom_radius = 0.064
	_mesh_sock_cuff.height = 0.065
	_mesh_sock_cuff.radial_segments = 12

	_mesh_sock = CylinderMesh.new()
	_mesh_sock.top_radius = 0.065
	_mesh_sock.bottom_radius = 0.044
	_mesh_sock.height = 0.34
	_mesh_sock.radial_segments = 12

	_mesh_boot = CapsuleMesh.new()
	_mesh_boot.radius = 0.052
	_mesh_boot.height = 0.24
	_mesh_boot.radial_segments = 10
	_mesh_boot.rings = 6

	_mesh_select_ring = TorusMesh.new()
	_mesh_select_ring.inner_radius = 0.56
	_mesh_select_ring.outer_radius = 0.72
	_mesh_select_ring.rings = 18
	_mesh_select_ring.ring_segments = 8

	_mesh_hikari_ring = TorusMesh.new()
	_mesh_hikari_ring.inner_radius = 0.60
	_mesh_hikari_ring.outer_radius = 0.88
	_mesh_hikari_ring.rings = 20
	_mesh_hikari_ring.ring_segments = 8

	_mesh_spark = BoxMesh.new()
	_mesh_spark.size = Vector3(0.18, 0.18, 0.18)

	_mesh_label_quad = QuadMesh.new()
	_mesh_label_quad.size = Vector2(1.0, 0.40)

	# Vertical 3D Formation Dual Stat Pillar meshes (classic 2002 red Attack + blue Defense pillars)
	_mesh_bar_frame = BoxMesh.new()
	_mesh_bar_frame.size = Vector3(0.17, 1.56, 0.10)

	_mesh_bar_bg = BoxMesh.new()
	_mesh_bar_bg.size = Vector3(0.125, 1.48, 0.115)

	_mesh_bar_fill = BoxMesh.new()
	_mesh_bar_fill.size = Vector3(0.105, 1.42, 0.13)

	# Shared materials
	_mat_shadow_shared = StandardMaterial3D.new()
	_mat_shadow_shared.albedo_color = Color(0.03, 0.08, 0.03, 0.42)
	_mat_shadow_shared.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_shadow_shared.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_mat_skin_shared = StandardMaterial3D.new()
	_mat_skin_shared.albedo_color = Color(0.86, 0.70, 0.57, 1.0)
	_mat_skin_shared.roughness = 0.88
	_mat_skin_shared.metallic = 0.0
	_mat_skin_shared.metallic_specular = 0.08
	_mat_skin_shared.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP

	_mat_white_shared = StandardMaterial3D.new()
	_mat_white_shared.albedo_color = Color(0.95, 0.96, 0.98, 1.0)
	_mat_white_shared.roughness = 0.68

	_mat_boot_shared = StandardMaterial3D.new()
	_mat_boot_shared.albedo_color = Color(0.10, 0.11, 0.14, 1.0)
	_mat_boot_shared.roughness = 0.42

	_mat_glove_shared = StandardMaterial3D.new()
	_mat_glove_shared.albedo_color = Color(0.96, 0.94, 0.85, 1.0)
	_mat_glove_shared.roughness = 0.62

	_mat_spark_shared = StandardMaterial3D.new()
	_mat_spark_shared.albedo_color = Color(1.0, 0.92, 0.28, 1.0)
	_mat_spark_shared.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mesh_spark.material = _mat_spark_shared

	_mat_label_border_shared = StandardMaterial3D.new()
	_mat_label_border_shared.albedo_color = Color(0.96, 0.98, 1.0, 0.94)
	_mat_label_border_shared.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_label_border_shared.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_label_border_shared.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_mat_label_border_shared.render_priority = 3

	_mat_label_bg_shared = StandardMaterial3D.new()
	_mat_label_bg_shared.albedo_color = Color(0.04, 0.06, 0.11, 0.84)
	_mat_label_bg_shared.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_label_bg_shared.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_label_bg_shared.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_mat_label_bg_shared.render_priority = 4

	_mat_bar_frame_shared = StandardMaterial3D.new()
	_mat_bar_frame_shared.albedo_color = Color(0.96, 0.98, 1.0, 0.96)
	_mat_bar_frame_shared.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_mat_bar_bg_shared = StandardMaterial3D.new()
	_mat_bar_bg_shared.albedo_color = Color(0.05, 0.10, 0.24, 0.92)
	_mat_bar_bg_shared.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_bar_bg_shared.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED


func _ready() -> void:
	_ensure_built()


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	_ensure_shared_resources()

	# Per-actor customizable materials
	_mat_jersey = StandardMaterial3D.new()
	_mat_jersey.albedo_color = Color(0.10, 0.38, 0.86, 1.0)
	_mat_jersey.roughness = 0.68

	_mat_stripe = StandardMaterial3D.new()
	_mat_stripe.albedo_color = Color(0.96, 0.97, 0.99, 1.0)
	_mat_stripe.roughness = 0.58

	_mat_shorts = StandardMaterial3D.new()
	_mat_shorts.albedo_color = Color(0.95, 0.96, 0.98, 1.0)
	_mat_shorts.roughness = 0.72

	_mat_boot = StandardMaterial3D.new()
	_mat_boot.albedo_color = Color(0.10, 0.11, 0.14, 1.0)
	_mat_boot.roughness = 0.36
	_mat_boot.metallic = 0.16

	_mat_hair = StandardMaterial3D.new()
	_mat_hair.albedo_color = HAIR_PALETTE[0].lightened(0.08)
	_mat_hair.roughness = 0.78
	_mat_hair.metallic = 0.0
	_mat_hair.metallic_specular = 0.16
	_mat_hair.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	var h_tex: Texture2D = RTWHeadBuilder.get_hair_strand_texture()
	if h_tex != null:
		_mat_hair.albedo_texture = h_tex

	_mat_face = StandardMaterial3D.new()
	_mat_face.albedo_color = Color(0.88, 0.85, 0.82, 1.0)
	_mat_face.roughness = 0.90
	_mat_face.metallic = 0.0
	_mat_face.metallic_specular = 0.08
	_mat_face.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	var def_face_tex: Texture2D = RTWHeadBuilder.get_face_texture("face_jp_young")
	if def_face_tex != null:
		_mat_face.albedo_texture = def_face_tex
	else:
		_mat_face.albedo_color = RTWHeadBuilder.get_base_skin_color("face_jp_young").darkened(0.08)

	_mat_skin = StandardMaterial3D.new()
	_mat_skin.albedo_color = RTWHeadBuilder.get_base_skin_color("face_jp_young").darkened(0.08)
	_mat_skin.roughness = 0.88
	_mat_skin.metallic = 0.0
	_mat_skin.metallic_specular = 0.08
	_mat_skin.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP

	# Classic Sakatsuku 2002 Dual Pillars: Red-Orange Attack + Royal-Blue Defense
	_mat_bar_fill = StandardMaterial3D.new()
	_mat_bar_fill.albedo_color = Color(0.98, 0.30, 0.18, 1.0)
	_mat_bar_fill.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_mat_bar_def_fill = StandardMaterial3D.new()
	_mat_bar_def_fill.albedo_color = Color(0.18, 0.62, 1.0, 1.0)
	_mat_bar_def_fill.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Realistic grounded turf shadow oval disc (Y = 0.02)
	_shadow_disc = MeshInstance3D.new()
	_shadow_disc.name = "GroundShadowDisc"
	_shadow_disc.mesh = _mesh_shadow
	_shadow_disc.material_override = _mat_shadow_shared
	_shadow_disc.position = Vector3(0.0, 0.02, 0.0)
	_shadow_disc.scale = Vector3(0.98, 1.0, 0.78)
	add_child(_shadow_disc)

	# Articulated Body Root (sleek 0.90 athletic broadcast proportions for spacious pitch!)
	_body_root = Node3D.new()
	_body_root.name = "BodyRoot"
	_body_root.scale = Vector3(0.90, 0.92, 0.90)
	add_child(_body_root)

	# --- LEGS (hip pivot y = 0.72 -> boots rest cleanly on y = 0.0) ---
	_l_leg = _build_leg("LeftLeg", -0.125)
	_r_leg = _build_leg("RightLeg", 0.125)

	# --- SHORTS (anatomical rounded hip-pelvis block, ZERO square corners!) ---
	_shorts_mi = MeshInstance3D.new()
	_shorts_mi.name = "Shorts"
	_shorts_mi.mesh = _mesh_shorts
	_shorts_mi.material_override = _mat_shorts
	_shorts_mi.position = Vector3(0.0, 0.87, 0.0)
	_shorts_mi.scale = Vector3(1.0, 1.0, 0.72)
	_body_root.add_child(_shorts_mi)

	# --- WAIST / SPINE PIVOT (allows natural torso counter-twist, sprint lean & kick coil!) ---
	_upper_body = Node3D.new()
	_upper_body.name = "UpperBody"
	_upper_body.position = Vector3(0.0, 0.94, 0.0)
	_body_root.add_child(_upper_body)

	# --- JERSEY TORSO (athletic V-taper chest-to-waist + rounded deltoid shoulders + knit torus collar) ---
	_torso_mi = MeshInstance3D.new()
	_torso_mi.name = "Torso"
	_torso_mi.mesh = _mesh_torso
	_torso_mi.material_override = _mat_jersey
	_torso_mi.position = Vector3(0.0, 0.29, 0.0)
	_torso_mi.scale = Vector3(1.0, 1.0, 0.68)
	_upper_body.add_child(_torso_mi)

	for s_side: float in [-1.0, 1.0]:
		var sh_mi: MeshInstance3D = MeshInstance3D.new()
		sh_mi.mesh = _mesh_shoulder
		sh_mi.material_override = _mat_jersey
		sh_mi.position = Vector3(s_side * 0.215, 0.49, 0.0)
		sh_mi.scale = Vector3(1.0, 0.92, 0.88)
		_upper_body.add_child(sh_mi)

	_stripe_horiz_mi = MeshInstance3D.new()
	_stripe_horiz_mi.name = "ChestStripe"
	_stripe_horiz_mi.mesh = _mesh_stripe_horiz
	_stripe_horiz_mi.material_override = _mat_stripe
	_stripe_horiz_mi.position = Vector3(0.0, 0.32, 0.0)
	_stripe_horiz_mi.scale = Vector3(1.01, 1.0, 0.70)
	_upper_body.add_child(_stripe_horiz_mi)

	_stripe_vert_l_mi = MeshInstance3D.new()
	_stripe_vert_l_mi.name = "VertStripeL"
	_stripe_vert_l_mi.mesh = _mesh_stripe_vert
	_stripe_vert_l_mi.material_override = _mat_stripe
	_stripe_vert_l_mi.position = Vector3(-0.095, 0.29, 0.0)
	_stripe_vert_l_mi.scale = Vector3(1.0, 1.0, 2.95)
	_stripe_vert_l_mi.visible = false
	_upper_body.add_child(_stripe_vert_l_mi)

	_stripe_vert_r_mi = MeshInstance3D.new()
	_stripe_vert_r_mi.name = "VertStripeR"
	_stripe_vert_r_mi.mesh = _mesh_stripe_vert
	_stripe_vert_r_mi.material_override = _mat_stripe
	_stripe_vert_r_mi.position = Vector3(0.095, 0.29, 0.0)
	_stripe_vert_r_mi.scale = Vector3(1.0, 1.0, 2.95)
	_stripe_vert_r_mi.visible = false
	_upper_body.add_child(_stripe_vert_r_mi)

	var collar_mi: MeshInstance3D = MeshInstance3D.new()
	collar_mi.name = "WhiteCollar"
	collar_mi.mesh = _mesh_collar
	collar_mi.material_override = _mat_white_shared
	collar_mi.position = Vector3(0.0, 0.54, 0.0)
	collar_mi.scale = Vector3(1.0, 0.85, 0.92)
	_upper_body.add_child(collar_mi)

	# --- CRISP BACK JERSEY NUMBER (波衫背號 1..99) ---
	_back_num_label = Label3D.new()
	_back_num_label.name = "BackJerseyNum"
	_back_num_label.position = Vector3(0.0, 0.30, -0.156)
	_back_num_label.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	_back_num_label.font_size = 44
	_back_num_label.outline_size = 12
	_back_num_label.pixel_size = 0.0046
	_back_num_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_back_num_label.outline_modulate = Color(0.04, 0.06, 0.12, 0.96)
	if _shared_font != null:
		_back_num_label.font = _shared_font
	_back_num_label.text = ""
	_back_num_label.visible = false
	_upper_body.add_child(_back_num_label)

	# --- ARMS (natural athletic shoulder pivot y = 0.49 relative to waist) ---
	_l_arm = _build_arm("LeftArm", -0.245, true)
	_r_arm = _build_arm("RightArm", 0.245, false)

	# --- NECK + REALISTIC HUMAN-PROPORTION 3D HEAD (scale 0.50, ~1:6.5 athletic ratio!) + SLIM SILKY HAIR ---
	var neck_mi: MeshInstance3D = MeshInstance3D.new()
	neck_mi.name = "Neck"
	neck_mi.mesh = _mesh_neck
	neck_mi.material_override = _mat_skin
	neck_mi.position = Vector3(0.0, 0.59, 0.0)
	_upper_body.add_child(neck_mi)

	_head_node = Node3D.new()
	_head_node.name = "HeadNode"
	_head_node.position = Vector3(0.0, 0.72, 0.0)
	_upper_body.add_child(_head_node)

	_head_mi = MeshInstance3D.new()
	_head_mi.name = "HeadMesh"
	_head_mi.mesh = RTWHeadBuilder.get_sculpted_head_mesh(false)
	_head_mi.scale = Vector3(0.50, 0.50, 0.50)
	_head_mi.material_override = _mat_face
	_head_node.add_child(_head_mi)

	_hair_mi = MeshInstance3D.new()
	_hair_mi.name = "HairCap"
	_hair_mi.mesh = RTWHeadBuilder.get_pitch_hair_mesh()
	_hair_mi.scale = Vector3(0.50, 0.50, 0.50)
	_hair_mi.material_override = _mat_hair
	_hair_mi.position = Vector3.ZERO
	_head_node.add_child(_hair_mi)

	# --- GOLDEN FLOOR SELECTION RING (Formation View) ---
	_select_ring = MeshInstance3D.new()
	_select_ring.name = "SelectRing"
	_select_ring.mesh = _mesh_select_ring
	_mat_select_ring = StandardMaterial3D.new()
	_mat_select_ring.albedo_color = Color(1.0, 0.88, 0.18, 0.94)
	_mat_select_ring.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_select_ring.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_select_ring.material_override = _mat_select_ring
	_select_ring.position = Vector3(0.0, 0.07, 0.0)
	_select_ring.visible = false
	add_child(_select_ring)

	# --- HIKARI GOLDEN AURA RING + PARTICLES ---
	_hikari_ring = MeshInstance3D.new()
	_hikari_ring.name = "HikariRing"
	_hikari_ring.mesh = _mesh_hikari_ring
	_mat_hikari_ring = StandardMaterial3D.new()
	_mat_hikari_ring.albedo_color = Color(1.0, 0.88, 0.20, 0.96)
	_mat_hikari_ring.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_hikari_ring.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hikari_ring.material_override = _mat_hikari_ring
	_hikari_ring.position = Vector3(0.0, 0.14, 0.0)
	_hikari_ring.visible = false
	add_child(_hikari_ring)

	_hikari_particles = CPUParticles3D.new()
	_hikari_particles.name = "HikariParticles"
	_hikari_particles.position = Vector3(0.0, 1.0, 0.0)
	_hikari_particles.emitting = false
	_hikari_particles.one_shot = true
	_hikari_particles.explosiveness = 0.88
	_hikari_particles.amount = 22
	_hikari_particles.lifetime = 0.80
	_hikari_particles.direction = Vector3(0.0, 1.0, 0.0)
	_hikari_particles.spread = 80.0
	_hikari_particles.initial_velocity_min = 2.6
	_hikari_particles.initial_velocity_max = 5.6
	_hikari_particles.gravity = Vector3(0.0, -4.8, 0.0)
	_hikari_particles.scale_amount_min = 0.7
	_hikari_particles.scale_amount_max = 1.25
	_hikari_particles.mesh = _mesh_spark
	add_child(_hikari_particles)

	# --- ORIGINAL SAKATSUKU OVERHEAD BLACK-BOX WHITE-BORDER NAMEPLATE ---
	_label_border_mi = MeshInstance3D.new()
	_label_border_mi.name = "LabelBorder"
	_label_border_mi.mesh = _mesh_label_quad
	_label_border_mi.material_override = _mat_label_border_shared
	_label_border_mi.position = Vector3(0.0, 2.26, 0.0)
	_label_border_mi.visible = false
	add_child(_label_border_mi)

	_label_bg_mi = MeshInstance3D.new()
	_label_bg_mi.name = "LabelBg"
	_label_bg_mi.mesh = _mesh_label_quad
	_label_bg_mi.material_override = _mat_label_bg_shared
	_label_bg_mi.position = Vector3(0.0, 2.26, 0.0)
	_label_bg_mi.visible = false
	add_child(_label_bg_mi)

	_name_label = Label3D.new()
	_name_label.name = "NameLabel"
	_name_label.position = Vector3(0.0, 2.26, 0.0)
	_name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_name_label.render_priority = 6
	_name_label.font_size = 28
	_name_label.outline_size = 10
	_name_label.pixel_size = 0.0105
	_name_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_name_label.outline_modulate = Color(0.02, 0.04, 0.08, 0.98)
	if _shared_font != null:
		_name_label.font = _shared_font
	_name_label.visible = false
	add_child(_name_label)

	# --- MATCH OVERHEAD STAMINA BAR & YELLOW/RED CARD BADGE (ONLY shown on ball carrier & active marker!) ---
	_stamina_bg_mi = MeshInstance3D.new()
	_stamina_bg_mi.name = "StaminaBg"
	_stamina_bg_mi.mesh = _mesh_label_quad
	_stamina_bg_mi.material_override = _mat_label_bg_shared
	_stamina_bg_mi.position = Vector3(0.0, 2.02, 0.0)
	_stamina_bg_mi.scale = Vector3(1.18, 0.24, 1.0)
	_stamina_bg_mi.visible = false
	add_child(_stamina_bg_mi)

	_mat_stamina_fill = StandardMaterial3D.new()
	_mat_stamina_fill.albedo_color = Color(0.22, 0.92, 0.36, 0.98)
	_mat_stamina_fill.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_stamina_fill.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_mat_stamina_fill.billboard_keep_scale = true
	_mat_stamina_fill.no_depth_test = true
	_mat_stamina_fill.render_priority = 7

	_stamina_fill_mi = MeshInstance3D.new()
	_stamina_fill_mi.name = "StaminaFill"
	_stamina_fill_mi.mesh = _mesh_label_quad
	_stamina_fill_mi.material_override = _mat_stamina_fill
	_stamina_fill_mi.position = Vector3(0.0, 2.02, 0.0)
	_stamina_fill_mi.scale = Vector3(1.12, 0.16, 1.0)
	_stamina_fill_mi.visible = false
	add_child(_stamina_fill_mi)

	_mat_card_badge = StandardMaterial3D.new()
	_mat_card_badge.albedo_color = Color(0.98, 0.84, 0.12, 1.0)
	_mat_card_badge.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_card_badge.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_mat_card_badge.billboard_keep_scale = true
	_mat_card_badge.no_depth_test = true
	_mat_card_badge.render_priority = 8

	_card_badge_mi = MeshInstance3D.new()
	_card_badge_mi.name = "CardBadge"
	_card_badge_mi.mesh = _mesh_label_quad
	_card_badge_mi.material_override = _mat_card_badge
	_card_badge_mi.position = Vector3(0.0, 2.54, 0.0)
	_card_badge_mi.scale = Vector3(0.24, 0.52, 1.0)
	_card_badge_mi.visible = false
	add_child(_card_badge_mi)

	# --- VERTICAL 3D FORMATION DUAL STAT PILLARS (經典 2002 攻紅 / 守藍兩條柱體!) ---
	_stat_bar_root = Node3D.new()
	_stat_bar_root.name = "StatBar3D"
	# Positioned cleanly beside player's right side in 3D formation view
	_stat_bar_root.position = Vector3(-0.68, 0.08, 0.0)
	_stat_bar_root.visible = false
	add_child(_stat_bar_root)

	# Left Pillar: ATTACK (紅橙攻力柱)
	var atk_frame: MeshInstance3D = MeshInstance3D.new()
	atk_frame.mesh = _mesh_bar_frame
	atk_frame.material_override = _mat_bar_frame_shared
	atk_frame.position = Vector3(-0.115, 0.78, 0.0)
	_stat_bar_root.add_child(atk_frame)

	var atk_bg: MeshInstance3D = MeshInstance3D.new()
	atk_bg.mesh = _mesh_bar_bg
	atk_bg.material_override = _mat_bar_bg_shared
	atk_bg.position = Vector3(-0.115, 0.78, 0.0)
	_stat_bar_root.add_child(atk_bg)

	_stat_bar_fill = MeshInstance3D.new()
	_stat_bar_fill.name = "BarFillAtk"
	_stat_bar_fill.mesh = _mesh_bar_fill
	_stat_bar_fill.material_override = _mat_bar_fill
	_stat_bar_fill.position = Vector3(-0.115, 0.78, 0.0)
	_stat_bar_root.add_child(_stat_bar_fill)

	# Right Pillar: DEFENSE (皇家藍防力柱)
	var def_frame: MeshInstance3D = MeshInstance3D.new()
	def_frame.mesh = _mesh_bar_frame
	def_frame.material_override = _mat_bar_frame_shared
	def_frame.position = Vector3(0.115, 0.78, 0.0)
	_stat_bar_root.add_child(def_frame)

	var def_bg: MeshInstance3D = MeshInstance3D.new()
	def_bg.mesh = _mesh_bar_bg
	def_bg.material_override = _mat_bar_bg_shared
	def_bg.position = Vector3(0.115, 0.78, 0.0)
	_stat_bar_root.add_child(def_bg)

	_stat_bar_def_fill = MeshInstance3D.new()
	_stat_bar_def_fill.name = "BarFillDef"
	_stat_bar_def_fill.mesh = _mesh_bar_fill
	_stat_bar_def_fill.material_override = _mat_bar_def_fill
	_stat_bar_def_fill.position = Vector3(0.115, 0.78, 0.0)
	_stat_bar_root.add_child(_stat_bar_def_fill)


func _build_arm(arm_name: String, x_offset: float, is_left: bool) -> Node3D:
	var arm_pivot: Node3D = Node3D.new()
	arm_pivot.name = arm_name
	arm_pivot.position = Vector3(x_offset, 0.49, 0.0)
	_upper_body.add_child(arm_pivot)

	var sleeve_mi: MeshInstance3D = MeshInstance3D.new()
	sleeve_mi.mesh = _mesh_sleeve
	sleeve_mi.material_override = _mat_jersey
	sleeve_mi.position = Vector3(0.0, -0.10, 0.0)
	arm_pivot.add_child(sleeve_mi)

	# Articulated Elbow Joint (y = -0.22 below shoulder)
	var elbow_pivot: Node3D = Node3D.new()
	elbow_pivot.name = arm_name + "Elbow"
	elbow_pivot.position = Vector3(0.0, -0.22, 0.0)
	arm_pivot.add_child(elbow_pivot)

	var forearm_mi: MeshInstance3D = MeshInstance3D.new()
	forearm_mi.mesh = _mesh_forearm
	forearm_mi.material_override = _mat_skin
	forearm_mi.position = Vector3(0.0, -0.11, 0.01)
	elbow_pivot.add_child(forearm_mi)

	var hand_mi: MeshInstance3D = MeshInstance3D.new()
	hand_mi.mesh = _mesh_hand
	hand_mi.material_override = _mat_skin
	hand_mi.position = Vector3(0.0, -0.27, 0.02)
	hand_mi.scale = Vector3(0.90, 1.12, 0.85)
	elbow_pivot.add_child(hand_mi)

	var glove_mi: MeshInstance3D = MeshInstance3D.new()
	glove_mi.mesh = _mesh_glove
	glove_mi.material_override = _mat_glove_shared
	glove_mi.position = Vector3(0.0, -0.27, 0.02)
	glove_mi.scale = Vector3(1.0, 1.05, 1.15)
	glove_mi.visible = false
	elbow_pivot.add_child(glove_mi)

	if is_left:
		_l_sleeve_mi = sleeve_mi
		_l_glove_mi = glove_mi
		_l_elbow = elbow_pivot
		# 隊長黃金臂章 (Captain Armband)
		var cb_mesh: CylinderMesh = CylinderMesh.new()
		cb_mesh.top_radius = 0.068
		cb_mesh.bottom_radius = 0.068
		cb_mesh.height = 0.062
		cb_mesh.radial_segments = 12
		var cb_mat: StandardMaterial3D = StandardMaterial3D.new()
		cb_mat.albedo_color = Color(1.0, 0.84, 0.14, 1.0)
		cb_mat.emission_enabled = true
		cb_mat.emission = Color(1.0, 0.78, 0.10, 1.0)
		cb_mat.emission_energy_multiplier = 0.35
		cb_mat.roughness = 0.25
		_captain_band_mi = MeshInstance3D.new()
		_captain_band_mi.name = "CaptainArmband"
		_captain_band_mi.mesh = cb_mesh
		_captain_band_mi.material_override = cb_mat
		_captain_band_mi.position = Vector3(0.0, -0.17, 0.0)
		_captain_band_mi.visible = false
		arm_pivot.add_child(_captain_band_mi)
	else:
		_r_sleeve_mi = sleeve_mi
		_r_glove_mi = glove_mi
		_r_elbow = elbow_pivot

	return arm_pivot


func _build_leg(leg_name: String, x_offset: float) -> Node3D:
	var leg_pivot: Node3D = Node3D.new()
	leg_pivot.name = leg_name
	leg_pivot.position = Vector3(x_offset, 0.72, 0.0)
	_body_root.add_child(leg_pivot)

	# Separated athletic short leg wrapping upper thigh cleanly
	var short_leg_mi: MeshInstance3D = MeshInstance3D.new()
	short_leg_mi.mesh = _mesh_short_leg
	short_leg_mi.material_override = _mat_shorts
	short_leg_mi.position = Vector3(0.0, 0.02, 0.0)
	leg_pivot.add_child(short_leg_mi)

	var thigh_mi: MeshInstance3D = MeshInstance3D.new()
	thigh_mi.mesh = _mesh_thigh
	thigh_mi.material_override = _mat_skin
	thigh_mi.position = Vector3(0.0, -0.14, 0.0)
	leg_pivot.add_child(thigh_mi)

	# Articulated Knee Joint (y = -0.29 below hip -> bends naturally backwards on stride & kick!)
	var knee_pivot: Node3D = Node3D.new()
	knee_pivot.name = leg_name + "Knee"
	knee_pivot.position = Vector3(0.0, -0.29, 0.0)
	leg_pivot.add_child(knee_pivot)

	# Club-colored sock top trim cuff (Sakatsuku football sock detail)
	var cuff_mi: MeshInstance3D = MeshInstance3D.new()
	cuff_mi.mesh = _mesh_sock_cuff
	cuff_mi.material_override = _mat_jersey
	cuff_mi.position = Vector3(0.0, 0.005, 0.0)
	knee_pivot.add_child(cuff_mi)
	if x_offset < 0.0:
		_l_sock_cuff_mi = cuff_mi
		_l_knee = knee_pivot
	else:
		_r_sock_cuff_mi = cuff_mi
		_r_knee = knee_pivot

	var sock_mi: MeshInstance3D = MeshInstance3D.new()
	sock_mi.mesh = _mesh_sock
	sock_mi.material_override = _mat_white_shared
	sock_mi.position = Vector3(0.0, -0.185, 0.0)
	knee_pivot.add_child(sock_mi)

	var boot_mi: MeshInstance3D = MeshInstance3D.new()
	boot_mi.mesh = _mesh_boot
	boot_mi.material_override = _mat_boot
	boot_mi.position = Vector3(0.0, -0.375, 0.05)
	boot_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	boot_mi.scale = Vector3(1.12, 1.0, 0.85)
	knee_pivot.add_child(boot_mi)
	if x_offset < 0.0:
		_l_boot_mi = boot_mi
	else:
		_r_boot_mi = boot_mi

	return leg_pivot


static func _get_kit_pattern_tex(pattern: String, primary: Color, accent: Color) -> Texture2D:
	var key: String = "%s_%s_%s" % [pattern, primary.to_html(false), accent.to_html(false)]
	if _kit_tex_cache.has(key):
		return _kit_tex_cache[key] as Texture2D
	var w: int = 64
	var h: int = 64
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y: int in range(h):
		var vy: float = float(y) / float(h)
		for x: int in range(w):
			var vx: float = float(x) / float(w)
			var c: Color = primary
			if pattern == "stripes":
				if (int(x / 8) % 2) == 1:
					c = accent
			elif pattern == "hoops":
				if (int(y / 10) % 2) == 1:
					c = accent
			elif pattern == "sash":
				var diag: float = absf((vx * 2.0 - 1.0) + (vy - 0.5))
				if diag < 0.22:
					c = accent
			elif pattern == "halves":
				if vx >= 0.5:
					c = accent
			elif pattern == "gk":
				var chev: int = int((x + y) / 10) % 2
				c = primary.lightened(0.14) if chev == 0 else primary.darkened(0.12)
			else:
				# Subtle breathable jersey vertical sheen + side panel shading
				var edge_shade: float = 0.08 if (vx < 0.14 or vx > 0.86) else 0.0
				c = primary.darkened(edge_shade)
			# Subtle top neckline & bottom hem accent trim
			if y <= 2 or y >= h - 3:
				c = accent.lerp(c, 0.35)
			img.set_pixel(x, y, c)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_kit_tex_cache[key] = tex
	return tex


func configure(
	jersey_col: Color,
	shorts_col: Color,
	is_gk: bool = false,
	p_name: String = "",
	show_label: bool = false,
	vertical_stripes: bool = false,
	jersey_num: int = 0,
	is_captain: bool = false,
	kit_pattern: String = ""
) -> void:
	_ensure_built()
	_is_gk_actor = is_gk

	_mat_shorts.albedo_color = shorts_col

	var lum: float = jersey_col.r * 0.299 + jersey_col.g * 0.587 + jersey_col.b * 0.114
	var accent_c: Color = Color(0.10, 0.18, 0.36, 1.0) if lum > 0.72 else Color(0.98, 0.99, 1.0, 1.0)
	if is_gk:
		accent_c = Color(0.10, 0.14, 0.22, 1.0) if lum > 0.55 else Color(1.0, 0.95, 0.45, 1.0)
	_mat_stripe.albedo_color = accent_c

	# Rich patterned jersey texture (直間 / 橫間 / 斜帶 / 雙色 / 門將斜紋)
	var pat_id: String = "gk" if is_gk else (kit_pattern if kit_pattern != "" else ("stripes" if vertical_stripes else "solid"))
	var kit_tex: Texture2D = _get_kit_pattern_tex(pat_id, jersey_col, accent_c)
	_mat_jersey.albedo_texture = kit_tex
	_mat_jersey.albedo_color = Color.WHITE

	# Toggle two-tone vertical stripe overlays cleanly when using classic solid mode
	var use_vert: bool = (pat_id == "stripes") and not is_gk
	if _stripe_horiz_mi != null:
		_stripe_horiz_mi.visible = (pat_id == "solid") and not is_gk
	if _stripe_vert_l_mi != null:
		_stripe_vert_l_mi.visible = use_vert
	if _stripe_vert_r_mi != null:
		_stripe_vert_r_mi.visible = use_vert

	if _l_glove_mi != null:
		_l_glove_mi.visible = is_gk
	if _r_glove_mi != null:
		_r_glove_mi.visible = is_gk
	if _captain_band_mi != null:
		_captain_band_mi.visible = is_captain and not is_gk

	# Back jersey number (波衫背號)
	if _back_num_label != null:
		if jersey_num > 0:
			_back_num_label.text = str(jersey_num)
			_back_num_label.modulate = Color(0.08, 0.10, 0.16, 1.0) if lum > 0.74 else Color(1.0, 0.98, 0.92, 1.0)
			_back_num_label.outline_modulate = Color(0.98, 0.98, 1.0, 0.95) if lum > 0.74 else Color(0.04, 0.06, 0.12, 0.98)
			_back_num_label.visible = true
		else:
			_back_num_label.visible = false

	# Deterministic varied hair color, pro football boots & SEGA Sakatsuku RTW sculpted face
	var h_val: int = absi(p_name.hash()) if not p_name.is_empty() else (get_instance_id() % 97)
	var boot_palette: Array[Color] = [
		Color(0.09, 0.10, 0.13, 1.0), # Classic carbon black
		Color(0.92, 0.94, 0.98, 1.0), # Pearl white
		Color(0.88, 0.16, 0.18, 1.0), # Crimson striker
		Color(0.12, 0.68, 0.96, 1.0), # Electric cyan
		Color(0.96, 0.76, 0.14, 1.0), # Golden star
	]
	if _mat_boot != null:
		_mat_boot.albedo_color = boot_palette[(h_val / 2) % boot_palette.size()]

	var h_roll: int = h_val % 10
	var hair_idx: int = 0
	if h_roll <= 4:
		hair_idx = 0
	elif h_roll <= 7:
		hair_idx = 1
	elif h_roll == 8:
		hair_idx = 2
	else:
		hair_idx = 3
	_mat_hair.albedo_color = HAIR_PALETTE[hair_idx].lightened(0.14)

	if _mat_face != null:
		var face_keys: Array[String] = [
			"face_jp_young",
			"face_jp_fierce",
			"face_jp_young",
			"face_euro_young",
			"face_euro_veteran",
			"face_latin_star",
			"face_african_star",
		]
		# Match East Asian vs foreign names cleanly when name is available
		var fkey: String = face_keys[(h_val / 7) % face_keys.size()]
		if not p_name.is_empty():
			if p_name.contains("・") or p_name.contains("迪") or p_name.contains("巴") or p_name.contains("朗") or p_name.contains("馬") or p_name.contains("韋") or p_name.contains("施") or p_name.contains("柏") or p_name.contains("古") or p_name.contains("法"):
				var intl_keys: Array[String] = ["face_euro_young", "face_euro_veteran", "face_latin_star", "face_african_star"]
				fkey = intl_keys[(h_val / 5) % intl_keys.size()]
			else:
				var jp_keys: Array[String] = ["face_jp_young", "face_jp_fierce"]
				fkey = jp_keys[(h_val / 3) % jp_keys.size()]
		var f_tex: Texture2D = RTWHeadBuilder.get_face_texture(fkey)
		if f_tex != null:
			_mat_face.albedo_texture = f_tex
			_mat_face.albedo_color = Color(0.88, 0.85, 0.82, 1.0)
		if _mat_skin != null:
			if f_tex != null:
				_mat_skin.albedo_texture = f_tex
				_mat_skin.uv1_scale = Vector3(0.001, 0.001, 0.001)
				_mat_skin.uv1_offset = Vector3(0.02, 0.02, 0.0)
				_mat_skin.albedo_color = Color(0.86, 0.83, 0.80, 1.0)
			else:
				_mat_skin.albedo_color = RTWHeadBuilder.get_base_skin_color(fkey).darkened(0.08)

	set_label_text(p_name, show_label and not p_name.is_empty())


func set_selected(sel: bool) -> void:
	_ensure_built()
	_is_selected = sel
	if _select_ring != null:
		_select_ring.visible = sel
		if sel:
			_select_ring.scale = Vector3.ONE


func set_overhead_ui_scale(ui_scale: float) -> void:
	_ensure_built()
	_overhead_ui_scale = clampf(ui_scale, 0.65, 2.2)
	var extra_y: float = (_overhead_ui_scale - 1.0) * 0.28
	if _name_label != null:
		_name_label.pixel_size = 0.0105 * _overhead_ui_scale
		_name_label.position.y = 2.26 + extra_y
	if _label_border_mi != null:
		_label_border_mi.position.y = 2.26 + extra_y
	if _label_bg_mi != null:
		_label_bg_mi.position.y = 2.26 + extra_y
	if _stamina_bg_mi != null:
		_stamina_bg_mi.position.y = 2.00 + extra_y * 0.65
		_stamina_bg_mi.scale = Vector3(1.18 * _overhead_ui_scale, 0.24 * _overhead_ui_scale, 1.0)
	if _stamina_fill_mi != null:
		_stamina_fill_mi.position.y = 2.00 + extra_y * 0.65
	if _card_badge_mi != null:
		_card_badge_mi.position.y = 2.58 + extra_y * 1.25
		_card_badge_mi.scale = Vector3(0.24 * _overhead_ui_scale, 0.52 * _overhead_ui_scale, 1.0)


func set_label_text(txt: String, show: bool) -> void:
	_ensure_built()
	if _name_label == null:
		return
	var vis: bool = show and not txt.is_empty()
	_name_label.text = txt
	_name_label.visible = vis
	if _label_border_mi != null and _label_bg_mi != null:
		_label_border_mi.visible = vis
		_label_bg_mi.visible = vis
		if vis:
			# Dynamically size crisp black-box white-frame pill around CJK / ASCII text
			var w: float = clampf(float(txt.length()) * 0.25 + 0.36, 0.78, 3.4) * _overhead_ui_scale
			_label_border_mi.scale = Vector3(w + 0.08 * _overhead_ui_scale, 1.16 * _overhead_ui_scale, 1.0)
			_label_bg_mi.scale = Vector3(w, 1.0 * _overhead_ui_scale, 1.0)
	if not vis:
		if _stamina_bg_mi != null:
			_stamina_bg_mi.visible = false
		if _stamina_fill_mi != null:
			_stamina_fill_mi.visible = false
		if _card_badge_mi != null:
			_card_badge_mi.visible = false


func set_match_hud(p_name: String, show_name: bool, stamina_ratio: float, yellow_cards: int, is_sent_off: bool) -> void:
	_ensure_built()
	if is_sent_off:
		visible = false
		return
	visible = true
	set_label_text(p_name, show_name)
	if _stamina_bg_mi != null and _stamina_fill_mi != null:
		_stamina_bg_mi.visible = show_name
		_stamina_fill_mi.visible = show_name
		if show_name:
			var r: float = clampf(stamina_ratio, 0.04, 1.0)
			_stamina_fill_mi.scale = Vector3(1.12 * r * _overhead_ui_scale, 0.16 * _overhead_ui_scale, 1.0)
			if r >= 0.60:
				_mat_stamina_fill.albedo_color = Color(0.22, 0.92, 0.38, 0.98)
			elif r >= 0.35:
				_mat_stamina_fill.albedo_color = Color(0.98, 0.78, 0.16, 0.98)
			else:
				_mat_stamina_fill.albedo_color = Color(0.96, 0.24, 0.20, 0.98)
	if _card_badge_mi != null:
		var has_card: bool = show_name and (yellow_cards > 0 or is_sent_off)
		_card_badge_mi.visible = has_card
		if has_card:
			_mat_card_badge.albedo_color = Color(0.96, 0.20, 0.16, 1.0) if (is_sent_off or yellow_cards >= 2) else Color(0.98, 0.86, 0.12, 1.0)


func set_formation_role_tint(role: String) -> void:
	_ensure_built()
	var c: Color = Color(0.14, 0.72, 0.34, 1.0)
	if role == "GK":
		c = Color(0.98, 0.80, 0.10, 1.0)
	elif role == "DF":
		c = Color(0.14, 0.50, 0.96, 1.0)
	elif role == "FW":
		c = Color(0.94, 0.24, 0.16, 1.0)
	if _mat_jersey != null:
		_mat_jersey.albedo_color = c
	if _mat_stripe != null:
		_mat_stripe.albedo_color = c.lightened(0.28)


func show_dual_stat_bars(atk_ratio: float, def_ratio: float) -> void:
	_ensure_built()
	if _stat_bar_root == null or _stat_bar_fill == null:
		return
	if atk_ratio < 0.0 and def_ratio < 0.0:
		_stat_bar_root.visible = false
		return
	var ar: float = clampf(atk_ratio, 0.08, 1.0)
	var dr: float = clampf(def_ratio, 0.08, 1.0)
	_stat_bar_root.visible = true
	_stat_bar_root.scale = Vector3(1.16, 1.22, 1.16)
	var bar_full_h: float = 1.42
	_stat_bar_fill.scale = Vector3(1.0, ar, 1.0)
	_stat_bar_fill.position = Vector3(-0.115, 0.07 + bar_full_h * ar * 0.5, 0.0)
	_mat_bar_fill.albedo_color = Color(1.0, 0.34, 0.16, 1.0) if ar >= 0.72 else Color(0.94, 0.26, 0.18, 1.0)
	if _stat_bar_def_fill != null:
		_stat_bar_def_fill.scale = Vector3(1.0, dr, 1.0)
		_stat_bar_def_fill.position = Vector3(0.115, 0.07 + bar_full_h * dr * 0.5, 0.0)
		_mat_bar_def_fill.albedo_color = Color(0.24, 0.78, 1.0, 1.0) if dr >= 0.72 else Color(0.16, 0.56, 0.96, 1.0)


func show_stat_bar(ratio: float) -> void:
	if ratio < 0.0:
		show_dual_stat_bars(-1.0, -1.0)
	else:
		show_dual_stat_bars(ratio, ratio)


func hide_stat_bar() -> void:
	show_dual_stat_bars(-1.0, -1.0)


func get_dribble_phase() -> float:
	return _run_phase


func animate_move(delta: float, speed_norm: float, is_dribbling: bool = false, is_gk_ready: bool = false) -> void:
	_ensure_built()
	var dt: float = minf(delta, 0.05)
	var target_spd: float = clampf(speed_norm, 0.0, 1.6)
	_smooth_spd = lerpf(_smooth_spd, target_spd, clampf(dt * 10.5, 0.0, 1.0))
	var spd: float = _smooth_spd

	# Compute smooth angular turn velocity for natural corner banking lean!
	var yaw_diff: float = wrapf(rotation.y - _prev_yaw, -PI, PI)
	_prev_yaw = rotation.y
	var raw_bank: float = clampf((yaw_diff / maxf(dt, 0.008)) * 0.055 * clampf(spd, 0.0, 1.1), -0.26, 0.26)
	_turn_bank = lerpf(_turn_bank, raw_bank, clampf(dt * 9.0, 0.0, 1.0))

	if _dive_timer > 0.0 or _celebrate_timer > 0.0 or _action_timer > 0.0:
		return

	var blend: float = clampf(dt * 13.0, 0.0, 1.0)
	if spd > 0.08:
		var cadence: float = (8.8 + spd * 6.8) * (1.14 if is_dribbling else 1.0)
		_run_phase += dt * cadence
		var stride_mag: float = clampf(spd, 0.0, 1.25)
		var hip_amp: float = stride_mag * (0.76 if is_dribbling else 0.92)
		var s_l: float = sin(_run_phase)
		var s_r: float = -s_l
		# Pelvis vertical bounce: slight dip on foot strike, springy lift on push-off
		var pelvis_y: float = -0.045 * stride_mag + absf(sin(_run_phase)) * 0.11 * minf(stride_mag, 1.0)
		if is_dribbling:
			pelvis_y -= 0.045
		_body_root.position.y = lerpf(_body_root.position.y, pelvis_y, blend)
		# Forward athletic acceleration lean + corner banking lean
		var fwd_lean: float = (0.16 + 0.10 * minf(stride_mag, 1.0)) + (0.08 if is_dribbling else 0.0)
		_body_root.rotation.x = lerpf(_body_root.rotation.x, fwd_lean * 0.45, blend)
		_body_root.rotation.z = lerpf(_body_root.rotation.z, _turn_bank + s_l * 0.035 * stride_mag, blend)
		_body_root.rotation.y = lerpf(_body_root.rotation.y, -s_l * 0.10 * stride_mag, blend)

		# Upper torso leans forward and counter-twists smoothly opposite to hips!
		if _upper_body != null:
			_upper_body.rotation.x = lerpf(_upper_body.rotation.x, fwd_lean * 0.58, blend)
			_upper_body.rotation.y = lerpf(_upper_body.rotation.y, s_l * 0.22 * stride_mag, blend)
			_upper_body.rotation.z = lerpf(_upper_body.rotation.z, -_turn_bank * 0.35, blend)

		# Legs: asymmetric forward swing + real knee bend (tucks back on recovery, straightens on plant!)
		# In Godot +Z forward, negative X rotation lifts thigh forward, positive X bends shin backward.
		var l_hip_x: float = -s_l * hip_amp + 0.06 * stride_mag
		var r_hip_x: float = -s_r * hip_amp + 0.06 * stride_mag
		_l_leg.rotation.x = lerpf(_l_leg.rotation.x, l_hip_x, clampf(dt * 18.0, 0.0, 1.0))
		_l_leg.rotation.z = lerpf(_l_leg.rotation.z, 0.03, blend)
		# Knee flexes most when leg swings backward & transitions forward (0.18..1.25 rad)
		var l_knee_flex: float = clampf(0.18 + maxf(0.0, -cos(_run_phase - 0.55)) * 1.08 * minf(stride_mag, 1.15), 0.12, 1.32)
		var r_knee_flex: float = clampf(0.18 + maxf(0.0, cos(_run_phase - 0.55)) * 1.08 * minf(stride_mag, 1.15), 0.12, 1.32)
		if _l_knee != null:
			_l_knee.rotation.x = lerpf(_l_knee.rotation.x, l_knee_flex, clampf(dt * 18.0, 0.0, 1.0))
		if _kick_timer <= 0.0:
			_r_leg.rotation.x = lerpf(_r_leg.rotation.x, r_hip_x, clampf(dt * 18.0, 0.0, 1.0))
			_r_leg.rotation.z = lerpf(_r_leg.rotation.z, -0.03, blend)
			if _r_knee != null:
				_r_knee.rotation.x = lerpf(_r_knee.rotation.x, r_knee_flex, clampf(dt * 18.0, 0.0, 1.0))

		# Arms: opposite counter-swing with realistic bent elbows (~65-95 deg forward bend)
		var arm_amp: float = stride_mag * (0.68 if is_dribbling else 0.85)
		_l_arm.rotation.x = lerpf(_l_arm.rotation.x, s_l * arm_amp - 0.12, clampf(dt * 16.0, 0.0, 1.0))
		_r_arm.rotation.x = lerpf(_r_arm.rotation.x, s_r * arm_amp - 0.12, clampf(dt * 16.0, 0.0, 1.0))
		var arm_spread: float = 0.24 if is_dribbling else 0.15
		_l_arm.rotation.z = lerpf(_l_arm.rotation.z, arm_spread + absf(_turn_bank) * 0.4, blend)
		_r_arm.rotation.z = lerpf(_r_arm.rotation.z, -arm_spread - absf(_turn_bank) * 0.4, blend)
		if _l_elbow != null:
			_l_elbow.rotation.x = lerpf(_l_elbow.rotation.x, -0.95 - maxf(0.0, -s_l) * 0.35 * minf(stride_mag, 1.0), blend)
		if _r_elbow != null:
			_r_elbow.rotation.x = lerpf(_r_elbow.rotation.x, -0.95 - maxf(0.0, -s_r) * 0.35 * minf(stride_mag, 1.0), blend)
	else:
		# Athletic idle: GK ready crouch OR natural footballer breathing/weight-shift stance
		_run_phase += dt * (3.1 if (is_gk_ready or _is_gk_actor) else 2.2)
		var idle_t: float = clampf(dt * 8.5, 0.0, 1.0)
		var breath: float = sin(_run_phase + float(get_instance_id() % 11))
		if is_gk_ready or _is_gk_actor:
			# Authentic goalkeeper ready-set crouch (knees bent, hands poised forward!)
			_body_root.position.y = lerpf(_body_root.position.y, -0.14 + breath * 0.025, idle_t)
			_body_root.rotation.x = lerpf(_body_root.rotation.x, 0.12, idle_t)
			_body_root.rotation.z = lerpf(_body_root.rotation.z, sin(_run_phase * 0.7) * 0.03, idle_t)
			_body_root.rotation.y = lerpf(_body_root.rotation.y, 0.0, idle_t)
			if _upper_body != null:
				_upper_body.rotation = _upper_body.rotation.lerp(Vector3(0.20, 0.0, 0.0), idle_t)
			_l_leg.rotation = _l_leg.rotation.lerp(Vector3(-0.34, 0.0, 0.14), idle_t)
			if _kick_timer <= 0.0:
				_r_leg.rotation = _r_leg.rotation.lerp(Vector3(-0.34, 0.0, -0.14), idle_t)
			if _l_knee != null:
				_l_knee.rotation.x = lerpf(_l_knee.rotation.x, 0.58, idle_t)
			if _r_knee != null and _kick_timer <= 0.0:
				_r_knee.rotation.x = lerpf(_r_knee.rotation.x, 0.58, idle_t)
			_l_arm.rotation = _l_arm.rotation.lerp(Vector3(-0.55, 0.0, 0.34), idle_t)
			_r_arm.rotation = _r_arm.rotation.lerp(Vector3(-0.55, 0.0, -0.34), idle_t)
			if _l_elbow != null:
				_l_elbow.rotation.x = lerpf(_l_elbow.rotation.x, -0.92, idle_t)
			if _r_elbow != null:
				_r_elbow.rotation.x = lerpf(_r_elbow.rotation.x, -0.92, idle_t)
		else:
			# Relaxed athletic ready stance (subtle knee flex, breathing chest, weight shift)
			var shift: float = sin(_run_phase * 0.55 + float(get_instance_id() % 7)) * 0.025
			_body_root.position.y = lerpf(_body_root.position.y, -0.025 + breath * 0.015, idle_t)
			_body_root.rotation = _body_root.rotation.lerp(Vector3(0.03, shift * 2.0, shift), idle_t)
			if _upper_body != null:
				_upper_body.rotation = _upper_body.rotation.lerp(Vector3(0.04 + breath * 0.015, -shift * 1.6, 0.0), idle_t)
			_l_leg.rotation = _l_leg.rotation.lerp(Vector3(-0.08, 0.0, 0.05), idle_t)
			if _kick_timer <= 0.0:
				_r_leg.rotation = _r_leg.rotation.lerp(Vector3(-0.06, 0.0, -0.05), idle_t)
			if _l_knee != null:
				_l_knee.rotation.x = lerpf(_l_knee.rotation.x, 0.14, idle_t)
			if _r_knee != null and _kick_timer <= 0.0:
				_r_knee.rotation.x = lerpf(_r_knee.rotation.x, 0.12, idle_t)
			_l_arm.rotation = _l_arm.rotation.lerp(Vector3(0.06 + breath * 0.03, 0.0, 0.10), idle_t)
			_r_arm.rotation = _r_arm.rotation.lerp(Vector3(0.06 - breath * 0.03, 0.0, -0.10), idle_t)
			if _l_elbow != null:
				_l_elbow.rotation.x = lerpf(_l_elbow.rotation.x, -0.26, idle_t)
			if _r_elbow != null:
				_r_elbow.rotation.x = lerpf(_r_elbow.rotation.x, -0.26, idle_t)


func trigger_kick() -> void:
	_ensure_built()
	_kick_timer = _kick_duration


func trigger_trap() -> void:
	_ensure_built()
	if _dive_timer > 0.0 or _celebrate_timer > 0.0 or _action_timer > 0.0:
		return
	_action_type = "trap"
	_action_duration = 0.34
	_action_timer = _action_duration


func trigger_header() -> void:
	_ensure_built()
	_action_type = "header"
	_action_duration = 0.72
	_action_timer = _action_duration


func trigger_header_clearance() -> void:
	_ensure_built()
	_action_type = "header_clear"
	_action_duration = 0.75
	_action_timer = _action_duration


func trigger_volley() -> void:
	_ensure_built()
	_action_type = "volley"
	_action_duration = 0.78
	_action_timer = _action_duration


func trigger_power_shot() -> void:
	_ensure_built()
	_action_type = "power_shot"
	_action_duration = 0.68
	_action_timer = _action_duration


func trigger_slide_tackle() -> void:
	_ensure_built()
	_action_type = "slide_tackle"
	_action_duration = 0.80
	_action_timer = _action_duration


func trigger_dive(dir_z: float) -> void:
	_ensure_built()
	_dive_timer = _dive_duration
	_dive_dir = 1.0 if dir_z >= 0.0 else -1.0


func trigger_celebrate() -> void:
	_ensure_built()
	_celebrate_timer = _celebrate_duration
	_celebrate_style = (int(Time.get_ticks_msec() / 137) + absi(get_instance_id())) % 3


func trigger_hikari_aura() -> void:
	_ensure_built()
	_hikari_timer = _hikari_duration
	if _hikari_ring != null:
		_hikari_ring.visible = true
		_hikari_ring.position = Vector3(0.0, 0.14, 0.0)
		_hikari_ring.scale = Vector3(0.75, 1.0, 0.75)
	if _hikari_particles != null and _hikari_particles.is_inside_tree():
		_hikari_particles.restart()
		_hikari_particles.emitting = true


func _process(delta: float) -> void:
	if not _built:
		return
	var dt: float = minf(delta, 0.05)

	# Keep grounded shadow responsive to jump height
	if _shadow_disc != null and _body_root != null:
		var lift: float = maxf(0.0, _body_root.position.y)
		var sh_sc: float = clampf(1.0 - lift * 0.28, 0.56, 1.05)
		_shadow_disc.scale = Vector3(1.12 * sh_sc, 1.0, 0.88 * sh_sc)

	if _is_selected and _select_ring != null and _select_ring.visible:
		_select_phase += dt * 4.2
		var s: float = 1.0 + sin(_select_phase) * 0.11
		_select_ring.scale = Vector3(s, 1.0, s)
		_select_ring.rotate_y(dt * 1.8)

	if _hikari_timer > 0.0:
		_hikari_timer = maxf(0.0, _hikari_timer - dt)
		var prog: float = 1.0 - (_hikari_timer / _hikari_duration)
		var rs: float = 0.75 + prog * 2.5
		_hikari_ring.scale = Vector3(rs, 1.0, rs)
		_hikari_ring.position.y = 0.14 + prog * 1.35
		_hikari_ring.rotate_y(dt * 5.2)
		_mat_hikari_ring.albedo_color = Color(1.0, 0.90, 0.22, clampf(1.0 - prog * 0.92, 0.0, 1.0))
		_hikari_ring.visible = _hikari_timer > 0.0
	elif _hikari_ring != null and _hikari_ring.visible:
		_hikari_ring.visible = false

	if _dive_timer > 0.0:
		_dive_timer = maxf(0.0, _dive_timer - dt)
		var p_d: float = clampf(1.0 - (_dive_timer / _dive_duration), 0.0, 1.0)
		var dive_fac: float = sin(p_d * PI)
		var smooth_end: float = clampf((1.0 - p_d) * 3.8, 0.0, 1.0)
		var env: float = dive_fac * smooth_end if p_d > 0.72 else dive_fac
		_body_root.position.y = env * 0.56
		_body_root.rotation.z = _dive_dir * env * 1.38
		_body_root.rotation.x = 0.08 * env
		if _upper_body != null:
			_upper_body.rotation = Vector3(-0.18 * env, _dive_dir * 0.24 * env, _dive_dir * 0.16 * env)
		_l_arm.rotation = Vector3(-2.35 * env, 0.0, -0.25 * env)
		_r_arm.rotation = Vector3(-2.35 * env, 0.0, 0.25 * env)
		if _l_elbow != null:
			_l_elbow.rotation.x = -0.15 * env
		if _r_elbow != null:
			_r_elbow.rotation.x = -0.15 * env
		_l_leg.rotation.x = 0.28 * env
		_r_leg.rotation.x = -0.22 * env
		if _l_knee != null:
			_l_knee.rotation.x = 0.42 * env
		if _r_knee != null:
			_r_knee.rotation.x = 0.28 * env
		return

	if _celebrate_timer > 0.0:
		_celebrate_timer = maxf(0.0, _celebrate_timer - dt)
		var p_c: float = clampf(1.0 - (_celebrate_timer / _celebrate_duration), 0.0, 1.0)
		var fade_out: float = clampf((1.0 - p_c) * 4.5, 0.0, 1.0)
		if _celebrate_style == 0:
			# 滑跪揮拳慶祝 (Knee slide + double fist pump!)
			var slide_env: float = sin(minf(p_c * 1.35, 1.0) * PI) * fade_out
			_body_root.position.y = lerpf(0.0, -0.34, slide_env)
			_body_root.rotation = Vector3(-0.26 * slide_env, 0.0, 0.0)
			if _upper_body != null:
				_upper_body.rotation = Vector3(-0.22 * slide_env, sin(p_c * 14.0) * 0.18 * slide_env, 0.0)
			_l_leg.rotation.x = -0.78 * slide_env
			_r_leg.rotation.x = -0.78 * slide_env
			if _l_knee != null:
				_l_knee.rotation.x = 1.65 * slide_env
			if _r_knee != null:
				_r_knee.rotation.x = 1.65 * slide_env
			var pump: float = absf(sin(p_c * 18.0))
			_l_arm.rotation = Vector3(-2.1 * slide_env + pump * 0.45, 0.0, 0.48 * slide_env)
			_r_arm.rotation = Vector3(-2.1 * slide_env + pump * 0.45, 0.0, -0.48 * slide_env)
			if _l_elbow != null:
				_l_elbow.rotation.x = -1.15 * slide_env
			if _r_elbow != null:
				_r_elbow.rotation.x = -1.15 * slide_env
		elif _celebrate_style == 1:
			# 展翅飛機狂奔慶祝 (Airplane arms sprint!)
			var run_c: float = p_c * 14.0
			_body_root.position.y = absf(sin(run_c)) * 0.18 * fade_out
			_body_root.rotation = Vector3(0.18 * fade_out, 0.0, sin(run_c * 0.5) * 0.16 * fade_out)
			if _upper_body != null:
				_upper_body.rotation = Vector3(0.14 * fade_out, 0.0, sin(run_c * 0.5) * 0.12 * fade_out)
			_l_arm.rotation = Vector3(-0.15 * fade_out, 0.0, 1.38 * fade_out)
			_r_arm.rotation = Vector3(-0.15 * fade_out, 0.0, -1.38 * fade_out)
			if _l_elbow != null:
				_l_elbow.rotation.x = -0.15 * fade_out
			if _r_elbow != null:
				_r_elbow.rotation.x = -0.15 * fade_out
			_l_leg.rotation.x = sin(run_c) * 0.85 * fade_out
			_r_leg.rotation.x = -sin(run_c) * 0.85 * fade_out
			if _l_knee != null:
				_l_knee.rotation.x = maxf(0.15, -cos(run_c) * 0.95) * fade_out
			if _r_knee != null:
				_r_knee.rotation.x = maxf(0.15, cos(run_c) * 0.95) * fade_out
		else:
			# 騰空躍起雙拳振臂 (Jumping fist punch!)
			var bounce: float = absf(sin(_celebrate_timer * 8.5)) * fade_out
			_body_root.position.y = bounce * 0.56
			_body_root.rotation = Vector3(-0.08 * fade_out, sin(_celebrate_timer * 6.0) * 0.18 * fade_out, sin(_celebrate_timer * 8.5) * 0.10 * fade_out)
			if _upper_body != null:
				_upper_body.rotation = Vector3(-0.12 * bounce, 0.0, 0.0)
			_l_arm.rotation = Vector3(-2.55 * fade_out, 0.0, 0.36 * fade_out)
			_r_arm.rotation = Vector3(-2.55 * fade_out, 0.0, -0.36 * fade_out)
			if _l_elbow != null:
				_l_elbow.rotation.x = -0.55 * fade_out
			if _r_elbow != null:
				_r_elbow.rotation.x = -0.55 * fade_out
			_l_leg.rotation.x = -bounce * 0.45
			_r_leg.rotation.x = bounce * 0.35
			if _l_knee != null:
				_l_knee.rotation.x = bounce * 0.85
			if _r_knee != null:
				_r_knee.rotation.x = bounce * 0.65
		return

	if _action_timer > 0.0:
		_action_timer = maxf(0.0, _action_timer - dt)
		var ap: float = clampf(1.0 - (_action_timer / maxf(0.01, _action_duration)), 0.0, 1.0)
		var arc: float = sin(ap * PI)
		if _action_type == "header" or _action_type == "header_clear":
			# 騰空跳起反弓蓄力＋甩頭攻門 / 高空頭槌解圍！
			var leap_h: float = 1.05 if _action_type == "header_clear" else 0.92
			_body_root.position.y = arc * leap_h
			var whip: float = lerpf(-0.42, 0.54, clampf((ap - 0.30) / 0.28, 0.0, 1.0)) if ap < 0.72 else lerpf(0.54, 0.0, (ap - 0.72) / 0.28)
			_body_root.rotation.x = whip * 0.45
			_body_root.rotation.z = (0.16 if _action_type == "header_clear" else -0.10) * arc
			if _upper_body != null:
				_upper_body.rotation = Vector3(whip * 0.72, -0.22 * arc if ap < 0.45 else 0.26 * arc, 0.0)
			if _head_node != null:
				_head_node.rotation.x = whip * 0.55
			_l_arm.rotation = Vector3(-0.35 * arc, 0.0, 0.92 * arc)
			_r_arm.rotation = Vector3(-0.35 * arc, 0.0, -0.92 * arc)
			if _l_elbow != null:
				_l_elbow.rotation.x = -0.82 * arc
			if _r_elbow != null:
				_r_elbow.rotation.x = -0.82 * arc
			_l_leg.rotation.x = 0.32 * arc
			_r_leg.rotation.x = -0.26 * arc
			if _l_knee != null:
				_l_knee.rotation.x = 0.95 * arc
			if _r_knee != null:
				_r_knee.rotation.x = 0.78 * arc
		elif _action_type == "volley":
			# 凌空側身窩利抽射（屈膝蓄力＋爆抽伸直！）
			_body_root.position.y = arc * 0.74
			_body_root.rotation.z = -0.78 * arc
			_body_root.rotation.x = -0.34 * arc
			if _upper_body != null:
				_upper_body.rotation = Vector3(-0.22 * arc, lerpf(0.45, -0.52, clampf((ap - 0.22) / 0.40, 0.0, 1.0)) * arc, -0.18 * arc)
			var swing: float = lerpf(1.08, -1.65, clampf((ap - 0.24) / 0.34, 0.0, 1.0)) if ap < 0.70 else lerpf(-1.65, 0.0, (ap - 0.70) / 0.30)
			_r_leg.rotation.x = swing
			if _r_knee != null:
				_r_knee.rotation.x = lerpf(1.25, 0.08, clampf((ap - 0.24) / 0.34, 0.0, 1.0)) * arc
			_l_leg.rotation.x = 0.48 * arc
			if _l_knee != null:
				_l_knee.rotation.x = 0.85 * arc
			_l_arm.rotation = Vector3(-0.45 * arc, 0.0, 1.12 * arc)
			_r_arm.rotation = Vector3(0.35 * arc, 0.0, -0.95 * arc)
			if _l_elbow != null:
				_l_elbow.rotation.x = -0.65 * arc
			if _r_elbow != null:
				_r_elbow.rotation.x = -0.55 * arc
		elif _action_type == "power_shot":
			# 禁區外大腳拉弓勁射（拉腿屈膝→上身扭轉爆射→跟進擺腿！）
			_body_root.position.y = arc * 0.14
			var p_ang: float = 0.0
			var knee_ang: float = 0.15
			var twist_y: float = 0.0
			if ap < 0.34:
				var wp: float = ap / 0.34
				p_ang = wp * 1.38
				knee_ang = wp * 1.35
				twist_y = -0.45 * wp
				_body_root.rotation.x = -0.14 * wp
			elif ap < 0.64:
				var sp2: float = (ap - 0.34) / 0.30
				p_ang = lerpf(1.38, -1.58, sp2)
				knee_ang = lerpf(1.35, 0.08, sp2)
				twist_y = lerpf(-0.45, 0.52, sp2)
				_body_root.rotation.x = lerpf(-0.14, 0.24, sp2)
			else:
				var rp2: float = (ap - 0.64) / 0.36
				p_ang = lerpf(-1.58, 0.0, rp2)
				knee_ang = lerpf(0.08, 0.15, rp2)
				twist_y = lerpf(0.52, 0.0, rp2)
				_body_root.rotation.x = lerpf(0.24, 0.0, rp2)
			if _upper_body != null:
				_upper_body.rotation = Vector3(_body_root.rotation.x * 0.6, twist_y, -0.18 * arc)
			_r_leg.rotation.x = p_ang
			if _r_knee != null:
				_r_knee.rotation.x = knee_ang
			_l_leg.rotation.x = -0.28 * arc
			if _l_knee != null:
				_l_knee.rotation.x = 0.42 * arc
			_l_arm.rotation = Vector3(-0.98 * arc, 0.0, 0.68 * arc)
			_r_arm.rotation = Vector3(0.68 * arc, 0.0, -0.35 * arc)
			if _l_elbow != null:
				_l_elbow.rotation.x = -0.78 * arc
			if _r_elbow != null:
				_r_elbow.rotation.x = -0.62 * arc
		elif _action_type == "slide_tackle":
			# 低身貼草皮飛剷攔截（前腿伸直掃球＋後腿屈膝貼地！）
			var slide_env: float = sin(clampf(ap * 1.12, 0.0, 1.0) * PI)
			_body_root.position.y = lerpf(0.0, -0.56, slide_env)
			_body_root.rotation = Vector3(-1.14 * slide_env, 0.20 * slide_env, 0.26 * slide_env)
			if _upper_body != null:
				_upper_body.rotation = Vector3(0.28 * slide_env, -0.25 * slide_env, 0.0)
			_r_leg.rotation.x = -1.28 * slide_env
			if _r_knee != null:
				_r_knee.rotation.x = 0.12 * slide_env
			_l_leg.rotation.x = 0.45 * slide_env
			if _l_knee != null:
				_l_knee.rotation.x = 1.48 * slide_env
			_l_arm.rotation = Vector3(0.55 * slide_env, 0.0, 0.72 * slide_env)
			_r_arm.rotation = Vector3(-0.45 * slide_env, 0.0, -0.58 * slide_env)
			if _l_elbow != null:
				_l_elbow.rotation.x = -0.65 * slide_env
			if _r_elbow != null:
				_r_elbow.rotation.x = -0.55 * slide_env
		elif _action_type == "trap":
			# 停波卸力反應（收腹屈膝＋腳背輕卸來球，接波更自然流暢！）
			_body_root.position.y = -0.10 * arc
			_body_root.rotation = Vector3(-0.14 * arc, 0.12 * arc, -0.06 * arc)
			if _upper_body != null:
				_upper_body.rotation = Vector3(-0.16 * arc, -0.14 * arc, 0.0)
			_r_leg.rotation.x = -0.62 * arc
			if _r_knee != null:
				_r_knee.rotation.x = 0.85 * arc
			_l_leg.rotation.x = 0.14 * arc
			if _l_knee != null:
				_l_knee.rotation.x = 0.36 * arc
			_l_arm.rotation = Vector3(-0.22 * arc, 0.0, 0.42 * arc)
			_r_arm.rotation = Vector3(-0.22 * arc, 0.0, -0.42 * arc)
		if _action_timer <= 0.0:
			_action_type = ""
		return

	if _kick_timer > 0.0:
		_kick_timer = maxf(0.0, _kick_timer - dt)
		var p: float = 1.0 - (_kick_timer / _kick_duration)
		var kick_angle: float = 0.0
		var knee_bend: float = 0.15
		var torso_twist: float = 0.0
		if p < 0.30:
			var wp2: float = p / 0.30
			kick_angle = wp2 * 0.96
			knee_bend = wp2 * 1.18
			torso_twist = -0.32 * wp2
		elif p < 0.65:
			var sp: float = (p - 0.30) / 0.35
			kick_angle = lerpf(0.96, -1.32, sp)
			knee_bend = lerpf(1.18, 0.10, sp)
			torso_twist = lerpf(-0.32, 0.38, sp)
		else:
			var rp: float = (p - 0.65) / 0.35
			kick_angle = lerpf(-1.32, 0.0, rp)
			knee_bend = lerpf(0.10, 0.15, rp)
			torso_twist = lerpf(0.38, 0.0, rp)
		_r_leg.rotation.x = kick_angle
		if _r_knee != null:
			_r_knee.rotation.x = knee_bend
		if _upper_body != null:
			_upper_body.rotation.y = lerpf(_upper_body.rotation.y, torso_twist, 0.45)
			_upper_body.rotation.x = lerpf(_upper_body.rotation.x, -0.10 * sin(p * PI), 0.35)
		_l_arm.rotation.z = lerpf(_l_arm.rotation.z, 0.55 * sin(p * PI) + 0.14, 0.35)
	elif _head_node != null:
		_idle_phase += dt
		_head_node.rotation.y = lerpf(_head_node.rotation.y, sin(_idle_phase * 1.35 + float(get_instance_id() % 17)) * 0.14, clampf(dt * 6.0, 0.0, 1.0))
		_head_node.rotation.x = lerpf(_head_node.rotation.x, sin(_idle_phase * 2.1) * 0.04, clampf(dt * 6.0, 0.0, 1.0))
