extends SubViewportContainer

## SEGA 創造球會特大號 2002 (v5.1) — 全角色即時 3D 頭像工作室 (Portrait3DControl)
## 100% 透明背景 (退地 / transparent_bg = true) + 獨立 3D 攝影棚三點光 (own_world_3d = true)：
## - 每位球員依 id / name / nat / pos / age 實時生成獨一無二嘅 3D 頭雕、髮型、膚色、眉眼表情、鬍鬚/頭帶與球衣配色！
## - 內建專屬 3D 秘書 (佐藤美咲)、3D 監督 (領隊) 及 3D 雙實況旁述員頭像，全面告別 2D 平面貼圖！
## - 支援 `animate = true` (即時呼吸轉頭 / 加盟發佈會 3D 旋轉) 及 `animate = false` (UPDATE_ONCE 零耗能列表縮圖)。

const SKIN_EAST_ASIAN: Array[Color] = [
	Color(0.95, 0.81, 0.70),
	Color(0.92, 0.76, 0.63),
	Color(0.87, 0.69, 0.55),
	Color(0.96, 0.84, 0.74),
]
const SKIN_EURO: Array[Color] = [
	Color(0.97, 0.84, 0.76),
	Color(0.93, 0.78, 0.68),
	Color(0.89, 0.72, 0.60),
]
const SKIN_SOUTH_AM: Array[Color] = [
	Color(0.86, 0.66, 0.50),
	Color(0.76, 0.54, 0.39),
	Color(0.64, 0.43, 0.30),
	Color(0.90, 0.73, 0.59),
]
const SKIN_DEEP: Array[Color] = [
	Color(0.56, 0.37, 0.26),
	Color(0.45, 0.29, 0.20),
	Color(0.68, 0.48, 0.34),
]

const HAIR_PALETTE: Array[Color] = [
	Color(0.09, 0.09, 0.11), # 曜石黑
	Color(0.20, 0.14, 0.10), # 深栗棕
	Color(0.36, 0.22, 0.13), # 暖咖啡棕
	Color(0.82, 0.67, 0.30), # J-League 2002 金髮
	Color(0.62, 0.26, 0.14), # 銅紅棕
	Color(0.14, 0.18, 0.28), # 深夜紺藍
	Color(0.76, 0.74, 0.70), # 銀白老將
	Color(0.48, 0.34, 0.19), # 淺亞麻棕
]

const EYE_PALETTE: Array[Color] = [
	Color(0.16, 0.11, 0.08),
	Color(0.26, 0.17, 0.11),
	Color(0.14, 0.30, 0.52),
	Color(0.16, 0.42, 0.28),
	Color(0.32, 0.26, 0.14),
]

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
	_vp.msaa_3d = Viewport.MSAA_2X
	var sz: Vector2i = Vector2i(
		clampi(int(round(custom_minimum_size.x * 1.5)), 96, 360),
		clampi(int(round(custom_minimum_size.y * 1.5)), 96, 360)
	)
	_vp.size = sz
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if (_animate or _celebrate_spin) else SubViewport.UPDATE_ONCE
	add_child(_vp)

	_world_root = Node3D.new()
	_vp.add_child(_world_root)

	# 獨立攝影棚三點光 (暖主光 + 冷藍青輪廓光 + 柔和底光，背景完全透明退地！)
	var env_node: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.90, 0.98)
	env.ambient_light_energy = 0.62
	env_node.environment = env
	_world_root.add_child(env_node)

	var key_light: DirectionalLight3D = DirectionalLight3D.new()
	key_light.light_color = Color(1.0, 0.96, 0.90)
	key_light.light_energy = 1.45
	key_light.rotation_degrees = Vector3(-24.0, 34.0, 0.0)
	_world_root.add_child(key_light)

	var rim_light: DirectionalLight3D = DirectionalLight3D.new()
	rim_light.light_color = Color(0.56, 0.86, 1.0)
	rim_light.light_energy = 1.05
	rim_light.rotation_degrees = Vector3(12.0, -142.0, 0.0)
	_world_root.add_child(rim_light)

	var fill_light: DirectionalLight3D = DirectionalLight3D.new()
	fill_light.light_color = Color(0.95, 0.84, 0.78)
	fill_light.light_energy = 0.42
	fill_light.rotation_degrees = Vector3(15.0, -35.0, 0.0)
	_world_root.add_child(fill_light)

	_cam = Camera3D.new()
	_cam.fov = 30.0
	_cam.position = Vector3(0.0, 0.14, 2.38)
	_cam.look_at(Vector3(0.0, 0.06, 0.0), Vector3.UP)
	_world_root.add_child(_cam)

	_rig_root = Node3D.new()
	_world_root.add_child(_rig_root)


func _process(delta: float) -> void:
	if _rig_root == null:
		return
	_time_acc += delta
	if _celebrate_spin:
		# 新球員加盟發佈會：華麗 3D 展示擺動＋微微點頭致意
		_rig_root.rotation.y = sin(_time_acc * 1.45) * 0.42
		_rig_root.position.y = sin(_time_acc * 2.6) * 0.025
		if _head_pivot != null:
			_head_pivot.rotation.x = sin(_time_acc * 2.2) * 0.05
	elif _animate:
		_rig_root.rotation.y = _base_yaw + sin(_time_acc * 1.25) * 0.14
		_rig_root.position.y = sin(_time_acc * 2.0) * 0.012
		if _head_pivot != null:
			_head_pivot.rotation.x = sin(_time_acc * 1.7 + 0.6) * 0.035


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
	_cam.position = Vector3(0.0, 0.12, 2.32)
	_cam.look_at(Vector3(0.0, 0.06, 0.0), Vector3.UP)

	var pid: int = int(p.get("id", 1))
	var pname: String = String(p.get("name", "選手"))
	var nat: String = String(p.get("nat", "日本"))
	var pos: String = String(p.get("pos", "MF"))
	var age: int = int(p.get("age", 21))
	var pers: String = String(p.get("personality", "冷靜"))

	var seed_val: int = absi((pname + "_" + str(pid) + "_" + nat).hash())
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_val

	# 依國籍挑選自然膚色
	var skin_pool: Array[Color] = SKIN_EAST_ASIAN
	if nat in ["巴西", "阿根廷", "哥倫比亞", "烏拉圭"]:
		skin_pool = SKIN_SOUTH_AM
	elif nat in ["意大利", "法國", "德國", "荷蘭", "西班牙", "英格蘭", "葡萄牙", "捷克", "克羅地亞"]:
		skin_pool = SKIN_EURO
	elif nat in ["尼日利亞", "喀麥隆", "塞內加爾", "加納"]:
		skin_pool = SKIN_DEEP
	var skin: Color = skin_pool[rng.randi() % skin_pool.size()]

	# 髮色 (日本/東亞偏黑棕與經典 J-League 2002 挑染金，歐美多金棕銅紅)
	var hair_idx: int = rng.randi() % HAIR_PALETTE.size()
	if nat == "日本" and rng.randf() < 0.62:
		hair_idx = [0, 1, 2, 3][rng.randi() % 4]
	if age >= 30 and rng.randf() < 0.35:
		hair_idx = 6
	var hair_col: Color = HAIR_PALETTE[hair_idx]

	var eye_col: Color = EYE_PALETTE[0] if nat == "日本" else EYE_PALETTE[rng.randi() % EYE_PALETTE.size()]
	var hair_style: int = rng.randi() % 8
	var brow_mood: int = 0
	if pers in ["熱血", "孤高"]:
		brow_mood = 1 # 銳利熱血眉
	elif pers in ["天才", "自信"]:
		brow_mood = 2 # 自信挑眉
	elif pers == "努力":
		brow_mood = 3 # 粗眉認真
	var has_beard: bool = (age >= 24 and rng.randf() < 0.42)
	var beard_type: int = rng.randi() % 3 # 0=下巴鬍, 1=落腮短渣, 2=八字鬍
	var has_headband: bool = (hair_style == 5) or (rng.randf() < 0.14)

	# 門將球衣與場上球員區隔
	var eff_kit: Color = kit_col
	var eff_trim: Color = accent_col
	if pos == "GK":
		eff_kit = Color(0.84, 0.56, 0.10) if kit_col.r < 0.6 else Color(0.10, 0.58, 0.44)
		eff_trim = Color(0.12, 0.16, 0.24)

	_base_yaw = rng.randf_range(-0.18, 0.18)
	_rig_root.rotation.y = _base_yaw

	_build_athletic_bust(skin, hair_col, eye_col, hair_style, brow_mood, has_beard, beard_type, has_headband, eff_kit, eff_trim, pers)
	_refresh_update_mode()


func set_secretary() -> void:
	if not _built:
		_pending_setup = func() -> void: set_secretary()
		return
	_clear_rig()
	_cam.position = Vector3(0.0, 0.14, 2.28)
	_cam.look_at(Vector3(0.0, 0.08, 0.0), Vector3.UP)
	_base_yaw = 0.08
	_rig_root.rotation.y = _base_yaw
	_build_secretary_bust()
	_refresh_update_mode()


func set_coach() -> void:
	if not _built:
		_pending_setup = func() -> void: set_coach()
		return
	_clear_rig()
	_cam.position = Vector3(0.0, 0.14, 2.30)
	_cam.look_at(Vector3(0.0, 0.07, 0.0), Vector3.UP)
	_base_yaw = -0.06
	_rig_root.rotation.y = _base_yaw
	_build_coach_bust()
	_refresh_update_mode()


func set_commentators() -> void:
	if not _built:
		_pending_setup = func() -> void: set_commentators()
		return
	_clear_rig()
	_cam.fov = 34.0
	_cam.position = Vector3(0.0, 0.12, 3.05)
	_cam.look_at(Vector3(0.0, 0.06, 0.0), Vector3.UP)
	_base_yaw = 0.0
	_rig_root.rotation.y = 0.0
	_build_commentators_duo()
	_refresh_update_mode()


# ==============================================================================
# 3D 幾何輔助與材質工廠
# ==============================================================================
func _mat(col: Color, rough: float = 0.56, metal: float = 0.0, emit: float = 0.0) -> StandardMaterial3D:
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
	sm.radial_segments = 20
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
# 1) 獨一無二球員 3D 頭雕與球衣半身像
# ==============================================================================
func _build_athletic_bust(
	skin: Color,
	hair_col: Color,
	eye_col: Color,
	hair_style: int,
	brow_mood: int,
	has_beard: bool,
	beard_type: int,
	has_headband: bool,
	kit_col: Color,
	trim_col: Color,
	pers: String
) -> void:
	var m_skin: StandardMaterial3D = _mat(skin, 0.54, 0.0)
	var m_skin_shade: StandardMaterial3D = _mat(skin.darkened(0.11), 0.58, 0.0)
	var m_hair: StandardMaterial3D = _mat(hair_col, 0.42, 0.08)
	var m_kit: StandardMaterial3D = _mat(kit_col, 0.46, 0.06)
	var m_trim: StandardMaterial3D = _mat(trim_col, 0.35, 0.25)

	# 肩膀與球衣胸口
	_add_sphere(_rig_root, 0.44, m_kit, Vector3(0.0, -0.44, -0.02), Vector3(1.18, 0.72, 0.64))
	_add_cyl(_rig_root, 0.33, 0.36, 0.38, m_kit, Vector3(0.0, -0.58, -0.02))
	# 雙肩動感飾條 + 領口 V-Trim + 胸口小球會盾徽
	_add_box(_rig_root, Vector3(0.24, 0.045, 0.14), m_trim, Vector3(-0.34, -0.26, 0.03), Vector3(0, 0, 22))
	_add_box(_rig_root, Vector3(0.24, 0.045, 0.14), m_trim, Vector3(0.34, -0.26, 0.03), Vector3(0, 0, -22))
	_add_cyl(_rig_root, 0.17, 0.19, 0.08, m_trim, Vector3(0.0, -0.22, 0.02))
	_add_box(_rig_root, Vector3(0.085, 0.10, 0.03), _mat(trim_col.lightened(0.15), 0.28, 0.45), Vector3(0.16, -0.39, 0.26), Vector3(-12, 16, 0))

	# 頸部
	_add_cyl(_rig_root, 0.125, 0.145, 0.24, m_skin_shade, Vector3(0.0, -0.14, 0.0))

	# 頭部樞紐
	_head_pivot = Node3D.new()
	_head_pivot.position = Vector3(0.0, 0.20, 0.0)
	_rig_root.add_child(_head_pivot)

	# 頭骨 + 下巴收窄 + 雙耳 + 鼻樑
	_add_sphere(_head_pivot, 0.32, m_skin, Vector3(0.0, 0.03, 0.0), Vector3(0.92, 1.07, 0.94))
	_add_sphere(_head_pivot, 0.21, m_skin, Vector3(0.0, -0.16, 0.06), Vector3(0.84, 0.80, 0.85))
	_add_sphere(_head_pivot, 0.075, m_skin_shade, Vector3(-0.295, -0.02, -0.01), Vector3(0.45, 1.05, 0.72))
	_add_sphere(_head_pivot, 0.075, m_skin_shade, Vector3(0.295, -0.02, -0.01), Vector3(0.45, 1.05, 0.72))
	_add_box(_head_pivot, Vector3(0.055, 0.11, 0.085), m_skin_shade, Vector3(0.0, -0.03, 0.285), Vector3(14, 0, 0))

	# 雙眼 (白眼鞏膜 + 虹膜 + 瞳孔 + 高光點) + 眉型
	var m_white: StandardMaterial3D = _mat(Color(0.98, 0.98, 1.0), 0.15, 0.0)
	var m_iris: StandardMaterial3D = _mat(eye_col, 0.12, 0.10)
	var m_pupil: StandardMaterial3D = _mat(Color(0.04, 0.04, 0.06), 0.08, 0.0)
	var m_glint: StandardMaterial3D = _mat(Color.WHITE, 0.05, 0.0, 0.6)
	var m_brow: StandardMaterial3D = _mat(hair_col.darkened(0.22), 0.55, 0.0)

	for side: float in [-1.0, 1.0]:
		var ex: float = side * 0.115
		_add_sphere(_head_pivot, 0.048, m_white, Vector3(ex, 0.04, 0.258), Vector3(1.12, 0.82, 0.65))
		_add_sphere(_head_pivot, 0.030, m_iris, Vector3(ex, 0.04, 0.286), Vector3(1.0, 0.98, 0.52))
		_add_sphere(_head_pivot, 0.016, m_pupil, Vector3(ex, 0.04, 0.298), Vector3(1.0, 1.0, 0.45))
		_add_sphere(_head_pivot, 0.010, m_glint, Vector3(ex + 0.011, 0.052, 0.304))
		# 眉型角度
		var b_tilt: float = -8.0 * side
		var b_thick: float = 0.024
		if brow_mood == 1:
			b_tilt = -16.0 * side
			b_thick = 0.030
		elif brow_mood == 2:
			b_tilt = 6.0 * side
		elif brow_mood == 3:
			b_tilt = -5.0 * side
			b_thick = 0.034
		_add_box(_head_pivot, Vector3(0.115, b_thick, 0.035), m_brow, Vector3(ex, 0.108, 0.275), Vector3(0, -14.0 * side, b_tilt))

	# 嘴巴表情
	var m_lip: StandardMaterial3D = _mat(Color(0.72, 0.36, 0.32), 0.42, 0.0)
	if pers in ["熱血", "天才", "自信"]:
		# 自信露齒笑
		_add_box(_head_pivot, Vector3(0.12, 0.032, 0.03), m_white, Vector3(0.0, -0.145, 0.270), Vector3(-6, 0, 0))
		_add_box(_head_pivot, Vector3(0.13, 0.016, 0.032), m_lip, Vector3(0.0, -0.162, 0.272))
	else:
		_add_box(_head_pivot, Vector3(0.11, 0.020, 0.03), m_lip, Vector3(0.0, -0.148, 0.272))

	# 鬍鬚 (24歲以上老練球員)
	if has_beard:
		var m_bd: StandardMaterial3D = _mat(hair_col.darkened(0.18), 0.72, 0.0)
		if beard_type == 0:
			_add_sphere(_head_pivot, 0.085, m_bd, Vector3(0.0, -0.22, 0.21), Vector3(1.1, 0.65, 0.75))
		elif beard_type == 1:
			_add_sphere(_head_pivot, 0.21, m_bd, Vector3(0.0, -0.16, 0.085), Vector3(0.88, 0.76, 0.86))
		else:
			_add_box(_head_pivot, Vector3(0.14, 0.025, 0.035), m_bd, Vector3(0.0, -0.115, 0.278))

	# 8 種 3D 立體髮型
	_build_player_hair(_head_pivot, m_hair, hair_style)

	# 運動頭帶
	if has_headband:
		var m_hb: StandardMaterial3D = _mat(trim_col, 0.45, 0.1)
		_add_cyl(_head_pivot, 0.315, 0.315, 0.068, m_hb, Vector3(0.0, 0.165, 0.0), Vector3(-8, 0, 0))


func _build_player_hair(head: Node3D, m_hair: StandardMaterial3D, style: int) -> void:
	# 基礎後腦髮帽
	_add_sphere(head, 0.335, m_hair, Vector3(0.0, 0.095, -0.045), Vector3(0.95, 0.96, 0.96))
	if style == 0:
		# 動漫刺蝟王牌頭
		for i: int in range(7):
			var ang: float = -0.85 + float(i) * 0.28
			_add_cyl(head, 0.015, 0.075, 0.22, m_hair, Vector3(sin(ang) * 0.18, 0.34, 0.06 + cos(ang) * 0.08), Vector3(24.0, 0.0, -ang * 42.0))
		_add_box(head, Vector3(0.28, 0.08, 0.14), m_hair, Vector3(0.0, 0.24, 0.21), Vector3(24, 0, 0))
	elif style == 1:
		# 霸氣全後梳隊長頭
		_add_sphere(head, 0.28, m_hair, Vector3(0.0, 0.24, -0.02), Vector3(1.06, 0.66, 1.12), Vector3(-18, 0, 0))
		_add_box(head, Vector3(0.07, 0.18, 0.10), m_hair, Vector3(-0.27, 0.08, 0.06))
		_add_box(head, Vector3(0.07, 0.18, 0.10), m_hair, Vector3(0.27, 0.08, 0.06))
	elif style == 2:
		# 俐落運動平頭
		_add_sphere(head, 0.318, m_hair, Vector3(0.0, 0.11, -0.015), Vector3(0.94, 0.92, 0.95))
	elif style == 3:
		# 旁分型男油頭
		_add_sphere(head, 0.25, m_hair, Vector3(-0.07, 0.25, 0.07), Vector3(1.12, 0.56, 1.05), Vector3(8, 0, 14))
		_add_sphere(head, 0.20, m_hair, Vector3(0.14, 0.22, 0.05), Vector3(0.95, 0.50, 0.95), Vector3(6, 0, -18))
	elif style == 4:
		# 蓬鬆捲髮 / 爆炸頭
		for a: int in range(10):
			var th: float = float(a) * (TAU / 10.0)
			_add_sphere(head, 0.14, m_hair, Vector3(cos(th) * 0.24, 0.24 + sin(th * 2.0) * 0.06, sin(th) * 0.20))
		_add_sphere(head, 0.22, m_hair, Vector3(0.0, 0.35, 0.0), Vector3(1.15, 0.80, 1.05))
	elif style == 5:
		# 頭帶猛將碎髮
		for i: int in range(6):
			var x0: float = -0.18 + float(i) * 0.072
			_add_cyl(head, 0.012, 0.065, 0.19, m_hair, Vector3(x0, 0.33, 0.04), Vector3(18, 0, -x0 * 110.0))
	elif style == 6:
		# 長髮紮辮 (武士 / 巴治奧馬尾)
		_add_sphere(head, 0.24, m_hair, Vector3(-0.16, 0.16, 0.08), Vector3(0.60, 1.12, 0.82))
		_add_sphere(head, 0.24, m_hair, Vector3(0.16, 0.16, 0.08), Vector3(0.60, 1.12, 0.82))
		_add_cyl(head, 0.09, 0.05, 0.42, m_hair, Vector3(0.0, -0.06, -0.32), Vector3(-22, 0, 0))
	else:
		# 層次斜瀏海新星頭
		for i: int in range(5):
			var x1: float = -0.15 + float(i) * 0.075
			_add_box(head, Vector3(0.085, 0.15, 0.07), m_hair, Vector3(x1, 0.20, 0.23), Vector3(26, 0, -10.0 + float(i) * 5.0))
		_add_sphere(head, 0.28, m_hair, Vector3(0.0, 0.24, 0.02), Vector3(1.06, 0.65, 1.04))


# ==============================================================================
# 2) 專屬 3D 秘書 (佐藤美咲 — 退地透明 3D 半身像！)
# ==============================================================================
func _build_secretary_bust() -> void:
	var m_skin: StandardMaterial3D = _mat(Color(0.98, 0.86, 0.78), 0.48, 0.0)
	var m_blush: StandardMaterial3D = _mat(Color(0.98, 0.72, 0.68), 0.55, 0.0)
	var m_hair: StandardMaterial3D = _mat(Color(0.28, 0.19, 0.14), 0.36, 0.10)
	var m_blazer: StandardMaterial3D = _mat(Color(0.15, 0.21, 0.32), 0.50, 0.05)
	var m_shirt: StandardMaterial3D = _mat(Color(0.96, 0.97, 1.0), 0.45, 0.0)
	var m_pin: StandardMaterial3D = _mat(Color(0.16, 0.78, 0.46), 0.25, 0.45, 0.18)

	# 俐落深藍西裝外套 + 白色翻領襯衫 + 翡翠球會襟章
	_add_sphere(_rig_root, 0.38, m_blazer, Vector3(0.0, -0.44, -0.02), Vector3(1.12, 0.74, 0.62))
	_add_cyl(_rig_root, 0.28, 0.31, 0.38, m_blazer, Vector3(0.0, -0.58, -0.02))
	_add_box(_rig_root, Vector3(0.17, 0.34, 0.12), m_shirt, Vector3(0.0, -0.42, 0.17))
	_add_box(_rig_root, Vector3(0.11, 0.22, 0.05), m_shirt, Vector3(-0.08, -0.27, 0.21), Vector3(0, 12, -24))
	_add_box(_rig_root, Vector3(0.11, 0.22, 0.05), m_shirt, Vector3(0.08, -0.27, 0.21), Vector3(0, -12, 24))
	_add_box(_rig_root, Vector3(0.055, 0.068, 0.025), m_pin, Vector3(0.16, -0.34, 0.25), Vector3(-10, 14, 0))
	# 手持紀錄夾板
	_add_box(_rig_root, Vector3(0.22, 0.28, 0.025), _mat(Color(0.56, 0.40, 0.25), 0.55), Vector3(0.30, -0.48, 0.26), Vector3(-12, -22, -22))
	_add_box(_rig_root, Vector3(0.18, 0.23, 0.028), m_shirt, Vector3(0.30, -0.48, 0.265), Vector3(-12, -22, -22))

	_add_cyl(_rig_root, 0.10, 0.115, 0.22, _mat(Color(0.94, 0.80, 0.72), 0.52), Vector3(0.0, -0.14, 0.0))

	_head_pivot = Node3D.new()
	_head_pivot.position = Vector3(0.0, 0.20, 0.0)
	_rig_root.add_child(_head_pivot)

	# 柔美鵝蛋臉 + 微紅臉頰
	_add_sphere(_head_pivot, 0.30, m_skin, Vector3(0.0, 0.03, 0.0), Vector3(0.90, 1.04, 0.92))
	_add_sphere(_head_pivot, 0.19, m_skin, Vector3(0.0, -0.15, 0.055), Vector3(0.80, 0.78, 0.82))
	_add_sphere(_head_pivot, 0.055, m_blush, Vector3(-0.14, -0.05, 0.235), Vector3(1.1, 0.62, 0.35))
	_add_sphere(_head_pivot, 0.055, m_blush, Vector3(0.14, -0.05, 0.235), Vector3(1.1, 0.62, 0.35))
	_add_sphere(_head_pivot, 0.032, _mat(Color(0.93, 0.78, 0.69), 0.5), Vector3(0.0, -0.03, 0.278), Vector3(0.8, 1.1, 0.8))

	# 大眼動漫明眸 + 燦爛笑容
	var m_w: StandardMaterial3D = _mat(Color.WHITE, 0.12)
	var m_ir: StandardMaterial3D = _mat(Color(0.34, 0.19, 0.11), 0.10, 0.10)
	var m_pu: StandardMaterial3D = _mat(Color(0.05, 0.04, 0.04), 0.05)
	var m_gl: StandardMaterial3D = _mat(Color.WHITE, 0.05, 0.0, 0.7)
	var m_lash: StandardMaterial3D = _mat(Color(0.14, 0.09, 0.07), 0.4)
	for s: float in [-1.0, 1.0]:
		var ex: float = s * 0.112
		_add_sphere(_head_pivot, 0.058, m_w, Vector3(ex, 0.035, 0.246), Vector3(1.08, 0.96, 0.62))
		_add_sphere(_head_pivot, 0.040, m_ir, Vector3(ex, 0.035, 0.272), Vector3(1.0, 1.02, 0.50))
		_add_sphere(_head_pivot, 0.020, m_pu, Vector3(ex, 0.035, 0.285), Vector3(1.0, 1.0, 0.45))
		_add_sphere(_head_pivot, 0.013, m_gl, Vector3(ex + 0.014, 0.052, 0.292))
		_add_box(_head_pivot, Vector3(0.12, 0.018, 0.03), m_lash, Vector3(ex, 0.088, 0.268), Vector3(0, -14.0 * s, -6.0 * s))
		_add_box(_head_pivot, Vector3(0.10, 0.014, 0.025), m_hair, Vector3(ex, 0.128, 0.260), Vector3(0, -12.0 * s, -4.0 * s))

	_add_sphere(_head_pivot, 0.052, _mat(Color(0.88, 0.44, 0.46), 0.38), Vector3(0.0, -0.145, 0.258), Vector3(1.35, 0.65, 0.52))
	_add_box(_head_pivot, Vector3(0.085, 0.018, 0.025), m_w, Vector3(0.0, -0.132, 0.274))

	# 經典栗色中長 Bob 鮑伯頭 + 斜瀏海
	_add_sphere(_head_pivot, 0.335, m_hair, Vector3(0.0, 0.09, -0.05), Vector3(0.98, 1.02, 0.98))
	_add_sphere(_head_pivot, 0.20, m_hair, Vector3(-0.26, -0.05, -0.02), Vector3(0.58, 1.48, 0.88), Vector3(0, 0, -8))
	_add_sphere(_head_pivot, 0.20, m_hair, Vector3(0.26, -0.05, -0.02), Vector3(0.58, 1.48, 0.88), Vector3(0, 0, 8))
	_add_sphere(_head_pivot, 0.28, m_hair, Vector3(0.0, -0.10, -0.19), Vector3(1.12, 1.15, 0.65))
	for i: int in range(5):
		var bx: float = -0.14 + float(i) * 0.07
		_add_box(_head_pivot, Vector3(0.08, 0.18, 0.065), m_hair, Vector3(bx, 0.20, 0.215), Vector3(24, 0, -14.0 + float(i) * 4.0))


# ==============================================================================
# 3) 專屬 3D 監督 / 領隊 (退地透明 3D 半身像！)
# ==============================================================================
func _build_coach_bust() -> void:
	var m_skin: StandardMaterial3D = _mat(Color(0.88, 0.69, 0.53), 0.56)
	var m_hair: StandardMaterial3D = _mat(Color(0.16, 0.16, 0.18), 0.45, 0.05)
	var m_suit: StandardMaterial3D = _mat(Color(0.14, 0.24, 0.42), 0.48, 0.05)
	var m_stripe: StandardMaterial3D = _mat(Color(0.92, 0.95, 1.0), 0.36)
	var m_silver: StandardMaterial3D = _mat(Color(0.84, 0.88, 0.94), 0.20, 0.85)

	# 監督運動外套 + 雙白肩條 + 高立領 + 銀色頸繩哨子！
	_add_sphere(_rig_root, 0.46, m_suit, Vector3(0.0, -0.45, -0.02), Vector3(1.22, 0.72, 0.66))
	_add_cyl(_rig_root, 0.34, 0.37, 0.38, m_suit, Vector3(0.0, -0.58, -0.02))
	_add_box(_rig_root, Vector3(0.28, 0.04, 0.14), m_stripe, Vector3(-0.36, -0.25, 0.04), Vector3(0, 0, 20))
	_add_box(_rig_root, Vector3(0.28, 0.04, 0.14), m_stripe, Vector3(0.36, -0.25, 0.04), Vector3(0, 0, -20))
	_add_cyl(_rig_root, 0.19, 0.21, 0.14, m_suit, Vector3(0.0, -0.20, 0.0))
	# 銀色哨子與頸繩
	_add_box(_rig_root, Vector3(0.02, 0.28, 0.02), m_silver, Vector3(-0.07, -0.34, 0.25), Vector3(-14, 0, -18))
	_add_box(_rig_root, Vector3(0.02, 0.28, 0.02), m_silver, Vector3(0.07, -0.34, 0.25), Vector3(-14, 0, 18))
	_add_box(_rig_root, Vector3(0.065, 0.09, 0.055), m_silver, Vector3(0.0, -0.49, 0.28))

	_add_cyl(_rig_root, 0.135, 0.155, 0.24, _mat(Color(0.80, 0.60, 0.45), 0.58), Vector3(0.0, -0.13, 0.0))

	_head_pivot = Node3D.new()
	_head_pivot.position = Vector3(0.0, 0.21, 0.0)
	_rig_root.add_child(_head_pivot)

	_add_sphere(_head_pivot, 0.325, m_skin, Vector3(0.0, 0.03, 0.0), Vector3(0.94, 1.08, 0.94))
	_add_sphere(_head_pivot, 0.22, m_skin, Vector3(0.0, -0.16, 0.06), Vector3(0.88, 0.82, 0.85))
	_add_sphere(_head_pivot, 0.075, m_skin, Vector3(-0.30, -0.02, -0.01), Vector3(0.45, 1.05, 0.72))
	_add_sphere(_head_pivot, 0.075, m_skin, Vector3(0.30, -0.02, -0.01), Vector3(0.45, 1.05, 0.72))
	_add_box(_head_pivot, Vector3(0.062, 0.12, 0.09), _mat(Color(0.82, 0.62, 0.46), 0.56), Vector3(0.0, -0.03, 0.288), Vector3(12, 0, 0))

	# 堅毅雙眼與濃眉 + 陽光鬍渣笑臉
	var m_w: StandardMaterial3D = _mat(Color.WHITE, 0.15)
	var m_ir: StandardMaterial3D = _mat(Color(0.18, 0.12, 0.08), 0.12)
	var m_gl: StandardMaterial3D = _mat(Color.WHITE, 0.05, 0.0, 0.6)
	for s: float in [-1.0, 1.0]:
		var ex: float = s * 0.118
		_add_sphere(_head_pivot, 0.048, m_w, Vector3(ex, 0.042, 0.262), Vector3(1.12, 0.78, 0.65))
		_add_sphere(_head_pivot, 0.030, m_ir, Vector3(ex, 0.042, 0.290), Vector3(1.0, 0.96, 0.50))
		_add_sphere(_head_pivot, 0.010, m_gl, Vector3(ex + 0.010, 0.052, 0.304))
		_add_box(_head_pivot, Vector3(0.13, 0.034, 0.038), m_hair, Vector3(ex, 0.112, 0.278), Vector3(0, -14.0 * s, -11.0 * s))

	_add_box(_head_pivot, Vector3(0.14, 0.032, 0.032), m_w, Vector3(0.0, -0.145, 0.274))
	_add_sphere(_head_pivot, 0.17, _mat(Color(0.68, 0.52, 0.40), 0.75), Vector3(0.0, -0.185, 0.13), Vector3(0.95, 0.64, 0.82))
	_build_player_hair(_head_pivot, m_hair, 0)


# ==============================================================================
# 4) 專屬 3D 實況雙旁述員 (配戴耳機與咪高峰，退地透明 3D！)
# ==============================================================================
func _build_commentators_duo() -> void:
	var m_jacket: StandardMaterial3D = _mat(Color(0.76, 0.66, 0.50), 0.55)
	var m_shirt: StandardMaterial3D = _mat(Color(0.96, 0.97, 1.0), 0.45)
	var m_headset: StandardMaterial3D = _mat(Color(0.12, 0.14, 0.18), 0.32, 0.35)

	for idx: int in range(2):
		var ox: float = -0.52 if idx == 0 else 0.52
		var sub: Node3D = Node3D.new()
		sub.position = Vector3(ox, 0.0, 0.0)
		sub.rotation.y = 0.14 if idx == 0 else -0.14
		_rig_root.add_child(sub)

		var skin: Color = Color(0.90, 0.73, 0.60) if idx == 0 else Color(0.94, 0.79, 0.67)
		var hcol: Color = Color(0.15, 0.14, 0.14) if idx == 0 else Color(0.24, 0.16, 0.11)
		var tie_col: Color = Color(0.16, 0.24, 0.50) if idx == 0 else Color(0.66, 0.26, 0.14)

		_add_sphere(sub, 0.38, m_jacket, Vector3(0.0, -0.44, -0.02), Vector3(1.12, 0.70, 0.60))
		_add_box(sub, Vector3(0.14, 0.28, 0.10), m_shirt, Vector3(0.0, -0.40, 0.16))
		_add_box(sub, Vector3(0.055, 0.26, 0.11), _mat(tie_col, 0.4), Vector3(0.0, -0.44, 0.175))
		_add_cyl(sub, 0.11, 0.125, 0.20, _mat(skin.darkened(0.10), 0.55), Vector3(0.0, -0.14, 0.0))

		var hd: Node3D = Node3D.new()
		hd.position = Vector3(0.0, 0.18, 0.0)
		sub.add_child(hd)
		if idx == 0:
			_head_pivot = hd

		_add_sphere(hd, 0.29, _mat(skin, 0.52), Vector3(0.0, 0.02, 0.0), Vector3(0.92, 1.05, 0.92))
		_build_player_hair(hd, _mat(hcol, 0.42), 3 if idx == 0 else 7)
		# 雙眼 + 開朗大笑
		for s: float in [-1.0, 1.0]:
			_add_sphere(hd, 0.036, _mat(Color(0.12, 0.09, 0.07), 0.15), Vector3(s * 0.10, 0.035, 0.262))
			_add_box(hd, Vector3(0.10, 0.024, 0.03), _mat(hcol, 0.5), Vector3(s * 0.10, 0.095, 0.258))
		_add_box(hd, Vector3(0.13, 0.038, 0.03), _mat(Color.WHITE, 0.15), Vector3(0.0, -0.13, 0.258))

		# 3D 廣播耳機與咪高峰
		_add_cyl(hd, 0.075, 0.075, 0.06, m_headset, Vector3(-0.29, 0.02, 0.0), Vector3(0, 0, 90))
		_add_cyl(hd, 0.075, 0.075, 0.06, m_headset, Vector3(0.29, 0.02, 0.0), Vector3(0, 0, 90))
		_add_cyl(hd, 0.305, 0.305, 0.04, m_headset, Vector3(0.0, 0.24, 0.0), Vector3(90, 0, 0))
		_add_box(hd, Vector3(0.22, 0.022, 0.022), m_headset, Vector3(0.18, -0.09, 0.24), Vector3(0, 28, 22))
		_add_sphere(hd, 0.032, m_headset, Vector3(0.07, -0.13, 0.285))
