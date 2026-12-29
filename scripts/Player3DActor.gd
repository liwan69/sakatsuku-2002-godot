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
static var _mesh_torso: BoxMesh
static var _mesh_stripe_horiz: BoxMesh
static var _mesh_stripe_vert: BoxMesh
static var _mesh_collar: BoxMesh
static var _mesh_shorts: BoxMesh
static var _mesh_neck: CylinderMesh
static var _mesh_head: SphereMesh
static var _mesh_hair: SphereMesh
static var _mesh_sleeve: BoxMesh
static var _mesh_forearm: BoxMesh
static var _mesh_glove: BoxMesh
static var _mesh_thigh: BoxMesh
static var _mesh_sock_cuff: BoxMesh
static var _mesh_sock: BoxMesh
static var _mesh_boot: BoxMesh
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

# Articulated 3D hierarchy
var _shadow_disc: MeshInstance3D
var _body_root: Node3D
var _head_node: Node3D
var _l_arm: Node3D
var _r_arm: Node3D
var _l_leg: Node3D
var _r_leg: Node3D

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
var _head_mi: MeshInstance3D
var _hair_mi: MeshInstance3D

var _mat_jersey: StandardMaterial3D
var _mat_stripe: StandardMaterial3D
var _mat_shorts: StandardMaterial3D
var _mat_face: StandardMaterial3D
var _mat_hair: StandardMaterial3D
var _mat_select_ring: StandardMaterial3D
var _mat_hikari_ring: StandardMaterial3D
var _mat_bar_fill: StandardMaterial3D

# VFX, Selection, Overhead Nameplate & Vertical Formation Stat Bar
var _select_ring: MeshInstance3D
var _hikari_ring: MeshInstance3D
var _hikari_particles: CPUParticles3D
var _name_label: Label3D
var _label_border_mi: MeshInstance3D
var _label_bg_mi: MeshInstance3D
var _stat_bar_root: Node3D
var _stat_bar_fill: MeshInstance3D

# Animation runtime state
var _is_selected: bool = false
var _select_phase: float = 0.0
var _run_phase: float = 0.0
var _kick_timer: float = 0.0
var _kick_duration: float = 0.36
var _dive_timer: float = 0.0
var _dive_duration: float = 0.85
var _dive_dir: float = 1.0
var _celebrate_timer: float = 0.0
var _celebrate_duration: float = 1.75
var _hikari_timer: float = 0.0
var _hikari_duration: float = 1.55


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

	# Athletic Sakatsuku 2002 footballer proportions (~1.82m)
	_mesh_torso = BoxMesh.new()
	_mesh_torso.size = Vector3(0.46, 0.52, 0.25)

	_mesh_stripe_horiz = BoxMesh.new()
	_mesh_stripe_horiz.size = Vector3(0.48, 0.12, 0.27)

	_mesh_stripe_vert = BoxMesh.new()
	_mesh_stripe_vert.size = Vector3(0.11, 0.525, 0.268)

	_mesh_collar = BoxMesh.new()
	_mesh_collar.size = Vector3(0.22, 0.075, 0.20)

	_mesh_shorts = BoxMesh.new()
	_mesh_shorts.size = Vector3(0.44, 0.27, 0.25)

	_mesh_neck = CylinderMesh.new()
	_mesh_neck.top_radius = 0.07
	_mesh_neck.bottom_radius = 0.08
	_mesh_neck.height = 0.12
	_mesh_neck.radial_segments = 8

	_mesh_head = SphereMesh.new()
	_mesh_head.radius = 0.175
	_mesh_head.height = 0.35
	_mesh_head.radial_segments = 12
	_mesh_head.rings = 6

	_mesh_hair = SphereMesh.new()
	_mesh_hair.radius = 0.184
	_mesh_hair.height = 0.22
	_mesh_hair.radial_segments = 12
	_mesh_hair.rings = 5

	_mesh_sleeve = BoxMesh.new()
	_mesh_sleeve.size = Vector3(0.14, 0.23, 0.14)

	_mesh_forearm = BoxMesh.new()
	_mesh_forearm.size = Vector3(0.105, 0.28, 0.105)

	_mesh_glove = BoxMesh.new()
	_mesh_glove.size = Vector3(0.13, 0.12, 0.14)

	# Longer athletic legs (hip at y=0.72 -> boots cleanly at y=0.0)
	_mesh_thigh = BoxMesh.new()
	_mesh_thigh.size = Vector3(0.155, 0.25, 0.155)

	_mesh_sock_cuff = BoxMesh.new()
	_mesh_sock_cuff.size = Vector3(0.148, 0.07, 0.148)

	_mesh_sock = BoxMesh.new()
	_mesh_sock.size = Vector3(0.135, 0.33, 0.135)

	_mesh_boot = BoxMesh.new()
	_mesh_boot.size = Vector3(0.145, 0.10, 0.24)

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

	# Vertical 3D Formation Stat Bar meshes (white frame + dark blue track + glowing blue fill)
	_mesh_bar_frame = BoxMesh.new()
	_mesh_bar_frame.size = Vector3(0.24, 1.66, 0.12)

	_mesh_bar_bg = BoxMesh.new()
	_mesh_bar_bg.size = Vector3(0.17, 1.56, 0.14)

	_mesh_bar_fill = BoxMesh.new()
	_mesh_bar_fill.size = Vector3(0.14, 1.50, 0.16)

	# Shared materials
	_mat_shadow_shared = StandardMaterial3D.new()
	_mat_shadow_shared.albedo_color = Color(0.03, 0.08, 0.03, 0.42)
	_mat_shadow_shared.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_shadow_shared.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_mat_skin_shared = StandardMaterial3D.new()
	_mat_skin_shared.albedo_color = Color(0.95, 0.77, 0.63, 1.0)
	_mat_skin_shared.roughness = 0.70

	_mat_white_shared = StandardMaterial3D.new()
	_mat_white_shared.albedo_color = Color(0.97, 0.98, 1.0, 1.0)
	_mat_white_shared.roughness = 0.62

	_mat_boot_shared = StandardMaterial3D.new()
	_mat_boot_shared.albedo_color = Color(0.10, 0.11, 0.14, 1.0)
	_mat_boot_shared.roughness = 0.42

	_mat_glove_shared = StandardMaterial3D.new()
	_mat_glove_shared.albedo_color = Color(0.98, 0.96, 0.86, 1.0)
	_mat_glove_shared.roughness = 0.55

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
	_mat_bar_bg_shared.albedo_color = Color(0.05, 0.12, 0.30, 0.92)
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
	_mat_jersey.roughness = 0.62

	_mat_stripe = StandardMaterial3D.new()
	_mat_stripe.albedo_color = Color(0.98, 0.99, 1.0, 1.0)
	_mat_stripe.roughness = 0.50

	_mat_shorts = StandardMaterial3D.new()
	_mat_shorts.albedo_color = Color(0.96, 0.97, 0.99, 1.0)
	_mat_shorts.roughness = 0.70

	_mat_hair = StandardMaterial3D.new()
	_mat_hair.albedo_color = HAIR_PALETTE[0].lightened(0.14)
	_mat_hair.roughness = 0.56
	_mat_hair.metallic = 0.06
	var h_tex: Texture2D = RTWHeadBuilder.get_hair_strand_texture()
	if h_tex != null:
		_mat_hair.albedo_texture = h_tex

	_mat_face = StandardMaterial3D.new()
	_mat_face.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	_mat_face.roughness = 0.66
	var def_face_tex: Texture2D = RTWHeadBuilder.get_face_texture("face_jp_young")
	if def_face_tex != null:
		_mat_face.albedo_texture = def_face_tex
	else:
		_mat_face.albedo_color = Color(0.95, 0.78, 0.64, 1.0)

	_mat_bar_fill = StandardMaterial3D.new()
	_mat_bar_fill.albedo_color = Color(0.18, 0.72, 1.0, 1.0)
	_mat_bar_fill.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Realistic grounded turf shadow oval disc (Y = 0.02)
	_shadow_disc = MeshInstance3D.new()
	_shadow_disc.name = "GroundShadowDisc"
	_shadow_disc.mesh = _mesh_shadow
	_shadow_disc.material_override = _mat_shadow_shared
	_shadow_disc.position = Vector3(0.0, 0.02, 0.0)
	_shadow_disc.scale = Vector3(1.12, 1.0, 0.88)
	add_child(_shadow_disc)

	# Articulated Body Root (~1.82m athletic footballer silhouette)
	_body_root = Node3D.new()
	_body_root.name = "BodyRoot"
	add_child(_body_root)

	# --- LEGS (hip pivot y = 0.72 -> boots rest cleanly on y = 0.0) ---
	_l_leg = _build_leg("LeftLeg", -0.125)
	_r_leg = _build_leg("RightLeg", 0.125)

	# --- SHORTS ---
	_shorts_mi = MeshInstance3D.new()
	_shorts_mi.name = "Shorts"
	_shorts_mi.mesh = _mesh_shorts
	_shorts_mi.material_override = _mat_shorts
	_shorts_mi.position = Vector3(0.0, 0.85, 0.0)
	_body_root.add_child(_shorts_mi)

	# --- JERSEY TORSO + HORIZONTAL/VERTICAL STRIPE OPTIONS + WHITE COLLAR ---
	_torso_mi = MeshInstance3D.new()
	_torso_mi.name = "Torso"
	_torso_mi.mesh = _mesh_torso
	_torso_mi.material_override = _mat_jersey
	_torso_mi.position = Vector3(0.0, 1.24, 0.0)
	_body_root.add_child(_torso_mi)

	_stripe_horiz_mi = MeshInstance3D.new()
	_stripe_horiz_mi.name = "ChestStripe"
	_stripe_horiz_mi.mesh = _mesh_stripe_horiz
	_stripe_horiz_mi.material_override = _mat_stripe
	_stripe_horiz_mi.position = Vector3(0.0, 1.27, 0.0)
	_body_root.add_child(_stripe_horiz_mi)

	_stripe_vert_l_mi = MeshInstance3D.new()
	_stripe_vert_l_mi.name = "VertStripeL"
	_stripe_vert_l_mi.mesh = _mesh_stripe_vert
	_stripe_vert_l_mi.material_override = _mat_stripe
	_stripe_vert_l_mi.position = Vector3(-0.11, 1.24, 0.0)
	_stripe_vert_l_mi.visible = false
	_body_root.add_child(_stripe_vert_l_mi)

	_stripe_vert_r_mi = MeshInstance3D.new()
	_stripe_vert_r_mi.name = "VertStripeR"
	_stripe_vert_r_mi.mesh = _mesh_stripe_vert
	_stripe_vert_r_mi.material_override = _mat_stripe
	_stripe_vert_r_mi.position = Vector3(0.11, 1.24, 0.0)
	_stripe_vert_r_mi.visible = false
	_body_root.add_child(_stripe_vert_r_mi)

	var collar_mi: MeshInstance3D = MeshInstance3D.new()
	collar_mi.name = "WhiteCollar"
	collar_mi.mesh = _mesh_collar
	collar_mi.material_override = _mat_white_shared
	collar_mi.position = Vector3(0.0, 1.51, 0.0)
	_body_root.add_child(collar_mi)

	# --- ARMS (natural athletic shoulder pivot y = 1.43) ---
	_l_arm = _build_arm("LeftArm", -0.30, true)
	_r_arm = _build_arm("RightArm", 0.30, false)

	# --- NECK + SCULPTED SEGA SAKATSUKU RTW 3D HEAD + SILKY HAIR ---
	var neck_mi: MeshInstance3D = MeshInstance3D.new()
	neck_mi.name = "Neck"
	neck_mi.mesh = _mesh_neck
	neck_mi.material_override = _mat_skin_shared
	neck_mi.position = Vector3(0.0, 1.54, 0.0)
	_body_root.add_child(neck_mi)

	_head_node = Node3D.new()
	_head_node.name = "HeadNode"
	_head_node.position = Vector3(0.0, 1.72, 0.0)
	_body_root.add_child(_head_node)

	_head_mi = MeshInstance3D.new()
	_head_mi.name = "HeadMesh"
	_head_mi.mesh = RTWHeadBuilder.get_sculpted_head_mesh(false)
	_head_mi.scale = Vector3(0.68, 0.68, 0.68)
	_head_mi.material_override = _mat_face
	_head_node.add_child(_head_mi)

	_hair_mi = MeshInstance3D.new()
	_hair_mi.name = "HairCap"
	_hair_mi.mesh = _mesh_hair
	_hair_mi.material_override = _mat_hair
	_hair_mi.position = Vector3(0.0, 0.095, -0.042)
	_hair_mi.scale = Vector3(1.18, 1.18, 1.18)
	_head_node.add_child(_hair_mi)

	var bangs_mi: MeshInstance3D = MeshInstance3D.new()
	bangs_mi.name = "HairBangs"
	bangs_mi.mesh = _mesh_hair
	bangs_mi.material_override = _mat_hair
	bangs_mi.position = Vector3(0.0, 0.145, 0.085)
	bangs_mi.scale = Vector3(0.95, 0.62, 0.65)
	bangs_mi.rotation_degrees = Vector3(24.0, 0.0, 0.0)
	_head_node.add_child(bangs_mi)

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

	# --- VERTICAL 3D FORMATION STAT BAR (White Frame + Blue Track + Glowing Fill) ---
	_stat_bar_root = Node3D.new()
	_stat_bar_root.name = "StatBar3D"
	# Positioned beside player's right side when viewed from behind our goal (+Z side when facing +X)
	_stat_bar_root.position = Vector3(-0.62, 0.08, 0.0)
	_stat_bar_root.visible = false
	add_child(_stat_bar_root)

	var frame_mi: MeshInstance3D = MeshInstance3D.new()
	frame_mi.mesh = _mesh_bar_frame
	frame_mi.material_override = _mat_bar_frame_shared
	frame_mi.position = Vector3(0.0, 0.83, 0.0)
	_stat_bar_root.add_child(frame_mi)

	var bg_mi: MeshInstance3D = MeshInstance3D.new()
	bg_mi.mesh = _mesh_bar_bg
	bg_mi.material_override = _mat_bar_bg_shared
	bg_mi.position = Vector3(0.0, 0.83, 0.0)
	_stat_bar_root.add_child(bg_mi)

	_stat_bar_fill = MeshInstance3D.new()
	_stat_bar_fill.name = "BarFill"
	_stat_bar_fill.mesh = _mesh_bar_fill
	_stat_bar_fill.material_override = _mat_bar_fill
	_stat_bar_fill.position = Vector3(0.0, 0.83, 0.0)
	_stat_bar_root.add_child(_stat_bar_fill)


func _build_arm(arm_name: String, x_offset: float, is_left: bool) -> Node3D:
	var arm_pivot: Node3D = Node3D.new()
	arm_pivot.name = arm_name
	arm_pivot.position = Vector3(x_offset, 1.43, 0.0)
	_body_root.add_child(arm_pivot)

	var sleeve_mi: MeshInstance3D = MeshInstance3D.new()
	sleeve_mi.mesh = _mesh_sleeve
	sleeve_mi.material_override = _mat_jersey
	sleeve_mi.position = Vector3(0.0, -0.10, 0.0)
	arm_pivot.add_child(sleeve_mi)

	var forearm_mi: MeshInstance3D = MeshInstance3D.new()
	forearm_mi.mesh = _mesh_forearm
	forearm_mi.material_override = _mat_skin_shared
	forearm_mi.position = Vector3(0.0, -0.34, 0.0)
	arm_pivot.add_child(forearm_mi)

	var glove_mi: MeshInstance3D = MeshInstance3D.new()
	glove_mi.mesh = _mesh_glove
	glove_mi.material_override = _mat_glove_shared
	glove_mi.position = Vector3(0.0, -0.49, 0.01)
	glove_mi.visible = false
	arm_pivot.add_child(glove_mi)

	if is_left:
		_l_sleeve_mi = sleeve_mi
		_l_glove_mi = glove_mi
	else:
		_r_sleeve_mi = sleeve_mi
		_r_glove_mi = glove_mi

	return arm_pivot


func _build_leg(leg_name: String, x_offset: float) -> Node3D:
	var leg_pivot: Node3D = Node3D.new()
	leg_pivot.name = leg_name
	leg_pivot.position = Vector3(x_offset, 0.72, 0.0)
	_body_root.add_child(leg_pivot)

	var thigh_mi: MeshInstance3D = MeshInstance3D.new()
	thigh_mi.mesh = _mesh_thigh
	thigh_mi.material_override = _mat_skin_shared
	thigh_mi.position = Vector3(0.0, -0.125, 0.0)
	leg_pivot.add_child(thigh_mi)

	# Club-colored sock top trim cuff (Sakatsuku football sock detail)
	var cuff_mi: MeshInstance3D = MeshInstance3D.new()
	cuff_mi.mesh = _mesh_sock_cuff
	cuff_mi.material_override = _mat_jersey
	cuff_mi.position = Vector3(0.0, -0.275, 0.0)
	leg_pivot.add_child(cuff_mi)
	if x_offset < 0.0:
		_l_sock_cuff_mi = cuff_mi
	else:
		_r_sock_cuff_mi = cuff_mi

	var sock_mi: MeshInstance3D = MeshInstance3D.new()
	sock_mi.mesh = _mesh_sock
	sock_mi.material_override = _mat_white_shared
	sock_mi.position = Vector3(0.0, -0.465, 0.0)
	leg_pivot.add_child(sock_mi)

	var boot_mi: MeshInstance3D = MeshInstance3D.new()
	boot_mi.mesh = _mesh_boot
	boot_mi.material_override = _mat_boot_shared
	boot_mi.position = Vector3(0.0, -0.67, 0.04)
	leg_pivot.add_child(boot_mi)

	return leg_pivot


func configure(
	jersey_col: Color,
	shorts_col: Color,
	is_gk: bool = false,
	p_name: String = "",
	show_label: bool = false,
	vertical_stripes: bool = false
) -> void:
	_ensure_built()

	_mat_jersey.albedo_color = jersey_col
	_mat_shorts.albedo_color = shorts_col

	var lum: float = jersey_col.r * 0.299 + jersey_col.g * 0.587 + jersey_col.b * 0.114
	if is_gk:
		_mat_stripe.albedo_color = Color(0.10, 0.14, 0.22, 1.0) if lum > 0.55 else Color(1.0, 0.95, 0.45, 1.0)
	else:
		_mat_stripe.albedo_color = Color(0.10, 0.18, 0.36, 1.0) if lum > 0.72 else Color(0.98, 0.99, 1.0, 1.0)

	# Toggle two-tone vertical stripe jersey vs classic J-League chest band
	var use_vert: bool = vertical_stripes and not is_gk
	if _stripe_horiz_mi != null:
		_stripe_horiz_mi.visible = not use_vert
	if _stripe_vert_l_mi != null:
		_stripe_vert_l_mi.visible = use_vert
	if _stripe_vert_r_mi != null:
		_stripe_vert_r_mi.visible = use_vert

	if _l_glove_mi != null:
		_l_glove_mi.visible = is_gk
	if _r_glove_mi != null:
		_r_glove_mi.visible = is_gk

	# Deterministic varied hair color & SEGA Sakatsuku RTW sculpted face from player name
	var h_val: int = absi(p_name.hash()) if not p_name.is_empty() else (get_instance_id() % 97)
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
			_mat_face.albedo_color = Color(1.0, 1.0, 1.0, 1.0)

	set_label_text(p_name, show_label and not p_name.is_empty())


func set_selected(sel: bool) -> void:
	_ensure_built()
	_is_selected = sel
	if _select_ring != null:
		_select_ring.visible = sel
		if sel:
			_select_ring.scale = Vector3.ONE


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
			var w: float = clampf(float(txt.length()) * 0.25 + 0.36, 0.78, 3.4)
			_label_border_mi.scale = Vector3(w + 0.08, 1.16, 1.0)
			_label_bg_mi.scale = Vector3(w, 1.0, 1.0)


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


func show_stat_bar(ratio: float) -> void:
	_ensure_built()
	if _stat_bar_root == null or _stat_bar_fill == null:
		return
	if ratio < 0.0:
		_stat_bar_root.visible = false
		return
	var r: float = clampf(ratio, 0.08, 1.0)
	_stat_bar_root.visible = true
	_stat_bar_root.scale = Vector3(1.18, 1.24, 1.18)
	var bar_full_h: float = 1.50
	_stat_bar_fill.scale = Vector3(1.0, r, 1.0)
	_stat_bar_fill.position = Vector3(0.0, 0.08 + bar_full_h * r * 0.5, 0.0)
	if r >= 0.78:
		_mat_bar_fill.albedo_color = Color(0.42, 0.96, 1.0, 1.0)
	elif r >= 0.55:
		_mat_bar_fill.albedo_color = Color(0.22, 0.76, 1.0, 1.0)
	else:
		_mat_bar_fill.albedo_color = Color(0.30, 0.58, 0.96, 1.0)


func hide_stat_bar() -> void:
	show_stat_bar(-1.0)


func animate_move(delta: float, speed_norm: float) -> void:
	_ensure_built()
	var dt: float = minf(delta, 0.05)
	var spd: float = clampf(speed_norm, 0.0, 1.6)

	if _dive_timer > 0.0 or _celebrate_timer > 0.0:
		return

	if spd > 0.06:
		_run_phase += dt * (8.2 + spd * 7.8)
		var amp: float = clampf(spd, 0.0, 1.2) * 0.84
		var bob: float = absf(sin(_run_phase)) * 0.14 * clampf(spd, 0.0, 1.0)
		_body_root.position.y = lerpf(_body_root.position.y, bob, clampf(dt * 15.0, 0.0, 1.0))
		_body_root.rotation.x = lerpf(_body_root.rotation.x, 0.14 * clampf(spd, 0.0, 1.0), clampf(dt * 12.0, 0.0, 1.0))
		_body_root.rotation.z = lerpf(_body_root.rotation.z, sin(_run_phase) * 0.05 * clampf(spd, 0.0, 1.0), clampf(dt * 12.0, 0.0, 1.0))

		_l_leg.rotation.x = sin(_run_phase) * amp
		if _kick_timer <= 0.0:
			_r_leg.rotation.x = -sin(_run_phase) * amp
		_l_arm.rotation.x = -sin(_run_phase) * amp * 0.92
		_r_arm.rotation.x = sin(_run_phase) * amp * 0.92
		_l_arm.rotation.z = lerpf(_l_arm.rotation.z, 0.10, clampf(dt * 10.0, 0.0, 1.0))
		_r_arm.rotation.z = lerpf(_r_arm.rotation.z, -0.10, clampf(dt * 10.0, 0.0, 1.0))
	else:
		_run_phase += dt * 2.4
		var idle_t: float = clampf(dt * 10.0, 0.0, 1.0)
		_body_root.position.y = lerpf(_body_root.position.y, sin(_run_phase) * 0.02, idle_t)
		_body_root.rotation.x = lerpf(_body_root.rotation.x, 0.0, idle_t)
		_body_root.rotation.z = lerpf(_body_root.rotation.z, 0.0, idle_t)
		_l_leg.rotation.x = lerpf(_l_leg.rotation.x, 0.0, idle_t)
		if _kick_timer <= 0.0:
			_r_leg.rotation.x = lerpf(_r_leg.rotation.x, 0.0, idle_t)
		_l_arm.rotation.x = lerpf(_l_arm.rotation.x, 0.0, idle_t)
		_r_arm.rotation.x = lerpf(_r_arm.rotation.x, 0.0, idle_t)
		_l_arm.rotation.z = lerpf(_l_arm.rotation.z, 0.06, idle_t)
		_r_arm.rotation.z = lerpf(_r_arm.rotation.z, -0.06, idle_t)


func trigger_kick() -> void:
	_ensure_built()
	_kick_timer = _kick_duration


func trigger_dive(dir_z: float) -> void:
	_ensure_built()
	_dive_timer = _dive_duration
	_dive_dir = 1.0 if dir_z >= 0.0 else -1.0


func trigger_celebrate() -> void:
	_ensure_built()
	_celebrate_timer = _celebrate_duration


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
		var dive_fac: float = sin(clampf(_dive_timer / _dive_duration, 0.0, 1.0) * PI)
		_body_root.position.y = dive_fac * 0.58
		_body_root.rotation.z = _dive_dir * dive_fac * 1.32
		_body_root.rotation.x = 0.0
		_l_arm.rotation.x = -2.2 * dive_fac
		_r_arm.rotation.x = -2.2 * dive_fac
		_l_arm.rotation.z = -0.35 * dive_fac
		_r_arm.rotation.z = 0.35 * dive_fac
		_l_leg.rotation.x = 0.25 * dive_fac
		_r_leg.rotation.x = -0.25 * dive_fac
		if _dive_timer <= 0.0:
			_body_root.position.y = 0.0
			_body_root.rotation = Vector3.ZERO
		return

	if _celebrate_timer > 0.0:
		_celebrate_timer = maxf(0.0, _celebrate_timer - dt)
		var bounce: float = absf(sin(_celebrate_timer * 9.5))
		_body_root.position.y = bounce * 0.54
		_body_root.rotation.z = sin(_celebrate_timer * 9.5) * 0.12
		_body_root.rotation.x = -0.06
		_l_arm.rotation.x = -2.55
		_r_arm.rotation.x = -2.55
		_l_arm.rotation.z = 0.32
		_r_arm.rotation.z = -0.32
		_l_leg.rotation.x = -bounce * 0.35
		_r_leg.rotation.x = bounce * 0.35
		if _celebrate_timer <= 0.0:
			_body_root.position.y = 0.0
			_body_root.rotation = Vector3.ZERO
		return

	if _kick_timer > 0.0:
		_kick_timer = maxf(0.0, _kick_timer - dt)
		var p: float = 1.0 - (_kick_timer / _kick_duration)
		var kick_angle: float = 0.0
		if p < 0.30:
			kick_angle = (p / 0.30) * 0.85
		elif p < 0.65:
			var sp: float = (p - 0.30) / 0.35
			kick_angle = lerpf(0.85, -1.35, sp)
		else:
			var rp: float = (p - 0.65) / 0.35
			kick_angle = lerpf(-1.35, 0.0, rp)
		_r_leg.rotation.x = kick_angle
		_body_root.rotation.x = lerpf(_body_root.rotation.x, -0.14 * sin(p * PI), 0.35)
