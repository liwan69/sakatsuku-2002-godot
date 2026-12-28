class_name Player3DActor
extends Node3D

## High-craft articulated 3D miniature Sega Sakatsuku 2002 footballer (~1.75m tall).
## Uses shared static meshes for locked 60fps on iPhone Xogot mobile GPUs.

const FONT_PATH: String = "res://assets/fonts/hk_arcade_bold.otf"
const HAIR_PALETTE: Array[Color] = [
	Color(0.09, 0.08, 0.10, 1.0), # Jet black
	Color(0.20, 0.13, 0.08, 1.0), # Dark espresso brown
	Color(0.34, 0.21, 0.11, 1.0), # Warm chestnut brown
	Color(0.76, 0.58, 0.22, 1.0), # Golden blonde
]

# Shared static meshes across all Player3DActor instances (zero redundant GPU buffers)
static var _shared_ready: bool = false
static var _shared_font: Font = null
static var _mesh_shadow: CylinderMesh
static var _mesh_torso: BoxMesh
static var _mesh_stripe: BoxMesh
static var _mesh_collar: BoxMesh
static var _mesh_shorts: BoxMesh
static var _mesh_neck: CylinderMesh
static var _mesh_head: SphereMesh
static var _mesh_hair: SphereMesh
static var _mesh_sleeve: BoxMesh
static var _mesh_forearm: BoxMesh
static var _mesh_glove: BoxMesh
static var _mesh_thigh: BoxMesh
static var _mesh_sock: BoxMesh
static var _mesh_boot: BoxMesh
static var _mesh_select_ring: TorusMesh
static var _mesh_hikari_ring: TorusMesh
static var _mesh_spark: BoxMesh

static var _mat_shadow_shared: StandardMaterial3D
static var _mat_skin_shared: StandardMaterial3D
static var _mat_white_shared: StandardMaterial3D
static var _mat_boot_shared: StandardMaterial3D
static var _mat_glove_shared: StandardMaterial3D
static var _mat_spark_shared: StandardMaterial3D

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
var _stripe_mi: MeshInstance3D
var _shorts_mi: MeshInstance3D
var _l_sleeve_mi: MeshInstance3D
var _r_sleeve_mi: MeshInstance3D
var _l_glove_mi: MeshInstance3D
var _r_glove_mi: MeshInstance3D
var _l_thigh_cuff_mi: MeshInstance3D
var _r_thigh_cuff_mi: MeshInstance3D
var _hair_mi: MeshInstance3D

var _mat_jersey: StandardMaterial3D
var _mat_stripe: StandardMaterial3D
var _mat_shorts: StandardMaterial3D
var _mat_hair: StandardMaterial3D
var _mat_select_ring: StandardMaterial3D
var _mat_hikari_ring: StandardMaterial3D

# VFX & Selection & Floating Tag
var _select_ring: MeshInstance3D
var _hikari_ring: MeshInstance3D
var _hikari_particles: CPUParticles3D
var _name_label: Label3D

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

	_mesh_shadow = CylinderMesh.new()
	_mesh_shadow.top_radius = 0.42
	_mesh_shadow.bottom_radius = 0.42
	_mesh_shadow.height = 0.02
	_mesh_shadow.radial_segments = 12

	_mesh_torso = BoxMesh.new()
	_mesh_torso.size = Vector3(0.48, 0.50, 0.28)

	_mesh_stripe = BoxMesh.new()
	_mesh_stripe.size = Vector3(0.50, 0.13, 0.30)

	_mesh_collar = BoxMesh.new()
	_mesh_collar.size = Vector3(0.24, 0.08, 0.22)

	_mesh_shorts = BoxMesh.new()
	_mesh_shorts.size = Vector3(0.46, 0.26, 0.27)

	_mesh_neck = CylinderMesh.new()
	_mesh_neck.top_radius = 0.075
	_mesh_neck.bottom_radius = 0.085
	_mesh_neck.height = 0.12
	_mesh_neck.radial_segments = 8

	_mesh_head = SphereMesh.new()
	_mesh_head.radius = 0.19
	_mesh_head.height = 0.38
	_mesh_head.radial_segments = 12
	_mesh_head.rings = 6

	_mesh_hair = SphereMesh.new()
	_mesh_hair.radius = 0.20
	_mesh_hair.height = 0.24
	_mesh_hair.radial_segments = 12
	_mesh_hair.rings = 5

	_mesh_sleeve = BoxMesh.new()
	_mesh_sleeve.size = Vector3(0.15, 0.22, 0.15)

	_mesh_forearm = BoxMesh.new()
	_mesh_forearm.size = Vector3(0.115, 0.26, 0.115)

	_mesh_glove = BoxMesh.new()
	_mesh_glove.size = Vector3(0.135, 0.12, 0.145)

	_mesh_thigh = BoxMesh.new()
	_mesh_thigh.size = Vector3(0.165, 0.22, 0.165)

	_mesh_sock = BoxMesh.new()
	_mesh_sock.size = Vector3(0.145, 0.30, 0.145)

	_mesh_boot = BoxMesh.new()
	_mesh_boot.size = Vector3(0.155, 0.10, 0.24)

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

	_mat_shadow_shared = StandardMaterial3D.new()
	_mat_shadow_shared.albedo_color = Color(0.0, 0.0, 0.0, 0.36)
	_mat_shadow_shared.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_shadow_shared.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_mat_skin_shared = StandardMaterial3D.new()
	_mat_skin_shared.albedo_color = Color(0.95, 0.77, 0.63, 1.0)
	_mat_skin_shared.roughness = 0.70

	_mat_white_shared = StandardMaterial3D.new()
	_mat_white_shared.albedo_color = Color(0.97, 0.98, 1.0, 1.0)
	_mat_white_shared.roughness = 0.62

	_mat_boot_shared = StandardMaterial3D.new()
	_mat_boot_shared.albedo_color = Color(0.11, 0.12, 0.15, 1.0)
	_mat_boot_shared.roughness = 0.45

	_mat_glove_shared = StandardMaterial3D.new()
	_mat_glove_shared.albedo_color = Color(0.98, 0.96, 0.86, 1.0)
	_mat_glove_shared.roughness = 0.55

	_mat_spark_shared = StandardMaterial3D.new()
	_mat_spark_shared.albedo_color = Color(1.0, 0.92, 0.28, 1.0)
	_mat_spark_shared.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mesh_spark.material = _mat_spark_shared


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
	_mat_hair.albedo_color = HAIR_PALETTE[0]
	_mat_hair.roughness = 0.78

	# Grounded contact shadow disc
	_shadow_disc = MeshInstance3D.new()
	_shadow_disc.name = "ContactShadow"
	_shadow_disc.mesh = _mesh_shadow
	_shadow_disc.material_override = _mat_shadow_shared
	_shadow_disc.position = Vector3(0.0, 0.02, 0.0)
	add_child(_shadow_disc)

	# Articulated Body Root (~1.75m total height from boots y=0.0 to hair crown y=1.76)
	_body_root = Node3D.new()
	_body_root.name = "BodyRoot"
	add_child(_body_root)

	# --- LEGS (hip pivot y = 0.62 -> boots rest cleanly on y = 0.0) ---
	_l_leg = _build_leg("LeftLeg", -0.13)
	_r_leg = _build_leg("RightLeg", 0.13)

	# --- SHORTS ---
	_shorts_mi = MeshInstance3D.new()
	_shorts_mi.name = "Shorts"
	_shorts_mi.mesh = _mesh_shorts
	_shorts_mi.material_override = _mat_shorts
	_shorts_mi.position = Vector3(0.0, 0.75, 0.0)
	_body_root.add_child(_shorts_mi)

	# --- JERSEY TORSO + CHEST STRIPE + WHITE COLLAR ---
	_torso_mi = MeshInstance3D.new()
	_torso_mi.name = "Torso"
	_torso_mi.mesh = _mesh_torso
	_torso_mi.material_override = _mat_jersey
	_torso_mi.position = Vector3(0.0, 1.13, 0.0)
	_body_root.add_child(_torso_mi)

	_stripe_mi = MeshInstance3D.new()
	_stripe_mi.name = "ChestStripe"
	_stripe_mi.mesh = _mesh_stripe
	_stripe_mi.material_override = _mat_stripe
	_stripe_mi.position = Vector3(0.0, 1.16, 0.0)
	_body_root.add_child(_stripe_mi)

	var collar_mi: MeshInstance3D = MeshInstance3D.new()
	collar_mi.name = "WhiteCollar"
	collar_mi.mesh = _mesh_collar
	collar_mi.material_override = _mat_white_shared
	collar_mi.position = Vector3(0.0, 1.39, 0.0)
	_body_root.add_child(collar_mi)

	# --- ARMS (shoulder pivot y = 1.32) ---
	_l_arm = _build_arm("LeftArm", -0.32, true)
	_r_arm = _build_arm("RightArm", 0.32, false)

	# --- NECK + HEAD + HAIR CAP ---
	var neck_mi: MeshInstance3D = MeshInstance3D.new()
	neck_mi.name = "Neck"
	neck_mi.mesh = _mesh_neck
	neck_mi.material_override = _mat_skin_shared
	neck_mi.position = Vector3(0.0, 1.43, 0.0)
	_body_root.add_child(neck_mi)

	_head_node = Node3D.new()
	_head_node.name = "HeadNode"
	_head_node.position = Vector3(0.0, 1.57, 0.0)
	_body_root.add_child(_head_node)

	var head_mi: MeshInstance3D = MeshInstance3D.new()
	head_mi.name = "HeadMesh"
	head_mi.mesh = _mesh_head
	head_mi.material_override = _mat_skin_shared
	_head_node.add_child(head_mi)

	_hair_mi = MeshInstance3D.new()
	_hair_mi.name = "HairCap"
	_hair_mi.mesh = _mesh_hair
	_hair_mi.material_override = _mat_hair
	_hair_mi.position = Vector3(0.0, 0.08, -0.02)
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
	_hikari_particles.position = Vector3(0.0, 0.95, 0.0)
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

	# --- FLOATING 3D NAME / OVR / POS TAG ---
	_name_label = Label3D.new()
	_name_label.name = "NameLabel"
	_name_label.position = Vector3(0.0, 2.22, 0.0)
	_name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_name_label.font_size = 30
	_name_label.outline_size = 9
	_name_label.pixel_size = 0.011
	_name_label.modulate = Color(1.0, 0.99, 0.94, 1.0)
	_name_label.outline_modulate = Color(0.04, 0.08, 0.16, 0.96)
	if _shared_font != null:
		_name_label.font = _shared_font
	_name_label.visible = false
	add_child(_name_label)


func _build_arm(arm_name: String, x_offset: float, is_left: bool) -> Node3D:
	var arm_pivot: Node3D = Node3D.new()
	arm_pivot.name = arm_name
	arm_pivot.position = Vector3(x_offset, 1.32, 0.0)
	_body_root.add_child(arm_pivot)

	var sleeve_mi: MeshInstance3D = MeshInstance3D.new()
	sleeve_mi.mesh = _mesh_sleeve
	sleeve_mi.material_override = _mat_jersey
	sleeve_mi.position = Vector3(0.0, -0.10, 0.0)
	arm_pivot.add_child(sleeve_mi)

	var forearm_mi: MeshInstance3D = MeshInstance3D.new()
	forearm_mi.mesh = _mesh_forearm
	forearm_mi.material_override = _mat_skin_shared
	forearm_mi.position = Vector3(0.0, -0.32, 0.0)
	arm_pivot.add_child(forearm_mi)

	var glove_mi: MeshInstance3D = MeshInstance3D.new()
	glove_mi.mesh = _mesh_glove
	glove_mi.material_override = _mat_glove_shared
	glove_mi.position = Vector3(0.0, -0.46, 0.01)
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
	leg_pivot.position = Vector3(x_offset, 0.62, 0.0)
	_body_root.add_child(leg_pivot)

	# Upper thigh (skin with shorts cuff blend)
	var thigh_mi: MeshInstance3D = MeshInstance3D.new()
	thigh_mi.mesh = _mesh_thigh
	thigh_mi.material_override = _mat_skin_shared
	thigh_mi.position = Vector3(0.0, -0.11, 0.0)
	leg_pivot.add_child(thigh_mi)

	if x_offset < 0.0:
		_l_thigh_cuff_mi = thigh_mi
	else:
		_r_thigh_cuff_mi = thigh_mi

	# White football sock shin
	var sock_mi: MeshInstance3D = MeshInstance3D.new()
	sock_mi.mesh = _mesh_sock
	sock_mi.material_override = _mat_white_shared
	sock_mi.position = Vector3(0.0, -0.37, 0.0)
	leg_pivot.add_child(sock_mi)

	# Dark football boot (toes facing +Z forward)
	var boot_mi: MeshInstance3D = MeshInstance3D.new()
	boot_mi.mesh = _mesh_boot
	boot_mi.material_override = _mat_boot_shared
	boot_mi.position = Vector3(0.0, -0.57, 0.04)
	leg_pivot.add_child(boot_mi)

	return leg_pivot


func configure(
	jersey_col: Color,
	shorts_col: Color,
	is_gk: bool = false,
	p_name: String = "",
	show_label: bool = false
) -> void:
	_ensure_built()

	_mat_jersey.albedo_color = jersey_col
	_mat_shorts.albedo_color = shorts_col

	# High-contrast chest stripe (dark navy on bright kits, crisp white on dark kits)
	var lum: float = jersey_col.r * 0.299 + jersey_col.g * 0.587 + jersey_col.b * 0.114
	if is_gk:
		_mat_stripe.albedo_color = Color(0.10, 0.14, 0.22, 1.0) if lum > 0.55 else Color(1.0, 0.95, 0.45, 1.0)
	else:
		_mat_stripe.albedo_color = Color(0.10, 0.18, 0.36, 1.0) if lum > 0.72 else Color(0.98, 0.99, 1.0, 1.0)

	if _l_glove_mi != null:
		_l_glove_mi.visible = is_gk
	if _r_glove_mi != null:
		_r_glove_mi.visible = is_gk

	# Deterministic varied hair color from player name (mostly dark/brown, occasional gold!)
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
	_mat_hair.albedo_color = HAIR_PALETTE[hair_idx]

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
	_name_label.text = txt
	_name_label.visible = show and not txt.is_empty()


func animate_move(delta: float, speed_norm: float) -> void:
	_ensure_built()
	var dt: float = minf(delta, 0.05)
	var spd: float = clampf(speed_norm, 0.0, 1.6)

	# Active dive or celebration overrides locomotion pose
	if _dive_timer > 0.0 or _celebrate_timer > 0.0:
		return

	if spd > 0.06:
		_run_phase += dt * (7.5 + spd * 7.5)
		var amp: float = clampf(spd, 0.0, 1.15) * 0.76
		var bob: float = absf(sin(_run_phase)) * 0.13 * clampf(spd, 0.0, 1.0)
		_body_root.position.y = lerpf(_body_root.position.y, bob, clampf(dt * 14.0, 0.0, 1.0))
		_body_root.rotation.x = lerpf(_body_root.rotation.x, 0.08 * clampf(spd, 0.0, 1.0), clampf(dt * 10.0, 0.0, 1.0))
		_body_root.rotation.z = lerpf(_body_root.rotation.z, 0.0, clampf(dt * 10.0, 0.0, 1.0))

		_l_leg.rotation.x = sin(_run_phase) * amp
		if _kick_timer <= 0.0:
			_r_leg.rotation.x = -sin(_run_phase) * amp
		_l_arm.rotation.x = -sin(_run_phase) * amp * 0.85
		_r_arm.rotation.x = sin(_run_phase) * amp * 0.85
		_l_arm.rotation.z = lerpf(_l_arm.rotation.z, 0.08, clampf(dt * 10.0, 0.0, 1.0))
		_r_arm.rotation.z = lerpf(_r_arm.rotation.z, -0.08, clampf(dt * 10.0, 0.0, 1.0))
	else:
		# Subtle idle breathing stance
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
	if _hikari_particles != null:
		_hikari_particles.restart()
		_hikari_particles.emitting = true


func _process(delta: float) -> void:
	if not _built:
		return
	var dt: float = minf(delta, 0.05)

	# Selection ring pulse (Formation view)
	if _is_selected and _select_ring != null and _select_ring.visible:
		_select_phase += dt * 4.2
		var s: float = 1.0 + sin(_select_phase) * 0.11
		_select_ring.scale = Vector3(s, 1.0, s)
		_select_ring.rotate_y(dt * 1.8)

	# Golden Hikari expanding aura ring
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

	# Goalkeeper horizontal diving lunge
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

	# Goal celebration jump + raised arms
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

	# Snappy right-leg shooting kick overlay
	if _kick_timer > 0.0:
		_kick_timer = maxf(0.0, _kick_timer - dt)
		var p: float = 1.0 - (_kick_timer / _kick_duration)
		var kick_angle: float = 0.0
		if p < 0.30:
			# Wind back leg
			kick_angle = (p / 0.30) * 0.85
		elif p < 0.65:
			# Explosive forward strike (-X rotates forward toward +Z)
			var sp: float = (p - 0.30) / 0.35
			kick_angle = lerpf(0.85, -1.35, sp)
		else:
			# Follow-through recovery
			var rp: float = (p - 0.65) / 0.35
			kick_angle = lerpf(-1.35, 0.0, rp)
		_r_leg.rotation.x = kick_angle
		_body_root.rotation.x = lerpf(_body_root.rotation.x, -0.14 * sin(p * PI), 0.35)
