extends SubViewportContainer

## SEGA 創造球會特大號 2002 (v5.4) — 全角色 SEGA 新創造球會 RTW 風格即時 3D 頭像工作室
## 100% 透明背景 (退地 / transparent_bg = true) + 獨立柔光攝影棚 (own_world_3d = true)：
## - 全角色（所有球員、秘書 佐藤美咲、領隊、雙實況旁述員）全面採用 RTWHeadBuilder 雕刻 3D 頭雕＋高質感繪製半寫實人面貼圖＋柔順分層髮束！
## - 採用經典《SEGA 新創造球會 RTW》2.5 頭身可愛立體比例，徹底告別積木／球體拼貼五官！

var _vp: SubViewport
var _world_root: Node3D
var _rig_root: Node3D
var _head_pivot: Node3D
var _cam: Camera3D

var _animate: bool = false
var _celebrate_spin: bool = false
var _time_acc: float = 0.0
var _base_yaw: float = 0.0
var _built: bool = false
var _pending_setup: Callable = Callable()


func _init(p_size: Vector2 = Vector2(72, 72), p_animate: bool = false) -> void:
	custom_minimum_size = p_size
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_animate = p_animate


func _ready() -> void:
	_ensure_viewport()
	if _pending_setup.is_valid():
		_pending_setup.call()
		_pending_setup = Callable()
	set_process(_animate or _celebrate_spin)


func _ensure_viewport() -> void:
	if _built:
		return
	_built = true

	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	_vp.msaa_3d = Viewport.MSAA_4X
	var sz: Vector2i = Vector2i(
		clampi(int(round(custom_minimum_size.x * 2.0)), 128, 420),
		clampi(int(round(custom_minimum_size.y * 2.0)), 128, 420)
	)
	_vp.size = sz
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if (_animate or _celebrate_spin) else SubViewport.UPDATE_ONCE
	add_child(_vp)

	_world_root = Node3D.new()
	_vp.add_child(_world_root)

	# ★ Broadcast Studio 美顏四點光＋Filmic 色調映射（令 3D 自製頭雕五官通透立體、髮絲自帶高光輪廓！）
	var env_node: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.96, 0.96, 0.99)
	env.ambient_light_energy = 0.88
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.06
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.09
	env_node.environment = env
	_world_root.add_child(env_node)

	# 1. 柔暖主光（自然提亮臉頰與眉眼）
	var key_light: DirectionalLight3D = DirectionalLight3D.new()
	key_light.light_color = Color(1.0, 0.97, 0.94)
	key_light.light_energy = 0.86
	key_light.rotation_degrees = Vector3(-16.0, 24.0, 0.0)
	_world_root.add_child(key_light)

	# 2. 柔桃下補光（柔化下巴與頸部陰影，面色健康自然）
	var fill_light: DirectionalLight3D = DirectionalLight3D.new()
	fill_light.light_color = Color(1.0, 0.91, 0.86)
	fill_light.light_energy = 0.36
	fill_light.rotation_degrees = Vector3(16.0, -28.0, 0.0)
	_world_root.add_child(fill_light)

	# 3. 寶藍體育棚側輪廓光（勾出立體肩線與髮際層次）
	var kicker_light: DirectionalLight3D = DirectionalLight3D.new()
	kicker_light.light_color = Color(0.64, 0.84, 1.0)
	kicker_light.light_energy = 0.50
	kicker_light.rotation_degrees = Vector3(8.0, -138.0, 0.0)
	_world_root.add_child(kicker_light)

	# 4. 香檳金頂背輪廓光（令頭頂髮絲帶細膩天使光圈！）
	var rim_gold: DirectionalLight3D = DirectionalLight3D.new()
	rim_gold.light_color = Color(1.0, 0.92, 0.72)
	rim_gold.light_energy = 0.56
	rim_gold.rotation_degrees = Vector3(-34.0, 152.0, 0.0)
	_world_root.add_child(rim_gold)

	# ★ 25° 人像長焦鏡頭（零廣角畸變，頭肩比例最俊朗耐看！）
	_cam = Camera3D.new()
	_cam.fov = 25.0
	_cam.look_at_from_position(Vector3(0.0, 0.14, 2.70), Vector3(0.0, 0.07, 0.0), Vector3.UP)
	_world_root.add_child(_cam)

	_rig_root = Node3D.new()
	_world_root.add_child(_rig_root)


func _process(delta: float) -> void:
	if _rig_root == null:
		return
	_time_acc += delta
	# Natural subtle blink pulse every ~3.4s (micro-scale eye region / head breath)
	var blink_mod: float = fmod(_time_acc + _base_yaw * 4.0, 3.6)
	var blink_fac: float = 1.0
	if blink_mod > 3.44 and blink_mod < 3.58:
		blink_fac = 0.965
	if _celebrate_spin:
		_rig_root.rotation.y = sin(_time_acc * 1.55) * 0.36
		_rig_root.position.y = absf(sin(_time_acc * 3.1)) * 0.026
		if _head_pivot != null:
			_head_pivot.rotation.x = -0.04 + sin(_time_acc * 2.6) * 0.055
			_head_pivot.rotation.z = sin(_time_acc * 1.5) * 0.042
			_head_pivot.scale = Vector3(1.0, blink_fac, 1.0)
	elif _animate:
		_rig_root.rotation.y = _base_yaw + sin(_time_acc * 1.05) * 0.12
		_rig_root.position.y = sin(_time_acc * 1.85) * 0.010
		if _head_pivot != null:
			_head_pivot.rotation.x = sin(_time_acc * 1.45 + 0.5) * 0.036
			_head_pivot.rotation.z = sin(_time_acc * 0.90) * 0.024
			_head_pivot.scale = Vector3(1.0, blink_fac, 1.0)


func _clear_rig() -> void:
	if _rig_root == null:
		return
	for ch: Node in _rig_root.get_children():
		ch.queue_free()
	_head_pivot = null


func _refresh_update_mode() -> void:
	if _vp != null:
		_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if (_animate or _celebrate_spin) else SubViewport.UPDATE_ONCE
	set_process(_animate or _celebrate_spin)


func set_celebrate_mode(enabled: bool) -> void:
	_celebrate_spin = enabled
	_animate = enabled
	_refresh_update_mode()


func set_player(p: Dictionary, kit_col: Color = Color("#1b4d89"), accent_col: Color = Color("#e8c468")) -> void:
	if not _built:
		_pending_setup = func() -> void: set_player(p, kit_col, accent_col)
		return
	_clear_rig()
	_cam.fov = 25.0
	_cam.look_at_from_position(Vector3(0.0, 0.13, 2.66), Vector3(0.0, 0.07, 0.0), Vector3.UP)

	var pos: String = String(p.get("pos", "MF"))
	var prof: Dictionary = RTWHeadBuilder.select_player_face_profile(p)

	var eff_kit: Color = kit_col
	var eff_trim: Color = accent_col
	if pos == "GK":
		eff_kit = Color(0.84, 0.56, 0.10) if kit_col.r < 0.6 else Color(0.10, 0.58, 0.44)
		eff_trim = Color(0.12, 0.16, 0.24)

	_base_yaw = float(prof["yaw"])
	_rig_root.rotation.y = _base_yaw

	_build_rtw_player_bust(
		String(prof["face_key"]),
		prof["skin_tint"] as Color,
		prof["skin_color"] as Color,
		int(prof["hair_style"]),
		prof["hair_col"] as Color,
		bool(prof["has_headband"]),
		eff_kit,
		eff_trim
	)
	_refresh_update_mode()


func set_secretary() -> void:
	if not _built:
		_pending_setup = func() -> void: set_secretary()
		return
	_clear_rig()
	_cam.fov = 25.0
	_cam.look_at_from_position(Vector3(0.0, 0.14, 2.62), Vector3(0.0, 0.08, 0.0), Vector3.UP)
	_base_yaw = 0.07
	_rig_root.rotation.y = _base_yaw
	_build_rtw_secretary_bust()
	_refresh_update_mode()


func set_coach() -> void:
	if not _built:
		_pending_setup = func() -> void: set_coach()
		return
	_clear_rig()
	_cam.fov = 25.0
	_cam.look_at_from_position(Vector3(0.0, 0.14, 2.64), Vector3(0.0, 0.07, 0.0), Vector3.UP)
	_base_yaw = -0.06
	_rig_root.rotation.y = _base_yaw
	_build_rtw_coach_bust()
	_refresh_update_mode()


func set_commentators() -> void:
	if not _built:
		_pending_setup = func() -> void: set_commentators()
		return
	_clear_rig()
	_cam.fov = 29.0
	_cam.look_at_from_position(Vector3(0.0, 0.14, 3.38), Vector3(0.0, 0.06, 0.0), Vector3.UP)
	_base_yaw = 0.0
	_rig_root.rotation.y = 0.0
	_build_rtw_commentators_duo()
	_refresh_update_mode()


# ==============================================================================
# 3D 幾何輔助與材質工廠
# ==============================================================================
func _mat(col: Color, rough: float = 0.54, metal: float = 0.0, emit: float = 0.0) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emit
	return m


func _add_mesh(parent: Node3D, mesh: Mesh, m: Material, pos: Vector3, scl: Vector3 = Vector3.ONE, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	mi.scale = scl
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_sphere(parent: Node3D, r: float, m: Material, pos: Vector3, scl: Vector3 = Vector3.ONE, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 18
	sm.rings = 12
	return _add_mesh(parent, sm, m, pos, scl, rot_deg)


func _add_cyl(parent: Node3D, r_top: float, r_bot: float, h: float, m: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 16
	return _add_mesh(parent, cm, m, pos, Vector3.ONE, rot_deg)


func _add_box(parent: Node3D, sz: Vector3, m: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	return _add_mesh(parent, bm, m, pos, Vector3.ONE, rot_deg)


# ==============================================================================
# 1) 球員 RTW 3D 頭雕＋球衣半身像 (2.5 頭身精緻比例！)
# ==============================================================================
func _build_rtw_player_bust(
	face_key: String,
	skin_tint: Color,
	_skin_col: Color,
	hair_style: int,
	hair_col: Color,
	has_headband: bool,
	kit_col: Color,
	trim_col: Color
) -> void:
	var m_skin_shade: StandardMaterial3D = RTWHeadBuilder.make_skin_material(face_key, skin_tint, 0.94)
	var m_kit: StandardMaterial3D = _mat(kit_col, 0.48, 0.05)
	var m_trim: StandardMaterial3D = _mat(trim_col, 0.34, 0.22)

	# 自然寫實運動員肩胸比例（流線飽滿雙肩＋雙條紋球衣細節＋立體金屬隊徽！）
	_add_sphere(_rig_root, 0.43, m_kit, Vector3(0.0, -0.44, -0.02), Vector3(1.26, 0.72, 0.64))
	_add_cyl(_rig_root, 0.33, 0.35, 0.38, m_kit, Vector3(0.0, -0.60, -0.02))
	_add_sphere(_rig_root, 0.16, m_kit, Vector3(-0.42, -0.44, -0.01), Vector3(0.92, 1.05, 0.82))
	_add_sphere(_rig_root, 0.16, m_kit, Vector3(0.42, -0.44, -0.01), Vector3(0.92, 1.05, 0.82))
	# 兩肩俐落運動裝飾線條
	_add_box(_rig_root, Vector3(0.22, 0.026, 0.065), m_trim, Vector3(-0.28, -0.25, 0.02), Vector3(0, 0, 20))
	_add_box(_rig_root, Vector3(0.22, 0.026, 0.065), m_trim, Vector3(0.28, -0.25, 0.02), Vector3(0, 0, -20))
	# 精緻圓領／V 領飾邊與金屬球會章
	var collar_torus: TorusMesh = TorusMesh.new()
	collar_torus.inner_radius = 0.108
	collar_torus.outer_radius = 0.146
	collar_torus.rings = 16
	collar_torus.ring_segments = 10
	_add_mesh(_rig_root, collar_torus, m_trim, Vector3(0.0, -0.215, 0.02), Vector3(1.04, 0.65, 1.06), Vector3(12, 0, 0))
	_add_box(_rig_root, Vector3(0.082, 0.096, 0.024), _mat(trim_col.lightened(0.18), 0.24, 0.52), Vector3(0.16, -0.40, 0.245), Vector3(-10, 14, 0))
	_add_box(_rig_root, Vector3(0.052, 0.064, 0.028), _mat(kit_col.darkened(0.22), 0.34, 0.22), Vector3(0.16, -0.40, 0.252), Vector3(-10, 14, 0))

	# 頸部（同源臉部膚色貼圖，零色差！）
	_add_cyl(_rig_root, 0.095, 0.112, 0.20, m_skin_shade, Vector3(0.0, -0.12, 0.0))

	# 寫實自然比例頭雕（縮細至 0.90，視覺清爽協調！）
	_head_pivot = Node3D.new()
	_head_pivot.position = Vector3(0.0, 0.20, 0.0)
	_head_pivot.scale = Vector3(0.90, 0.90, 0.90)
	_rig_root.add_child(_head_pivot)

	var head_node: Node3D = RTWHeadBuilder.build_rtw_head_node(face_key, hair_style, hair_col, skin_tint, has_headband, trim_col, true)
	_head_pivot.add_child(head_node)


# ==============================================================================
# 2) SEGA 新創造球會 RTW 秘書 (佐藤美咲) 專屬 3D 頭雕與炭灰西裝套裝！
# ==============================================================================
func _build_rtw_secretary_bust() -> void:
	var m_skin_shade: StandardMaterial3D = RTWHeadBuilder.make_skin_material("face_secretary", Color.WHITE, 0.95)
	var m_blazer: StandardMaterial3D = _mat(Color(0.20, 0.24, 0.34), 0.46, 0.08) # 典雅深海軍灰西裝外套
	var m_blazer_lapel: StandardMaterial3D = _mat(Color(0.14, 0.18, 0.27), 0.42, 0.12)
	var m_blouse: StandardMaterial3D = _mat(Color(0.98, 0.96, 0.91), 0.40, 0.03) # 絲質米白色內搭
	var m_pearl: StandardMaterial3D = _mat(Color(0.99, 0.97, 0.93), 0.18, 0.22)
	var m_gold: StandardMaterial3D = _mat(Color(0.98, 0.84, 0.34), 0.20, 0.78)

	# 優雅真人比例秘書西裝肩身
	_add_sphere(_rig_root, 0.37, m_blazer, Vector3(0.0, -0.45, -0.02), Vector3(1.20, 0.72, 0.60))
	_add_cyl(_rig_root, 0.27, 0.29, 0.38, m_blazer, Vector3(0.0, -0.60, -0.02))
	_add_sphere(_rig_root, 0.13, m_blazer, Vector3(-0.36, -0.45, -0.01), Vector3(0.90, 1.02, 0.78))
	_add_sphere(_rig_root, 0.13, m_blazer, Vector3(0.36, -0.45, -0.01), Vector3(0.90, 1.02, 0.78))
	# 米白內搭 V 領＋立體西裝雙翻領＋精緻珍珠項鍊
	_add_cyl(_rig_root, 0.11, 0.075, 0.28, m_blouse, Vector3(0.0, -0.39, 0.12))
	_add_box(_rig_root, Vector3(0.068, 0.25, 0.05), m_blazer_lapel, Vector3(-0.088, -0.38, 0.188), Vector3(0, 14, -16))
	_add_box(_rig_root, Vector3(0.068, 0.25, 0.05), m_blazer_lapel, Vector3(0.088, -0.38, 0.188), Vector3(0, -14, 16))
	for pi: int in range(-3, 4):
		var ang: float = float(pi) * 0.28
		var px: float = sin(ang) * 0.112
		var pz: float = cos(ang) * 0.112 + 0.015
		var py: float = -0.228 - cos(ang) * 0.016
		_add_sphere(_rig_root, 0.013, m_pearl, Vector3(px, py, pz))
	# 金色小胸針
	_add_sphere(_rig_root, 0.022, m_gold, Vector3(0.15, -0.37, 0.22))

	# 纖細頸部
	_add_cyl(_rig_root, 0.080, 0.094, 0.20, m_skin_shade, Vector3(0.0, -0.14, 0.0))

	# 自然寫實比例秘書頭雕（縮細至 0.92，頭肩比例更自然耐看！）
	_head_pivot = Node3D.new()
	_head_pivot.position = Vector3(0.0, 0.20, 0.0)
	_head_pivot.scale = Vector3(0.92, 0.92, 0.92)
	_rig_root.add_child(_head_pivot)

	var sec_hair_col: Color = Color(0.34, 0.21, 0.17) # 暖栗棕柔順秀髮
	var head_node: Node3D = RTWHeadBuilder.build_rtw_head_node("face_secretary", 99, sec_hair_col, Color.WHITE, false, Color.WHITE, true)
	_head_pivot.add_child(head_node)
	# 精緻金色耳釘
	_add_sphere(_head_pivot, 0.018, m_gold, Vector3(-0.312, -0.078, 0.015))
	_add_sphere(_head_pivot, 0.018, m_gold, Vector3(0.312, -0.078, 0.015))


# ==============================================================================
# 3) 3D 球會領隊 / 監督 (RTW 風格威嚴名帥)
# ==============================================================================
func _build_rtw_coach_bust() -> void:
	var m_skin_shade: StandardMaterial3D = RTWHeadBuilder.make_skin_material("face_coach", Color.WHITE, 0.94)
	var m_suit: StandardMaterial3D = _mat(Color(0.11, 0.16, 0.27), 0.44, 0.09)
	var m_lapel: StandardMaterial3D = _mat(Color(0.08, 0.12, 0.21), 0.40, 0.12)
	var m_shirt: StandardMaterial3D = _mat(Color(0.96, 0.97, 0.99), 0.40, 0.0)
	var m_tie: StandardMaterial3D = _mat(Color(0.76, 0.16, 0.22), 0.30, 0.16)
	var m_pin: StandardMaterial3D = _mat(Color(0.96, 0.80, 0.30), 0.20, 0.78)

	_add_sphere(_rig_root, 0.43, m_suit, Vector3(0.0, -0.45, -0.02), Vector3(1.26, 0.72, 0.64))
	_add_cyl(_rig_root, 0.33, 0.35, 0.38, m_suit, Vector3(0.0, -0.60, -0.02))
	_add_cyl(_rig_root, 0.10, 0.08, 0.28, m_shirt, Vector3(0.0, -0.40, 0.13))
	# 剪裁西裝翻領＋領帶結＋金色領襟徽章
	_add_box(_rig_root, Vector3(0.078, 0.26, 0.052), m_lapel, Vector3(-0.098, -0.39, 0.195), Vector3(0, 14, -14))
	_add_box(_rig_root, Vector3(0.078, 0.26, 0.052), m_lapel, Vector3(0.098, -0.39, 0.195), Vector3(0, -14, 14))
	_add_box(_rig_root, Vector3(0.054, 0.24, 0.045), m_tie, Vector3(0.0, -0.42, 0.21))
	_add_sphere(_rig_root, 0.036, m_tie, Vector3(0.0, -0.28, 0.205), Vector3(1.05, 0.95, 0.85))
	_add_sphere(_rig_root, 0.018, m_pin, Vector3(0.115, -0.35, 0.228))
	_add_cyl(_rig_root, 0.102, 0.118, 0.20, m_skin_shade, Vector3(0.0, -0.14, 0.0))

	_head_pivot = Node3D.new()
	_head_pivot.position = Vector3(0.0, 0.19, 0.0)
	_head_pivot.scale = Vector3(0.90, 0.90, 0.90)
	_rig_root.add_child(_head_pivot)

	var head_node: Node3D = RTWHeadBuilder.build_rtw_head_node("face_coach", 8, Color(0.28, 0.28, 0.32), Color.WHITE, false, Color.WHITE, true)
	_head_pivot.add_child(head_node)


# ==============================================================================
# 4) 3D 雙實況旁述員 (八塚實況 ＋ 解説員，RTW 風格頭雕＋耳麥)
# ==============================================================================
func _build_rtw_commentators_duo() -> void:
	var configs: Array = [
		{"x": -0.46, "face": "face_jp_young", "suit": Color(0.12, 0.22, 0.44), "tie": Color(0.86, 0.24, 0.20), "hair": Color(0.14, 0.13, 0.16), "style": 4, "yaw": 12.0},
		{"x": 0.46, "face": "face_coach", "suit": Color(0.22, 0.18, 0.26), "tie": Color(0.92, 0.72, 0.18), "hair": Color(0.32, 0.30, 0.34), "style": 8, "yaw": -12.0},
	]
	var m_mic: StandardMaterial3D = _mat(Color(0.14, 0.16, 0.20), 0.35, 0.45)

	for cfg_v: Variant in configs:
		var cfg: Dictionary = cfg_v as Dictionary
		var holder: Node3D = Node3D.new()
		holder.position = Vector3(float(cfg["x"]), -0.02, 0.0)
		holder.rotation_degrees.y = float(cfg["yaw"])
		holder.scale = Vector3(0.86, 0.86, 0.86)
		_rig_root.add_child(holder)

		var fk: String = String(cfg["face"])
		var m_sk: StandardMaterial3D = RTWHeadBuilder.make_skin_material(fk, Color.WHITE, 0.94)
		var m_st: StandardMaterial3D = _mat(cfg["suit"] as Color, 0.48, 0.06)
		var m_sh: StandardMaterial3D = _mat(Color(0.96, 0.97, 0.99), 0.45, 0.0)
		var m_ti: StandardMaterial3D = _mat(cfg["tie"] as Color, 0.35, 0.12)

		_add_sphere(holder, 0.40, m_st, Vector3(0.0, -0.44, -0.02), Vector3(1.18, 0.72, 0.62))
		_add_cyl(holder, 0.095, 0.075, 0.26, m_sh, Vector3(0.0, -0.39, 0.12))
		_add_box(holder, Vector3(0.048, 0.22, 0.042), m_ti, Vector3(0.0, -0.41, 0.20))
		_add_cyl(holder, 0.096, 0.112, 0.20, m_sk, Vector3(0.0, -0.14, 0.0))

		var hp: Node3D = Node3D.new()
		hp.position = Vector3(0.0, 0.19, 0.0)
		hp.scale = Vector3(0.90, 0.90, 0.90)
		holder.add_child(hp)
		var hn: Node3D = RTWHeadBuilder.build_rtw_head_node(fk, int(cfg["style"]), cfg["hair"] as Color, Color.WHITE, false, Color.WHITE, true)
		hp.add_child(hn)

		# 實況耳麥＋收音咪桿
		_add_box(hp, Vector3(0.065, 0.11, 0.085), m_mic, Vector3(0.32, -0.02, 0.0), Vector3(0, 0, -6))
		_add_box(hp, Vector3(0.24, 0.020, 0.020), m_mic, Vector3(0.21, -0.12, 0.22), Vector3(8, 28, -14))
		_add_sphere(hp, 0.026, _mat(Color(0.08, 0.09, 0.12), 0.7, 0.0), Vector3(0.09, -0.15, 0.32))
