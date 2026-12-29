class_name RTWHeadBuilder
extends RefCounted
## SEGA 新創造球會 (Sakatsuku RTW) 風格 3D 雕刻頭雕＋繪製面孔貼圖＋柔順分層髮束工廠 (v5.4)
## 讓全遊戲所有角色（秘書、球員、領隊、旁述員、球場 3D 球員）統一呈現高質感 3D 半寫實可愛比例人樣！

const FACE_TEX_DIR: String = "res://assets/textures/faces/"

const FACE_SKIN_COLORS: Dictionary = {
	"face_secretary": Color(0.973, 0.851, 0.776),
	"face_jp_young": Color(0.949, 0.800, 0.682),
	"face_jp_fierce": Color(0.910, 0.745, 0.620),
	"face_euro_young": Color(0.976, 0.839, 0.737),
	"face_euro_veteran": Color(0.925, 0.753, 0.627),
	"face_latin_star": Color(0.839, 0.635, 0.494),
	"face_african_star": Color(0.580, 0.384, 0.282),
	"face_coach": Color(0.910, 0.737, 0.612),
}

const HAIR_PALETTE: Array[Color] = [
	Color(0.11, 0.10, 0.13), # 曜石黑
	Color(0.24, 0.16, 0.12), # 暖栗棕
	Color(0.38, 0.24, 0.15), # 焦糖咖啡棕
	Color(0.84, 0.69, 0.32), # 2002 經典挑染金
	Color(0.58, 0.26, 0.16), # 銅紅棕
	Color(0.16, 0.20, 0.30), # 深夜藍黑
	Color(0.76, 0.74, 0.72), # 銀白老將
	Color(0.50, 0.36, 0.22), # 淺亞麻棕
]

static var _head_mesh_hi: ArrayMesh = null
static var _head_mesh_lo: ArrayMesh = null
static var _pitch_hair_mesh: ArrayMesh = null
static var _lock_mesh: CapsuleMesh = null
static var _cap_mesh: SphereMesh = null
static var _ear_mesh: SphereMesh = null
static var _face_tex_cache: Dictionary = {}
static var _hair_strand_tex: Texture2D = null
static var _hair_tex_tried: bool = false


static func _load_texture_safe(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var res: Resource = ResourceLoader.load(path)
		if res is Texture2D:
			return res as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img: Image = Image.new()
		if img.load(abs_path) == OK and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null


static func get_face_texture(face_key: String) -> Texture2D:
	if _face_tex_cache.has(face_key):
		return _face_tex_cache[face_key] as Texture2D
	var path: String = FACE_TEX_DIR + face_key + ".png"
	var tex: Texture2D = _load_texture_safe(path)
	_face_tex_cache[face_key] = tex
	return tex


static func get_hair_strand_texture() -> Texture2D:
	if not _hair_tex_tried:
		_hair_tex_tried = true
		_hair_strand_tex = _load_texture_safe(FACE_TEX_DIR + "hair_strands.png")
	return _hair_strand_tex


static func get_base_skin_color(face_key: String) -> Color:
	return FACE_SKIN_COLORS.get(face_key, Color(0.937, 0.773, 0.647)) as Color


static func get_sculpted_head_mesh(high_res: bool = true) -> ArrayMesh:
	if high_res and _head_mesh_hi != null:
		return _head_mesh_hi
	if not high_res and _head_mesh_lo != null:
		return _head_mesh_lo

	# 以 Godot 原生 SphereMesh 網格為基礎進行 Sakatsuku RTW 頭骨雕刻與無縫 360° 連續正面 UV 投影
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.32
	sm.height = 0.64
	sm.radial_segments = 28 if high_res else 16
	sm.rings = 20 if high_res else 12

	var arrays: Array = sm.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]

	var new_verts: PackedVector3Array = PackedVector3Array()
	var new_uvs: PackedVector2Array = PackedVector2Array()
	new_verts.resize(verts.size())
	new_uvs.resize(verts.size())

	for i: int in range(verts.size()):
		var v: Vector3 = verts[i]
		var n: Vector3 = v.normalized()
		# Sakatsuku RTW 可愛半寫實頭骨比例：圓潤雙頰 + 柔順收窄下巴 + 微立體鼻樑輪廓
		var sx: float = 0.94
		var sy: float = 1.08
		var sz: float = 0.95
		if n.y < -0.08:
			var chin_t: float = clampf((-n.y - 0.08) / 0.92, 0.0, 1.0)
			sx *= (1.0 - 0.23 * chin_t * chin_t)
			sz *= (1.0 - 0.14 * chin_t)
		elif n.y > 0.25:
			var crown_t: float = clampf((n.y - 0.25) / 0.75, 0.0, 1.0)
			sx *= (1.0 + 0.03 * sin(crown_t * PI))

		var p: Vector3 = Vector3(v.x * sx, v.y * sy, v.z * sz)

		if n.z > 0.25:
			var nose_dx: float = n.x / 0.16
			var nose_dy: float = (n.y + 0.13) / 0.22
			var nose_bump: float = exp(-(nose_dx * nose_dx + nose_dy * nose_dy)) * 0.011
			p.z += nose_bump
			var cheek_dx: float = (absf(n.x) - 0.36) / 0.26
			var cheek_dy: float = (n.y + 0.14) / 0.28
			p.z += exp(-(cheek_dx * cheek_dx + cheek_dy * cheek_dy)) * 0.008

		new_verts[i] = p

		# 零接縫連續 UV 投影：正面平滑對應五官；側面至後腦沿純淨同色膚色邊緣平順收斂至 (0.02, 0.02)，完全消除臉旁色差與拉扯線！
		var u: float = clampf(0.50 + (n.x / 0.80) * 0.48, 0.02, 0.98)
		var vv: float = clampf(0.50 - (n.y / 0.84) * 0.48, 0.02, 0.98)
		if n.z < 0.22:
			var back_t: float = clampf((0.22 - n.z) / 0.24, 0.0, 1.0)
			back_t = back_t * back_t * (3.0 - 2.0 * back_t)
			u = lerpf(u, 0.02, back_t)
			vv = lerpf(vv, 0.02, back_t)
		new_uvs[i] = Vector2(u, vv)

	# 重算平滑頂點法線
	var acc_n: PackedVector3Array = PackedVector3Array()
	acc_n.resize(new_verts.size())
	for i: int in range(acc_n.size()):
		acc_n[i] = Vector3.ZERO
	var tri_cnt: int = indices.size() / 3
	for t: int in range(tri_cnt):
		var i0: int = indices[t * 3]
		var i1: int = indices[t * 3 + 1]
		var i2: int = indices[t * 3 + 2]
		var fn: Vector3 = (new_verts[i2] - new_verts[i0]).cross(new_verts[i1] - new_verts[i0])
		acc_n[i0] += fn
		acc_n[i1] += fn
		acc_n[i2] += fn
	var new_norms: PackedVector3Array = PackedVector3Array()
	new_norms.resize(new_verts.size())
	for i: int in range(new_norms.size()):
		var nv: Vector3 = acc_n[i]
		if nv.length_squared() > 0.00001:
			nv = nv.normalized()
			if nv.dot(new_verts[i]) < 0.0:
				nv = -nv
			new_norms[i] = nv
		else:
			new_norms[i] = norms[i]

	var out_arrays: Array = []
	out_arrays.resize(Mesh.ARRAY_MAX)
	out_arrays[Mesh.ARRAY_VERTEX] = new_verts
	out_arrays[Mesh.ARRAY_NORMAL] = new_norms
	out_arrays[Mesh.ARRAY_TEX_UV] = new_uvs
	out_arrays[Mesh.ARRAY_INDEX] = indices

	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out_arrays)
	if high_res:
		_head_mesh_hi = mesh
	else:
		_head_mesh_lo = mesh
	return mesh


static func get_pitch_hair_mesh() -> ArrayMesh:
	if _pitch_hair_mesh != null:
		return _pitch_hair_mesh

	# v8.1 柔順貼服高細分 3D 髮冠網格：髮際邊緣自然向內收薄貼合頭皮，附細膩髮絲起伏（告別硬塊頭盔感！）
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.326
	sm.height = 0.652
	sm.radial_segments = 32
	sm.rings = 22

	var arrays: Array = sm.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]

	var out_v: PackedVector3Array = PackedVector3Array()
	var out_n: PackedVector3Array = PackedVector3Array()
	var out_uv: PackedVector2Array = PackedVector2Array()
	var out_i: PackedInt32Array = PackedInt32Array()

	var keep: PackedByteArray = PackedByteArray()
	keep.resize(verts.size())
	var sculpted: PackedVector3Array = PackedVector3Array()
	sculpted.resize(verts.size())

	for i: int in range(verts.size()):
		var v: Vector3 = verts[i]
		var n: Vector3 = v.normalized()
		var front_t: float = clampf((n.z + 0.14) / 1.14, 0.0, 1.0)
		var azim: float = atan2(n.x, n.z)
		var bang_wave: float = (sin(n.x * 13.0 + 0.6) * 0.036 + sin(n.x * 23.0) * 0.014) * front_t
		var min_y: float = lerpf(-0.46, 0.27, front_t * front_t) + bang_wave

		# 越接近髮際邊緣越自然貼緊頭骨收薄，唔會突出一塊硬邊！
		var edge_dist: float = clampf((n.y - min_y) / 0.16, 0.0, 1.0)
		var strand_ripple: float = sin(azim * 16.0 + n.y * 4.0) * 0.006 * edge_dist
		var sx: float = lerpf(0.915, 0.942, edge_dist) + strand_ripple
		var sy: float = lerpf(1.035, 1.068, edge_dist)
		var sz: float = lerpf(0.925, 0.955, edge_dist) + strand_ripple
		if n.y > 0.42:
			sy *= 1.018
		var p: Vector3 = Vector3(v.x * sx, v.y * sy + 0.006, v.z * sz - 0.006)
		sculpted[i] = p
		keep[i] = 1 if n.y >= min_y else 0

	var remap: PackedInt32Array = PackedInt32Array()
	remap.resize(verts.size())
	for i: int in range(verts.size()):
		remap[i] = -1

	var tri_cnt: int = indices.size() / 3
	for t: int in range(tri_cnt):
		var a: int = indices[t * 3]
		var b: int = indices[t * 3 + 1]
		var c: int = indices[t * 3 + 2]
		if keep[a] == 1 and keep[b] == 1 and keep[c] == 1:
			for idx: int in [a, b, c]:
				if remap[idx] == -1:
					remap[idx] = out_v.size()
					out_v.append(sculpted[idx])
					out_n.append(norms[idx])
					out_uv.append(uvs[idx])
				out_i.append(remap[idx])

	var hair_arrays: Array = []
	hair_arrays.resize(Mesh.ARRAY_MAX)
	hair_arrays[Mesh.ARRAY_VERTEX] = out_v
	hair_arrays[Mesh.ARRAY_NORMAL] = out_n
	hair_arrays[Mesh.ARRAY_TEX_UV] = out_uv
	hair_arrays[Mesh.ARRAY_INDEX] = out_i

	_pitch_hair_mesh = ArrayMesh.new()
	_pitch_hair_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, hair_arrays)
	return _pitch_hair_mesh


static func _ensure_shared_hair_meshes() -> void:
	if _lock_mesh == null:
		# 纖細柔順髮束（減少厚實臘腸硬塊感！）
		_lock_mesh = CapsuleMesh.new()
		_lock_mesh.radius = 0.048
		_lock_mesh.height = 0.22
		_lock_mesh.radial_segments = 16
		_lock_mesh.rings = 8
	if _cap_mesh == null:
		_cap_mesh = SphereMesh.new()
		_cap_mesh.radius = 0.320
		_cap_mesh.height = 0.640
		_cap_mesh.radial_segments = 28
		_cap_mesh.rings = 18
	if _ear_mesh == null:
		_ear_mesh = SphereMesh.new()
		_ear_mesh.radius = 0.062
		_ear_mesh.height = 0.124
		_ear_mesh.radial_segments = 14
		_ear_mesh.rings = 10


static func make_face_material(face_key: String, skin_tint: Color = Color.WHITE) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	var tex: Texture2D = get_face_texture(face_key)
	# 柔和暖膚色控光（防止強光下臉部過爆慘白，保留立體五官與腮紅層次！）
	var calm_tint: Color = Color(
		clampf(skin_tint.r * 0.88, 0.0, 1.0),
		clampf(skin_tint.g * 0.85, 0.0, 1.0),
		clampf(skin_tint.b * 0.82, 0.0, 1.0),
		1.0
	)
	if tex != null:
		m.albedo_texture = tex
		m.albedo_color = calm_tint
	else:
		m.albedo_color = get_base_skin_color(face_key) * calm_tint
	m.roughness = 0.90
	m.metallic = 0.0
	m.metallic_specular = 0.08
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	return m


static func make_skin_material(face_key: String, skin_tint: Color = Color.WHITE, shade_mul: float = 1.0) -> StandardMaterial3D:
	# 與面孔共用同一張 face_<key>.png 貼圖及同一條 GPU sRGB->Linear 採樣管線，鎖定取樣純膚色邊角 (0.02, 0.02)，確保臉、臉旁、耳、頸、四肢 100% 零色差！
	var m: StandardMaterial3D = StandardMaterial3D.new()
	var tex: Texture2D = get_face_texture(face_key)
	var col_mul: Color = Color(
		clampf(skin_tint.r * shade_mul * 0.88, 0.0, 1.0),
		clampf(skin_tint.g * shade_mul * 0.85, 0.0, 1.0),
		clampf(skin_tint.b * shade_mul * 0.82, 0.0, 1.0),
		1.0
	)
	if tex != null:
		m.albedo_texture = tex
		m.uv1_scale = Vector3(0.001, 0.001, 0.001)
		m.uv1_offset = Vector3(0.02, 0.02, 0.0)
		m.albedo_color = col_mul
	else:
		m.albedo_color = get_base_skin_color(face_key) * col_mul
	m.roughness = 0.90
	m.metallic = 0.0
	m.metallic_specular = 0.08
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	return m


static func make_hair_material(hair_col: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	var htex: Texture2D = get_hair_strand_texture()
	if htex != null:
		m.albedo_texture = htex
		m.albedo_color = hair_col.lightened(0.04)
	else:
		m.albedo_color = hair_col
	m.roughness = 0.78
	m.metallic = 0.0
	m.metallic_specular = 0.16
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	return m


static func select_player_face_profile(p: Dictionary) -> Dictionary:
	var pid: int = int(p.get("id", 1))
	var pname: String = String(p.get("name", "選手"))
	var nat: String = String(p.get("nat", "日本"))
	var pos: String = String(p.get("pos", "MF"))
	var age: int = int(p.get("age", 21))
	var pers: String = String(p.get("personality", "冷靜"))

	var seed_val: int = absi((pname + "_" + str(pid) + "_" + nat).hash())
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_val

	var face_key: String = "face_jp_young"
	if nat in ["尼日利亞", "喀麥隆", "塞內加爾", "加納"]:
		face_key = "face_african_star"
	elif nat in ["巴西", "阿根廷", "哥倫比亞", "烏拉圭"]:
		face_key = "face_latin_star" if rng.randf() < 0.78 else "face_euro_veteran"
	elif nat in ["意大利", "法國", "德國", "荷蘭", "西班牙", "英格蘭", "葡萄牙", "捷克", "克羅地亞"]:
		face_key = "face_euro_veteran" if (age >= 26 or pos == "DF" or rng.randf() < 0.42) else "face_euro_young"
	else:
		# 日本 / 香港 / 亞洲球員：結合年齡與性格分派多款帥氣半寫實人樣
		if age >= 30 and rng.randf() < 0.45:
			face_key = "face_coach"
		elif pers in ["熱血", "孤高"] or (pos == "FW" and rng.randf() < 0.55) or rng.randf() < 0.42:
			face_key = "face_jp_fierce"
		else:
			face_key = "face_jp_young"

	# 微妙膚色調整，確保同國籍球員之間都各有特色
	var tone_shift: float = rng.randf_range(0.94, 1.03)
	var warm_shift: float = rng.randf_range(-0.025, 0.025)
	var skin_tint: Color = Color(
		clampf(tone_shift + warm_shift, 0.86, 1.05),
		clampf(tone_shift, 0.86, 1.04),
		clampf(tone_shift - warm_shift, 0.84, 1.04),
		1.0
	)

	var hair_idx: int = rng.randi() % HAIR_PALETTE.size()
	if nat in ["日本", "香港"] and rng.randf() < 0.65:
		hair_idx = [0, 1, 2, 3][rng.randi() % 4]
	if age >= 31 and rng.randf() < 0.38:
		hair_idx = 6
	var hair_col: Color = HAIR_PALETTE[hair_idx]
	var hair_style: int = rng.randi() % 10
	var has_headband: bool = (hair_style == 5 and rng.randf() < 0.55) or (rng.randf() < 0.10)

	return {
		"face_key": face_key,
		"skin_tint": skin_tint,
		"skin_color": get_base_skin_color(face_key) * skin_tint,
		"hair_col": hair_col,
		"hair_style": hair_style,
		"has_headband": has_headband,
		"yaw": rng.randf_range(-0.14, 0.14),
	}


static func _add_lock(parent: Node3D, m: Material, pos: Vector3, scl: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _lock_mesh
	mi.material_override = m
	mi.position = pos
	mi.scale = scl
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func build_rtw_head_node(
	face_key: String,
	hair_style: int,
	hair_col: Color,
	skin_tint: Color = Color.WHITE,
	has_headband: bool = false,
	headband_col: Color = Color(0.95, 0.96, 1.0),
	high_res: bool = true
) -> Node3D:
	_ensure_shared_hair_meshes()
	var head_root: Node3D = Node3D.new()

	# 1) 雕刻 3D 頭雕＋高解析繪製半寫實人面貼圖
	var head_mi: MeshInstance3D = MeshInstance3D.new()
	head_mi.mesh = get_sculpted_head_mesh(high_res)
	head_mi.material_override = make_face_material(face_key, skin_tint)
	head_root.add_child(head_mi)

	# 2) 圓潤立體雙耳（共用同源臉部貼圖 swatch，100% 與臉側無色差！）
	var m_ear: StandardMaterial3D = make_skin_material(face_key, skin_tint, 0.97)
	for side: float in [-1.0, 1.0]:
		var ear_mi: MeshInstance3D = MeshInstance3D.new()
		ear_mi.mesh = _ear_mesh
		ear_mi.material_override = m_ear
		ear_mi.position = Vector3(side * 0.292, -0.02, -0.02)
		ear_mi.scale = Vector3(0.42, 1.02, 0.70)
		head_root.add_child(ear_mi)

	# 3) 柔順髮絲紋理多層 3D 髮束造型！
	var m_hair: StandardMaterial3D = make_hair_material(hair_col)
	var m_hair_dark: StandardMaterial3D = make_hair_material(hair_col.darkened(0.16))

	if hair_style == 99:
		# ★ SEGA 新創造球會 RTW 秘書專屬：蓬鬆栗棕色斜分波波頭＋雙頰柔順瀏海髮束 (還原參考圖！)
		var crown: MeshInstance3D = MeshInstance3D.new()
		crown.mesh = _cap_mesh
		crown.material_override = m_hair
		crown.position = Vector3(0.0, 0.085, -0.055)
		crown.scale = Vector3(1.10, 0.96, 1.08)
		head_root.add_child(crown)
		# 後腦飽滿層次波波頭
		_add_lock(head_root, m_hair_dark, Vector3(0.0, -0.10, -0.22), Vector3(2.85, 2.30, 1.55), Vector3(8, 0, 0))
		_add_lock(head_root, m_hair, Vector3(-0.22, -0.11, -0.15), Vector3(1.35, 2.15, 1.25), Vector3(5, -18, 12))
		_add_lock(head_root, m_hair, Vector3(0.22, -0.11, -0.15), Vector3(1.35, 2.15, 1.25), Vector3(5, 18, -12))
		# 斜分微捲長瀏海（右側主片斜掃、左側柔和修臉髮束，完全露出明亮大眼！）
		_add_lock(head_root, m_hair, Vector3(0.14, 0.24, 0.20), Vector3(1.65, 1.15, 0.85), Vector3(-12, 18, -28))
		_add_lock(head_root, m_hair, Vector3(0.25, 0.12, 0.18), Vector3(0.95, 1.65, 0.78), Vector3(-8, 22, -16))
		_add_lock(head_root, m_hair, Vector3(-0.19, 0.22, 0.19), Vector3(1.30, 1.05, 0.80), Vector3(-10, -16, 26))
		# 雙頰修臉自然髮尾
		_add_lock(head_root, m_hair, Vector3(-0.31, -0.04, 0.07), Vector3(0.72, 2.15, 0.88), Vector3(6, -12, 11))
		_add_lock(head_root, m_hair, Vector3(0.31, -0.04, 0.07), Vector3(0.72, 2.15, 0.88), Vector3(6, 12, -11))
		_add_lock(head_root, m_hair_dark, Vector3(-0.28, -0.18, 0.04), Vector3(0.55, 1.15, 0.65), Vector3(12, -10, -14))
		_add_lock(head_root, m_hair_dark, Vector3(0.28, -0.18, 0.04), Vector3(0.55, 1.15, 0.65), Vector3(12, 10, 14))
	elif hair_style == 9:
		# 俐落運動平頭 (全包覆短髮絕不露禿塊)
		var buzz: MeshInstance3D = MeshInstance3D.new()
		buzz.mesh = get_pitch_hair_mesh()
		buzz.material_override = m_hair_dark
		buzz.scale = Vector3(0.97, 0.96, 0.97)
		head_root.add_child(buzz)
	else:
		# 通用貼頭全包覆底層髮冠（俐落不臃腫，後腦與兩側零禿點）
		var cap: MeshInstance3D = MeshInstance3D.new()
		cap.mesh = get_pitch_hair_mesh()
		cap.material_override = m_hair
		cap.scale = Vector3(1.00, 1.00, 1.00)
		head_root.add_child(cap)
		# 貼合細緻鬢角（纖瘦俐落，絕不似耳罩凸起！）
		_add_lock(head_root, m_hair_dark, Vector3(-0.275, 0.03, 0.02), Vector3(0.26, 0.95, 0.52), Vector3(0, 0, 6))
		_add_lock(head_root, m_hair_dark, Vector3(0.275, 0.03, 0.02), Vector3(0.26, 0.95, 0.52), Vector3(0, 0, -6))

		match hair_style:
			0:
				# 經典日系斜掃帥氣瀏海
				_add_lock(head_root, m_hair, Vector3(-0.10, 0.25, 0.18), Vector3(1.38, 0.72, 0.72), Vector3(-10, -10, 18))
				_add_lock(head_root, m_hair, Vector3(0.14, 0.24, 0.17), Vector3(1.22, 0.68, 0.70), Vector3(-10, 12, -16))
				_add_lock(head_root, m_hair, Vector3(0.02, 0.30, 0.10), Vector3(1.36, 0.64, 0.85), Vector3(-8, 0, 5))
			1:
				# 2002 熱血刺蝟頭 / 動感豎髮
				for s: int in range(-2, 3):
					var sx_p: float = float(s) * 0.088
					_add_lock(head_root, m_hair, Vector3(sx_p, 0.34 - absf(sx_p) * 0.28, 0.09 - absf(sx_p) * 0.16), Vector3(0.55, 1.05, 0.55), Vector3(-16, 0, -sx_p * 65.0))
				_add_lock(head_root, m_hair, Vector3(0.0, 0.26, 0.19), Vector3(1.15, 0.52, 0.62), Vector3(-14, 0, 0))
			2:
				# 2002 經典中分男神瀏海（貼臉修長，絕唔突兩團！）
				_add_lock(head_root, m_hair, Vector3(-0.14, 0.24, 0.19), Vector3(1.08, 0.96, 0.66), Vector3(-12, -16, 24))
				_add_lock(head_root, m_hair, Vector3(0.14, 0.24, 0.19), Vector3(1.08, 0.96, 0.66), Vector3(-12, 16, -24))
				_add_lock(head_root, m_hair, Vector3(-0.25, 0.07, 0.09), Vector3(0.36, 1.05, 0.56), Vector3(0, -10, 8))
				_add_lock(head_root, m_hair, Vector3(0.25, 0.07, 0.09), Vector3(0.36, 1.05, 0.56), Vector3(0, 10, -8))
			3:
				# 陽光清新短碎髮
				_add_lock(head_root, m_hair, Vector3(0.0, 0.27, 0.16), Vector3(1.55, 0.54, 0.78), Vector3(-8, 0, 0))
				_add_lock(head_root, m_hair, Vector3(-0.13, 0.25, 0.16), Vector3(0.85, 0.50, 0.65), Vector3(-6, -12, 14))
				_add_lock(head_root, m_hair, Vector3(0.13, 0.25, 0.16), Vector3(0.85, 0.50, 0.65), Vector3(-6, 12, -14))
			4:
				# 穩重側分隊長波浪髮
				_add_lock(head_root, m_hair, Vector3(0.07, 0.29, 0.15), Vector3(1.62, 0.66, 0.82), Vector3(-10, 8, -12))
				_add_lock(head_root, m_hair, Vector3(-0.19, 0.22, 0.13), Vector3(0.75, 0.68, 0.66), Vector3(-6, -14, 16))
			5:
				# 瀟灑飄逸長髮中場（俐落後披＋貼臉長鬢）
				_add_lock(head_root, m_hair, Vector3(-0.13, 0.24, 0.19), Vector3(1.06, 0.90, 0.68), Vector3(-10, -14, 22))
				_add_lock(head_root, m_hair, Vector3(0.13, 0.24, 0.19), Vector3(1.06, 0.90, 0.68), Vector3(-10, 14, -22))
				_add_lock(head_root, m_hair_dark, Vector3(-0.27, -0.08, -0.06), Vector3(0.46, 1.90, 0.76), Vector3(8, -10, 8))
				_add_lock(head_root, m_hair_dark, Vector3(0.27, -0.08, -0.06), Vector3(0.46, 1.90, 0.76), Vector3(8, 10, -8))
				_add_lock(head_root, m_hair_dark, Vector3(0.0, -0.14, -0.24), Vector3(2.15, 2.05, 1.00), Vector3(14, 0, 0))
			6:
				# 霸氣貝克漢姆 2002 雞冠莫霍克頭
				_add_lock(head_root, m_hair, Vector3(0.0, 0.35, 0.07), Vector3(0.68, 1.22, 1.65), Vector3(-12, 0, 0))
				_add_lock(head_root, m_hair, Vector3(0.0, 0.29, 0.19), Vector3(0.64, 0.78, 0.80), Vector3(-20, 0, 0))
			7:
				# 自然微捲運動短髮（緊貼頭型不浮腫）
				for k: int in range(7):
					var ang: float = -1.15 + float(k) * 0.38
					_add_lock(head_root, m_hair, Vector3(sin(ang) * 0.21, 0.27 + cos(ang) * 0.06, cos(ang) * 0.13), Vector3(0.76, 0.72, 0.74))
			_:
				# 8: 成熟領隊／名嘴精煉側分髮型
				_add_lock(head_root, m_hair, Vector3(0.05, 0.27, 0.14), Vector3(1.62, 0.62, 0.84), Vector3(-6, 6, -10))
				_add_lock(head_root, m_hair_dark, Vector3(-0.19, 0.19, 0.11), Vector3(0.72, 0.64, 0.68), Vector3(0, -10, 10))

	# 4) 選配運動頭帶
	if has_headband and hair_style != 99:
		var band: CylinderMesh = CylinderMesh.new()
		band.top_radius = 0.312
		band.bottom_radius = 0.316
		band.height = 0.052
		band.radial_segments = 20
		var b_mi: MeshInstance3D = MeshInstance3D.new()
		b_mi.mesh = band
		var m_band: StandardMaterial3D = StandardMaterial3D.new()
		m_band.albedo_color = headband_col
		m_band.roughness = 0.45
		b_mi.material_override = m_band
		b_mi.position = Vector3(0.0, 0.175, -0.01)
		b_mi.rotation_degrees = Vector3(-10, 0, 0)
		head_root.add_child(b_mi)

	return head_root
