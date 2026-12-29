class_name MainUI
extends CanvasLayer

## SEGA 創造球會特大號 2002 加強版 (Sakatsuku 2002 PC) — v3.1 獨立多畫面架構 ＋ 全連結流暢動畫版
## 徹底告別「一個介面走天涯」，六大主場景各有專屬原版構圖與配色，並且每一條按鈕連結、選單條、捷徑與過場均具備流暢彈跳/滑入動畫：
## 1) Office 社長室 (紅黑金屬頂條 + 左側滑動藍綠金屬條 + 底部彈跳 6 大捷徑)
## 2) システム 3D 陣型畫面 (金棕頂條 + 左側紅箭頭切換 + 45度 3D 球場與藍色 ZONE + 底部教練解說)
## 3) PRACTICE 3D 練習場・留學・集訓 (天藍綠頂條 + 開放 65% 全 3D 練習場 + 底部橫向卡牌列 / 留學登機牌)
## 4) 人事・移籍 Club Select (銀白資金條 + 左深藍球員名單 + 右六角雷達特寫 + 底部黑框秘書評論)
## 5) 施設・経営 3D 園區藍圖擴建 (翡翠金頂條 + 左側 58% 全開 3D 球場視角切換 + 右側藍圖等級塊卡片)
## 6) データ室 電視體育數據中心 (深藍青廣播頂條 + 全寬積分榜 / 12個月視覺月曆賽程網格 / 獎盃射手殿堂)
## 7) 開賽前雙旗 VS 過場 ＋ 全 3D 實況比賽 (綠灰頂帶 + 圓形餅圖時鐘 + 右上滑動金框控球牌 + 雙旁述員 + 巨型 GOAL)

const SegaUIAnim = preload("res://scripts/SegaUIAnim.gd")
const ClubFlagControl = preload("res://scripts/ClubFlagControl.gd")
const Portrait3DControl = preload("res://scripts/Portrait3DControl.gd")
const FONT_PATH: String = "res://assets/fonts/hk_arcade_bold.otf"
const SECRETARY_TEX_PATH: String = "res://assets/textures/secretary_cutout.png"
const COACH_TEX_PATH: String = "res://assets/textures/coach_cutout.png"
const COMMENTATORS_TEX_PATH: String = "res://assets/textures/commentators.jpg"

# v5.1 多元素層次漸變主題配色 (告別單調三原色：酒紅香檳、暮光紺藍、翡翠青碧、琥珀銅金、星雲紫藍！)
const COL_OFFICE_CRIMSON: Color = Color(0.56, 0.16, 0.28, 0.88)
const COL_OFFICE_DARK: Color = Color(0.08, 0.10, 0.18, 0.86)
const COL_CHROME_EDGE: Color = Color(0.84, 0.88, 0.94, 0.92)
const COL_DIGITAL_CYAN: Color = Color(0.52, 0.94, 0.92, 1.0)
const COL_MENU_BLUE: Color = Color(0.14, 0.34, 0.62, 0.86)
const COL_MENU_BLUE_HI: Color = Color(0.24, 0.50, 0.80, 0.94)
const COL_MENU_GREEN: Color = Color(0.12, 0.46, 0.40, 0.86)
const COL_MENU_GREEN_HI: Color = Color(0.20, 0.62, 0.52, 0.94)
const COL_PRACTICE_SKY: Color = Color(0.12, 0.44, 0.68, 0.88)
const COL_FACILITY_EMERALD: Color = Color(0.09, 0.36, 0.36, 0.88)
const COL_DATA_BROADCAST: Color = Color(0.10, 0.18, 0.38, 0.90)
const COL_DEEP_NAVY: Color = Color(0.08, 0.12, 0.26, 0.84)
const COL_NAVY_ROW: Color = Color(0.12, 0.19, 0.36, 0.82)
const COL_NAVY_ALT: Color = Color(0.09, 0.14, 0.28, 0.82)
const COL_NAVY_SEL: Color = Color(0.24, 0.36, 0.64, 0.92)
const COL_GOLD: Color = Color(0.98, 0.84, 0.38, 1.0)
const COL_BRONZE_BAR: Color = Color(0.32, 0.22, 0.16, 0.88)
const COL_TEAL_TAB: Color = Color(0.14, 0.36, 0.44, 0.88)
const COL_MATCH_GREEN: Color = Color(0.14, 0.38, 0.34, 0.84)
const COL_MATCH_OLIVE: Color = Color(0.10, 0.20, 0.22, 0.82)
const COL_SILVER_TOP: Color = Color(0.84, 0.88, 0.94, 0.90)
const COL_SCORE_ORANGE: Color = Color(1.0, 0.68, 0.24, 1.0)
const COL_INK_DARK: Color = Color(0.07, 0.10, 0.18, 1.0)
const COL_RED_ACCENT: Color = Color(0.76, 0.24, 0.32, 0.92)
const COL_AMETHYST: Color = Color(0.34, 0.22, 0.56, 0.88)
const COL_AMBER_COPPER: Color = Color(0.68, 0.38, 0.16, 0.88)

# 12 款多元素球會隊服配色 (不再只得單調三原色！)
const KIT_PRESETS: Array = [
	{"name": "深海紺青", "hex": "#1d4e89"},
	{"name": "勃艮第紅", "hex": "#8e1d36"},
	{"name": "翡翠青碧", "hex": "#147a66"},
	{"name": "皇家紫金", "hex": "#522d80"},
	{"name": "落日琥珀", "hex": "#c86d1f"},
	{"name": "櫻花粉玫", "hex": "#c9487a"},
	{"name": "冰川天青", "hex": "#2388a8"},
	{"name": "曜石金黑", "hex": "#282e3c"},
	{"name": "森林墨綠", "hex": "#225b3c"},
	{"name": "夕陽赤銅", "hex": "#b84228"},
	{"name": "銀霜鈦藍", "hex": "#4b6b8a"},
	{"name": "皇室青銅", "hex": "#7c5c32"},
]

const FORMATION_LIST: Array[String] = ["4-4-2", "3-5-2", "4-3-3", "4-5-1"]
const FORMATION_DESCS: Dictionary = {
	"4-4-2": "平衡型四四二陣式。攻守層次分明，兩翼與中路連攜穩定，最適合初創球會穩步搶分。",
	"3-5-2": "中場控制型三五二陣式。雙翼衛積極壓上支援雙箭頭，強大中場壓迫力可壓制對手組織。",
	"4-3-3": "銳利邊鋒進攻陣式。前場三叉戟拉開防線空檔，配合快速直傳極易觸發光プレイ破門！",
	"4-5-1": "五中場鐵壁控球陣式。中後場站位緊密，特別擅長封鎖強隊嘅邊路與中路滲透。",
}
const MENTALITY_LIST: Array[String] = ["balanced", "attack", "defend"]
const MENTALITY_NAMES: Dictionary = {
	"balanced": "攻守平衡",
	"attack": "全力強攻",
	"defend": "穩守反擊",
}
const MENTALITY_SHORT: Dictionary = {
	"balanced": "平衡",
	"attack": "強攻",
	"defend": "穩守",
}
const STAT_NAMES: Array[String] = ["進攻", "防守", "體能", "技術", "速度", "戰術"]

var state: GameState
var audio: AudioSFX
var world_3d: ClubWorld3D
var match_view: ClubWorld3D

const OFFICE_BG_TEX_PATH: String = "res://assets/textures/office_room_bg.jpg"
const UI_SKIN_PATHS: Dictionary = {
	"office_top": "res://assets/ui/office_top_bar.png",
	"strip_blue": "res://assets/ui/menu_strip_blue.png",
	"strip_blue_hi": "res://assets/ui/menu_strip_blue_hi.png",
	"strip_green": "res://assets/ui/menu_strip_green.png",
	"strip_green_hi": "res://assets/ui/menu_strip_green_hi.png",
	"strip_crimson": "res://assets/ui/menu_strip_crimson.png",
	"tactics_top": "res://assets/ui/tactics_top_bar.png",
	"match_top": "res://assets/ui/match_top_bar.png",
	"silver_top": "res://assets/ui/silver_top_bar.png",
	"dock_badge": "res://assets/ui/dock_badge.png",
	"carrier_bar": "res://assets/ui/carrier_bar.png",
	"hikari_bar": "res://assets/ui/hikari_bar.png",
}

var _font: Font
var _sec_tex: Texture2D
var _coach_tex: Texture2D
var _comm_tex: Texture2D
var _office_bg_tex: Texture2D
var _ui_tex: Dictionary = {}
var _grad_box_cache: Dictionary = {}

var _screen_mode: String = "title"
var _practice_sub: String = "training"
var _personnel_sub: String = "scout"
var _facilities_sub: String = "build"
var _data_sub: String = "table"

var _selected_swap_idx: int = -1
var _selected_person_idx: int = 0
var _fw_type_idx: int = 0
var _mf_type_idx: int = 0
var _chem_beams_on: bool = true
var _in_match: bool = false
var _prematch_timer: float = 0.0
var _pulse_time: float = 0.0
var _current_fixture: Dictionary = {}
var _last_home_score: int = 0
var _last_away_score: int = 0

# 獨立 8 大圖層 (每個功能都有專屬獨立構圖！)
var _root: Control
var _title_layer: Control
var _office_layer: Control
var _tactics_layer: Control
var _practice_layer: Control
var _personnel_layer: Control
var _facilities_layer: Control
var _data_layer: Control
var _prematch_layer: Control
var _match_layer: Control
var _modal_layer: Control
var _signing_layer: Control
var _transition_curtain: ColorRect
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: float = 0.0

# Title Controls
var _inp_club_name: LineEdit
var _inp_hometown: LineEdit
var _inp_edit_name: LineEdit
var _selected_kit_hex: String = "#1d4e89"
var _selected_region_id: String = "kowloon"
var _selected_flag_style: String = "stripes"
var _selected_edit_pos: String = "FW"
var _selected_edit_growth: String = "普通"
var _kit_btns: Array[Button] = []
var _region_btns: Array[Button] = []
var _flag_style_btns: Array[Button] = []
var _pos_btns: Array[Button] = []
var _growth_btns: Array[Button] = []
var _lbl_region_detail: Label
var _title_flag_preview: Control
var _title_edit_portrait: Control
var _title_edit_hex: RadarChartControl
var _btn_load_save: Button

# 1) Office Controls
var _off_club_flag: Control
var _lbl_off_date: Label
var _lbl_off_funds: Label
var _lbl_off_club_info: Label
var _btn_off_advance: Button
var _btn_off_advance_big: Button
var _lbl_off_sec_note: Label
var _off_sec_card: PanelContainer
var _off_team_hex: RadarChartControl
var _off_ops_hb: HBoxContainer
var _lbl_off_ap: Label
var _off_left_vb: VBoxContainer
var _off_dock_hb: HBoxContainer
var _off_match_day: bool = false

# 2) Tactics Controls
var _lbl_tac_system: Label
var _lbl_tac_style: Label
var _lbl_tac_df: Label
var _lbl_tac_press: Label
var _lbl_tac_form_sel: Label
var _lbl_tac_ment_sel: Label
var _lbl_tac_fw_sel: Label
var _lbl_tac_mf_sel: Label
var _btn_tac_chem: Button
var _tac_team_hex: RadarChartControl
var _lbl_tac_coach_advice: Label
var _tac_roster_body: VBoxContainer
var _tac_coach_bar: PanelContainer
var _hikari_vignette: ColorRect

# 3) Practice / Hometown Controls (v5.1 六角深度特訓＋個別強化＋3D頭像＋實時六角預覽！)
var _lbl_prac_status: Label
var _prac_tabs_hb: HBoxContainer
var _prac_float_badge: PanelContainer
var _prac_team_hex: RadarChartControl
var _prac_focus_portrait: Control
var _lbl_prac_float_info: Label
var _prac_deck_hb: HBoxContainer
var _prac_deck_vb: VBoxContainer
var _prac_focus_player_idx: int = 0

# 4) Personnel / Club Select Controls (原版 photo-4 中左專用介面！)
var _lbl_per_funds: Label
var _per_tabs_hb: HBoxContainer
var _per_left_body: VBoxContainer
var _per_right_body: VBoxContainer
var _per_sec_panel: PanelContainer
var _lbl_per_sec_comment: Label

# 5) Facilities 3D Blueprint Controls (全新左側 58% 全開 3D 球場 + 右側藍圖卡介面！)
var _lbl_fac_funds: Label
var _lbl_fac_cap_badge: Label
var _fac_tabs_hb: HBoxContainer
var _fac_right_body: VBoxContainer
var _fac_cam_btns: Dictionary = {}

# 6) Data Room Broadcast Controls (全新全寬體育廣播數據中心！)
var _lbl_data_title: Label
var _data_tabs_hb: HBoxContainer
var _data_main_body: VBoxContainer

# 7) Pre-Match Intro Controls
var _pm_top_vb: VBoxContainer
var _pm_home_vb: VBoxContainer
var _pm_away_vb: VBoxContainer
var _pm_vs_lbl: Label
var _pm_vs_hex: RadarChartControl
var _lbl_pm_div: Label
var _lbl_pm_stage: Label
var _lbl_pm_round: Label
var _lbl_pm_home_name: Label
var _lbl_pm_away_name: Label
var _pm_home_flag: Control
var _pm_away_flag: Control
var _lbl_pm_details: Label

# 8) Match Broadcast Controls
var _btn_m_tactic: Button
var _m_home_flag: Control
var _m_away_flag: Control
var _lbl_m_home_score: Label
var _lbl_m_away_score: Label
var _lbl_m_home_yc: Label
var _lbl_m_home_rc: Label
var _lbl_m_away_yc: Label
var _lbl_m_away_rc: Label
var _m_clock_dial: MatchClockControl
var _hl_badge_panel: PanelContainer
var _lbl_hl_badge: Label
var _carrier_bar: PanelContainer
var _carrier_portrait: Control
var _carrier_pos_badge: PanelContainer
var _lbl_carrier_pos: Label
var _lbl_carrier_name: Label
var _carrier_sta_bar: ProgressBar
var _carrier_card_icon: ColorRect
var _marker_row: HBoxContainer
var _lbl_marker_name: Label
var _marker_sta_bar: ProgressBar
var _marker_card_icon: ColorRect
var _lbl_m_comm_speaker: Label
var _lbl_m_comm_text: Label
var _goal_banner: PanelContainer
var _lbl_goal_text: Label
var _lbl_goal_sub: Label
var _goal_timer: float = 0.0
var _hikari_banner: PanelContainer
var _lbl_hikari_title: Label
var _lbl_hikari_sub: Label
var _hikari_timer: float = 0.0
var _m_speed_btns: Dictionary = {}
var _btn_m_mode: Button
var _btn_m_subs: Button
var _btn_m_skip: Button
var _subs_panel: PanelContainer
var _subs_body: VBoxContainer
var _sub_pick_starter_slot: int = -1
var _selected_match_mode: String = "highlights"
var _last_match_summary: Dictionary = {}
var _tac_pitch_view: PitchFormationControl = null
var _match_radar: MatchRadarControl = null
var _radar_tick: float = 0.0
var _lbl_m_weather: Label = null
var _lt_banner: PanelContainer = null
var _lt_accent: ColorRect = null
var _lbl_lt_tag: Label = null
var _lbl_lt_msg: Label = null
var _lt_timer: float = 0.0

# Negotiation State
var _neg_player: Dictionary = {}
var _neg_is_renewal: bool = false
var _neg_round: int = 1
var _neg_offer_salary: int = 1500
var _neg_years: int = 2

# v8.0 系統設定 (iPhone 字體放大 / BGM與音效獨立開關 / 比賽預設速度與模式)
const SETTINGS_PATH: String = "user://sakatsuku2002_settings.json"
var _font_scale_mode: String = "normal"
var _font_scale_mult: float = 1.0
var _default_match_speed: int = 1
var _mentor_pick_veteran_id: int = -1


func _load_user_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var f: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed as Dictionary
	_set_font_scale_mode(String(d.get("font_scale_mode", "normal")), false)
	_default_match_speed = clampi(int(d.get("default_match_speed", 1)), 1, 3)
	var m_mode: String = String(d.get("default_match_mode", "highlights"))
	if m_mode in ["highlights", "full", "instant"]:
		_selected_match_mode = m_mode
	if audio != null:
		audio.set_bgm_enabled(bool(d.get("bgm_enabled", true)))
		audio.set_sfx_enabled(bool(d.get("sfx_enabled", true)))


func _save_user_settings() -> void:
	var payload: Dictionary = {
		"font_scale_mode": _font_scale_mode,
		"default_match_speed": _default_match_speed,
		"default_match_mode": _selected_match_mode,
		"bgm_enabled": audio.bgm_enabled if audio != null else true,
		"sfx_enabled": audio.sfx_enabled if audio != null else true,
	}
	var f: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload))
		f.close()


func _apply_font_scale_recursive(node: Node, prev_mult: float, new_mult: float) -> void:
	if node == null or prev_mult <= 0.01:
		return
	if node is Label or node is Button:
		var ctrl: Control = node as Control
		if ctrl.has_theme_font_size_override("font_size"):
			var cur_sz: int = ctrl.get_theme_font_size("font_size")
			var base_sz: float = float(cur_sz) / prev_mult
			ctrl.add_theme_font_size_override("font_size", clampi(int(roundf(base_sz * new_mult)), 11, 58))
	for ch: Node in node.get_children():
		_apply_font_scale_recursive(ch, prev_mult, new_mult)


func _set_font_scale_mode(mode: String, refresh_now: bool = true) -> void:
	var prev_mult: float = _font_scale_mult
	if mode == "large":
		_font_scale_mode = "large"
		_font_scale_mult = 1.15
	elif mode == "xlarge":
		_font_scale_mode = "xlarge"
		_font_scale_mult = 1.26
	else:
		_font_scale_mode = "normal"
		_font_scale_mult = 1.0
	if _root != null and _root.theme != null:
		_root.theme.default_font_size = int(roundf(18.0 * _font_scale_mult))
	if _root != null and absf(_font_scale_mult - prev_mult) > 0.005:
		_apply_font_scale_recursive(_root, prev_mult, _font_scale_mult)
	if refresh_now:
		_save_user_settings()
		if _screen_mode == "office":
			_refresh_office_screen()
		elif _screen_mode == "tactics":
			_refresh_tactics_screen()
		elif _screen_mode == "practice":
			_refresh_practice_screen()
		elif _screen_mode == "personnel":
			_refresh_personnel_screen()
		elif _screen_mode == "facilities":
			_refresh_facilities_screen()
		elif _screen_mode == "data":
			_refresh_data_screen()


func _make_grade_badge(val: int, font_sz: int = 12) -> PanelContainer:
	var grd: String = GameState.stat_to_grade(val)
	var col: Color = GameState.grade_color(grd)
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", _make_box(col, Color(1.0, 1.0, 1.0, 0.88), 1, 4, 6, 1))
	var l: Label = _make_label(grd, font_sz, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 1)
	l.custom_minimum_size = Vector2(18, 0)
	p.add_child(l)
	return p


func _make_dual_atk_def_pillars(p: Dictionary, compact: bool = true) -> Control:
	# Classic Sakatsuku 2002 Dual Pillars: Red-Orange Attack Bar + Royal-Blue Defense Bar (NO raw numbers!)
	var atk_v: int = GameState.calc_atk_rating(p)
	var def_v: int = GameState.calc_def_rating(p)
	var atk_g: String = GameState.stat_to_grade(atk_v)
	var def_g: String = GameState.stat_to_grade(def_v)
	if compact:
		var box: VBoxContainer = VBoxContainer.new()
		box.custom_minimum_size = Vector2(82, 0)
		box.add_theme_constant_override("separation", 2)
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		for row_d: Dictionary in [
			{"tag": "攻", "v": atk_v, "g": atk_g, "col": Color(0.96, 0.30, 0.16, 1.0), "tc": Color(0.76, 0.16, 0.10, 1.0)},
			{"tag": "守", "v": def_v, "g": def_g, "col": Color(0.14, 0.56, 0.96, 1.0), "tc": Color(0.08, 0.32, 0.72, 1.0)},
		]:
			var hb: HBoxContainer = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 3)
			hb.alignment = BoxContainer.ALIGNMENT_CENTER
			box.add_child(hb)
			hb.add_child(_make_label(String(row_d["tag"]), 10, row_d["tc"] as Color, HORIZONTAL_ALIGNMENT_LEFT, 0))
			var pb: ProgressBar = ProgressBar.new()
			pb.min_value = 0.0
			pb.max_value = 100.0
			pb.value = float(row_d["v"])
			pb.show_percentage = false
			pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pb.custom_minimum_size = Vector2(40, 7)
			pb.add_theme_stylebox_override("background", _make_box(Color(0.12, 0.18, 0.30, 0.85), Color(0.72, 0.80, 0.92, 0.85), 1, 2, 0, 0))
			pb.add_theme_stylebox_override("fill", _make_box(row_d["col"] as Color, Color(1.0, 1.0, 1.0, 0.5), 0, 2, 0, 0))
			hb.add_child(pb)
			var gl: Label = _make_label(String(row_d["g"]), 10, GameState.grade_color(String(row_d["g"])), HORIZONTAL_ALIGNMENT_RIGHT, 0)
			gl.custom_minimum_size = Vector2(12, 0)
			hb.add_child(gl)
		return box
	else:
		# Detailed dual vertical pillars card (classic 2002 twin vertical columns: left red Atk, right blue Def)
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(Color(0.95, 0.97, 1.0, 0.96), Color(0.56, 0.68, 0.86, 0.95), 2, 6, 8, 6))
		var hb2: HBoxContainer = HBoxContainer.new()
		hb2.add_theme_constant_override("separation", 10)
		hb2.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(hb2)
		for col_d: Dictionary in [
			{"tag": "進攻力", "v": atk_v, "g": atk_g, "col": Color(0.96, 0.30, 0.16, 1.0), "tc": Color(0.76, 0.14, 0.10, 1.0)},
			{"tag": "防守力", "v": def_v, "g": def_g, "col": Color(0.14, 0.56, 0.96, 1.0), "tc": Color(0.08, 0.30, 0.72, 1.0)},
		]:
			var cv: VBoxContainer = VBoxContainer.new()
			cv.alignment = BoxContainer.ALIGNMENT_CENTER
			cv.add_theme_constant_override("separation", 3)
			hb2.add_child(cv)
			cv.add_child(_make_label(String(col_d["g"]), 14, GameState.grade_color(String(col_d["g"])), HORIZONTAL_ALIGNMENT_CENTER, 0))
			var track: PanelContainer = PanelContainer.new()
			track.custom_minimum_size = Vector2(24, 84)
			track.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.14, 0.28, 0.92), Color(0.78, 0.86, 0.96, 0.95), 1, 3, 2, 2))
			var fill_vb: VBoxContainer = VBoxContainer.new()
			fill_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
			fill_vb.add_theme_constant_override("separation", 0)
			track.add_child(fill_vb)
			var ratio: float = clampf(float(col_d["v"]) / 100.0, 0.08, 1.0)
			var sp_top: Control = Control.new()
			sp_top.size_flags_vertical = Control.SIZE_EXPAND_FILL
			sp_top.size_flags_stretch_ratio = maxf(0.02, 1.0 - ratio)
			fill_vb.add_child(sp_top)
			var bar_r: ColorRect = ColorRect.new()
			bar_r.color = col_d["col"] as Color
			bar_r.size_flags_vertical = Control.SIZE_EXPAND_FILL
			bar_r.size_flags_stretch_ratio = ratio
			fill_vb.add_child(bar_r)
			cv.add_child(track)
			cv.add_child(_make_label(String(col_d["tag"]), 11, col_d["tc"] as Color, HORIZONTAL_ALIGNMENT_CENTER, 0))
		return card


func setup(p_state: GameState, p_audio: AudioSFX, p_world_3d: ClubWorld3D = null) -> void:
	state = p_state
	audio = p_audio
	world_3d = p_world_3d
	match_view = p_world_3d

	_load_user_settings()
	_load_assets()
	_build_root_theme()
	_build_all_layers()
	_connect_world_signals()

	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("office")

	_show_title_screen()


func _process(delta: float) -> void:
	_pulse_time += delta
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_panel != null:
			_toast_panel.visible = false
	if _goal_timer > 0.0:
		_goal_timer -= delta
		if _goal_timer <= 0.0 and _goal_banner != null:
			_goal_banner.visible = false
	if _lt_timer > 0.0:
		_lt_timer -= delta
		if _lt_timer <= 0.0 and _lt_banner != null:
			_lt_banner.visible = false
	if _hikari_timer > 0.0:
		_hikari_timer -= delta
		if _hikari_vignette != null:
			_hikari_vignette.visible = true
			_hikari_vignette.color = Color(0.0, 0.02, 0.08, clampf(_hikari_timer / 2.4 * 0.46, 0.0, 0.46))
		if _hikari_timer <= 0.0:
			if _hikari_banner != null:
				_hikari_banner.visible = false
			if _hikari_vignette != null:
				_hikari_vignette.visible = false
	if _in_match and _match_radar != null and world_3d != null:
		_radar_tick += delta
		if _radar_tick >= 0.08:
			_radar_tick = 0.0
			_match_radar.update_radar(world_3d.get_radar_snapshot())
	if _screen_mode == "prematch" and _prematch_timer > 0.0:
		_prematch_timer -= delta
		if _prematch_timer <= 0.0:
			_launch_live_match_from_prematch()
	# 比賽日讓 Office「★ 試合進行」按鈕持續呼吸發光！
	if _screen_mode == "office" and _off_match_day:
		var pulse: float = 1.0 + 0.03 * sin(_pulse_time * 5.2)
		var g: float = 1.0 + 0.16 * (0.5 + 0.5 * sin(_pulse_time * 5.2))
		for adv_b: Button in [_btn_off_advance, _btn_off_advance_big]:
			if adv_b != null and adv_b.is_visible_in_tree():
				adv_b.pivot_offset = adv_b.size * 0.5
				adv_b.scale = Vector2(pulse, pulse)
				adv_b.modulate = Color(g, g * 0.97, 0.90, 1.0)


func _load_bulletproof_cjk_font() -> Font:
	var base_font: Font = null
	if ResourceLoader.exists(FONT_PATH):
		var loaded: Font = load(FONT_PATH) as Font
		if loaded != null and loaded.has_char(0x7403) and loaded.has_char(0x6703):
			base_font = loaded
	if base_font == null:
		var raw_ff: FontFile = FontFile.new()
		if raw_ff.load_dynamic_font(FONT_PATH) == OK and raw_ff.has_char(0x7403):
			base_font = raw_ff
	var sys_fb: SystemFont = SystemFont.new()
	sys_fb.font_names = PackedStringArray([
		"PingFang HK", "PingFang TC", "Hiragino Sans", "Heiti TC",
		"Noto Sans CJK HK", "Noto Sans CJK TC", "Noto Sans CJK SC", "sans-serif"
	])
	sys_fb.font_weight = 700
	sys_fb.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	if base_font != null:
		var fv: FontVariation = FontVariation.new()
		fv.base_font = base_font
		var fbs: Array[Font] = [sys_fb]
		fv.fallbacks = fbs
		return fv
	return sys_fb


func _load_assets() -> void:
	_font = _load_bulletproof_cjk_font()
	if ResourceLoader.exists(SECRETARY_TEX_PATH):
		_sec_tex = load(SECRETARY_TEX_PATH) as Texture2D
	if ResourceLoader.exists(COACH_TEX_PATH):
		_coach_tex = load(COACH_TEX_PATH) as Texture2D
	if ResourceLoader.exists(COMMENTATORS_TEX_PATH):
		_comm_tex = load(COMMENTATORS_TEX_PATH) as Texture2D
	if ResourceLoader.exists(OFFICE_BG_TEX_PATH):
		_office_bg_tex = load(OFFICE_BG_TEX_PATH) as Texture2D
	_ui_tex.clear()
	for k: String in UI_SKIN_PATHS.keys():
		var p: String = String(UI_SKIN_PATHS[k])
		if ResourceLoader.exists(p):
			_ui_tex[k] = load(p) as Texture2D
	# v7.0 明亮銀白金屬 2002 UI 貼圖與 5 款高清透明運動圖示 (ZERO AI faces!)
	var v7_assets: Dictionary = {
		"v7_dock": "res://assets/ui_v7/dock_silver.png",
		"v7_pearl": "res://assets/ui_v7/card_pearl.png",
		"v7_ribbon": "res://assets/ui_v7/ribbon_royal.png",
		"v7_hero": "res://assets/ui_v7/btn_hero_crimson.png",
		"v7_hero_hi": "res://assets/ui_v7/btn_hero_crimson_hi.png",
		"v7_blue_tab": "res://assets/ui_v7/btn_blue_tab.png",
		"v7_silver_tab": "res://assets/ui_v7/btn_silver_tab.png",
		"icon_train": "res://assets/ui_v7/icon_train.png",
		"icon_squad": "res://assets/ui_v7/icon_squad.png",
		"icon_scout": "res://assets/ui_v7/icon_scout.png",
		"icon_facility": "res://assets/ui_v7/icon_facility.png",
		"icon_data": "res://assets/ui_v7/icon_data.png",
	}
	for vk: String in v7_assets.keys():
		var vp: String = String(v7_assets[vk])
		if ResourceLoader.exists(vp):
			_ui_tex[vk] = load(vp) as Texture2D


func _build_root_theme() -> void:
	_root = Control.new()
	_root.name = "RootControl"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var th: Theme = Theme.new()
	if _font != null:
		th.default_font = _font
		th.default_font_size = 18
		for ctrl_type: StringName in [&"Label", &"Button", &"RichTextLabel", &"LineEdit", &"OptionButton", &"TabBar"]:
			th.set_font(&"font", ctrl_type, _font)
	_root.theme = th
	add_child(_root)
	_apply_safe_area()
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_apply_safe_area):
		get_viewport().size_changed.connect(_apply_safe_area)


func _apply_safe_area() -> void:
	if _root == null:
		return
	var win_sz: Vector2i = DisplayServer.window_get_size()
	if win_sz.x <= 0 or win_sz.y <= 0:
		return
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return
	var vp_sz: Vector2 = get_viewport().get_visible_rect().size
	if vp_sz.x <= 0.0 or vp_sz.y <= 0.0:
		return
	var sx: float = vp_sz.x / float(win_sz.x)
	var sy: float = vp_sz.y / float(win_sz.y)
	_root.offset_left = clampf(float(safe.position.x) * sx, 0.0, 40.0)
	_root.offset_top = clampf(float(safe.position.y) * sy, 0.0, 22.0)
	_root.offset_right = -clampf(float(win_sz.x - (safe.position.x + safe.size.x)) * sx, 0.0, 40.0)
	_root.offset_bottom = -clampf(float(win_sz.y - (safe.position.y + safe.size.y)) * sy, 0.0, 18.0)


func _connect_world_signals() -> void:
	if world_3d == null:
		return
	if not world_3d.score_changed.is_connected(_on_match_score_changed):
		world_3d.score_changed.connect(_on_match_score_changed)
	if not world_3d.clock_changed.is_connected(_on_match_clock_changed):
		world_3d.clock_changed.connect(_on_match_clock_changed)
	if not world_3d.commentary_posted.is_connected(_on_match_commentary):
		world_3d.commentary_posted.connect(_on_match_commentary)
	if not world_3d.hikari_triggered.is_connected(_on_match_hikari):
		world_3d.hikari_triggered.connect(_on_match_hikari)
	if not world_3d.sfx_requested.is_connected(_on_world_sfx):
		world_3d.sfx_requested.connect(_on_world_sfx)
	if not world_3d.match_finished.is_connected(_on_match_finished):
		world_3d.match_finished.connect(_on_match_finished)
	if world_3d.has_signal("carrier_changed") and not world_3d.is_connected("carrier_changed", _on_match_carrier_changed):
		world_3d.connect("carrier_changed", _on_match_carrier_changed)
	if world_3d.has_signal("highlight_state_changed") and not world_3d.is_connected("highlight_state_changed", _on_match_highlight_state_changed):
		world_3d.connect("highlight_state_changed", _on_match_highlight_state_changed)
	if world_3d.has_signal("match_hud_updated") and not world_3d.is_connected("match_hud_updated", _on_match_hud_updated):
		world_3d.connect("match_hud_updated", _on_match_hud_updated)
	if world_3d.has_signal("halftime_talk_requested") and not world_3d.is_connected("halftime_talk_requested", _open_halftime_talk_modal):
		world_3d.connect("halftime_talk_requested", _open_halftime_talk_modal)
	if world_3d.has_signal("penalty_shootout_requested") and not world_3d.is_connected("penalty_shootout_requested", _open_penalty_shootout_modal):
		world_3d.connect("penalty_shootout_requested", _open_penalty_shootout_modal)


func _make_v7_panel(key: String, fallback_bg: Color = Color(0.94, 0.96, 0.99, 0.96), px: int = 12, py: int = 8) -> StyleBox:
	if _ui_tex.has(key) and _ui_tex[key] is Texture2D:
		var st: StyleBoxTexture = StyleBoxTexture.new()
		st.texture = _ui_tex[key] as Texture2D
		st.texture_margin_left = 18.0
		st.texture_margin_right = 18.0
		st.texture_margin_top = 14.0
		st.texture_margin_bottom = 14.0
		st.content_margin_left = float(px)
		st.content_margin_right = float(px)
		st.content_margin_top = float(py)
		st.content_margin_bottom = float(py)
		return st
	return _make_box(fallback_bg, Color(0.58, 0.68, 0.82, 0.95), 2, 10, px, py)


func _style_v7_button(btn: Button, skin_norm: String, skin_hi: String, txt_col: Color, font_sz: int = 15, px: int = 12, py: int = 6) -> void:
	var sn: StyleBox = _make_v7_panel(skin_norm, Color(0.94, 0.96, 0.99, 0.96), px, py)
	var sh: StyleBox = _make_v7_panel(skin_hi, Color(0.98, 0.99, 1.0, 1.0), px, py)
	btn.add_theme_stylebox_override("normal", sn)
	btn.add_theme_stylebox_override("hover", sh)
	btn.add_theme_stylebox_override("pressed", sh)
	btn.add_theme_stylebox_override("focus", sh)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", txt_col)
	btn.add_theme_color_override("font_pressed_color", txt_col)
	btn.add_theme_font_size_override("font_size", maxi(13, int(roundf(float(font_sz) * _font_scale_mult))))
	if txt_col.r > 0.7:
		btn.add_theme_color_override("font_outline_color", Color(0.06, 0.08, 0.14, 0.92))
		btn.add_theme_constant_override("outline_size", 3)
	else:
		btn.add_theme_constant_override("outline_size", 0)
	SegaUIAnim.bind_link(btn)


# ==============================================================================
# 樣式與連結動畫統一工具 (v4.1 拉絲金屬 StyleBoxTexture + iPhone 清晰大字體 + 安全觸控)
# ==============================================================================
func _make_tex_box(skin_key: String, fallback_bg: Color, px: int = 10, py: int = 5) -> StyleBox:
	if _ui_tex.has(skin_key) and _ui_tex[skin_key] is Texture2D:
		var st: StyleBoxTexture = StyleBoxTexture.new()
		st.texture = _ui_tex[skin_key] as Texture2D
		st.texture_margin_left = 10.0
		st.texture_margin_right = 10.0
		st.texture_margin_top = 8.0
		st.texture_margin_bottom = 8.0
		st.content_margin_left = float(px)
		st.content_margin_right = float(px)
		st.content_margin_top = float(py)
		st.content_margin_bottom = float(py)
		return st
	return _make_box(fallback_bg, COL_CHROME_EDGE, 2, 3, px, py)


func _style_tex_button(
	btn: Button,
	skin_norm: String,
	skin_hi: String,
	fallback_bg: Color,
	txt_col: Color = Color.WHITE,
	font_sz: int = 16,
	hover_shift: Vector2 = Vector2.ZERO
) -> void:
	var n: StyleBox = _make_tex_box(skin_norm, fallback_bg, 10, 4)
	var h: StyleBox = _make_tex_box(skin_hi, fallback_bg.lightened(0.20), 10, 4)
	var p: StyleBox = _make_box(fallback_bg.lightened(0.14), COL_GOLD, 2, 4, 10, 4)
	p.content_margin_top = 6.0
	p.content_margin_bottom = 2.0
	var d: StyleBox = _make_box(Color(0.20, 0.24, 0.28, 0.72), Color(0.45, 0.48, 0.52, 0.7), 1, 3, 10, 4)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("focus", h)
	btn.add_theme_stylebox_override("disabled", d)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", COL_GOLD)
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.97, 0.78, 1.0))
	btn.add_theme_color_override("font_disabled_color", Color(0.7, 0.74, 0.78, 0.7))
	var eff_sz: int = maxi(15, int(roundf(float(font_sz) * 1.12)))
	btn.add_theme_font_size_override("font_size", eff_sz)
	SegaUIAnim.bind_link(btn, 1.05, 0.88, hover_shift)


func _get_grad_panel_tex(bg: Color, border: Color, bw: int, radius: int) -> ImageTexture:
	var key: String = "v59_%s_%s_%d_%d" % [bg.to_html(true), border.to_html(true), bw, radius]
	if _grad_box_cache.has(key):
		return _grad_box_cache[key] as ImageTexture

	var w: int = 64
	var h: int = 64
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	# ★ SEGA 2002 HD Remaster 拉絲琉璃質感 9-Slice（64x64 抗鋸齒斜切角＋雙層柔光頂部高光＋香檳金內框細線，Retina 螢幕零顆粒感！）
	var eff_a: float = clampf(bg.a, 0.44, 0.96)
	var is_light_paper: bool = (bg.r + bg.g + bg.b) > 2.05
	var c_top: Color = bg.lightened(0.11 if is_light_paper else 0.22)
	c_top.a = minf(0.97, eff_a + 0.03)
	var c_mid: Color = Color(bg.r, bg.g, bg.b, eff_a)
	var c_bot: Color = bg.darkened(0.10 if is_light_paper else 0.28)
	c_bot.a = minf(0.98, eff_a + 0.04)
	var c_warm: Color = Color(
		clampf(bg.r + 0.06, 0.0, 1.0),
		clampf(bg.g + 0.04, 0.0, 1.0),
		clampf(bg.b + 0.01, 0.0, 1.0),
		eff_a
	)
	var cut: float = float(clampi(radius + 4, 6, 13))
	var bw_f: float = float(clampi(bw, 1, 3))
	var bw_i: int = int(bw_f)

	for y: int in range(h):
		var ty: float = float(y) / float(h - 1)
		var v_col: Color = c_top.lerp(c_mid, ty / 0.38) if ty < 0.38 else c_mid.lerp(c_bot, (ty - 0.38) / 0.62)
		# 細緻平滑琉璃頂光（無顆粒感斜紋）
		var top_gloss: float = pow(maxf(0.0, 1.0 - ty / 0.34), 1.6) * (0.10 if is_light_paper else 0.20)
		for x: int in range(w):
			var fx: float = float(x)
			var fy: float = float(y)
			# 抗鋸齒非對稱 45° 斜切角（左上＋右下）
			var d_tl: float = fx + fy
			var d_br: float = float(w - 1 - x) + float(h - 1 - y)
			var edge_cov: float = clampf(minf(d_tl - cut, d_br - cut) + 1.0, 0.0, 1.0)
			if edge_cov <= 0.001:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue

			var on_tl_chamfer: bool = d_tl < cut + bw_f + 1.2
			var on_br_chamfer: bool = d_br < cut + bw_f + 1.2
			var on_top: bool = y < bw_i
			var on_left: bool = x < bw_i
			var on_bot: bool = y >= h - bw_i
			var on_right: bool = x >= w - bw_i

			var out_c: Color
			if on_top or on_left or on_tl_chamfer:
				# 左上香檳金屬高光邊
				out_c = border.lightened(0.24)
				out_c.a = clampf(border.a, 0.78, 0.98) * edge_cov
			elif on_bot or on_right or on_br_chamfer:
				# 右下沉穩金屬暗角倒角
				out_c = border.darkened(0.36)
				out_c.a = clampf(border.a, 0.80, 0.98) * edge_cov
			else:
				var tx: float = float(x) / float(w - 1)
				var px_c: Color = v_col.lerp(c_warm, tx * 0.22)
				# 左側運動直播 3px 精細強調色飾條
				if x >= bw_i and x < bw_i + 3 and d_tl > cut + 2.0:
					px_c = px_c.lerp(border, 0.36)
				# 頂部平滑玻璃高光層
				if top_gloss > 0.001:
					px_c.r = minf(1.0, px_c.r + (1.0 - px_c.r) * top_gloss)
					px_c.g = minf(1.0, px_c.g + (1.0 - px_c.g) * top_gloss)
					px_c.b = minf(1.0, px_c.b + (1.0 - px_c.b) * top_gloss)
				# 內層 1px 細金白亮線（頂邊）與微暗底線（底邊）
				if y == bw_i and d_tl > cut + 2.0:
					px_c = px_c.lerp(Color(1.0, 0.98, 0.90, px_c.a), 0.42)
				elif y == h - bw_i - 1 and d_br > cut + 2.0:
					px_c = px_c.darkened(0.22)
				out_c = px_c
				out_c.a *= edge_cov
			img.set_pixel(x, y, out_c)

	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_grad_box_cache[key] = tex
	return tex


func _make_box(
	bg: Color,
	border: Color = COL_CHROME_EDGE,
	bw: int = 2,
	radius: int = 4,
	px: int = 8,
	py: int = 5
) -> StyleBox:
	var st: StyleBoxTexture = StyleBoxTexture.new()
	st.texture = _get_grad_panel_tex(bg, border, bw, maxi(radius, 3))
	var m: float = float(clampi(maxi(radius, 3) + bw + 8, 12, 20))
	st.texture_margin_left = m
	st.texture_margin_right = m
	st.texture_margin_top = m
	st.texture_margin_bottom = m
	st.content_margin_left = float(px)
	st.content_margin_right = float(px)
	st.content_margin_top = float(py)
	st.content_margin_bottom = float(py)
	return st


func _make_3d_portrait(kind: String, sz: Vector2, animate: bool = false, player_data: Dictionary = {}, kit_override: Color = Color(0, 0, 0, 0)) -> Control:
	var p3d: Control = Portrait3DControl.new(sz, animate)
	if kind == "secretary":
		p3d.call("set_secretary")
	elif kind == "coach":
		p3d.call("set_coach")
	elif kind == "commentator":
		p3d.call("set_commentators")
	else:
		var kc: Color = kit_override if kit_override.a > 0.1 else (state.kit_color if state != null else Color.html(_selected_kit_hex))
		p3d.call("set_player", player_data, kc, COL_GOLD)
	return p3d


func _style_link_button(
	btn: Button,
	bg: Color,
	bg_hi: Color,
	border: Color = COL_CHROME_EDGE,
	txt_col: Color = Color.WHITE,
	font_sz: int = 15,
	radius: int = 4,
	hover_shift: Vector2 = Vector2.ZERO
) -> void:
	var n: StyleBox = _make_box(bg, border, 2, maxi(radius, 4), 10, 4)
	var h: StyleBox = _make_box(bg_hi, COL_GOLD, 2, maxi(radius, 4), 10, 4)
	var p: StyleBox = _make_box(bg_hi.lightened(0.12), Color(1.0, 0.92, 0.42, 1.0), 3, maxi(radius, 4), 10, 4)
	p.content_margin_top = 6.0
	p.content_margin_bottom = 2.0
	var d: StyleBox = _make_box(Color(0.20, 0.24, 0.30, 0.68), Color(0.50, 0.56, 0.64, 0.65), 1, maxi(radius, 4), 10, 4)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("focus", h)
	btn.add_theme_stylebox_override("disabled", d)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", COL_GOLD)
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.98, 0.80, 1.0))
	btn.add_theme_color_override("font_disabled_color", Color(0.7, 0.74, 0.78, 0.7))
	var eff_sz: int = maxi(15, int(roundf(float(font_sz) * 1.12 * _font_scale_mult)))
	btn.add_theme_font_size_override("font_size", eff_sz)
	SegaUIAnim.bind_link(btn, 1.05, 0.88, hover_shift)


func _make_label(
	txt: String,
	sz: int = 15,
	col: Color = Color.WHITE,
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	outline_sz: int = 2
) -> Label:
	var l: Label = Label.new()
	l.text = txt
	l.horizontal_alignment = align
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var eff_sz: int = sz if sz >= 32 else maxi(15, int(roundf(float(sz) * 1.16 * _font_scale_mult)))
	l.add_theme_font_size_override("font_size", eff_sz)
	l.add_theme_color_override("font_color", col)
	if outline_sz > 0:
		l.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.86))
		l.add_theme_constant_override("outline_size", outline_sz)
		l.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.44))
		l.add_theme_constant_override("shadow_offset_x", 1)
		l.add_theme_constant_override("shadow_offset_y", 2)
		l.add_theme_constant_override("shadow_outline_size", 1)
	return l


func _make_pos_badge(pos: String) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var c: Color = Color(0.14, 0.58, 0.22, 1.0)
	if pos == "GK":
		c = Color(0.84, 0.62, 0.06, 1.0)
	elif pos == "DF":
		c = Color(0.12, 0.40, 0.82, 1.0)
	elif pos == "FW":
		c = Color(0.82, 0.16, 0.16, 1.0)
	p.add_theme_stylebox_override("panel", _make_box(c, Color.WHITE, 1, 2, 4, 1))
	p.custom_minimum_size = Vector2(38, 22)
	p.add_child(_make_label(pos, 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 1))
	return p


func _get_rank_letter(v: int) -> String:
	if v >= 90:
		return "S"
	elif v >= 78:
		return "A"
	elif v >= 65:
		return "B"
	elif v >= 50:
		return "C"
	return "D"


func _get_rank_color(v: int) -> Color:
	if v >= 90:
		return Color(1.0, 0.42, 0.72, 1.0)
	elif v >= 78:
		return COL_GOLD
	elif v >= 65:
		return Color(0.38, 0.94, 0.52, 1.0)
	elif v >= 50:
		return Color(0.45, 0.82, 1.0, 1.0)
	return Color(0.72, 0.78, 0.86, 1.0)


func _get_cond_arrow(cond: int) -> Dictionary:
	if cond >= 85:
		return {"txt": "▲▲ 絕好調", "col": Color(1.0, 0.56, 0.18, 1.0)}
	elif cond >= 65:
		return {"txt": "▲ 好調", "col": Color(0.40, 0.96, 0.48, 1.0)}
	elif cond >= 40:
		return {"txt": "● 普通", "col": Color(0.60, 0.86, 1.0, 1.0)}
	return {"txt": "▼ 不調", "col": Color(0.76, 0.58, 1.0, 1.0)}


func _play_sfx(k: String) -> void:
	if audio != null:
		audio.play(k)


func _show_toast(msg: String) -> void:
	if msg.strip_edges() == "":
		return
	if _toast_label != null and _toast_panel != null:
		_toast_label.text = msg
		_toast_panel.visible = true
		SegaUIAnim.punch_banner(_toast_panel, 1.12, 0.20)
		_toast_timer = 3.2


func _clear_container(c: Node) -> void:
	for ch: Node in c.get_children():
		ch.queue_free()


func _hide_all_layers() -> void:
	_title_layer.visible = false
	_office_layer.visible = false
	_tactics_layer.visible = false
	_practice_layer.visible = false
	_personnel_layer.visible = false
	_facilities_layer.visible = false
	_data_layer.visible = false
	_prematch_layer.visible = false
	_match_layer.visible = false


func _flash_screen_wipe(tint: Color = Color(0.05, 0.18, 0.44, 0.62)) -> void:
	SegaUIAnim.flash_curtain(_transition_curtain, tint, 0.26)
	if _root == null or not is_inside_tree():
		return
	var vp_w: float = 960.0
	var vp_h: float = 540.0
	if get_viewport() != null:
		var vs: Vector2 = get_viewport().get_visible_rect().size
		if vs.x >= 100.0 and vs.y >= 100.0:
			vp_w = vs.x
			vp_h = vs.y
	var sweep: ColorRect = ColorRect.new()
	sweep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sweep.color = Color(1.0, 0.94, 0.68, 0.32)
	sweep.size = Vector2(96.0, vp_h * 1.6)
	sweep.rotation = deg_to_rad(18.0)
	sweep.position = Vector2(-180.0, -vp_h * 0.25)
	_root.add_child(sweep)
	var tw: Tween = sweep.create_tween()
	tw.set_trans(Tween.TRANS_CUBIC)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(sweep, "position:x", vp_w + 180.0, 0.30)
	tw.parallel().tween_property(sweep, "modulate:a", 0.0, 0.30)
	tw.finished.connect(func() -> void:
		if is_instance_valid(sweep):
			sweep.queue_free()
	)


# ==============================================================================
# 建構全部獨立圖層 (3D 社長室與 3D 秘書直接由 ClubWorld3D 渲染，唔再被 2D 圖層遮蓋！)
# ==============================================================================
func _build_all_layers() -> void:
	_build_title_layer()
	_build_office_layer()
	_build_tactics_layer()
	_build_practice_layer()
	_build_personnel_layer()
	_build_facilities_layer()
	_build_data_layer()
	_build_prematch_layer()
	_build_match_layer()
	_build_modal_and_toast()


# ==============================================================================
# 0) 開局球會設立畫面 (全即時 3D 社長室 ＋ 真人 3D 秘書步出歡迎！)
# ==============================================================================
func _build_title_layer() -> void:
	_title_layer = Control.new()
	_title_layer.name = "TitleLayer"
	_title_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_title_layer)

	var top_strip: PanelContainer = PanelContainer.new()
	top_strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_strip.offset_left = 0
	top_strip.offset_top = 0
	top_strip.offset_right = 0
	top_strip.offset_bottom = 48
	top_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_strip.add_theme_stylebox_override("panel", _make_tex_box("office_top", COL_OFFICE_CRIMSON, 14, 4))
	_title_layer.add_child(top_strip)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_strip.add_child(top_hb)
	var t1: Label = _make_label("J.LEAGUE 創造球會特大號 2002 加強版", 20, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 3)
	t1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(t1)
	top_hb.add_child(_make_label("SEGA FULL-3D", 15, COL_DIGITAL_CYAN))

	# 左下秘書歡迎框 (比例錨點 0.015..0.445，完全唔會同右側設定卡重疊，仲留空正中俾 3D 秘書行出嚟！)
	var sec_box: PanelContainer = PanelContainer.new()
	sec_box.anchor_left = 0.015
	sec_box.anchor_right = 0.445
	sec_box.anchor_top = 0.72
	sec_box.anchor_bottom = 0.975
	sec_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sec_box.add_theme_stylebox_override("panel", _make_box(Color(0.03, 0.04, 0.07, 0.90), Color.WHITE, 2, 2, 10, 6))
	_title_layer.add_child(sec_box)
	var shb: HBoxContainer = HBoxContainer.new()
	shb.add_theme_constant_override("separation", 10)
	shb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sec_box.add_child(shb)
	shb.add_child(_make_3d_portrait("secretary", Vector2(76, 76), true))
	var stxt: Label = _make_label(
		"秘書 佐藤美咲：\n「歡迎就任代表！請喺右邊揀成立地方、12色隊服同王牌，即刻入社長室開季！」",
		14, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1
	)
	stxt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stxt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shb.add_child(stxt)

	# 右側球會設立卡片 (比例錨點 0.465..0.985，任何 iPhone 比例都零重疊！)
	var card: PanelContainer = PanelContainer.new()
	card.anchor_left = 0.465
	card.anchor_right = 0.985
	card.anchor_top = 0.105
	card.anchor_bottom = 0.975
	card.add_theme_stylebox_override("panel", _make_box(COL_DEEP_NAVY, COL_CHROME_EDGE, 2, 5, 0, 0))
	_title_layer.add_child(card)

	var card_vb: VBoxContainer = VBoxContainer.new()
	card_vb.add_theme_constant_override("separation", 0)
	card.add_child(card_vb)

	var hdr: PanelContainer = PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", _make_tex_box("silver_top", COL_SILVER_TOP, 12, 5))
	hdr.add_child(_make_label("Club Creation — 新球會設立登錄", 16, COL_INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, 0))
	card_vb.add_child(hdr)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card_vb.add_child(sc)
	var pad: MarginContainer = MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 12)
	pad.add_theme_constant_override("margin_right", 12)
	pad.add_theme_constant_override("margin_top", 8)
	pad.add_theme_constant_override("margin_bottom", 8)
	sc.add_child(pad)

	var form: VBoxContainer = VBoxContainer.new()
	form.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	form.add_theme_constant_override("separation", 7)
	pad.add_child(form)

	# 1) 球會名稱 ＋ 專屬隊旗即時預覽
	var r1: HBoxContainer = HBoxContainer.new()
	r1.add_theme_constant_override("separation", 8)
	form.add_child(r1)
	var c1: VBoxContainer = VBoxContainer.new()
	c1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c1.add_child(_make_label("球會名稱", 13, COL_GOLD))
	_inp_club_name = LineEdit.new()
	_inp_club_name.text = "九龍FC"
	_inp_club_name.add_theme_stylebox_override("normal", _make_box(COL_OFFICE_DARK, COL_CHROME_EDGE, 1, 4, 8, 4))
	_inp_club_name.add_theme_color_override("font_color", Color.WHITE)
	_inp_club_name.add_theme_font_size_override("font_size", 17)
	c1.add_child(_inp_club_name)
	r1.add_child(c1)

	var flag_box: PanelContainer = PanelContainer.new()
	flag_box.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.10, 0.22, 0.84), COL_GOLD, 2, 4, 4, 4))
	_title_flag_preview = ClubFlagControl.new()
	_title_flag_preview.custom_minimum_size = Vector2(88, 56)
	flag_box.add_child(_title_flag_preview)
	r1.add_child(flag_box)

	# 2) 成立地區選擇 (6 大地方：不同經濟等級、開局資金、球迷、建費與青訓方向！)
	form.add_child(_make_label("成立根據地 (選擇地方・影響經濟、資金、球迷與發展方向)", 13, COL_GOLD))
	var reg_grid: GridContainer = GridContainer.new()
	reg_grid.columns = 3
	reg_grid.add_theme_constant_override("h_separation", 4)
	reg_grid.add_theme_constant_override("v_separation", 4)
	form.add_child(reg_grid)
	_region_btns.clear()
	for r_var: Variant in GameState.REGIONS_DEF:
		var rd: Dictionary = r_var as Dictionary
		var rid: String = String(rd["id"])
		var rb: Button = Button.new()
		rb.text = "%s [經濟%s]" % [String(rd["name"]), String(rd["econ_rank"])]
		rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rb.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_region_id = rid
			if _inp_hometown != null:
				_inp_hometown.text = String(rd["name"])
			_refresh_title_styles()
		)
		reg_grid.add_child(rb)
		_region_btns.append(rb)

	var reg_card: PanelContainer = PanelContainer.new()
	reg_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reg_card.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.16, 0.30, 0.84), COL_DIGITAL_CYAN, 1, 4, 8, 5))
	_lbl_region_detail = _make_label("", 12, Color(0.92, 0.97, 1.0, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_lbl_region_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reg_card.add_child(_lbl_region_detail)
	form.add_child(reg_card)

	# 隱藏但保留自訂城市名欄位（向下相容）
	_inp_hometown = LineEdit.new()
	_inp_hometown.text = "九龍・旺角"
	_inp_hometown.visible = false
	form.add_child(_inp_hometown)

	# 3) 12 款多元素球衣配色 ＋ 專屬旗幟花紋
	form.add_child(_make_label("主場隊服 12 色多元素配色 & 專屬旗幟花紋", 13, COL_GOLD))
	var kit_grid: GridContainer = GridContainer.new()
	kit_grid.columns = 6
	kit_grid.add_theme_constant_override("h_separation", 4)
	kit_grid.add_theme_constant_override("v_separation", 4)
	form.add_child(kit_grid)
	_kit_btns.clear()
	for kp: Variant in KIT_PRESETS:
		var kd: Dictionary = kp as Dictionary
		var hx: String = String(kd["hex"])
		var b: Button = Button.new()
		b.text = String(kd["name"])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var col: Color = Color.html(hx)
		_style_link_button(b, col, col.lightened(0.2), COL_CHROME_EDGE, Color.WHITE, 11)
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_kit_hex = hx
			state.kit_color = Color.html(hx)
			if world_3d != null:
				world_3d.sync_club_visuals(state)
			_refresh_title_styles()
		)
		kit_grid.add_child(b)
		_kit_btns.append(b)

	var fl_row: HBoxContainer = HBoxContainer.new()
	fl_row.add_theme_constant_override("separation", 4)
	form.add_child(fl_row)
	_flag_style_btns.clear()
	for fs: Variant in ClubFlagControl.PLAYER_FLAG_STYLES:
		var fsd: Dictionary = fs as Dictionary
		var fid: String = String(fsd["id"])
		var fb: Button = Button.new()
		fb.text = String(fsd["name"])
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_flag_style = fid
			_refresh_title_styles()
		)
		fl_row.add_child(fb)
		_flag_style_btns.append(fb)

	# 4) 自創王牌球員 ＋ 實時 3D 頭像 ＋ 六角形能力預覽！
	form.add_child(_make_label("自創王牌球員 (EDIT PLAYER・即時 3D 樣貌 & 六角能力)", 13, COL_GOLD))
	var ed_hb: HBoxContainer = HBoxContainer.new()
	ed_hb.add_theme_constant_override("separation", 6)
	form.add_child(ed_hb)

	var ed_left: VBoxContainer = VBoxContainer.new()
	ed_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ed_left.add_theme_constant_override("separation", 5)
	ed_hb.add_child(ed_left)

	_inp_edit_name = LineEdit.new()
	_inp_edit_name.text = "陳浩南"
	_inp_edit_name.add_theme_stylebox_override("normal", _make_box(COL_OFFICE_DARK, COL_CHROME_EDGE, 1, 4, 8, 4))
	_inp_edit_name.add_theme_color_override("font_color", Color.WHITE)
	_inp_edit_name.add_theme_font_size_override("font_size", 17)
	_inp_edit_name.text_changed.connect(func(_nt: String) -> void: _refresh_title_styles())
	ed_left.add_child(_inp_edit_name)

	var pos_row: HBoxContainer = HBoxContainer.new()
	pos_row.add_theme_constant_override("separation", 4)
	ed_left.add_child(pos_row)
	_pos_btns.clear()
	for pk: String in ["FW", "MF", "DF", "GK"]:
		var pb: Button = Button.new()
		pb.text = pk
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_edit_pos = pk
			_refresh_title_styles()
		)
		pos_row.add_child(pb)
		_pos_btns.append(pb)

	var gr_row: HBoxContainer = HBoxContainer.new()
	gr_row.add_theme_constant_override("separation", 4)
	ed_left.add_child(gr_row)
	_growth_btns.clear()
	for gk: String in ["早熟", "普通", "晚成", "超晚成"]:
		var gb: Button = Button.new()
		gb.text = gk
		gb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gb.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_edit_growth = gk
			_refresh_title_styles()
		)
		gr_row.add_child(gb)
		_growth_btns.append(gb)

	_title_edit_portrait = _make_3d_portrait("player", Vector2(88, 108), true, {"id": 999, "name": "陳浩南", "nat": "香港", "pos": "FW", "age": 18, "personality": "熱血"}, Color.html(_selected_kit_hex))
	ed_hb.add_child(_title_edit_portrait)

	_title_edit_hex = RadarChartControl.new()
	_title_edit_hex.custom_minimum_size = Vector2(146, 132)
	ed_hb.add_child(_title_edit_hex)

	# 固定底部開始按鈕列 (唔使捲動，隨時一撳成立球會！)
	var foot_pad: MarginContainer = MarginContainer.new()
	foot_pad.add_theme_constant_override("margin_left", 12)
	foot_pad.add_theme_constant_override("margin_right", 12)
	foot_pad.add_theme_constant_override("margin_top", 6)
	foot_pad.add_theme_constant_override("margin_bottom", 8)
	card_vb.add_child(foot_pad)
	var foot_hb: HBoxContainer = HBoxContainer.new()
	foot_hb.add_theme_constant_override("separation", 8)
	foot_pad.add_child(foot_hb)

	var btn_start: Button = Button.new()
	btn_start.text = "★ 決定！於此地成立球會"
	btn_start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_start.custom_minimum_size = Vector2(0, 44)
	_style_tex_button(btn_start, "strip_crimson", "strip_crimson", COL_OFFICE_CRIMSON, COL_GOLD, 16)
	btn_start.pressed.connect(_on_start_new_club)
	foot_hb.add_child(btn_start)

	_btn_load_save = Button.new()
	_btn_load_save.text = "讀檔"
	_btn_load_save.custom_minimum_size = Vector2(88, 44)
	_style_link_button(_btn_load_save, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 14)
	_btn_load_save.pressed.connect(_on_load_saved_game)
	foot_hb.add_child(_btn_load_save)

	_refresh_title_styles()


func _refresh_title_styles() -> void:
	for i: int in range(_region_btns.size()):
		var rd: Dictionary = GameState.REGIONS_DEF[i] as Dictionary
		var act: bool = String(rd["id"]) == _selected_region_id
		_style_link_button(_region_btns[i], COL_OFFICE_CRIMSON if act else COL_NAVY_ROW, COL_MENU_BLUE_HI, COL_GOLD if act else COL_CHROME_EDGE, COL_GOLD if act else Color.WHITE, 12)
	var cur_reg: Dictionary = state.get_region_def(_selected_region_id) if state != null else (GameState.REGIONS_DEF[0] as Dictionary)
	if _lbl_region_detail != null:
		_lbl_region_detail.text = "【%s・%s】 經濟:%s | 資金:%s | 起步球迷:%d\n%s" % [
			String(cur_reg["name"]), String(cur_reg["style_tag"]), String(cur_reg["econ_rank"]),
			GameState.format_yen(int(cur_reg["start_funds"])), int(cur_reg["start_fans"]), String(cur_reg["desc"])
		]
	for i: int in range(_kit_btns.size()):
		var kd: Dictionary = KIT_PRESETS[i] as Dictionary
		var hx: String = String(kd["hex"])
		var c: Color = Color.html(hx)
		_style_link_button(_kit_btns[i], c, c.lightened(0.2), COL_GOLD if hx == _selected_kit_hex else COL_CHROME_EDGE, Color.WHITE, 11)
	for i: int in range(_flag_style_btns.size()):
		var fsd: Dictionary = ClubFlagControl.PLAYER_FLAG_STYLES[i] as Dictionary
		var act: bool = String(fsd["id"]) == _selected_flag_style
		_style_link_button(_flag_style_btns[i], COL_TEAL_TAB if act else COL_NAVY_ALT, COL_MENU_BLUE_HI, COL_GOLD if act else COL_CHROME_EDGE, COL_GOLD if act else Color.WHITE, 12)
	if _title_flag_preview != null and _title_flag_preview.has_method("set_club"):
		_title_flag_preview.call("set_club", "player", Color.html(_selected_kit_hex), _selected_flag_style)

	var plist: Array[String] = ["FW", "MF", "DF", "GK"]
	for i: int in range(_pos_btns.size()):
		var act: bool = plist[i] == _selected_edit_pos
		_style_link_button(_pos_btns[i], COL_OFFICE_CRIMSON if act else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD if act else COL_CHROME_EDGE, Color.WHITE, 13)
	var glist: Array[String] = ["早熟", "普通", "晚成", "超晚成"]
	for i: int in range(_growth_btns.size()):
		var act: bool = glist[i] == _selected_edit_growth
		_style_link_button(_growth_btns[i], COL_OFFICE_CRIMSON if act else COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD if act else COL_CHROME_EDGE, Color.WHITE, 13)

	if _title_edit_portrait != null and _title_edit_portrait.has_method("set_player"):
		var en: String = _inp_edit_name.text.strip_edges() if _inp_edit_name != null else "陳浩南"
		_title_edit_portrait.call("set_player", {"id": 999, "name": en if en != "" else "王牌", "nat": "香港", "pos": _selected_edit_pos, "age": 18, "personality": "熱血"}, Color.html(_selected_kit_hex), COL_GOLD)

	if _title_edit_hex != null:
		var st_p: Array = [66, 42, 68, 66, 70, 64]
		var cp_p: Array = [94, 62, 90, 92, 92, 88]
		if _selected_edit_pos == "GK":
			st_p = [28, 68, 66, 50, 62, 68]
			cp_p = [42, 95, 88, 66, 82, 94]
		elif _selected_edit_pos == "DF":
			st_p = [46, 68, 70, 56, 64, 66]
			cp_p = [66, 95, 92, 76, 84, 92]
		elif _selected_edit_pos == "MF":
			st_p = [62, 58, 70, 70, 66, 68]
			cp_p = [86, 80, 92, 95, 86, 94]
		_title_edit_hex.set_stats_with_cap(st_p, cp_p, _selected_edit_pos)


func _show_title_screen() -> void:
	_screen_mode = "title"
	_hide_all_layers()
	_title_layer.visible = true
	_btn_load_save.visible = FileAccess.file_exists(GameState.SAVE_PATH)
	if world_3d != null:
		world_3d.set_camera_mode("office")
		world_3d.trigger_office_secretary_walk_in()
	if audio != null:
		audio.set_music_mode("office")


func _on_start_new_club() -> void:
	_play_sfx("hikari")
	var reg: Dictionary = state.get_region_def(_selected_region_id)
	state.init_new_game(
		_inp_club_name.text,
		String(reg["name"]),
		_selected_kit_hex,
		_inp_edit_name.text,
		_selected_edit_pos,
		_selected_edit_growth,
		_selected_region_id,
		_selected_flag_style
	)
	_enter_office_screen()
	_show_toast("於【%s】成立球會「%s」！(%s)" % [String(reg["name"]), state.club_name, String(reg["style_tag"])])


func _on_load_saved_game() -> void:
	if state.load_from_disk():
		_play_sfx("coin")
		_enter_office_screen()
		_show_toast("已讀取存檔：%s (%s)" % [state.club_name, state.get_date_text()])
	else:
		_play_sfx("fail")
		_show_toast("讀取存檔失敗。")


# ==============================================================================
# 1) Office 社長室畫面 (v7.0 明亮銀白 2002 金屬風格 × 80% 通透大圖示 Dock ＋ 保留 Q 版 3D 秘書！)
# ==============================================================================
var _btn_off_action_pill: Button = null


func _build_office_layer() -> void:
	_office_layer = Control.new()
	_office_layer.name = "OfficeLayer"
	_office_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_office_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_office_layer.visible = false
	_root.add_child(_office_layer)

	# 1. 頂部懸浮斜切皇家藍＋拉絲銀白資訊帶 (預留 iPhone 橫屏 Safe Area 邊距)
	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 18
	top_bar.offset_top = 8
	top_bar.offset_right = -18
	top_bar.offset_bottom = 60
	top_bar.add_theme_stylebox_override("panel", _make_v7_panel("v7_ribbon", Color(0.08, 0.24, 0.56, 0.96), 14, 5))
	_office_layer.add_child(top_bar)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(top_hb)

	_off_club_flag = ClubFlagControl.new()
	_off_club_flag.custom_minimum_size = Vector2(46, 30)
	top_hb.add_child(_off_club_flag)

	_lbl_off_date = _make_label("第1年  1月 第1週", 18, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 3)
	top_hb.add_child(_lbl_off_date)

	# 亮銀珍珠白排名戰力徽章 (2002 明亮金屬對比！)
	var rank_pill: PanelContainer = PanelContainer.new()
	rank_pill.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.95, 0.97, 1.0, 0.96), 12, 3))
	_lbl_off_club_info = _make_label("九龍FC・J2 第1位・實力 C級", 14, Color(0.08, 0.14, 0.26, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0)
	_lbl_off_club_info.clip_text = true
	rank_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rank_pill.add_child(_lbl_off_club_info)
	top_hb.add_child(rank_pill)

	# 金色資金銘牌
	var fund_plate: PanelContainer = PanelContainer.new()
	fund_plate.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.12, 0.26, 0.92), COL_GOLD, 2, 8, 12, 3))
	_lbl_off_funds = _make_label("¥3億5,000萬", 18, COL_GOLD, HORIZONTAL_ALIGNMENT_RIGHT, 2)
	fund_plate.add_child(_lbl_off_funds)
	top_hb.add_child(fund_plate)

	var btn_cfg: Button = Button.new()
	btn_cfg.text = "設定・存檔"
	btn_cfg.custom_minimum_size = Vector2(92, 34)
	_style_v7_button(btn_cfg, "v7_silver_tab", "v7_pearl", Color(0.08, 0.14, 0.26, 1.0), 13, 10, 4)
	btn_cfg.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_settings_modal()
	)
	top_hb.add_child(btn_cfg)

	# 2. 懸浮於 3D Q版秘書身旁嘅「珍珠白清爽對話氣泡」(唔遮擋成間 3D 社長室與獎盃櫃！)
	_off_sec_card = PanelContainer.new()
	_off_sec_card.anchor_left = 0.26
	_off_sec_card.anchor_right = 0.67
	_off_sec_card.anchor_top = 0.145
	_off_sec_card.anchor_bottom = 0.305
	_off_sec_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_off_sec_card.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.97, 0.98, 1.0, 0.94), 14, 8))
	_office_layer.add_child(_off_sec_card)
	_lbl_off_sec_note = _make_label("秘書 佐藤美咲：歡迎返到社長室！", 14, Color(0.08, 0.15, 0.28, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0)
	_lbl_off_sec_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_off_sec_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_off_sec_card.add_child(_lbl_off_sec_note)

	# 3. 右下主鍵正上方嘅精簡提示條 (開年贊助／開年續約／本週 2 次內部指令快捷入口)
	_btn_off_action_pill = Button.new()
	_btn_off_action_pill.anchor_left = 0.695
	_btn_off_action_pill.anchor_right = 0.980
	_btn_off_action_pill.anchor_top = 0.695
	_btn_off_action_pill.anchor_bottom = 0.775
	_btn_off_action_pill.text = "★ 本週球會指令 (2/2)"
	_style_v7_button(_btn_off_action_pill, "v7_blue_tab", "v7_ribbon", Color.WHITE, 14, 10, 4)
	_btn_off_action_pill.pressed.connect(_on_office_action_pill_clicked)
	_office_layer.add_child(_btn_off_action_pill)

	# 4. 左下懸浮「珍珠白拉絲金屬 5 大圖示 Dock」(80% 空間留返畀 3D 社長室同獎盃櫃！)
	var dock_panel: PanelContainer = PanelContainer.new()
	dock_panel.anchor_left = 0.020
	dock_panel.anchor_right = 0.675
	dock_panel.anchor_top = 0.790
	dock_panel.anchor_bottom = 0.975
	dock_panel.add_theme_stylebox_override("panel", _make_v7_panel("v7_dock", Color(0.94, 0.96, 0.99, 0.96), 10, 6))
	_office_layer.add_child(dock_panel)

	_off_dock_hb = HBoxContainer.new()
	_off_dock_hb.add_theme_constant_override("separation", 6)
	_off_dock_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	dock_panel.add_child(_off_dock_hb)

	var dock_items: Array = [
		{"icon": "icon_train", "label": "練習", "cb": func() -> void: _open_practice_screen("training")},
		{"icon": "icon_squad", "label": "陣容", "cb": func() -> void: _open_tactics_screen()},
		{"icon": "icon_scout", "label": "轉會", "cb": func() -> void: _open_personnel_screen("scout")},
		{"icon": "icon_facility", "label": "設施", "cb": func() -> void: _open_facilities_screen("build")},
		{"icon": "icon_data", "label": "數據", "cb": func() -> void: _open_data_screen("table")},
	]
	for idx_d: int in range(dock_items.size()):
		var it: Dictionary = dock_items[idx_d] as Dictionary
		if idx_d > 0:
			var div_l: ColorRect = ColorRect.new()
			div_l.custom_minimum_size = Vector2(1.5, 58)
			div_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			div_l.color = Color(0.66, 0.74, 0.84, 0.75)
			div_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_off_dock_hb.add_child(div_l)

		var tile_btn: Button = Button.new()
		tile_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
		var hover_sb: StyleBox = _make_box(Color(0.16, 0.44, 0.88, 0.14), Color(0.24, 0.56, 0.96, 0.55), 1, 10, 2, 2)
		tile_btn.add_theme_stylebox_override("normal", empty_sb)
		tile_btn.add_theme_stylebox_override("hover", hover_sb)
		tile_btn.add_theme_stylebox_override("pressed", hover_sb)
		tile_btn.add_theme_stylebox_override("focus", empty_sb)
		SegaUIAnim.bind_link(tile_btn, 1.06, 0.92)

		var tvb: VBoxContainer = VBoxContainer.new()
		tvb.set_anchors_preset(Control.PRESET_FULL_RECT)
		tvb.alignment = BoxContainer.ALIGNMENT_CENTER
		tvb.add_theme_constant_override("separation", 2)
		tvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile_btn.add_child(tvb)

		var ic_rect: TextureRect = TextureRect.new()
		ic_rect.custom_minimum_size = Vector2(46, 46)
		ic_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ic_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ik: String = String(it["icon"])
		if _ui_tex.has(ik):
			ic_rect.texture = _ui_tex[ik] as Texture2D
		tvb.add_child(ic_rect)

		var lbl_t: Label = _make_label(String(it["label"]), 15, Color(0.08, 0.14, 0.28, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0)
		tvb.add_child(lbl_t)

		var cb_fn: Callable = it["cb"] as Callable
		tile_btn.pressed.connect(func() -> void:
			_play_sfx("click")
			cb_fn.call()
		)
		_off_dock_hb.add_child(tile_btn)

	# 5. 右下角巨型金屬紅金斜角主鍵 (「試合進行 ▶ / 前進一週 ▶」)
	_btn_off_advance = Button.new()
	_btn_off_advance.anchor_left = 0.695
	_btn_off_advance.anchor_right = 0.980
	_btn_off_advance.anchor_top = 0.790
	_btn_off_advance.anchor_bottom = 0.975
	_btn_off_advance.text = "前進一週 ▶"
	_style_v7_button(_btn_off_advance, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 21, 14, 8)
	_btn_off_advance.pressed.connect(_on_office_advance_clicked)
	_office_layer.add_child(_btn_off_advance)
	_btn_off_advance_big = _btn_off_advance
	_off_left_vb = null
	_off_team_hex = null
	_lbl_off_ap = null
	_off_ops_hb = null


func _on_office_action_pill_clicked() -> void:
	_play_sfx("click")
	if state.pending_sponsor_pick:
		_open_new_year_sponsor_modal(func() -> void:
			if not state.pending_renewals.is_empty():
				_open_new_year_renewals_modal()
		)
	elif not state.pending_renewals.is_empty():
		_open_new_year_renewals_modal()
	else:
		_open_weekly_ops_modal()


func _open_weekly_ops_modal() -> void:
	var vb: VBoxContainer = _open_modal("★ 本週球會內部事務 (剩餘指令：%d / %d)" % [state.weekly_ap, GameState.MAX_WEEKLY_AP], 580.0, 380.0)
	vb.add_child(_make_label("揀選本週社長指示（可於賽前微調球隊士氣、連攜或宣傳人氣）：", 13, Color(0.90, 0.95, 1.0, 1.0)))
	for op_v: Variant in GameState.CLUB_OPS_DEF:
		var opd: Dictionary = op_v as Dictionary
		var op_id: String = String(opd["id"])
		var ob: Button = Button.new()
		ob.text = "%s — %s" % [String(opd["name"]), String(opd["desc"])]
		ob.custom_minimum_size = Vector2(0, 48)
		ob.disabled = state.weekly_ap <= 0
		_style_v7_button(ob, "v7_silver_tab", "v7_pearl", Color(0.08, 0.14, 0.28, 1.0), 14, 12, 6)
		ob.pressed.connect(func() -> void:
			var rr: Dictionary = state.run_club_operation(op_id)
			_play_sfx("hikari" if bool(rr.get("ok", false)) else "fail")
			_show_toast(String(rr.get("msg", "")))
			_close_modal()
			_refresh_office_screen()
		)
		vb.add_child(ob)


func _enter_office_screen() -> void:
	_screen_mode = "office"
	_in_match = false
	_hide_all_layers()
	_office_layer.visible = true
	_flash_screen_wipe(Color(0.14, 0.30, 0.62, 0.36))
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("office")
		world_3d.trigger_office_secretary_walk_in()
	if audio != null:
		audio.set_music_mode("office")
	_refresh_office_screen()
	if _off_dock_hb != null:
		SegaUIAnim.cascade_children(_off_dock_hb, Vector2.ZERO, 0.04, 0.22)
	if _off_sec_card != null:
		SegaUIAnim.fade_slide_control(_off_sec_card, 0.0, 0.94, 0.28)
	# 開年自動彈出：揀選年度主贊助商 -> 到期球員續約談判！
	if state.month == 1 and state.week == 1:
		if state.pending_sponsor_pick:
			call_deferred("_open_new_year_sponsor_modal", func() -> void:
				if not state.pending_renewals.is_empty():
					_open_new_year_renewals_modal()
			)
		elif not state.pending_renewals.is_empty():
			call_deferred("_open_new_year_renewals_modal")


func _refresh_office_screen() -> void:
	if state == null:
		return
	var reg: Dictionary = state.get_region_def()
	_lbl_off_date.text = "第%d年  %d月%d週" % [state.year, state.month, state.week]
	_lbl_off_funds.text = "¥" + GameState.format_yen(state.funds)
	_lbl_off_club_info.text = "%s (%s)  |  %s 第%d位  |  實力 %s級" % [
		state.club_name, String(reg["name"]), state.division, state.get_player_rank(), GameState.calc_team_power_grade(state.get_team_power())
	]
	if _off_club_flag != null and _off_club_flag.has_method("set_club"):
		_off_club_flag.call("set_club", "player", state.kit_color, state.player_flag_style)

	# 更新精簡快捷提示條 (開年贊助 / 開年續約 / 本週指令)
	if _btn_off_action_pill != null:
		if state.pending_sponsor_pick:
			_btn_off_action_pill.text = "★ 開年必辦：揀選主贊助商！"
			_style_v7_button(_btn_off_action_pill, "v7_hero", "v7_hero_hi", COL_GOLD, 14, 10, 4)
		elif not state.pending_renewals.is_empty():
			_btn_off_action_pill.text = "★ 開年續約談判 (%d人待處理)" % state.pending_renewals.size()
			_style_v7_button(_btn_off_action_pill, "v7_hero", "v7_hero_hi", COL_GOLD, 14, 10, 4)
		else:
			_btn_off_action_pill.text = "◆ 本週球會指令 (%d/%d)｜贊助:%s" % [
				state.weekly_ap, GameState.MAX_WEEKLY_AP, String(state.sponsor.get("name", "未定")).substr(0, 6)
			]
			_style_v7_button(_btn_off_action_pill, "v7_blue_tab", "v7_ribbon", Color.WHITE, 13, 10, 4)

	var cur_fix: Dictionary = state.get_current_fixture()
	_off_match_day = not cur_fix.is_empty()
	if _off_match_day:
		var opp_n: String = String(cur_fix.get("opp_name", "對手"))
		var tag_fx: String = "【宿敵打吡】" if bool(cur_fix.get("is_derby", false)) else ("【亞冠ACL】" if bool(cur_fix.get("is_acl", false)) else "")
		_btn_off_advance.text = "試合進行 ▶\n%svs %s" % [tag_fx, opp_n]
		_style_v7_button(_btn_off_advance, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.88, 1.0), 18, 12, 6)
	else:
		_btn_off_advance.scale = Vector2.ONE
		_btn_off_advance.modulate = Color.WHITE
		_btn_off_advance.text = "前進一週 ▶"
		_style_v7_button(_btn_off_advance, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 21, 14, 8)

	var note: String = state.secretary_msg if state.secretary_msg.strip_edges() != "" else "今週係球會備戰期，社長可以透過下方大圖示處理練習、陣容同轉會！"
	if _off_match_day:
		var ha: String = "主場" if bool(cur_fix.get("is_home", true)) else "作客"
		note = "今週係【%s】大戰！%s迎戰 %s，隨時按右下角「試合進行 ▶」出戰！" % [
			String(cur_fix.get("comp", "聯賽")), ha, String(cur_fix.get("opp_name", "對手"))
		]
	_lbl_off_sec_note.text = "秘書 佐藤美咲：\n「" + note + "」"


# ==============================================================================
# 2) システム 3D 陣型戰術畫面 (v7.0 明亮銀白 2002 經典橫列名單 ＋ 綠茵陣型圖 ＋ Q版 3D 頭像，零卡片！)
# ==============================================================================
func _build_tactics_layer() -> void:
	_tactics_layer = Control.new()
	_tactics_layer.name = "TacticsLayer"
	_tactics_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tactics_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tactics_layer.visible = false
	_root.add_child(_tactics_layer)

	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 14
	top_bar.offset_top = 6
	top_bar.offset_right = -14
	top_bar.offset_bottom = 56
	top_bar.add_theme_stylebox_override("panel", _make_v7_panel("v7_ribbon", Color(0.08, 0.24, 0.56, 0.96), 12, 4))
	_tactics_layer.add_child(top_bar)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 12)
	top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(top_hb)

	var zone_p: PanelContainer = PanelContainer.new()
	zone_p.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.96, 0.98, 1.0, 0.98), 10, 2))
	zone_p.add_child(_make_label("TACTICS", 14, Color(0.08, 0.20, 0.48, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0))
	top_hb.add_child(zone_p)

	_lbl_tac_system = _make_label("SYSTEM  4-4-2", 15, Color.WHITE)
	_lbl_tac_style = _make_label("TACTICS  靜觀平衡", 15, Color.WHITE)
	_lbl_tac_df = _make_label("DF TYPE ライン", 14, COL_GOLD)
	_lbl_tac_press = _make_label("戰力 55 / 連攜 50", 14, Color(0.90, 0.97, 1.0, 1.0))
	top_hb.add_child(_lbl_tac_system)
	top_hb.add_child(_lbl_tac_style)
	top_hb.add_child(_lbl_tac_df)
	top_hb.add_child(_lbl_tac_press)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(sp)

	var btn_go_scout: Button = Button.new()
	btn_go_scout.text = "轉會・青訓"
	_style_v7_button(btn_go_scout, "v7_silver_tab", "v7_pearl", Color(0.08, 0.16, 0.34, 1.0), 13, 10, 4)
	btn_go_scout.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_personnel_screen("scout")
	)
	top_hb.add_child(btn_go_scout)

	var btn_back: Button = Button.new()
	btn_back.text = "返回社長室"
	_style_v7_button(btn_back, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 13, 12, 4)
	btn_back.pressed.connect(func() -> void:
		_play_sfx("click")
		_enter_office_screen()
	)
	top_hb.add_child(btn_back)

	var sys_tab: PanelContainer = PanelContainer.new()
	sys_tab.anchor_left = 0.012
	sys_tab.anchor_right = 0.295
	sys_tab.anchor_top = 0.112
	sys_tab.anchor_bottom = 0.166
	sys_tab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sys_tab.add_theme_stylebox_override("panel", _make_v7_panel("v7_ribbon", Color(0.10, 0.28, 0.62, 0.96), 8, 2))
	sys_tab.add_child(_make_label("陣型・戰術設定", 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 2))
	_tactics_layer.add_child(sys_tab)

	var left_ctrl: PanelContainer = PanelContainer.new()
	left_ctrl.anchor_left = 0.012
	left_ctrl.anchor_right = 0.295
	left_ctrl.anchor_top = 0.172
	left_ctrl.anchor_bottom = 0.790
	left_ctrl.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.95, 0.97, 1.0, 0.95), 8, 6))
	_tactics_layer.add_child(left_ctrl)

	var lc_sc: ScrollContainer = ScrollContainer.new()
	lc_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lc_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_ctrl.add_child(lc_sc)

	var lc_vb: VBoxContainer = VBoxContainer.new()
	lc_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lc_vb.add_theme_constant_override("separation", 6)
	lc_sc.add_child(lc_vb)

	var ink_dark: Color = Color(0.08, 0.15, 0.30, 1.0)
	var ink_blue: Color = Color(0.10, 0.28, 0.62, 1.0)

	# 1) 陣型 SYSTEM
	var f_hb: HBoxContainer = HBoxContainer.new()
	f_hb.add_theme_constant_override("separation", 4)
	lc_vb.add_child(f_hb)
	var btn_fl: Button = Button.new()
	btn_fl.text = "◀"
	_style_v7_button(btn_fl, "v7_blue_tab", "v7_ribbon", Color.WHITE, 13, 8, 3)
	btn_fl.pressed.connect(func() -> void: _cycle_formation(-1))
	f_hb.add_child(btn_fl)
	_lbl_tac_form_sel = _make_label("陣型  4-4-2", 14, ink_dark, HORIZONTAL_ALIGNMENT_CENTER, 0)
	_lbl_tac_form_sel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f_hb.add_child(_lbl_tac_form_sel)
	var btn_fr: Button = Button.new()
	btn_fr.text = "▶"
	_style_v7_button(btn_fr, "v7_blue_tab", "v7_ribbon", Color.WHITE, 13, 8, 3)
	btn_fr.pressed.connect(func() -> void: _cycle_formation(1))
	f_hb.add_child(btn_fr)

	# 2) FWタイプ
	var fw_hb: HBoxContainer = HBoxContainer.new()
	fw_hb.add_theme_constant_override("separation", 4)
	lc_vb.add_child(fw_hb)
	var btn_fwl: Button = Button.new()
	btn_fwl.text = "◀"
	_style_v7_button(btn_fwl, "v7_silver_tab", "v7_pearl", ink_dark, 12, 8, 3)
	btn_fwl.pressed.connect(func() -> void:
		_play_sfx("click")
		_fw_type_idx = (_fw_type_idx + 2) % 3
		_refresh_tactics_screen()
	)
	fw_hb.add_child(btn_fwl)
	_lbl_tac_fw_sel = _make_label("FWタイプ  A", 13, Color(0.68, 0.16, 0.16, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0)
	_lbl_tac_fw_sel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fw_hb.add_child(_lbl_tac_fw_sel)
	var btn_fwr: Button = Button.new()
	btn_fwr.text = "▶"
	_style_v7_button(btn_fwr, "v7_silver_tab", "v7_pearl", ink_dark, 12, 8, 3)
	btn_fwr.pressed.connect(func() -> void:
		_play_sfx("click")
		_fw_type_idx = (_fw_type_idx + 1) % 3
		_refresh_tactics_screen()
	)
	fw_hb.add_child(btn_fwr)

	# 3) MFタイプ
	var mf_hb: HBoxContainer = HBoxContainer.new()
	mf_hb.add_theme_constant_override("separation", 4)
	lc_vb.add_child(mf_hb)
	var btn_mfl: Button = Button.new()
	btn_mfl.text = "◀"
	_style_v7_button(btn_mfl, "v7_silver_tab", "v7_pearl", ink_dark, 12, 8, 3)
	btn_mfl.pressed.connect(func() -> void:
		_play_sfx("click")
		_mf_type_idx = (_mf_type_idx + 2) % 3
		_refresh_tactics_screen()
	)
	mf_hb.add_child(btn_mfl)
	_lbl_tac_mf_sel = _make_label("MFタイプ  E", 13, Color(0.08, 0.44, 0.24, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0)
	_lbl_tac_mf_sel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mf_hb.add_child(_lbl_tac_mf_sel)
	var btn_mfr: Button = Button.new()
	btn_mfr.text = "▶"
	_style_v7_button(btn_mfr, "v7_silver_tab", "v7_pearl", ink_dark, 12, 8, 3)
	btn_mfr.pressed.connect(func() -> void:
		_play_sfx("click")
		_mf_type_idx = (_mf_type_idx + 1) % 3
		_refresh_tactics_screen()
	)
	mf_hb.add_child(btn_mfr)

	# 4) 戰術 TACTICS
	var m_hb: HBoxContainer = HBoxContainer.new()
	m_hb.add_theme_constant_override("separation", 4)
	lc_vb.add_child(m_hb)
	var btn_ml: Button = Button.new()
	btn_ml.text = "◀"
	_style_v7_button(btn_ml, "v7_blue_tab", "v7_ribbon", Color.WHITE, 13, 8, 3)
	btn_ml.pressed.connect(func() -> void: _cycle_mentality(-1))
	m_hb.add_child(btn_ml)
	_lbl_tac_ment_sel = _make_label("戰術  靜觀平衡", 14, ink_dark, HORIZONTAL_ALIGNMENT_CENTER, 0)
	_lbl_tac_ment_sel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_hb.add_child(_lbl_tac_ment_sel)
	var btn_mr: Button = Button.new()
	btn_mr.text = "▶"
	_style_v7_button(btn_mr, "v7_blue_tab", "v7_ribbon", Color.WHITE, 13, 8, 3)
	btn_mr.pressed.connect(func() -> void: _cycle_mentality(1))
	m_hb.add_child(btn_mr)

	_btn_tac_chem = Button.new()
	_btn_tac_chem.text = "3D 連攜光線：開啟"
	_style_v7_button(_btn_tac_chem, "v7_blue_tab", "v7_ribbon", Color.WHITE, 13, 10, 4)
	_btn_tac_chem.pressed.connect(func() -> void:
		_play_sfx("click")
		_chem_beams_on = not _chem_beams_on
		_btn_tac_chem.text = "3D 連攜光線：%s" % ("開啟" if _chem_beams_on else "隱藏")
		if world_3d != null:
			world_3d.set_show_chem_beams(_chem_beams_on)
	)
	lc_vb.add_child(_btn_tac_chem)

	var btn_auto: Button = Button.new()
	btn_auto.text = "自動最強 11 人配置"
	_style_v7_button(btn_auto, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 13, 10, 4)
	btn_auto.pressed.connect(func() -> void:
		_play_sfx("coin")
		state.auto_pick_best_xi()
		_selected_swap_idx = -1
		if world_3d != null:
			world_3d.sync_club_visuals(state)
		_refresh_tactics_screen()
		_show_toast("已自動配置最強正選陣容！")
	)
	lc_vb.add_child(btn_auto)

	lc_vb.add_child(_make_label("★ 球隊總實力六角形", 12, ink_blue, HORIZONTAL_ALIGNMENT_CENTER, 0))
	var hex_bg: PanelContainer = PanelContainer.new()
	hex_bg.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.16, 0.34, 0.94), Color(0.56, 0.72, 0.92, 0.90), 2, 6, 4, 4))
	_tac_team_hex = RadarChartControl.new()
	_tac_team_hex.custom_minimum_size = Vector2(210, 162)
	hex_bg.add_child(_tac_team_hex)
	lc_vb.add_child(hex_bg)

	# 右側珍珠銀白 2002 經典排陣＆名單列表 (零卡片！清爽銀白橫列＋體力條＋狀態箭頭！)
	var r_panel: PanelContainer = PanelContainer.new()
	r_panel.anchor_left = 0.625
	r_panel.anchor_right = 0.988
	r_panel.anchor_top = 0.112
	r_panel.anchor_bottom = 0.790
	r_panel.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.95, 0.97, 1.0, 0.95), 8, 6))
	_tactics_layer.add_child(r_panel)

	var r_sc: ScrollContainer = ScrollContainer.new()
	r_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r_panel.add_child(r_sc)
	_tac_roster_body = VBoxContainer.new()
	_tac_roster_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tac_roster_body.add_theme_constant_override("separation", 4)
	r_sc.add_child(_tac_roster_body)

	# 底部珍珠白教練建議橫列 (保留 Q 版 3D 領隊頭像)
	_tac_coach_bar = PanelContainer.new()
	_tac_coach_bar.anchor_left = 0.012
	_tac_coach_bar.anchor_right = 0.988
	_tac_coach_bar.anchor_top = 0.805
	_tac_coach_bar.anchor_bottom = 0.985
	_tac_coach_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tac_coach_bar.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.96, 0.98, 1.0, 0.95), 10, 6))
	_tactics_layer.add_child(_tac_coach_bar)

	var c_hb: HBoxContainer = HBoxContainer.new()
	c_hb.add_theme_constant_override("separation", 12)
	c_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tac_coach_bar.add_child(c_hb)

	c_hb.add_child(_make_3d_portrait("coach", Vector2(78, 78), true))

	_lbl_tac_coach_advice = _make_label(FORMATION_DESCS["4-4-2"], 15, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0)
	_lbl_tac_coach_advice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_tac_coach_advice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c_hb.add_child(_lbl_tac_coach_advice)


func _open_tactics_screen() -> void:
	_screen_mode = "tactics"
	_selected_swap_idx = -1
	_hide_all_layers()
	_tactics_layer.visible = true
	_flash_screen_wipe(Color(0.10, 0.24, 0.52, 0.36))
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("formation")
		world_3d.set_formation_highlight(-1)
		world_3d.set_show_chem_beams(_chem_beams_on)
	_refresh_tactics_screen()
	SegaUIAnim.fade_slide_control(_tac_coach_bar, 0.0, 0.96, 0.24)


func _cycle_formation(dir: int) -> void:
	_play_sfx("click")
	var idx: int = FORMATION_LIST.find(state.formation)
	if idx == -1:
		idx = 0
	idx = (idx + dir + FORMATION_LIST.size()) % FORMATION_LIST.size()
	state.formation = FORMATION_LIST[idx]
	if world_3d != null:
		world_3d.sync_club_visuals(state)
	_refresh_tactics_screen()
	SegaUIAnim.punch_banner(_lbl_tac_form_sel, 1.18, 0.20)


func _cycle_mentality(dir: int) -> void:
	_play_sfx("click")
	var idx: int = MENTALITY_LIST.find(state.mentality)
	if idx == -1:
		idx = 0
	idx = (idx + dir + MENTALITY_LIST.size()) % MENTALITY_LIST.size()
	state.mentality = MENTALITY_LIST[idx]
	if world_3d != null:
		world_3d.sync_club_visuals(state)
	_refresh_tactics_screen()
	SegaUIAnim.punch_banner(_lbl_tac_ment_sel, 1.18, 0.20)


func _refresh_tactics_screen() -> void:
	var m_name: String = String(MENTALITY_NAMES.get(state.mentality, "靜觀平衡"))
	var fw_codes: Array[String] = ["A (柱躉)", "B (突擊)", "C (邊切)"]
	var mf_codes: Array[String] = ["E (盒型)", "B (菱形)", "C (雙腰)"]
	_lbl_tac_system.text = "SYSTEM  %s" % state.formation
	_lbl_tac_style.text = "TACTICS  %s" % m_name
	_lbl_tac_df.text = "DF TYPE ライン"
	_lbl_tac_press.text = "團隊實力 %s級 | 連攜 %.1f" % [GameState.calc_team_power_grade(state.get_team_power()), state.get_avg_starter_chem()]
	_lbl_tac_form_sel.text = "陣型  %s" % state.formation
	_lbl_tac_ment_sel.text = "戰術  %s" % m_name
	if _lbl_tac_fw_sel != null:
		_lbl_tac_fw_sel.text = "FWタイプ %s" % fw_codes[_fw_type_idx % 3]
	if _lbl_tac_mf_sel != null:
		_lbl_tac_mf_sel.text = "MFタイプ %s" % mf_codes[_mf_type_idx % 3]
	if _tac_team_hex != null:
		_tac_team_hex.set_team_hex(state.get_team_hex_stats(), "實力 %s級" % GameState.calc_team_power_grade(state.get_team_power()))
	_lbl_tac_coach_advice.text = "%s\n（點擊右側綠茵草地或下方經典名單即可換位；請留意球員體力與疲勞，適時輪換避免受傷！）" % String(FORMATION_DESCS.get(state.formation, ""))

	_clear_container(_tac_roster_body)
	# 互動綠茵草地 2D 排陣圖 (顯示黃金連攜線＋狀態燈＋體力條，點擊即可直接換位！)
	_tac_pitch_view = PitchFormationControl.new()
	_tac_pitch_view.custom_minimum_size = Vector2(0, 198)
	_tac_pitch_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tac_pitch_view.set_data(state, _selected_swap_idx)
	_tac_pitch_view.slot_clicked.connect(func(slot_i: int) -> void:
		_play_sfx("click")
		if _selected_swap_idx == -1:
			_selected_swap_idx = slot_i
			if world_3d != null:
				world_3d.set_formation_highlight(slot_i)
		elif _selected_swap_idx == slot_i:
			_selected_swap_idx = -1
			if world_3d != null:
				world_3d.set_formation_highlight(-1)
		else:
			state.swap_squad(_selected_swap_idx, slot_i)
			_selected_swap_idx = -1
			if world_3d != null:
				world_3d.set_formation_highlight(-1)
				world_3d.sync_club_visuals(state)
			_show_toast("綠茵排陣換位完成！")
		_refresh_tactics_screen()
	)
	_tac_roster_body.add_child(_tac_pitch_view)

	var ink_dark: Color = Color(0.08, 0.14, 0.28, 1.0)
	for i: int in range(state.squad.size()):
		if i == 0:
			var h1: PanelContainer = PanelContainer.new()
			h1.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.26, 0.56, 0.94), Color(0.62, 0.78, 0.96), 1, 4, 8, 2))
			h1.add_child(_make_label("【先發正選 11 人】  位置｜姓名｜評級｜攻守柱｜體力", 12, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 1))
			_tac_roster_body.add_child(h1)
		elif i == 11:
			var h2: PanelContainer = PanelContainer.new()
			h2.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.34, 0.52, 0.92), Color(0.62, 0.78, 0.96), 1, 4, 8, 2))
			h2.add_child(_make_label("【後備輪換席】", 12, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1))
			_tac_roster_body.add_child(h2)

		var p: Dictionary = state.squad[i]
		var is_sel: bool = (i == _selected_swap_idx)
		var row_bg: Color = Color(1.0, 0.94, 0.70, 0.98) if is_sel else (Color(0.96, 0.98, 1.0, 0.96) if i % 2 == 0 else Color(0.87, 0.92, 0.98, 0.96))
		var row_bd: Color = Color(0.86, 0.56, 0.08, 1.0) if is_sel else Color(0.68, 0.76, 0.88, 0.92)
		var row: PanelContainer = PanelContainer.new()
		row.add_theme_stylebox_override("panel", _make_box(row_bg, row_bd, 2 if is_sel else 1, 4, 6, 3))
		_tac_roster_body.add_child(row)

		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 5)
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(hb)

		hb.add_child(_make_3d_portrait("player", Vector2(32, 32), false, p))
		hb.add_child(_make_pos_badge(String(p["pos"])))

		var ovr: int = GameState.calc_overall(p)
		var sta_pct: int = clampi(100 - int(p.get("fatigue", 10)), 10, 100)
		var status_tag: String = ""
		if int(p.get("injured_left", 0)) > 0:
			status_tag = "[傷]"
		elif int(p.get("loan_left", 0)) > 0:
			status_tag = "[借]"
		elif int(p.get("study_left", 0)) > 0:
			status_tag = "[留]"

		var info_vb: VBoxContainer = VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 2)
		hb.add_child(info_vb)

		var top_r: HBoxContainer = HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 4)
		info_vb.add_child(top_r)
		var nl: Label = _make_label("%s%s" % [String(p["name"]), status_tag], 13, Color(0.72, 0.14, 0.14, 1.0) if status_tag != "" else ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.clip_text = true
		top_r.add_child(nl)
		top_r.add_child(_make_grade_badge(ovr, 11))
		var cd_i: Dictionary = _get_cond_arrow(int(p.get("cond", 70)))
		var arrow_s: String = String(cd_i["txt"]).split(" ")[0]
		top_r.add_child(_make_label(arrow_s, 12, (cd_i["col"] as Color).darkened(0.22), HORIZONTAL_ALIGNMENT_CENTER, 0))

		var sta_bar: ProgressBar = ProgressBar.new()
		sta_bar.min_value = 0.0
		sta_bar.max_value = 100.0
		sta_bar.value = float(sta_pct)
		sta_bar.show_percentage = false
		sta_bar.custom_minimum_size = Vector2(0, 5)
		_style_stamina_bar(sta_bar, float(sta_pct))
		info_vb.add_child(sta_bar)

		hb.add_child(_make_dual_atk_def_pillars(p, true))

		var b_sw: Button = Button.new()
		b_sw.text = "取消" if is_sel else ("換" if _selected_swap_idx != -1 else "選")
		_style_v7_button(b_sw, "v7_hero" if is_sel else "v7_blue_tab", "v7_ribbon", Color.WHITE, 12, 8, 3)
		var ci: int = i
		b_sw.pressed.connect(func() -> void:
			_play_sfx("click")
			if _selected_swap_idx == -1:
				_selected_swap_idx = ci
				if world_3d != null:
					world_3d.set_formation_highlight(ci if ci < 11 else -1)
			elif _selected_swap_idx == ci:
				_selected_swap_idx = -1
				if world_3d != null:
					world_3d.set_formation_highlight(-1)
			else:
				state.swap_squad(_selected_swap_idx, ci)
				_selected_swap_idx = -1
				if world_3d != null:
					world_3d.set_formation_highlight(-1)
					world_3d.sync_club_visuals(state)
				_show_toast("陣型換位完成！")
			_refresh_tactics_screen()
		)
		hb.add_child(b_sw)

		var b_info: Button = Button.new()
		b_info.text = "詳"
		_style_v7_button(b_info, "v7_silver_tab", "v7_pearl", ink_dark, 12, 8, 3)
		var cp: Dictionary = p
		b_info.pressed.connect(func() -> void:
			_play_sfx("click")
			_open_player_detail_modal(cp)
		)
		hb.add_child(b_info)


# ==============================================================================
# 3) PRACTICE 3D 練習場・海外留學・集訓營 (專屬獨立構圖！上方 65% 全開睇 3D 球員練波，下方橫向卡牌列！)
# ==============================================================================
func _build_practice_layer() -> void:
	_practice_layer = Control.new()
	_practice_layer.name = "PracticeLayer"
	_practice_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_practice_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_practice_layer.visible = false
	_root.add_child(_practice_layer)

	# 頂部 v7.0 明亮皇家藍＋拉絲銀白 PRACTICE 橫條
	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 14
	top_bar.offset_top = 6
	top_bar.offset_right = -14
	top_bar.offset_bottom = 56
	top_bar.add_theme_stylebox_override("panel", _make_v7_panel("v7_ribbon", Color(0.08, 0.24, 0.56, 0.96), 14, 4))
	_practice_layer.add_child(top_bar)

	var thb: HBoxContainer = HBoxContainer.new()
	thb.add_theme_constant_override("separation", 10)
	thb.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(thb)

	var p_badge: PanelContainer = PanelContainer.new()
	p_badge.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.96, 0.98, 1.0, 0.98), 10, 2))
	p_badge.add_child(_make_label("PRACTICE", 14, Color(0.08, 0.20, 0.48, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0))
	thb.add_child(p_badge)

	_lbl_prac_status = _make_label("3D 練習場・目前方針：均衡綜合練習", 14, Color.WHITE)
	_lbl_prac_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	thb.add_child(_lbl_prac_status)

	_prac_tabs_hb = HBoxContainer.new()
	_prac_tabs_hb.add_theme_constant_override("separation", 6)
	thb.add_child(_prac_tabs_hb)

	var btn_ret: Button = Button.new()
	btn_ret.text = "返回社長室"
	_style_v7_button(btn_ret, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 13, 12, 4)
	btn_ret.pressed.connect(func() -> void:
		_play_sfx("click")
		_enter_office_screen()
	)
	thb.add_child(btn_ret)

	# 左上輕量浮動狀態牌 (左邊實時六角訓練預覽圖 + 右邊設施/強度/個別特訓狀態，右半留空睇 3D 球員練波！)
	_prac_float_badge = PanelContainer.new()
	_prac_float_badge.anchor_left = 0.015
	_prac_float_badge.anchor_right = 0.565
	_prac_float_badge.anchor_top = 0.105
	_prac_float_badge.anchor_bottom = 0.525
	_prac_float_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prac_float_badge.add_theme_stylebox_override("panel", _make_box(Color(0.03, 0.14, 0.28, 0.84), Color(0.50, 0.88, 1.0, 0.90), 2, 4, 8, 6))
	_practice_layer.add_child(_prac_float_badge)

	var pf_hb: HBoxContainer = HBoxContainer.new()
	pf_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pf_hb.add_theme_constant_override("separation", 6)
	_prac_float_badge.add_child(pf_hb)

	_prac_focus_portrait = _make_3d_portrait("coach", Vector2(88, 108), true)
	pf_hb.add_child(_prac_focus_portrait)

	_prac_team_hex = RadarChartControl.new()
	_prac_team_hex.custom_minimum_size = Vector2(174, 156)
	pf_hb.add_child(_prac_team_hex)

	_lbl_prac_float_info = _make_label("草皮 Lv.0 | 重訓 Lv.0 | 醫療 Lv.0", 12, Color.WHITE)
	_lbl_prac_float_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_prac_float_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pf_hb.add_child(_lbl_prac_float_info)

	# 底部寬幅「深度訓練控制甲板」 (統一 2002 珍珠銀白＋皇家藍金屬框！)
	var deck_panel: PanelContainer = PanelContainer.new()
	deck_panel.anchor_left = 0.015
	deck_panel.anchor_right = 0.985
	deck_panel.anchor_top = 0.538
	deck_panel.anchor_bottom = 0.985
	deck_panel.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.95, 0.97, 1.0, 0.96), 8, 6))
	_practice_layer.add_child(deck_panel)

	_prac_deck_vb = VBoxContainer.new()
	_prac_deck_vb.add_theme_constant_override("separation", 5)
	deck_panel.add_child(_prac_deck_vb)

	_prac_deck_hb = HBoxContainer.new()
	_prac_deck_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_prac_deck_hb.add_theme_constant_override("separation", 8)
	_prac_deck_vb.add_child(_prac_deck_hb)


func _open_practice_screen(sub: String = "training") -> void:
	_screen_mode = "practice"
	_practice_sub = sub
	_hide_all_layers()
	_practice_layer.visible = true
	_flash_screen_wipe(Color(0.04, 0.24, 0.44, 0.45))
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("training")
	_refresh_practice_screen()


func _refresh_practice_screen() -> void:
	var ink_dark: Color = Color(0.08, 0.14, 0.28, 1.0)
	var ink_blue: Color = Color(0.08, 0.28, 0.64, 1.0)
	_clear_container(_prac_tabs_hb)
	for td: Variant in [
		{"id": "training", "label": "團隊特訓"},
		{"id": "focus", "label": "個別特訓"},
		{"id": "mentor", "label": "師徒傳承"},
		{"id": "study", "label": "海外留學"},
		{"id": "camp", "label": "集訓營"},
	]:
		var d: Dictionary = td as Dictionary
		var sid: String = String(d["id"])
		var b: Button = Button.new()
		b.text = String(d["label"])
		var act: bool = sid == _practice_sub
		if act:
			_style_v7_button(b, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.88, 1.0), 12, 7, 3)
		else:
			_style_v7_button(b, "v7_silver_tab", "v7_pearl", ink_dark, 12, 7, 3)
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			_practice_sub = sid
			_refresh_practice_screen()
		)
		_prac_tabs_hb.add_child(b)

	var cur_menu: Dictionary = state.get_training_menu_def()
	var cur_inten: Dictionary = GameState.TRAINING_INTENSITIES_DEF.get(state.training_intensity, GameState.TRAINING_INTENSITIES_DEF["normal"]) as Dictionary
	var pwr_g: String = GameState.calc_team_power_grade(state.get_team_power())
	_lbl_prac_status.text = "%s 3D練習場 | %s (%s) | 實力 %s級" % [
		state.hometown, String(cur_menu["name"]), String(cur_inten["name"]), pwr_g
	]

	var studying_names: Array[String] = []
	for p: Dictionary in state.squad:
		if int(p.get("study_left", 0)) > 0:
			studying_names.append("%s(%s餘%d)" % [String(p["name"]), String(p["study_dest"]), int(p["study_left"])])
	var st_line: String = "留學(%d/%d)：%s" % [state.get_active_study_count(), GameState.MAX_STUDY_ABROAD, ", ".join(studying_names)] if not studying_names.is_empty() else "留學名額：0/%d（可派遣）" % GameState.MAX_STUDY_ABROAD

	var foc_line: String = "個別特訓：未指定 (點擊「個別特訓」指派)"
	if state.training_focus_player_id > 0:
		var fp_cur: Dictionary = state.get_player_by_id(state.training_focus_player_id)
		if not fp_cur.is_empty():
			var ax_n: String = STAT_NAMES[clampi(state.training_focus_axis, 0, 5)]
			foc_line = "★ 個別特訓：%s → 【%s】重點突破！" % [String(fp_cur["name"]), ax_n]

	var reg: Dictionary = state.get_region_def()
	var gr_pct: int = int(round(float(reg.get("growth_bonus", 0.0)) * 100.0))
	_lbl_prac_float_info.text = "【%s・%s】 %s\n草皮Lv.%d | 重訓Lv.%d | 醫療Lv.%d | 連攜 %.1f\n%s\n據點育成加成：+%d%%  |  %s" % [
		String(cur_menu["name"]), String(cur_inten["name"]), String(cur_menu["boost_txt"]),
		int(state.facilities.get("turf", 0)),
		int(state.facilities.get("gym", 0)),
		int(state.facilities.get("medical", 0)),
		state.get_avg_starter_chem(),
		foc_line,
		gr_pct,
		st_line,
	]

	# 更新左側 3D 頭像與六角雷達：團隊訓練睇 3D 監督＋全隊成長預覽，個別特訓睇 3D 球員本尊＋潛力上限！
	if _prac_team_hex != null:
		if _practice_sub == "focus" and not state.squad.is_empty():
			_prac_focus_player_idx = clampi(_prac_focus_player_idx, 0, state.squad.size() - 1)
			var fp: Dictionary = state.squad[_prac_focus_player_idx]
			if _prac_focus_portrait != null and _prac_focus_portrait.has_method("set_player"):
				_prac_focus_portrait.call("set_player", fp, state.kit_color, COL_GOLD)
			_prac_team_hex.set_stats_with_cap(
				fp.get("stats", [50, 50, 50, 50, 50, 50]) as Array,
				fp.get("cap", [80, 80, 80, 80, 80, 80]) as Array,
				"%s %s級" % [String(fp["pos"]), GameState.calc_overall_grade(fp)]
			)
		else:
			if _prac_focus_portrait != null and _prac_focus_portrait.has_method("set_coach"):
				_prac_focus_portrait.call("set_coach")
			_prac_team_hex.set_training_preview(
				state.get_team_hex_stats(),
				state.get_training_preview_hex(),
				state.get_training_boost_axes(),
				"實力 %s級" % pwr_g
			)

	_clear_container(_prac_deck_vb)
	if _practice_sub == "training":
		# 1) 訓練強度切換列 (輕量調整 / 標準強度 / 魔鬼地獄)
		var int_hb: HBoxContainer = HBoxContainer.new()
		int_hb.add_theme_constant_override("separation", 6)
		_prac_deck_vb.add_child(int_hb)
		int_hb.add_child(_make_label("訓練強度：", 13, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
		for ikey: String in ["light", "normal", "hard"]:
			var idf: Dictionary = GameState.TRAINING_INTENSITIES_DEF[ikey] as Dictionary
			var act_i: bool = state.training_intensity == ikey
			var ib: Button = Button.new()
			ib.text = "%s%s" % [String(idf["name"]), " ★" if act_i else ""]
			var ic: Color = COL_MENU_GREEN if ikey == "light" else (COL_MENU_BLUE if ikey == "normal" else COL_OFFICE_CRIMSON)
			_style_link_button(ib, ic.lightened(0.14) if act_i else ic.darkened(0.18), ic.lightened(0.22), COL_GOLD if act_i else COL_CHROME_EDGE, COL_GOLD if act_i else Color.WHITE, 12, 3)
			var cap_ik: String = ikey
			var cap_in: String = String(idf["name"])
			ib.pressed.connect(func() -> void:
				_play_sfx("click")
				state.training_intensity = cap_ik
				_show_toast("訓練強度切換為：%s" % cap_in)
				_refresh_practice_screen()
			)
			int_hb.add_child(ib)
		var idesc: Label = _make_label(String(cur_inten["desc"]), 12, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0)
		idesc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		idesc.clip_text = true
		int_hb.add_child(idesc)

		# 2) 4x2 八大六角深度訓練菜單格
		var t_grid: GridContainer = GridContainer.new()
		t_grid.columns = 4
		t_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		t_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_grid.add_theme_constant_override("h_separation", 6)
		t_grid.add_theme_constant_override("v_separation", 5)
		_prac_deck_vb.add_child(t_grid)

		for m: Variant in GameState.TRAINING_MENUS_DEF:
			var md: Dictionary = m as Dictionary
			var mid: String = String(md["id"])
			var act: bool = state.training_menu == mid
			var fat_v: int = int(md.get("fatigue", 5))
			var fat_s: String = "疲勞大減" if fat_v < 0 else ("疲勞+%d" % fat_v)
			var chem_v: int = int(md.get("chem", 0))
			var chem_s: String = (" 連攜+%d" % chem_v) if chem_v > 0 else ""
			var btn: Button = Button.new()
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
			btn.text = "[%s] %s%s\n%s (%s%s)" % [
				String(md["tag"]),
				String(md["name"]),
				" ★" if act else "",
				String(md["boost_txt"]),
				fat_s,
				chem_s,
			]
			var base_c: Color = Color.html(String(md.get("col", "#1a56b8")))
			_style_link_button(btn, base_c.lightened(0.14) if act else base_c.darkened(0.12), base_c.lightened(0.24), COL_GOLD if act else COL_CHROME_EDGE, Color.WHITE, 12, 4)
			btn.pressed.connect(func() -> void:
				_play_sfx("coin")
				state.training_menu = mid
				_show_toast("全隊 3D 練習方針切換為：%s (%s)" % [String(md["name"]), String(md["boost_txt"])])
				_refresh_practice_screen()
			)
			t_grid.add_child(btn)
		SegaUIAnim.cascade_children(t_grid, Vector2(0.0, 14.0), 0.025, 0.20)
	elif _practice_sub == "focus":
		# 個別選手一對一六角專項特訓！
		var sp_hb: HBoxContainer = HBoxContainer.new()
		sp_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sp_hb.add_theme_constant_override("separation", 10)
		_prac_deck_vb.add_child(sp_hb)

		var l_sc: ScrollContainer = ScrollContainer.new()
		l_sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_sc.size_flags_stretch_ratio = 1.05
		l_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sp_hb.add_child(l_sc)
		var l_vb: VBoxContainer = VBoxContainer.new()
		l_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_vb.add_theme_constant_override("separation", 4)
		l_sc.add_child(l_vb)

		if state.squad.is_empty():
			l_vb.add_child(_make_label("目前無可用球員。", 13, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
		else:
			_prac_focus_player_idx = clampi(_prac_focus_player_idx, 0, state.squad.size() - 1)
			for i: int in range(state.squad.size()):
				var p: Dictionary = state.squad[i]
				var is_sel: bool = (i == _prac_focus_player_idx)
				var is_act_f: bool = (int(p["id"]) == state.training_focus_player_id)
				var b_p: Button = Button.new()
				var f_tag: String = " ★特訓[%s]" % STAT_NAMES[clampi(state.training_focus_axis, 0, 5)] if is_act_f else ""
				b_p.text = "[%s] %s (%d歲・%s級)%s" % [String(p["pos"]), String(p["name"]), int(p["age"]), GameState.calc_overall_grade(p), f_tag]
				b_p.alignment = HORIZONTAL_ALIGNMENT_LEFT
				if is_sel:
					_style_v7_button(b_p, "v7_hero", "v7_hero_hi", Color.WHITE, 12, 8, 3)
				elif is_act_f:
					_style_v7_button(b_p, "v7_blue_tab", "v7_ribbon", COL_GOLD, 12, 8, 3)
				else:
					_style_v7_button(b_p, "v7_silver_tab", "v7_pearl", ink_dark, 12, 8, 3)
				var ci: int = i
				b_p.pressed.connect(func() -> void:
					_play_sfx("click")
					_prac_focus_player_idx = ci
					_refresh_practice_screen()
				)
				l_vb.add_child(b_p)

			var sel_p: Dictionary = state.squad[_prac_focus_player_idx]
			var sel_pid: int = int(sel_p["id"])
			var st_arr: Array = sel_p.get("stats", [50, 50, 50, 50, 50, 50]) as Array
			var cp_arr: Array = sel_p.get("cap", [80, 80, 80, 80, 80, 80]) as Array

			var r_vb: VBoxContainer = VBoxContainer.new()
			r_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			r_vb.size_flags_stretch_ratio = 1.0
			r_vb.add_theme_constant_override("separation", 6)
			sp_hb.add_child(r_vb)

			r_vb.add_child(_make_label("指定【%s】(%s・%s級) 重點強化項目：" % [
				String(sel_p["name"]), String(sel_p["pos"]), GameState.calc_overall_grade(sel_p)
			], 13, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
			var ax_grid: GridContainer = GridContainer.new()
			ax_grid.columns = 3
			ax_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
			ax_grid.add_theme_constant_override("h_separation", 6)
			ax_grid.add_theme_constant_override("v_separation", 6)
			r_vb.add_child(ax_grid)
			for ax_i: int in range(6):
				var cur_g: String = GameState.stat_to_grade(int(st_arr[ax_i]))
				var cap_g: String = GameState.stat_to_grade(int(cp_arr[ax_i]))
				var is_this: bool = (sel_pid == state.training_focus_player_id and state.training_focus_axis == ax_i)
				var ab: Button = Button.new()
				ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				ab.size_flags_vertical = Control.SIZE_EXPAND_FILL
				ab.text = "%s%s\n現%s級 / 潛%s級" % [STAT_NAMES[ax_i], " ★" if is_this else "", cur_g, cap_g]
				_style_link_button(ab, COL_OFFICE_CRIMSON if is_this else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD if is_this else COL_CHROME_EDGE, COL_GOLD if is_this else Color.WHITE, 13, 4)
				var cap_ax: int = ax_i
				ab.pressed.connect(func() -> void:
					var rr: Dictionary = state.set_individual_focus(sel_pid, cap_ax)
					_play_sfx("hikari" if bool(rr.get("ok", false)) else "fail")
					_show_toast(String(rr.get("msg", "")))
					_refresh_practice_screen()
				)
				ax_grid.add_child(ab)
	elif _practice_sub == "study":
		var study_used: int = state.get_active_study_count()
		var study_full: bool = (study_used >= GameState.MAX_STUDY_ABROAD)
		var q_bar: PanelContainer = PanelContainer.new()
		q_bar.add_theme_stylebox_override("panel", _make_box(Color(0.98, 0.90, 0.88, 0.96) if study_full else Color(0.88, 0.94, 1.0, 0.96), Color(0.82, 0.22, 0.20) if study_full else Color(0.18, 0.46, 0.86), 1, 4, 8, 3))
		q_bar.add_child(_make_label("★ 海外留學名額：%d / %d 人%s（為期 6 個月，歸隊後攻守技術大幅蛻變！）" % [
			study_used, GameState.MAX_STUDY_ABROAD, "【名額已滿】" if study_full else "【可派遣】"
		], 12, Color(0.76, 0.14, 0.14, 1.0) if study_full else ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
		_prac_deck_vb.add_child(q_bar)

		_prac_deck_hb = HBoxContainer.new()
		_prac_deck_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_prac_deck_hb.add_theme_constant_override("separation", 8)
		_prac_deck_vb.add_child(_prac_deck_hb)
		for d: Variant in GameState.STUDY_DESTS:
			var dd: Dictionary = d as Dictionary
			var btn: Button = Button.new()
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
			btn.text = "★ 海外留學 (6個月)\n%s\n費用：%s\n%s" % [
				String(dd["name"]),
				GameState.format_yen(int(dd["cost"])),
				String(dd.get("desc", "")).substr(0, 14),
			]
			_style_link_button(btn, Color(0.36, 0.40, 0.48, 0.88) if study_full else Color(0.10, 0.30, 0.62, 0.96), COL_MENU_BLUE_HI, COL_CHROME_EDGE if study_full else COL_GOLD, Color.WHITE, 12, 5, Vector2(0.0, -8.0))
			var did: String = String(dd["id"])
			var dname: String = String(dd["name"])
			btn.pressed.connect(func() -> void:
				_play_sfx("click")
				if state.get_active_study_count() >= GameState.MAX_STUDY_ABROAD:
					_play_sfx("fail")
					_show_toast("海外留學名額已滿（上限 %d 人）！請待現有留學球員歸隊。" % GameState.MAX_STUDY_ABROAD)
					return
				_open_study_picker_modal(did, dname)
			)
			_prac_deck_hb.add_child(btn)
		SegaUIAnim.cascade_children(_prac_deck_hb, Vector2(0.0, 22.0), 0.04, 0.24)
	elif _practice_sub == "mentor":
		# v8.0 更衣室師徒傳承：資深老將（26歲+）一對一指導年輕小將（23歲-），加速成長＋互增默契！
		var top_m_hb: HBoxContainer = HBoxContainer.new()
		top_m_hb.add_theme_constant_override("separation", 8)
		_prac_deck_vb.add_child(top_m_hb)
		top_m_hb.add_child(_make_label("★ 更衣室師徒傳承（最多 3 組｜每週 +3 默契＋額外能力突破）", 13, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
		var sp_m: Control = Control.new()
		sp_m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_m_hb.add_child(sp_m)
		var b_auto_m: Button = Button.new()
		b_auto_m.text = "自動最佳師徒配對"
		_style_v7_button(b_auto_m, "v7_blue_tab", "v7_hero", Color.WHITE, 12, 10, 4)
		b_auto_m.pressed.connect(func() -> void:
			_play_sfx("coin")
			state.auto_assign_mentorships()
			_show_toast("已按位置與年齡自動安排最佳師徒傳承組合！")
			_refresh_practice_screen()
		)
		top_m_hb.add_child(b_auto_m)

		var pairs_hb: HBoxContainer = HBoxContainer.new()
		pairs_hb.add_theme_constant_override("separation", 8)
		pairs_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_prac_deck_vb.add_child(pairs_hb)

		# 左側：目前師徒組合名單
		var cur_box: PanelContainer = PanelContainer.new()
		cur_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cur_box.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.95, 0.97, 1.0, 0.96), 8, 6))
		pairs_hb.add_child(cur_box)
		var cur_vb: VBoxContainer = VBoxContainer.new()
		cur_vb.add_theme_constant_override("separation", 4)
		cur_box.add_child(cur_vb)
		cur_vb.add_child(_make_label("目前傳承組合 (%d/3)" % state.mentorships.size(), 13, Color(0.08, 0.24, 0.56, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))
		if state.mentorships.is_empty():
			cur_vb.add_child(_make_label("暫無師徒配對（需有 26歲+老將 及 23歲-年輕球員）", 12, Color(0.32, 0.38, 0.48, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))
		else:
			for pr: Dictionary in state.mentorships:
				var mp: Dictionary = state.get_player_by_id(int(pr.get("mentor_id", -1)))
				var yp: Dictionary = state.get_player_by_id(int(pr.get("mentee_id", -1)))
				if mp.is_empty() or yp.is_empty():
					continue
				var ch_v: int = int((mp.get("chem", {}) as Dictionary).get(str(int(yp["id"])), 50))
				var row_m: PanelContainer = PanelContainer.new()
				row_m.add_theme_stylebox_override("panel", _make_box(Color(0.90, 0.94, 0.99, 0.98), Color(0.34, 0.54, 0.84, 0.9), 1, 5, 8, 4))
				var r_lbl: Label = _make_label("【師】%s (%s・%d歲)  →  【徒】%s (%s・%d歲) ｜ 默契 %d" % [
					String(mp["name"]), String(mp["pos"]), int(mp["age"]),
					String(yp["name"]), String(yp["pos"]), int(yp["age"]), ch_v
				], 12, Color(0.06, 0.14, 0.30, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0)
				row_m.add_child(r_lbl)
				cur_vb.add_child(row_m)

		# 右側：手動指定師父 → 徒弟
		var pick_box: PanelContainer = PanelContainer.new()
		pick_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pick_box.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.95, 0.97, 1.0, 0.96), 8, 6))
		pairs_hb.add_child(pick_box)
		var pick_vb: VBoxContainer = VBoxContainer.new()
		pick_vb.add_theme_constant_override("separation", 4)
		pick_box.add_child(pick_vb)
		pick_vb.add_child(_make_label("手動結對：先揀師父 (26歲+)，再點選徒弟 (23歲-)", 12, Color(0.08, 0.24, 0.56, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))
		var vet_hb: HBoxContainer = HBoxContainer.new()
		vet_hb.add_theme_constant_override("separation", 4)
		pick_vb.add_child(vet_hb)
		var vets: Array[Dictionary] = []
		var yths: Array[Dictionary] = []
		for sp_q: Dictionary in state.squad:
			if int(sp_q.get("age", 24)) >= 26:
				vets.append(sp_q)
			elif int(sp_q.get("age", 24)) <= 23:
				yths.append(sp_q)
		if _mentor_pick_veteran_id <= 0 and not vets.is_empty():
			_mentor_pick_veteran_id = int(vets[0]["id"])
		for vi: int in range(mini(4, vets.size())):
			var vp: Dictionary = vets[vi]
			var vid: int = int(vp["id"])
			var vb_btn: Button = Button.new()
			vb_btn.text = "%s(%d)" % [String(vp["name"]), int(vp["age"])]
			var sel_v: bool = (vid == _mentor_pick_veteran_id)
			_style_v7_button(vb_btn, "v7_hero" if sel_v else "v7_silver_tab", "v7_hero_hi", Color.WHITE if sel_v else Color(0.08, 0.14, 0.28, 1.0), 11, 6, 3)
			vb_btn.pressed.connect(func() -> void:
				_play_sfx("click")
				_mentor_pick_veteran_id = vid
				_refresh_practice_screen()
			)
			vet_hb.add_child(vb_btn)
		var yth_hb: HBoxContainer = HBoxContainer.new()
		yth_hb.add_theme_constant_override("separation", 4)
		pick_vb.add_child(yth_hb)
		for yi: int in range(mini(4, yths.size())):
			var yp2: Dictionary = yths[yi]
			var yid: int = int(yp2["id"])
			var yb_btn: Button = Button.new()
			yb_btn.text = "+ %s(%d)" % [String(yp2["name"]), int(yp2["age"])]
			_style_v7_button(yb_btn, "v7_blue_tab", "v7_hero", Color.WHITE, 11, 6, 3)
			yb_btn.pressed.connect(func() -> void:
				var r_m: Dictionary = state.set_mentorship_pair(_mentor_pick_veteran_id, yid)
				_play_sfx("coin" if bool(r_m.get("ok", false)) else "fail")
				_show_toast(String(r_m.get("msg", "")))
				_refresh_practice_screen()
			)
			yth_hb.add_child(yb_btn)
	else:
		_prac_deck_hb = HBoxContainer.new()
		_prac_deck_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_prac_deck_hb.add_theme_constant_override("separation", 8)
		_prac_deck_vb.add_child(_prac_deck_hb)
		var can_c: bool = (state.month == 1 or state.month == 7) and state.camp_done_month != state.month
		for c: Variant in GameState.CAMPS_DEF:
			var cd: Dictionary = c as Dictionary
			var btn: Button = Button.new()
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
			btn.disabled = not can_c
			btn.text = "%s  (%s)\n費用：%s\n連攜 +%d  |  疲勞 +%d\n%s" % [
				String(cd["name"]),
				"現正開放！" if can_c else "限1月/7月",
				GameState.format_yen(int(cd["cost"])),
				int(cd["chem_bonus"]),
				int(cd["fatigue"]),
				String(cd["desc"]),
			]
			_style_link_button(btn, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD, Color.WHITE, 13, 5, Vector2(0.0, -8.0))
			var cid: String = String(cd["id"])
			btn.pressed.connect(func() -> void:
				var r: Dictionary = state.run_camp(cid)
				_play_sfx("hikari" if bool(r.get("ok", false)) else "fail")
				_show_toast(String(r.get("msg", "")))
				_refresh_practice_screen()
			)
			_prac_deck_hb.add_child(btn)
		SegaUIAnim.cascade_children(_prac_deck_hb, Vector2(0.0, 22.0), 0.04, 0.24)


# ==============================================================================
# 4) 人事・移籍・青訓營 (v7.0 明亮銀白 2002 經典橫列名單 ＋ 16-18歲青訓提拔 ＋ 賣人／外借練級！)
# ==============================================================================
func _build_personnel_layer() -> void:
	_personnel_layer = Control.new()
	_personnel_layer.name = "PersonnelLayer"
	_personnel_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_personnel_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_personnel_layer.visible = false
	_root.add_child(_personnel_layer)

	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 14
	top_bar.offset_top = 6
	top_bar.offset_right = -14
	top_bar.offset_bottom = 56
	top_bar.add_theme_stylebox_override("panel", _make_v7_panel("v7_ribbon", Color(0.08, 0.24, 0.56, 0.96), 14, 4))
	_personnel_layer.add_child(top_bar)

	var thb: HBoxContainer = HBoxContainer.new()
	thb.add_theme_constant_override("separation", 10)
	thb.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(thb)

	var badge_p: PanelContainer = PanelContainer.new()
	badge_p.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.96, 0.98, 1.0, 0.98), 10, 2))
	badge_p.add_child(_make_label("TRANSFER", 14, Color(0.08, 0.20, 0.48, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0))
	thb.add_child(badge_p)

	_per_tabs_hb = HBoxContainer.new()
	_per_tabs_hb.add_theme_constant_override("separation", 6)
	_per_tabs_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	thb.add_child(_per_tabs_hb)

	var fund_p: PanelContainer = PanelContainer.new()
	fund_p.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.12, 0.26, 0.92), COL_GOLD, 2, 8, 10, 2))
	_lbl_per_funds = _make_label("¥3億5,000萬", 16, COL_GOLD, HORIZONTAL_ALIGNMENT_RIGHT, 2)
	fund_p.add_child(_lbl_per_funds)
	thb.add_child(fund_p)

	var btn_ret: Button = Button.new()
	btn_ret.text = "返回社長室"
	_style_v7_button(btn_ret, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 13, 12, 4)
	btn_ret.pressed.connect(func() -> void:
		_play_sfx("click")
		_enter_office_screen()
	)
	thb.add_child(btn_ret)

	var left_panel: PanelContainer = PanelContainer.new()
	left_panel.anchor_left = 0.012
	left_panel.anchor_right = 0.505
	left_panel.anchor_top = 0.112
	left_panel.anchor_bottom = 0.795
	left_panel.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.95, 0.97, 1.0, 0.96), 8, 6))
	_personnel_layer.add_child(left_panel)

	var l_sc: ScrollContainer = ScrollContainer.new()
	l_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	l_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_panel.add_child(l_sc)
	_per_left_body = VBoxContainer.new()
	_per_left_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_per_left_body.add_theme_constant_override("separation", 5)
	l_sc.add_child(_per_left_body)

	var right_panel: PanelContainer = PanelContainer.new()
	right_panel.anchor_left = 0.515
	right_panel.anchor_right = 0.988
	right_panel.anchor_top = 0.112
	right_panel.anchor_bottom = 0.795
	right_panel.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.96, 0.98, 1.0, 0.96), 10, 6))
	_personnel_layer.add_child(right_panel)

	var r_sc: ScrollContainer = ScrollContainer.new()
	r_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_panel.add_child(r_sc)
	_per_right_body = VBoxContainer.new()
	_per_right_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_per_right_body.add_theme_constant_override("separation", 6)
	r_sc.add_child(_per_right_body)

	_per_sec_panel = PanelContainer.new()
	_per_sec_panel.anchor_left = 0.012
	_per_sec_panel.anchor_right = 0.988
	_per_sec_panel.anchor_top = 0.808
	_per_sec_panel.anchor_bottom = 0.985
	_per_sec_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_per_sec_panel.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.96, 0.98, 1.0, 0.96), 10, 5))
	_personnel_layer.add_child(_per_sec_panel)

	var shb: HBoxContainer = HBoxContainer.new()
	shb.add_theme_constant_override("separation", 12)
	_per_sec_panel.add_child(shb)
	shb.add_child(_make_3d_portrait("secretary", Vector2(78, 78), true))

	_lbl_per_sec_comment = _make_label("秘書 佐藤美咲：請點選球員查看 Q版 3D 樣貌、六角能力、青訓潛力與轉會報價。", 15, Color(0.08, 0.14, 0.28, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0)
	_lbl_per_sec_comment.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_per_sec_comment.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shb.add_child(_lbl_per_sec_comment)


func _open_personnel_screen(sub: String = "scout") -> void:
	_screen_mode = "personnel"
	_personnel_sub = sub
	_selected_person_idx = 0
	_hide_all_layers()
	_personnel_layer.visible = true
	_flash_screen_wipe(Color(0.10, 0.24, 0.52, 0.36))
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("hub")
	_refresh_personnel_screen()


func _make_skills_summary_box(p: Dictionary) -> PanelContainer:
	var box: PanelContainer = PanelContainer.new()
	box.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.15, 0.32, 0.92), COL_GOLD, 1, 5, 8, 5))
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	box.add_child(vb)

	var awakened: Array[Dictionary] = GameState.get_player_awakened_skills(p)
	if not awakened.is_empty():
		var names: Array[String] = []
		for sd: Dictionary in awakened:
			names.append("【%s】" % String(sd["name"]))
		var lbl_a: Label = _make_label("★ 已覺醒絕招：%s" % " ".join(names), 12, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 1)
		lbl_a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(lbl_a)
	else:
		vb.add_child(_make_label("★ 已覺醒絕招：尚未覺醒（需透過訓練提升六角能力）", 12, Color(0.84, 0.90, 0.98, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 1))

	var nxt: Dictionary = GameState.get_next_unlockable_skill(p)
	if not nxt.is_empty():
		var lbl_n: Label = _make_label("下一個覺醒目標：%s（門檻：%s）" % [
			String(nxt["name"]), String(nxt.get("req_text", ""))
		], 11, COL_DIGITAL_CYAN, HORIZONTAL_ALIGNMENT_LEFT, 1)
		lbl_n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(lbl_n)
	return box


func _refresh_personnel_screen() -> void:
	_lbl_per_funds.text = "¥" + GameState.format_yen(state.funds)
	_clear_container(_per_tabs_hb)
	var ink_dark: Color = Color(0.08, 0.14, 0.28, 1.0)
	var ink_blue: Color = Color(0.08, 0.28, 0.64, 1.0)

	for td: Variant in [
		{"id": "scout", "label": "移籍"},
		{"id": "expedition", "label": "遠征"},
		{"id": "staff", "label": "教練團"},
		{"id": "squad", "label": "一線(%d)" % state.squad.size()},
		{"id": "youth", "label": "青訓(%d)" % state.youth_pool.size()},
		{"id": "tactics", "label": "3D陣型"},
	]:
		var d: Dictionary = td as Dictionary
		var sid: String = String(d["id"])
		var b: Button = Button.new()
		b.text = String(d["label"])
		var act: bool = sid == _personnel_sub
		if act:
			_style_v7_button(b, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.88, 1.0), 11, 6, 3)
		else:
			_style_v7_button(b, "v7_silver_tab", "v7_pearl", ink_dark, 11, 6, 3)
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			if sid == "tactics":
				_open_tactics_screen()
				return
			_personnel_sub = sid
			_selected_person_idx = 0
			_refresh_personnel_screen()
		)
		_per_tabs_hb.add_child(b)

	_clear_container(_per_left_body)
	_clear_container(_per_right_body)

	# v8.0 教練團聘請系統 (主教練 / 體能教練 / 球探長)
	if _personnel_sub == "staff":
		_build_personnel_staff_view(ink_dark, ink_blue)
		return

	# v8.0 球探海外遠征系統 (亞洲 / 南美 / 歐洲蹲點發掘隱藏奇才！)
	if _personnel_sub == "expedition":
		_build_personnel_expedition_view(ink_dark, ink_blue)
		return

	var pool: Array[Dictionary] = state.scout_list
	if _personnel_sub == "squad":
		pool = state.squad
	elif _personnel_sub == "youth":
		pool = state.youth_pool

	if _personnel_sub == "scout":
		var pinfo: Dictionary = state.get_prestige_stage_info()
		var p_card: PanelContainer = PanelContainer.new()
		p_card.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.22, 0.48, 0.94), Color.html(String(pinfo["col"])), 2, 5, 8, 5))
		var p_lbl: Label = _make_label("球會聲望 Lv.%d【%s】— %s" % [
			int(pinfo["stage"]), String(pinfo["name"]), String(pinfo["desc"])
		], 11, Color.html(String(pinfo["col"])), HORIZONTAL_ALIGNMENT_LEFT, 1)
		p_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p_card.add_child(p_lbl)
		_per_left_body.add_child(p_card)

		var cur_sc: Dictionary = GameState.SCOUTS_DEF[clampi(state.scout_level - 1, 0, 2)] as Dictionary
		var sc_hb: HBoxContainer = HBoxContainer.new()
		sc_hb.add_theme_constant_override("separation", 6)
		_per_left_body.add_child(sc_hb)
		var b_ref: Button = Button.new()
		b_ref.text = "球探搜索 (%s)" % GameState.format_yen(int(cur_sc["refresh_cost"]))
		b_ref.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_v7_button(b_ref, "v7_blue_tab", "v7_ribbon", Color.WHITE, 13, 10, 4)
		b_ref.pressed.connect(func() -> void:
			var r: Dictionary = state.refresh_scout_list(true)
			_play_sfx("coin" if bool(r.get("ok", false)) else "fail")
			_show_toast(String(r.get("msg", "")))
			_selected_person_idx = 0
			_refresh_personnel_screen()
		)
		sc_hb.add_child(b_ref)
		if state.scout_level < 3:
			var nlv: int = state.scout_level + 1
			var nxt: Dictionary = GameState.SCOUTS_DEF[state.scout_level] as Dictionary
			var ulk: Dictionary = state.get_scout_unlock_status(nlv)
			var is_ulk: bool = bool(ulk.get("unlocked", false))
			var b_up: Button = Button.new()
			if is_ulk:
				b_up.text = "聘請 %s (%s)" % [String(nxt["name"]), GameState.format_yen(int(nxt["hire_cost"]))]
				_style_v7_button(b_up, "v7_hero", "v7_hero_hi", Color.WHITE, 12, 8, 4)
			else:
				b_up.text = "【鎖定】%s (未達聲望)" % String(nxt["name"])
				_style_v7_button(b_up, "v7_silver_tab", "v7_pearl", Color(0.40, 0.44, 0.52, 1.0), 11, 8, 4)
			b_up.pressed.connect(func() -> void:
				var r: Dictionary = state.hire_scout(nlv)
				_play_sfx("hikari" if bool(r.get("ok", false)) else "fail")
				_show_toast(String(r.get("msg", "")))
				_refresh_personnel_screen()
			)
			sc_hb.add_child(b_up)
	elif _personnel_sub == "youth":
		var y_lv: int = int(state.facilities.get("youth", 0))
		var y_card: PanelContainer = PanelContainer.new()
		y_card.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.34, 0.24, 0.94), COL_GOLD, 2, 5, 8, 5))
		var y_lbl: Label = _make_label("★ 球會青訓營 Lv.%d — 每年發掘 16-18 歲本地超級新星！免費提拔上一隊（無需轉會費，升級青訓設施出產更強超晚成幼苗！）" % y_lv, 11, Color(0.96, 0.99, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 1)
		y_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		y_card.add_child(y_lbl)
		_per_left_body.add_child(y_card)
	else:
		var s_card: PanelContainer = PanelContainer.new()
		s_card.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.26, 0.56, 0.94), Color(0.62, 0.80, 0.98), 1, 5, 8, 4))
		s_card.add_child(_make_label("一線隊名單 (%d / %d人) — 可續約、外借練級(≤24歲)或掛牌出售套現！" % [state.squad.size(), GameState.MAX_SQUAD_SIZE], 12, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1))
		_per_left_body.add_child(s_card)

	if pool.is_empty():
		var empty_txt: String = "青訓營本年度幼苗已全部提拔完畢，明年 1 月將會補充全新 16-18 歲新星！" if _personnel_sub == "youth" else "名單為空，請按上方「球探搜索」。"
		_per_left_body.add_child(_make_label(empty_txt, 14, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
		return

	_selected_person_idx = clampi(_selected_person_idx, 0, pool.size() - 1)
	for i: int in range(pool.size()):
		var p: Dictionary = pool[i]
		var is_sel: bool = (i == _selected_person_idx)
		var row_bg: Color = Color(1.0, 0.94, 0.70, 0.98) if is_sel else (Color(0.98, 0.99, 1.0, 0.96) if i % 2 == 0 else Color(0.88, 0.93, 0.99, 0.96))
		var row_bd: Color = Color(0.86, 0.56, 0.08, 1.0) if is_sel else Color(0.68, 0.76, 0.88, 0.92)
		var row: PanelContainer = PanelContainer.new()
		row.add_theme_stylebox_override("panel", _make_box(row_bg, row_bd, 2 if is_sel else 1, 4, 6, 4))
		_per_left_body.add_child(row)
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 5)
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(hb)
		var p_kit: Color = Color(0.28, 0.34, 0.48) if _personnel_sub == "scout" else (Color(0.10, 0.56, 0.34) if _personnel_sub == "youth" else state.kit_color)
		hb.add_child(_make_3d_portrait("player", Vector2(34, 34), false, p, p_kit))
		hb.add_child(_make_pos_badge(String(p["pos"])))
		var ovr: int = GameState.calc_overall(p)
		var sk_cnt: int = GameState.get_player_awakened_skills(p).size()
		var sk_tag: String = (" ★%d技" % sk_cnt) if sk_cnt > 0 else ""
		var ln_tag: String = (" [借%d週]" % int(p.get("loan_left", 0))) if int(p.get("loan_left", 0)) > 0 else ""
		var gr_s: String = String(p["growth"])
		var nl: Label = _make_label("%s (%d歲・%s)%s%s" % [String(p["name"]), int(p["age"]), gr_s, sk_tag, ln_tag], 12, Color(0.68, 0.14, 0.14, 1.0) if gr_s == "超晚成" else ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.clip_text = true
		hb.add_child(nl)
		hb.add_child(_make_grade_badge(ovr, 11))
		hb.add_child(_make_dual_atk_def_pillars(p, true))
		var b_pick: Button = Button.new()
		b_pick.text = "睇"
		_style_v7_button(b_pick, "v7_hero" if is_sel else "v7_blue_tab", "v7_ribbon", Color.WHITE, 11, 7, 3)
		var ci: int = i
		b_pick.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_person_idx = ci
			_refresh_personnel_screen()
		)
		hb.add_child(b_pick)

	var sp: Dictionary = pool[_selected_person_idx]
	var ovr_s: int = GameState.calc_overall(sp)
	var grd_s: String = GameState.stat_to_grade(ovr_s)
	var cmt: Dictionary = GameState.get_sega_comment(ovr_s)
	if _personnel_sub == "youth":
		_lbl_per_sec_comment.text = "秘書 佐藤美咲：\n「青訓營 %d 歲本地幼苗【%s (%s・%s)】！免費提拔上一隊後再外借練級或重點特訓，隨時養成未來王牌！」" % [int(sp["age"]), String(sp["name"]), String(sp["pos"]), String(sp["growth"])]
	else:
		_lbl_per_sec_comment.text = "秘書 佐藤美咲：\n「%s (%s・%d歲) — %s」" % [String(sp["name"]), String(sp["pos"]), int(sp["age"]), String(cmt["text"])]

	var top_card: HBoxContainer = HBoxContainer.new()
	top_card.add_theme_constant_override("separation", 8)
	top_card.alignment = BoxContainer.ALIGNMENT_CENTER
	_per_right_body.add_child(top_card)
	top_card.add_child(_make_pos_badge(String(sp["pos"])))
	top_card.add_child(_make_grade_badge(ovr_s, 13))
	top_card.add_child(_make_label("%s  (%s・%d歲・%s)" % [String(sp["name"]), String(sp["nat"]), int(sp["age"]), String(sp["growth"])], 15, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))

	var hero_hb: HBoxContainer = HBoxContainer.new()
	hero_hb.add_theme_constant_override("separation", 6)
	_per_right_body.add_child(hero_hb)
	var sp_kit: Color = Color(0.28, 0.34, 0.48) if _personnel_sub == "scout" else (Color(0.10, 0.56, 0.34) if _personnel_sub == "youth" else state.kit_color)
	hero_hb.add_child(_make_3d_portrait("player", Vector2(106, 136), true, sp, sp_kit))
	hero_hb.add_child(_make_dual_atk_def_pillars(sp, false))

	var rad_wrap: PanelContainer = PanelContainer.new()
	rad_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rad_wrap.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.16, 0.34, 0.94), Color(0.56, 0.74, 0.94), 2, 6, 4, 4))
	var radar: RadarChartControl = RadarChartControl.new()
	radar.custom_minimum_size = Vector2(168, 152)
	radar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	radar.set_stats_with_cap(
		sp.get("stats", [50, 50, 50, 50, 50, 50]) as Array,
		sp.get("cap", [80, 80, 80, 80, 80, 80]) as Array,
		"綜合 %s級" % grd_s
	)
	rad_wrap.add_child(radar)
	hero_hb.add_child(rad_wrap)

	var fee_line: String = ""
	if _personnel_sub == "scout":
		fee_line = "轉會費 %s  |  希望年薪 %s" % [GameState.format_yen(int(sp.get("transfer_fee", 0))), GameState.format_yen(int(sp.get("salary", 1000)))]
	elif _personnel_sub == "youth":
		fee_line = "青訓提拔費：免費 (¥0)  |  青訓年薪 %s (3年合約)" % GameState.format_yen(int(sp.get("salary", 400)))
	else:
		var mval: int = state.calc_market_value(sp)
		var loan_info: String = "  |  外借中：%s (餘%d週)" % [String(sp.get("loan_club", "")), int(sp.get("loan_left", 0))] if int(sp.get("loan_left", 0)) > 0 else ""
		fee_line = "年薪 %s  |  餘約 %d年  |  市場估值 %s  |  %d球 %d助%s" % [
			GameState.format_yen(int(sp.get("salary", 1000))),
			int(sp.get("contract_years", 1)),
			GameState.format_yen(mval),
			int(sp.get("goals", 0)),
			int(sp.get("assists", 0)),
			loan_info,
		]
	var fee_lbl: Label = _make_label(fee_line, 12, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0)
	fee_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_per_right_body.add_child(fee_lbl)

	# 顯示該球員已覺醒絕招與下一個覺醒門檻！
	_per_right_body.add_child(_make_skills_summary_box(sp))

	var st: Array = sp.get("stats", [50, 50, 50, 50, 50, 50]) as Array
	var cp_a: Array = sp.get("cap", [80, 80, 80, 80, 80, 80]) as Array
	for k: int in range(6):
		var v: int = int(st[k])
		var cv: int = int(cp_a[k]) if k < cp_a.size() else 80
		var vg: String = GameState.stat_to_grade(v)
		var cg: String = GameState.stat_to_grade(cv)
		var bh: HBoxContainer = HBoxContainer.new()
		bh.add_theme_constant_override("separation", 6)
		_per_right_body.add_child(bh)
		bh.add_child(_make_label("%s" % STAT_NAMES[k], 12, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
		var pb: ProgressBar = ProgressBar.new()
		pb.min_value = 0
		pb.max_value = 100
		pb.value = v
		pb.show_percentage = false
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.custom_minimum_size = Vector2(0, 11)
		pb.add_theme_stylebox_override("background", _make_box(Color(0.78, 0.84, 0.92, 0.95), Color(0.56, 0.66, 0.80), 1, 3, 0, 0))
		pb.add_theme_stylebox_override("fill", _make_box(GameState.grade_color(vg), Color.WHITE, 1, 3, 0, 0))
		bh.add_child(pb)
		bh.add_child(_make_label("現%s / 潛%s" % [vg, cg], 12, GameState.grade_color(vg), HORIZONTAL_ALIGNMENT_RIGHT, 0))

	var cap_sp: Dictionary = sp
	if _personnel_sub == "youth":
		var btn_pro: Button = Button.new()
		btn_pro.text = "★ 免費提拔上一隊 (簽 3 年青訓合約)"
		btn_pro.custom_minimum_size = Vector2(0, 44)
		_style_v7_button(btn_pro, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 15, 12, 6)
		btn_pro.pressed.connect(func() -> void:
			var rr: Dictionary = state.promote_youth_player(int(cap_sp["id"]))
			if bool(rr.get("ok", false)):
				_play_sfx("hikari")
				_selected_person_idx = 0
				_refresh_personnel_screen()
				_play_signing_ceremony(rr.get("player", cap_sp) as Dictionary, int(cap_sp.get("salary", 400)), 3)
			else:
				_play_sfx("fail")
				_show_toast(String(rr.get("msg", "")))
		)
		_per_right_body.add_child(btn_pro)
	elif _personnel_sub == "scout":
		var btn_act: Button = Button.new()
		var elig: Dictionary = state.get_player_sign_eligibility(sp)
		if bool(elig.get("eligible", true)):
			btn_act.text = "★ 開始移籍交涉 (一次付清)"
			_style_v7_button(btn_act, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 15, 12, 6)
		else:
			btn_act.text = "【聲望不足・後期解鎖】無法洽談"
			_style_v7_button(btn_act, "v7_silver_tab", "v7_pearl", Color(0.42, 0.46, 0.54, 1.0), 14, 12, 6)
		btn_act.custom_minimum_size = Vector2(0, 44)
		btn_act.pressed.connect(func() -> void:
			if not bool(elig.get("eligible", true)):
				_play_sfx("fail")
				_show_toast(String(elig.get("reason", "球會聲望不足")))
				return
			_play_sfx("click")
			_open_negotiation_modal(cap_sp, false)
		)
		_per_right_body.add_child(btn_act)
	else:
		# 一線隊管理三合一指令：續約交涉 ｜ 年輕外借練級(3個月) ｜ 主動掛牌出售套現！
		var sq_act_hb: HBoxContainer = HBoxContainer.new()
		sq_act_hb.add_theme_constant_override("separation", 6)
		_per_right_body.add_child(sq_act_hb)

		var b_ren: Button = Button.new()
		b_ren.text = "★ 續約交涉"
		b_ren.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b_ren.custom_minimum_size = Vector2(0, 42)
		_style_v7_button(b_ren, "v7_blue_tab", "v7_ribbon", Color.WHITE, 13, 8, 5)
		b_ren.pressed.connect(func() -> void:
			_play_sfx("click")
			_open_negotiation_modal(cap_sp, true)
		)
		sq_act_hb.add_child(b_ren)

		var can_loan: bool = int(sp.get("age", 25)) <= 24 and int(sp.get("loan_left", 0)) == 0 and int(sp.get("study_left", 0)) == 0 and int(sp.get("injured_left", 0)) == 0
		var b_loan: Button = Button.new()
		b_loan.text = "外借練級(3月)" if can_loan else ("外借中" if int(sp.get("loan_left", 0)) > 0 else "限≤24歲外借")
		b_loan.disabled = not can_loan
		b_loan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b_loan.custom_minimum_size = Vector2(0, 42)
		_style_v7_button(b_loan, "v7_silver_tab", "v7_pearl", ink_dark if can_loan else Color(0.48, 0.52, 0.58), 12, 8, 5)
		b_loan.pressed.connect(func() -> void:
			var rr: Dictionary = state.loan_out_player(int(cap_sp["id"]))
			_play_sfx("coin" if bool(rr.get("ok", false)) else "fail")
			_show_toast(String(rr.get("msg", "")))
			_refresh_personnel_screen()
		)
		sq_act_hb.add_child(b_loan)

		var mval_btn: int = state.calc_market_value(sp)
		var is_ed: bool = bool(sp.get("is_edit", false))
		var b_sell: Button = Button.new()
		b_sell.text = "非賣王牌" if is_ed else "掛牌賣出(+%s)" % GameState.format_yen(mval_btn)
		b_sell.disabled = is_ed
		b_sell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b_sell.custom_minimum_size = Vector2(0, 42)
		_style_v7_button(b_sell, "v7_hero" if not is_ed else "v7_silver_tab", "v7_hero_hi", Color.WHITE if not is_ed else Color(0.48, 0.52, 0.58), 12, 8, 5)
		b_sell.pressed.connect(func() -> void:
			var rr: Dictionary = state.sell_player(int(cap_sp["id"]))
			_play_sfx("coin" if bool(rr.get("ok", false)) else "fail")
			_show_toast(String(rr.get("msg", "")))
			_selected_person_idx = maxi(0, _selected_person_idx - 1)
			_refresh_personnel_screen()
		)
		sq_act_hb.add_child(b_sell)

	SegaUIAnim.fade_slide_control(_per_right_body, 0.25, 0.97, 0.20)
	SegaUIAnim.fade_slide_control(_per_sec_panel, 0.4, 0.99, 0.18)


func _build_personnel_staff_view(ink_dark: Color, ink_blue: Color) -> void:
	# 左側：三大職位教練團候選名單（主教練 / 體能教練 / 球探長）
	var role_defs: Array = [
		{"key": "head_coach", "title": "【主教練 / 監督】影響比賽火力・青訓育成・隊內連攜"},
		{"key": "fitness_coach", "title": "【體能教練】影響體力消耗・疲勞恢復・降低拉傷"},
		{"key": "chief_scout", "title": "【球探長】影響海外遠征速度・發現未發掘奇才機率"},
	]
	for rd_v: Variant in role_defs:
		var rd: Dictionary = rd_v as Dictionary
		var rkey: String = String(rd["key"])
		var cur_id: String = String(state.coaching_staff.get(rkey, ""))
		var hdr: PanelContainer = PanelContainer.new()
		hdr.add_theme_stylebox_override("panel", _make_v7_panel("v7_ribbon", Color(0.08, 0.24, 0.56, 0.96), 8, 4))
		hdr.add_child(_make_label(String(rd["title"]), 12, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1))
		_per_left_body.add_child(hdr)

		var pool_r: Array = GameState.COACH_STAFF_POOL.get(rkey, []) as Array
		for cand_v: Variant in pool_r:
			var cand: Dictionary = cand_v as Dictionary
			var cid: String = String(cand["id"])
			var hired: bool = (cid == cur_id)
			var row: PanelContainer = PanelContainer.new()
			row.add_theme_stylebox_override("panel", _make_box(Color(0.86, 0.93, 1.0, 0.98) if hired else Color(0.96, 0.97, 0.99, 0.96), ink_blue if hired else Color(0.74, 0.80, 0.90, 0.95), 2 if hired else 1, 6, 8, 5))
			_per_left_body.add_child(row)
			var hb: HBoxContainer = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 8)
			row.add_child(hb)

			var info_v: VBoxContainer = VBoxContainer.new()
			info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info_v.add_theme_constant_override("separation", 2)
			hb.add_child(info_v)
			info_v.add_child(_make_label("%s 【%s】 (%s)  |  年薪 %s" % [
				String(cand["name"]), String(cand["title"]), String(cand["nat"]), GameState.format_yen(int(cand["salary"]))
			], 13, ink_blue if hired else ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
			var dl: Label = _make_label(String(cand["desc"]), 11, Color(0.24, 0.30, 0.42, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0)
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			info_v.add_child(dl)

			var btn_h: Button = Button.new()
			if hired:
				btn_h.text = "任職中"
				btn_h.disabled = true
				_style_v7_button(btn_h, "v7_silver_tab", "v7_silver_tab", Color(0.30, 0.42, 0.58, 1.0), 12, 10, 5)
			else:
				var sfee: int = int(cand.get("sign_fee", 0))
				btn_h.text = "聘請 (%s)" % (GameState.format_yen(sfee) if sfee > 0 else "免費")
				_style_v7_button(btn_h, "v7_blue_tab", "v7_hero", Color.WHITE, 12, 10, 5)
				btn_h.pressed.connect(func() -> void:
					var res: Dictionary = state.hire_staff(rkey, cid)
					_play_sfx("coin" if bool(res.get("ok", false)) else "fail")
					_show_toast(String(res.get("msg", "")))
					_refresh_personnel_screen()
				)
			hb.add_child(btn_h)

	# 右側：現役教練團 Q版 3D 頭像 ＋ 實戰加成總覽！
	var hc: Dictionary = state.get_staff_member("head_coach")
	var fc: Dictionary = state.get_staff_member("fitness_coach")
	var cs: Dictionary = state.get_staff_member("chief_scout")

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	_per_right_body.add_child(top_hb)
	top_hb.add_child(_make_3d_portrait("coach", Vector2(88, 88), true))
	var tvb: VBoxContainer = VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.add_theme_constant_override("separation", 3)
	top_hb.add_child(tvb)
	tvb.add_child(_make_label("現役球會教練團總覽", 17, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
	tvb.add_child(_make_label("主教練：%s（%s）" % [String(hc.get("name", "")), String(hc.get("title", ""))], 13, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
	tvb.add_child(_make_label("體能教練：%s（%s）" % [String(fc.get("name", "")), String(fc.get("title", ""))], 13, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
	tvb.add_child(_make_label("球探長：%s（%s）" % [String(cs.get("name", "")), String(cs.get("title", ""))], 13, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))

	var bonus_p: PanelContainer = PanelContainer.new()
	bonus_p.add_theme_stylebox_override("panel", _make_box(Color(0.90, 0.94, 0.99, 0.98), ink_blue, 2, 7, 10, 8))
	_per_right_body.add_child(bonus_p)
	var bvb: VBoxContainer = VBoxContainer.new()
	bvb.add_theme_constant_override("separation", 5)
	bonus_p.add_child(bvb)
	bvb.add_child(_make_label("★ 教練團即時實戰加成", 14, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
	bvb.add_child(_make_label("・比賽臨場進攻火力：+%.1f  |  青訓育成加成：+%d%%" % [
		float(hc.get("atk_bonus", 1.5)), int(round(float(hc.get("youth_bonus", 0.04)) * 100.0))
	], 13, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
	bvb.add_child(_make_label("・比賽體力消耗倍率：x%.2f  |  每週疲勞額外恢復：+%d" % [
		float(fc.get("sta_mult", 0.96)), int(fc.get("fat_rec", 2))
	], 13, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
	bvb.add_child(_make_label("・海外遠征縮短：%d 週  |  奇才發現加成：+%d%%" % [
		int(cs.get("exp_reduce", 0)), int(round(float(cs.get("prodigy_bonus", 0.05)) * 100.0))
	], 13, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
	bvb.add_child(_make_label("・教練團年度總薪金：%s / 年" % GameState.format_yen(state.get_staff_total_annual_salary()), 13, Color(0.68, 0.14, 0.16, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))

	_lbl_per_sec_comment.text = "秘書 佐藤美咲：好教練係球會靈魂！升級體能教練可以減傷保體力，請頂級球探長去海外遠征更容易挖到超級奇才！"


func _build_personnel_expedition_view(ink_dark: Color, ink_blue: Color) -> void:
	var cs: Dictionary = state.get_staff_member("chief_scout")
	var active_exp: Dictionary = state.scout_expedition
	var in_prog: bool = (not active_exp.is_empty() and int(active_exp.get("weeks_left", 0)) > 0)

	var banner: PanelContainer = PanelContainer.new()
	banner.add_theme_stylebox_override("panel", _make_v7_panel("v7_ribbon", Color(0.08, 0.24, 0.56, 0.96), 10, 6))
	_per_left_body.add_child(banner)
	if in_prog:
		banner.add_child(_make_label("★ 遠征進行中：%s 蹲點中（尚餘 %d / %d 週歸隊）" % [
			String(active_exp.get("region_name", "海外")),
			int(active_exp.get("weeks_left", 1)),
			int(active_exp.get("total_weeks", 4))
		], 13, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 1))
	else:
		banner.add_child(_make_label("★ 球探長 %s 待命中！請揀選海外遠征地區：" % String(cs.get("name", "渡邊隼")), 13, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1))

	for r_v: Variant in GameState.SCOUT_EXPEDITION_REGIONS:
		var rd: Dictionary = r_v as Dictionary
		var rid: String = String(rd["id"])
		var eff_w: int = maxi(2, int(rd["weeks"]) - int(cs.get("exp_reduce", 0)))
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(Color(0.95, 0.97, 1.0, 0.98), ink_blue, 2, 7, 10, 8))
		_per_left_body.add_child(card)
		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		card.add_child(vb)
		vb.add_child(_make_label(String(rd["name"]), 15, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
		var dl: Label = _make_label(String(rd["desc"]), 12, Color(0.24, 0.30, 0.42, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(dl)
		var foot: HBoxContainer = HBoxContainer.new()
		foot.add_theme_constant_override("separation", 8)
		vb.add_child(foot)
		foot.add_child(_make_label("經費：%s  |  考察需時：%d 週" % [GameState.format_yen(int(rd["cost"])), eff_w], 13, Color(0.68, 0.42, 0.04, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))
		var sp_e: Control = Control.new()
		sp_e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		foot.add_child(sp_e)
		var b_go: Button = Button.new()
		b_go.text = "遠征中…" if in_prog else "立即出發遠征"
		b_go.disabled = in_prog
		_style_v7_button(b_go, "v7_hero" if not in_prog else "v7_silver_tab", "v7_hero_hi", Color.WHITE if not in_prog else Color(0.45, 0.50, 0.58, 1.0), 13, 12, 5)
		b_go.pressed.connect(func() -> void:
			var res: Dictionary = state.start_scout_expedition(rid)
			_play_sfx("coin" if bool(res.get("ok", false)) else "fail")
			_show_toast(String(res.get("msg", "")))
			_refresh_personnel_screen()
		)
		foot.add_child(b_go)

	# 右側：球探長資料 ＋ 已發掘海外奇才清單
	_per_right_body.add_child(_make_label("負責球探長：%s（%s）" % [String(cs.get("name", "")), String(cs.get("title", ""))], 16, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
	_per_right_body.add_child(_make_label("遠征縮短：%d 週  |  發現「未發掘奇才」機率：%d%%" % [
		int(cs.get("exp_reduce", 0)),
		mini(95, int(round((0.45 + float(cs.get("prodigy_bonus", 0.05))) * 100.0)))
	], 13, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))

	_per_right_body.add_child(_make_label("【目前球探名單內嘅海外遠征發現】", 14, Color(0.68, 0.42, 0.04, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))
	var found_cnt: int = 0
	for p_sc: Dictionary in state.scout_list:
		if not bool(p_sc.get("is_expedition_find", false)):
			continue
		found_cnt += 1
		var frow: PanelContainer = PanelContainer.new()
		frow.add_theme_stylebox_override("panel", _make_box(Color(0.99, 0.96, 0.86, 0.98), Color(0.84, 0.62, 0.12, 1.0), 2, 6, 8, 5))
		_per_right_body.add_child(frow)
		var fhb: HBoxContainer = HBoxContainer.new()
		fhb.add_theme_constant_override("separation", 6)
		frow.add_child(fhb)
		fhb.add_child(_make_pos_badge(String(p_sc["pos"])))
		var fl: Label = _make_label("%s  %s (%s・%d歲) %s級" % [
			String(p_sc.get("expedition_tag", "★ 海外奇才")), String(p_sc["name"]), String(p_sc["nat"]), int(p_sc["age"]), GameState.calc_overall_grade(p_sc)
		], 12, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0)
		fl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fhb.add_child(fl)
		var b_neg: Button = Button.new()
		b_neg.text = "談判"
		_style_v7_button(b_neg, "v7_blue_tab", "v7_hero", Color.WHITE, 12, 10, 3)
		var cap_p: Dictionary = p_sc
		b_neg.pressed.connect(func() -> void:
			_play_sfx("click")
			_open_negotiation_modal(cap_p, false)
		)
		fhb.add_child(b_neg)
	if found_cnt == 0:
		_per_right_body.add_child(_make_label("暫時未有海外遠征報告，派遣球探長飛赴亞洲、南美或歐洲發掘隱藏奇才啦！", 12, Color(0.32, 0.38, 0.48, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))

	_lbl_per_sec_comment.text = "秘書 佐藤美咲：遠征歸隊後會直接向你匯報發現嘅「未發掘奇才」同隱藏外援，並自動放入移籍球探名單！"


# ==============================================================================
# 5) 施設・経営 3D 園區藍圖擴建 (專屬獨立構圖！左側 58% 全景 3D 球場 + 視角切換，右側翡翠藍圖卡！)
# ==============================================================================
func _build_facilities_layer() -> void:
	_facilities_layer = Control.new()
	_facilities_layer.name = "FacilitiesLayer"
	_facilities_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_facilities_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_facilities_layer.visible = false
	_root.add_child(_facilities_layer)

	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 14
	top_bar.offset_top = 6
	top_bar.offset_right = -14
	top_bar.offset_bottom = 56
	top_bar.add_theme_stylebox_override("panel", _make_v7_panel("v7_ribbon", Color(0.08, 0.24, 0.56, 0.96), 14, 4))
	_facilities_layer.add_child(top_bar)

	var thb: HBoxContainer = HBoxContainer.new()
	thb.add_theme_constant_override("separation", 10)
	thb.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(thb)

	var f_badge: PanelContainer = PanelContainer.new()
	f_badge.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.96, 0.98, 1.0, 0.98), 10, 2))
	f_badge.add_child(_make_label("FACILITY 3D", 14, Color(0.08, 0.20, 0.48, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0))
	thb.add_child(f_badge)

	_fac_tabs_hb = HBoxContainer.new()
	_fac_tabs_hb.add_theme_constant_override("separation", 6)
	_fac_tabs_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	thb.add_child(_fac_tabs_hb)

	_lbl_fac_cap_badge = _make_label("收容 10,000人", 13, Color(0.90, 0.97, 1.0, 1.0))
	thb.add_child(_lbl_fac_cap_badge)
	var f_fund_p: PanelContainer = PanelContainer.new()
	f_fund_p.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.12, 0.26, 0.92), COL_GOLD, 2, 8, 10, 2))
	_lbl_fac_funds = _make_label("¥3億5,000萬", 16, COL_GOLD)
	f_fund_p.add_child(_lbl_fac_funds)
	thb.add_child(f_fund_p)

	var btn_ret: Button = Button.new()
	btn_ret.text = "返回社長室"
	_style_v7_button(btn_ret, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 13, 12, 4)
	btn_ret.pressed.connect(func() -> void:
		_play_sfx("click")
		_enter_office_screen()
	)
	thb.add_child(btn_ret)

	# 左下浮動「3D 園區實景巡視視角列」(完全留空整個左邊 49% 睇實時升級 3D 球場！)
	var cam_dock: PanelContainer = PanelContainer.new()
	cam_dock.anchor_left = 0.01
	cam_dock.anchor_right = 0.485
	cam_dock.anchor_top = 0.845
	cam_dock.anchor_bottom = 0.98
	cam_dock.add_theme_stylebox_override("panel", _make_box(Color(0.03, 0.18, 0.16, 0.86), COL_GOLD, 2, 5, 8, 5))
	_facilities_layer.add_child(cam_dock)

	var chb: HBoxContainer = HBoxContainer.new()
	chb.add_theme_constant_override("separation", 6)
	cam_dock.add_child(chb)
	chb.add_child(_make_label("視角：", 13, COL_GOLD))
	_fac_cam_btns.clear()
	for cd: Variant in [
		{"k": "stadium", "t": "主場"},
		{"k": "hub", "t": "全園區"},
		{"k": "training", "t": "練習場"},
	]:
		var d: Dictionary = cd as Dictionary
		var ck: String = String(d["k"])
		var cb: Button = Button.new()
		cb.text = String(d["t"])
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_link_button(cb, COL_FACILITY_EMERALD, COL_MENU_GREEN_HI, COL_CHROME_EDGE, Color.WHITE, 13, 3)
		cb.pressed.connect(func() -> void:
			_play_sfx("click")
			if world_3d != null:
				world_3d.set_camera_mode(ck)
		)
		chb.add_child(cb)
		_fac_cam_btns[ck] = cb

	# 右側專屬翡翠藍圖擴建清單 (佔右側 49%，零重疊！)
	var r_panel: PanelContainer = PanelContainer.new()
	r_panel.anchor_left = 0.50
	r_panel.anchor_right = 0.99
	r_panel.anchor_top = 0.11
	r_panel.anchor_bottom = 0.98
	r_panel.add_theme_stylebox_override("panel", _make_box(Color(0.03, 0.15, 0.14, 0.88), Color(0.32, 0.88, 0.72, 0.90), 2, 4, 8, 8))
	_facilities_layer.add_child(r_panel)

	var r_sc: ScrollContainer = ScrollContainer.new()
	r_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r_panel.add_child(r_sc)
	_fac_right_body = VBoxContainer.new()
	_fac_right_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fac_right_body.add_theme_constant_override("separation", 8)
	r_sc.add_child(_fac_right_body)


func _open_facilities_screen(sub: String = "build") -> void:
	_screen_mode = "facilities"
	_facilities_sub = sub
	_hide_all_layers()
	_facilities_layer.visible = true
	_flash_screen_wipe(Color(0.03, 0.22, 0.16, 0.45))
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("stadium")
	_refresh_facilities_screen()


func _refresh_facilities_screen() -> void:
	_lbl_fac_funds.text = GameState.format_yen(state.funds)
	_lbl_fac_cap_badge.text = "球場上限 %d人 | 支持者 %d" % [state.get_stadium_capacity(), state.fans]

	_clear_container(_fac_tabs_hb)
	for td: Variant in [
		{"id": "build", "label": "3D 建築擴建"},
		{"id": "sponsor", "label": "贊助商合約"},
		{"id": "finance", "label": "票價與財務帳簿"},
	]:
		var d: Dictionary = td as Dictionary
		var sid: String = String(d["id"])
		var b: Button = Button.new()
		b.text = String(d["label"])
		var act: bool = sid == _facilities_sub
		_style_link_button(b, COL_GOLD if act else Color(0.05, 0.24, 0.20, 0.94), COL_MENU_GREEN_HI, Color.WHITE if act else COL_CHROME_EDGE, COL_INK_DARK if act else Color.WHITE, 13, 3)
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			_facilities_sub = sid
			_refresh_facilities_screen()
		)
		_fac_tabs_hb.add_child(b)

	_clear_container(_fac_right_body)
	if _facilities_sub == "build":
		var reg: Dictionary = state.get_region_def()
		var b_pct: int = int(round((float(reg.get("build_mult", 1.0)) - 1.0) * 100.0))
		var b_tag: String = "標準建費" if b_pct == 0 else ("建費 %+d%%" % b_pct)
		_fac_right_body.add_child(_make_label("★ 據點【%s】(%s) — 擴建任何設施，左側 3D 球場即刻實景改建！" % [String(reg["name"]), b_tag], 12, COL_DIGITAL_CYAN))
		for f: Variant in GameState.FACILITIES_DEF:
			var fd: Dictionary = f as Dictionary
			var fkey: String = String(fd["key"])
			var lv: int = int(state.facilities.get(fkey, 0))
			var lvls: Array = fd["levels"] as Array
			var max_lv: int = lvls.size() - 1

			var card: PanelContainer = PanelContainer.new()
			card.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.22, 0.20, 0.92), Color(0.35, 0.80, 0.66, 0.80), 1, 4, 10, 8))
			_fac_right_body.add_child(card)

			var hb: HBoxContainer = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 8)
			card.add_child(hb)

			var vb: VBoxContainer = VBoxContainer.new()
			vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var pips: String = ""
			for pi: int in range(max_lv):
				pips += "◆ " if pi < lv else "◇ "
			vb.add_child(_make_label("%s  %s" % [String(fd["name"]), pips], 15, COL_GOLD))
			vb.add_child(_make_label("現狀：%s" % String(lvls[lv]), 13, Color.WHITE))
			var dl: Label = _make_label(String(fd["desc"]), 11, Color(0.76, 0.92, 0.88, 1.0))
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vb.add_child(dl)
			hb.add_child(vb)

			var btn: Button = Button.new()
			if lv >= max_lv:
				btn.text = "已達最高"
				btn.disabled = true
			else:
				var fcost: int = state.get_facility_cost(fkey, lv + 1)
				btn.text = "興建升級\n%s" % GameState.format_yen(fcost)
			_style_link_button(btn, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, Color.WHITE, 12, 4)
			btn.pressed.connect(func() -> void:
				var r: Dictionary = state.upgrade_facility(fkey)
				if bool(r.get("ok", false)):
					_play_sfx("hikari")
					if world_3d != null:
						world_3d.sync_club_visuals(state)
						world_3d.set_camera_mode("training" if fkey == "turf" else ("hub" if fkey == "clubhouse" else "stadium"))
				else:
					_play_sfx("fail")
				_show_toast(String(r.get("msg", "")))
				_refresh_facilities_screen()
			)
			hb.add_child(btn)
	elif _facilities_sub == "sponsor":
		_fac_right_body.add_child(_make_label("【球會主贊助商簽約板】", 15, COL_GOLD))
		for s: Variant in GameState.SPONSORS_DEF:
			var sd: Dictionary = s as Dictionary
			var sid: String = String(sd["id"])
			var cur: bool = String(state.sponsor.get("id", "")) == sid
			var lkd: bool = String(sd["min_div"]) == "J1" and state.division != "J1"
			var b: Button = Button.new()
			b.disabled = cur or lkd
			b.custom_minimum_size = Vector2(0, 62)
			b.text = "%s [%s專屬]%s\n年費 %s  |  勝場獎金 %s" % [
				String(sd["name"]), String(sd["min_div"]),
				"  ★ 簽約中" if cur else ("  (需升班J1)" if lkd else ""),
				GameState.format_yen(int(sd["annual"])),
				GameState.format_yen(int(sd["win_bonus"])),
			]
			_style_link_button(b, COL_MENU_GREEN if cur else Color(0.06, 0.24, 0.22, 0.94), COL_MENU_GREEN_HI, COL_GOLD if cur else COL_CHROME_EDGE, Color.WHITE, 13, 4)
			b.pressed.connect(func() -> void:
				var r: Dictionary = state.switch_sponsor(sid)
				_play_sfx("coin" if bool(r.get("ok", false)) else "fail")
				_show_toast(String(r.get("msg", "")))
				_refresh_facilities_screen()
			)
			_fac_right_body.add_child(b)
	else:
		_fac_right_body.add_child(_make_label("【主場門票定價】目前：%d 円" % state.ticket_price, 15, COL_GOLD))
		var tk_hb: HBoxContainer = HBoxContainer.new()
		tk_hb.add_theme_constant_override("separation", 6)
		_fac_right_body.add_child(tk_hb)
		for pr: int in [1500, 2200, 3000, 3800]:
			var bp: Button = Button.new()
			bp.text = "%d円" % pr
			bp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_style_link_button(bp, COL_OFFICE_CRIMSON if state.ticket_price == pr else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD if state.ticket_price == pr else COL_CHROME_EDGE, Color.WHITE, 13)
			var cpr: int = pr
			bp.pressed.connect(func() -> void:
				_play_sfx("click")
				state.ticket_price = cpr
				_show_toast("主場門票設定為 %d 円。" % cpr)
				_refresh_facilities_screen()
			)
			tk_hb.add_child(bp)
		var fin_chart: FinanceChartControl = FinanceChartControl.new()
		fin_chart.custom_minimum_size = Vector2(0, 128)
		fin_chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fin_chart.set_from_state(state)
		_fac_right_body.add_child(fin_chart)

		_fac_right_body.add_child(_make_label("【球會收支帳簿 (最新 18 筆)】", 14, COL_DIGITAL_CYAN))
		var take_cnt: int = mini(18, state.ledger.size())
		for i: int in range(take_cnt):
			var it: Dictionary = state.ledger[i]
			var amt: int = int(it.get("amount", 0))
			var dt_str: String = String(it.get("date", "第%d年%d月" % [int(it.get("year", state.year)), int(it.get("month", state.month))]))
			_fac_right_body.add_child(_make_label("%s  %s  %s" % [
				dt_str, String(it.get("desc", "")),
				("+" if amt > 0 else "") + GameState.format_yen(amt)
			], 12, Color(0.45, 0.96, 0.56, 1.0) if amt >= 0 else Color(1.0, 0.52, 0.52, 1.0)))

	SegaUIAnim.cascade_children(_fac_right_body, Vector2(24.0, 0.0), 0.035, 0.22)


# ==============================================================================
# 6) データ室 電視體育廣播數據中心 (專屬全寬廣播數據頁：全寬積分榜 / 12個月視覺月曆網格 / 獎盃射手殿堂！)
# ==============================================================================
func _build_data_layer() -> void:
	_data_layer = Control.new()
	_data_layer.name = "DataLayer"
	_data_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_data_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_data_layer.visible = false
	_root.add_child(_data_layer)

	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 14
	top_bar.offset_top = 6
	top_bar.offset_right = -14
	top_bar.offset_bottom = 56
	top_bar.add_theme_stylebox_override("panel", _make_v7_panel("v7_ribbon", Color(0.08, 0.24, 0.56, 0.96), 14, 4))
	_data_layer.add_child(top_bar)

	var thb: HBoxContainer = HBoxContainer.new()
	thb.add_theme_constant_override("separation", 10)
	thb.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(thb)

	var d_badge: PanelContainer = PanelContainer.new()
	d_badge.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.96, 0.98, 1.0, 0.98), 10, 2))
	d_badge.add_child(_make_label("DATA ROOM", 14, Color(0.08, 0.20, 0.48, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0))
	thb.add_child(d_badge)

	_lbl_data_title = _make_label("J.LEAGUE OFFICIAL TELEMETRY", 15, Color.WHITE)
	thb.add_child(_lbl_data_title)

	_data_tabs_hb = HBoxContainer.new()
	_data_tabs_hb.add_theme_constant_override("separation", 6)
	_data_tabs_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	thb.add_child(_data_tabs_hb)

	var btn_ret: Button = Button.new()
	btn_ret.text = "返回社長室"
	_style_v7_button(btn_ret, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 13, 12, 4)
	btn_ret.pressed.connect(func() -> void:
		_play_sfx("click")
		_enter_office_screen()
	)
	thb.add_child(btn_ret)

	# 中央寬幅 2002 珍珠銀白數據面板 (統一全介面風格！)
	var board: PanelContainer = PanelContainer.new()
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.offset_left = 20
	board.offset_top = 62
	board.offset_right = -20
	board.offset_bottom = -14
	board.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.95, 0.97, 1.0, 0.96), 14, 10))
	_data_layer.add_child(board)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	board.add_child(sc)
	_data_main_body = VBoxContainer.new()
	_data_main_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_data_main_body.add_theme_constant_override("separation", 8)
	sc.add_child(_data_main_body)


func _open_data_screen(sub: String = "table") -> void:
	_screen_mode = "data"
	_data_sub = sub
	_hide_all_layers()
	_data_layer.visible = true
	_flash_screen_wipe(Color(0.02, 0.14, 0.28, 0.50))
	if world_3d != null:
		world_3d.set_camera_mode("hub")
	_refresh_data_screen()


func _refresh_data_screen() -> void:
	var ink_dark: Color = Color(0.08, 0.14, 0.28, 1.0)
	var ink_blue: Color = Color(0.08, 0.28, 0.64, 1.0)
	var ink_gold: Color = Color(0.68, 0.42, 0.04, 1.0)
	_lbl_data_title.text = "第 %d 年 %s" % [state.year, state.division]
	_clear_container(_data_tabs_hb)
	for td: Variant in [
		{"id": "table", "label": "積分榜"},
		{"id": "calendar", "label": "賽程月曆"},
		{"id": "fame", "label": "獎盃射手"},
		{"id": "history", "label": "歷史名人堂"},
	]:
		var d: Dictionary = td as Dictionary
		var sid: String = String(d["id"])
		var b: Button = Button.new()
		b.text = String(d["label"])
		var act: bool = sid == _data_sub
		if act:
			_style_v7_button(b, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.88, 1.0), 12, 8, 3)
		else:
			_style_v7_button(b, "v7_silver_tab", "v7_pearl", ink_dark, 12, 8, 3)
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			_data_sub = sid
			_refresh_data_screen()
		)
		_data_tabs_hb.add_child(b)

	_clear_container(_data_main_body)
	if _data_sub == "table":
		# 頂部球會戰力六角形 ＋ 據點經濟總覽卡片 (皇家藍亮邊摘要橫幅)
		var sum_card: PanelContainer = PanelContainer.new()
		sum_card.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.24, 0.52, 0.96), Color(0.56, 0.76, 0.98, 0.95), 2, 6, 12, 8))
		_data_main_body.add_child(sum_card)
		var s_hb: HBoxContainer = HBoxContainer.new()
		s_hb.add_theme_constant_override("separation", 14)
		sum_card.add_child(s_hb)

		var my_fl_wrap: PanelContainer = PanelContainer.new()
		my_fl_wrap.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.14, 0.30, 0.94), Color.WHITE, 2, 3, 4, 4))
		var my_fl: Control = ClubFlagControl.new()
		my_fl.custom_minimum_size = Vector2(72, 46)
		my_fl.call("set_club", "player", state.kit_color, state.player_flag_style)
		my_fl_wrap.add_child(my_fl)
		s_hb.add_child(my_fl_wrap)

		var reg: Dictionary = state.get_region_def()
		var pwr_g: String = GameState.calc_team_power_grade(state.get_team_power())
		var info_vb: VBoxContainer = VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		info_vb.add_theme_constant_override("separation", 3)
		s_hb.add_child(info_vb)
		info_vb.add_child(_make_label("%s  [%s 第%d位・團隊實力 %s級]" % [state.club_name, state.division, state.get_player_rank(), pwr_g], 17, COL_GOLD))
		info_vb.add_child(_make_label("根據地：【%s】 (%s・經濟 %s)" % [String(reg["name"]), String(reg["style_tag"]), String(reg["econ_rank"])], 13, Color.WHITE))
		info_vb.add_child(_make_label("據點補正：贊助 x%.2f | 門票 x%.2f | 球迷 x%.2f | 建費 x%.2f | 育成 +%d%%" % [
			float(reg.get("sponsor_mult", 1.0)),
			float(reg.get("ticket_mult", 1.0)),
			float(reg.get("fan_mult", 1.0)),
			float(reg.get("build_mult", 1.0)),
			int(round(float(reg.get("growth_bonus", 0.0)) * 100.0)),
		], 12, COL_DIGITAL_CYAN))

		var data_hex: RadarChartControl = RadarChartControl.new()
		data_hex.custom_minimum_size = Vector2(168, 142)
		data_hex.set_team_hex(state.get_team_hex_stats(), "實力 %s級" % pwr_g)
		s_hb.add_child(data_hex)

		var hdr: PanelContainer = PanelContainer.new()
		hdr.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.26, 0.56, 0.96), Color(0.62, 0.78, 0.96), 1, 4, 12, 5))
		hdr.add_child(_make_label("順位   區間     旗幟  球會名稱                   賽   勝   和   負   入   失   差   積分", 13, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 1))
		_data_main_body.add_child(hdr)

		var tbl: Array[Dictionary] = state.get_sorted_table()
		for i: int in range(tbl.size()):
			var r: Dictionary = tbl[i]
			var cid: String = String(r["id"])
			var me: bool = cid == "player"
			var zone_txt: String = "▲升班" if (state.division == "J2" and i < 2) else ("★榜首" if i == 0 else ("▼降班" if (state.division == "J1" and i >= tbl.size() - 2) else "     "))
			var row_bg: Color = Color(1.0, 0.94, 0.70, 0.98) if me else (Color(0.98, 0.99, 1.0, 0.98) if i % 2 == 0 else Color(0.89, 0.94, 0.99, 0.98))
			var border_c: Color = Color(0.86, 0.56, 0.08, 1.0) if me else (Color(0.16, 0.68, 0.36, 0.90) if i < 2 else Color(0.70, 0.78, 0.88, 0.90))
			var row: PanelContainer = PanelContainer.new()
			row.add_theme_stylebox_override("panel", _make_box(row_bg, border_c, 2 if me else 1, 4, 10, 4))
			_data_main_body.add_child(row)

			var rhb: HBoxContainer = HBoxContainer.new()
			rhb.add_theme_constant_override("separation", 8)
			row.add_child(rhb)

			var l_rk: Label = _make_label("%02d  %-4s" % [i + 1, zone_txt], 13, ink_gold if me else ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0)
			l_rk.custom_minimum_size = Vector2(96, 0)
			rhb.add_child(l_rk)

			var cflag: Control = ClubFlagControl.new()
			cflag.custom_minimum_size = Vector2(36, 22)
			cflag.call("set_club", cid, state.kit_color if me else Color("#cc2222"), state.player_flag_style)
			rhb.add_child(cflag)

			var l_nm: Label = _make_label(String(r["name"]), 14, ink_blue if me else ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0)
			l_nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rhb.add_child(l_nm)

			var gd: int = int(r["gf"]) - int(r["ga"])
			rhb.add_child(_make_label("%2d  %2d  %2d  %2d  %3d  %3d  %+3d  %3d分" % [
				int(r.get("played", 0)), int(r.get("w", 0)), int(r.get("d", 0)), int(r.get("l", 0)),
				int(r.get("gf", 0)), int(r.get("ga", 0)), gd, int(r.get("pts", 0))
			], 13, ink_blue if me else ink_dark, HORIZONTAL_ALIGNMENT_RIGHT, 0))
	elif _data_sub == "calendar":
		# 全新 4x3 明亮銀白月曆視覺賽程網格
		var league_cnt: int = 0
		for fx_c: Dictionary in state.fixtures:
			if not bool(fx_c.get("is_cup", false)):
				league_cnt += 1
		var acl_note: String = " ＋ 11月第2週 亞洲冠軍聯賽(ACL)決戰！" if state.acl_qualified else ""
		var derby_note: String = (" ｜ 本季宿敵打吡：%s" % state.rival_club_name) if state.rival_club_name != "" else ""
		var cal_hdr: Label = _make_label(
			"★ %s 真實雙循環主客場賽程：全季 %d 輪聯賽 ＋ 9月第4週 J聯賽盃決賽%s%s" % [state.division, league_cnt, acl_note, derby_note],
			13, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0
		)
		cal_hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_data_main_body.add_child(cal_hdr)

		var grid: GridContainer = GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_data_main_body.add_child(grid)

		for m_num: int in range(1, 13):
			var is_now_m: bool = (m_num == state.month)
			var cell: PanelContainer = PanelContainer.new()
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cell.custom_minimum_size = Vector2(0, 128)
			cell.add_theme_stylebox_override("panel", _make_box(Color(1.0, 0.96, 0.80, 0.98) if is_now_m else Color(0.98, 0.99, 1.0, 0.96), Color(0.86, 0.56, 0.08) if is_now_m else Color(0.68, 0.78, 0.90), 2 if is_now_m else 1, 5, 8, 6))
			grid.add_child(cell)
			var cvb: VBoxContainer = VBoxContainer.new()
			cvb.add_theme_constant_override("separation", 3)
			cell.add_child(cvb)
			cvb.add_child(_make_label("%d 月%s%s" % [m_num, " ★本月" if is_now_m else "", " [集訓]" if (m_num == 1 or m_num == 7) else ""], 13, ink_gold if is_now_m else ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))

			var found_any: bool = false
			for f: Dictionary in state.fixtures:
				if int(f["month"]) == m_num:
					found_any = true
					var hs: String = "W%d" % int(f.get("week", 2 if int(f.get("half", 0)) == 0 else 4))
					var ha_s: String = "亞冠" if bool(f.get("is_acl", false)) else ("盃" if bool(f.get("is_cup", false)) else ("打吡" if bool(f.get("is_derby", false)) else ("主" if bool(f.get("is_home", true)) else "客")))
					var played: bool = bool(f.get("played", false))
					var line: String = ""
					var col: Color = ink_dark
					if played:
						var mg: int = int(f.get("my_goals", 0))
						var og: int = int(f.get("opp_goals", 0))
						var tag: String = "勝" if mg > og else ("負" if mg < og else "和")
						line = "[%s・%s] %s %d-%d %s" % [hs, ha_s, tag, mg, og, String(f["opp_name"])]
						col = Color(0.10, 0.56, 0.24, 1.0) if mg > og else (Color(0.76, 0.14, 0.16, 1.0) if mg < og else ink_gold)
					else:
						line = "[%s・%s] vs %s" % [hs, ha_s, String(f["opp_name"])]
						if bool(f.get("is_cup", false)) or bool(f.get("is_derby", false)):
							col = Color(0.76, 0.14, 0.16, 1.0)
					var fl: Label = _make_label(line, 11, col, HORIZONTAL_ALIGNMENT_LEFT, 0)
					fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					cvb.add_child(fl)
			if not found_any:
				cvb.add_child(_make_label("球會休整・轉會強化期", 11, Color(0.40, 0.48, 0.60, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))
	elif _data_sub == "fame":
		var split: HBoxContainer = HBoxContainer.new()
		split.add_theme_constant_override("separation", 14)
		_data_main_body.add_child(split)

		var left_v: VBoxContainer = VBoxContainer.new()
		left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left_v.add_theme_constant_override("separation", 8)
		split.add_child(left_v)
		left_v.add_child(_make_label("【球會光輝獎盃殿堂】", 16, ink_gold, HORIZONTAL_ALIGNMENT_LEFT, 0))
		if state.trophies.is_empty():
			left_v.add_child(_make_label("尚未奪得冠軍獎盃，本季衝擊聯賽與聯賽盃！", 13, Color(0.32, 0.40, 0.54, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))
		else:
			for tr_s: String in state.trophies:
				var tp: PanelContainer = PanelContainer.new()
				tp.add_theme_stylebox_override("panel", _make_box(Color(1.0, 0.95, 0.78, 0.98), Color(0.84, 0.58, 0.08), 2, 5, 12, 8))
				tp.add_child(_make_label("★ %s ★" % tr_s, 15, ink_gold, HORIZONTAL_ALIGNMENT_LEFT, 0))
				left_v.add_child(tp)

		var right_v: VBoxContainer = VBoxContainer.new()
		right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		right_v.add_theme_constant_override("separation", 6)
		split.add_child(right_v)
		right_v.add_child(_make_label("【隊內神射手與助攻王】", 16, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
		var sq: Array[Dictionary] = state.squad.duplicate()
		sq.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get("goals", 0)) * 10 + int(a.get("assists", 0)) > int(b.get("goals", 0)) * 10 + int(b.get("assists", 0))
		)
		for i: int in range(mini(10, sq.size())):
			var p: Dictionary = sq[i]
			var row: PanelContainer = PanelContainer.new()
			row.add_theme_stylebox_override("panel", _make_box(Color(0.98, 0.99, 1.0, 0.98) if i % 2 == 0 else Color(0.89, 0.94, 0.99, 0.98), Color(0.84, 0.58, 0.08) if i == 0 else Color(0.70, 0.78, 0.88), 2 if i == 0 else 1, 4, 10, 5))
			right_v.add_child(row)
			var hb: HBoxContainer = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 6)
			row.add_child(hb)
			hb.add_child(_make_label("%02d. " % (i + 1), 14, ink_gold if i < 3 else ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
			hb.add_child(_make_3d_portrait("player", Vector2(30, 30), false, p))
			hb.add_child(_make_pos_badge(String(p["pos"])))
			var nl: Label = _make_label(" %s" % String(p["name"]), 14, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0)
			nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hb.add_child(nl)
			hb.add_child(_make_label("%d 球  |  %d 助" % [int(p.get("goals", 0)), int(p.get("assists", 0))], 14, ink_blue, HORIZONTAL_ALIGNMENT_RIGHT, 0))
	elif _data_sub == "history":
		# v8.0 多年度球會歷史紀錄、最高轉會費、歷屆戰績、退役球衣號碼與名人堂！
		var cr: Dictionary = state.club_records
		var rec_card: PanelContainer = PanelContainer.new()
		rec_card.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.24, 0.52, 0.96), COL_GOLD, 2, 6, 12, 8))
		_data_main_body.add_child(rec_card)
		var rvb: VBoxContainer = VBoxContainer.new()
		rvb.add_theme_constant_override("separation", 4)
		rec_card.add_child(rvb)
		rvb.add_child(_make_label("★ %s 球會歷史殿堂紀錄" % state.club_name, 16, COL_GOLD))
		var h_fee: int = int(cr.get("highest_sale_fee", 0))
		var h_sale_str: String = "%s（%s）" % [GameState.format_yen(h_fee), String(cr.get("highest_sale_name", ""))] if h_fee > 0 else "暫無轉會出售紀錄"
		var ret_nums_arr: Array[String] = []
		for rn: int in state.retired_numbers:
			ret_nums_arr.append("#%d" % rn)
		var ret_line: String = "、".join(ret_nums_arr) if not ret_nums_arr.is_empty() else "尚未退役任何球衣號碼"
		rvb.add_child(_make_label("・最高轉會出售：%s  |  最長連勝：%d 連勝" % [h_sale_str, int(cr.get("win_streak_best", 0))], 13, Color.WHITE))
		rvb.add_child(_make_label("・最大勝仗紀錄：%s  |  主場最高入場：%d 人" % [String(cr.get("biggest_win_text", "暫無紀錄")), int(cr.get("record_attendance", 0))], 13, COL_DIGITAL_CYAN))
		rvb.add_child(_make_label("・永久退役球衣號碼：%s" % ret_line, 13, COL_GOLD))

		var split_h: HBoxContainer = HBoxContainer.new()
		split_h.add_theme_constant_override("separation", 12)
		_data_main_body.add_child(split_h)

		# 左側：歷屆球季歷史表
		var hist_v: VBoxContainer = VBoxContainer.new()
		hist_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hist_v.add_theme_constant_override("separation", 5)
		split_h.add_child(hist_v)
		hist_v.add_child(_make_label("【歷屆球季戰績紀錄】", 15, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
		if state.season_history.is_empty():
			hist_v.add_child(_make_label("完成第 1 年球季後，歷年聯賽排名、神射手與助攻王會永久記載於此！", 13, Color(0.32, 0.40, 0.54, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))
		else:
			for sh: Dictionary in state.season_history:
				var srow: PanelContainer = PanelContainer.new()
				srow.add_theme_stylebox_override("panel", _make_box(Color(0.98, 0.99, 1.0, 0.98), Color(0.84, 0.58, 0.08) if int(sh.get("rank", 9)) <= 2 else Color(0.68, 0.78, 0.90), 2 if int(sh.get("rank", 9)) <= 2 else 1, 5, 10, 6))
				hist_v.add_child(srow)
				var svb: VBoxContainer = VBoxContainer.new()
				svb.add_theme_constant_override("separation", 2)
				srow.add_child(svb)
				svb.add_child(_make_label("第 %d 年 [%s 第%d名]  %d勝%d和%d負 (%d:%d) 積分 %d" % [
					int(sh.get("year", 1)), String(sh.get("division", "J2")), int(sh.get("rank", 1)),
					int(sh.get("w", 0)), int(sh.get("d", 0)), int(sh.get("l", 0)),
					int(sh.get("gf", 0)), int(sh.get("ga", 0)), int(sh.get("pts", 0))
				], 13, ink_gold if int(sh.get("rank", 9)) == 1 else ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
				svb.add_child(_make_label("金靴：%s ｜ 助攻王：%s ｜ 獎盃：%s" % [
					String(sh.get("top_scorer", "無")), String(sh.get("top_assister", "無")), String(sh.get("trophies", "—"))
				], 12, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))

		# 右側：球會名人堂 (Hall of Fame) + 球衣退役操作
		var hof_v: VBoxContainer = VBoxContainer.new()
		hof_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hof_v.add_theme_constant_override("separation", 5)
		split_h.add_child(hof_v)
		hof_v.add_child(_make_label("【球會名人堂 Hall of Fame】", 15, ink_gold, HORIZONTAL_ALIGNMENT_LEFT, 0))
		if state.hall_of_fame.is_empty():
			hof_v.add_child(_make_label("當效力球會嘅功勳老將掛靴退役時，將會光榮入選名人堂，並可為佢永久退役球衣號碼！", 13, Color(0.32, 0.40, 0.54, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))
		else:
			for hi: int in range(state.hall_of_fame.size()):
				var h: Dictionary = state.hall_of_fame[hi]
				var is_ret_j: bool = bool(h.get("retired_jersey", false))
				var hrow: PanelContainer = PanelContainer.new()
				hrow.add_theme_stylebox_override("panel", _make_box(Color(1.0, 0.95, 0.78, 0.98) if is_ret_j else Color(0.98, 0.99, 1.0, 0.98), Color(0.84, 0.58, 0.08), 2 if is_ret_j else 1, 5, 10, 6))
				hof_v.add_child(hrow)
				var hhb: HBoxContainer = HBoxContainer.new()
				hhb.add_theme_constant_override("separation", 8)
				hrow.add_child(hhb)
				var hinfo: VBoxContainer = VBoxContainer.new()
				hinfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				hinfo.add_theme_constant_override("separation", 2)
				hhb.add_child(hinfo)
				hinfo.add_child(_make_label("★ #%d %s (%s・第%d年入選) 巔峰 %s級" % [
					int(h.get("jersey_num", 10)), String(h.get("name", "名宿")), String(h.get("pos", "MF")),
					int(h.get("year_inducted", 1)), GameState.stat_to_grade(int(h.get("peak_ovr", 70)))
				], 13, ink_gold, HORIZONTAL_ALIGNMENT_LEFT, 0))
				hinfo.add_child(_make_label("生涯出場 %d ｜ %d 入球 ｜ %d 助攻%s" % [
					int(h.get("career_apps", 0)), int(h.get("career_goals", 0)), int(h.get("career_assists", 0)),
					"  【已永久退役球衣】" if is_ret_j else ""
				], 12, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
				var b_ret_j: Button = Button.new()
				b_ret_j.text = "取消退役" if is_ret_j else "退役 #%d 球衣" % int(h.get("jersey_num", 10))
				_style_v7_button(b_ret_j, "v7_silver_tab" if is_ret_j else "v7_hero", "v7_hero_hi", ink_dark if is_ret_j else Color.WHITE, 11, 8, 4)
				var cap_hi: int = hi
				b_ret_j.pressed.connect(func() -> void:
					var r_j: Dictionary = state.toggle_retire_hof_jersey(cap_hi)
					_play_sfx("hikari" if bool(r_j.get("ok", false)) else "fail")
					_show_toast(String(r_j.get("msg", "")))
					_refresh_data_screen()
				)
				hhb.add_child(b_ret_j)

	SegaUIAnim.cascade_children(_data_main_body, Vector2(0.0, 18.0), 0.025, 0.20)


# ==============================================================================
# 7) 開賽前 3D 球場雙旗介紹畫面 (附 punch-in 動畫 + iPhone 960x540 比例適配！)
# ==============================================================================
func _build_prematch_layer() -> void:
	_prematch_layer = Control.new()
	_prematch_layer.name = "PrematchLayer"
	_prematch_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_prematch_layer.visible = false
	_root.add_child(_prematch_layer)

	_pm_top_vb = VBoxContainer.new()
	_pm_top_vb.anchor_left = 0.06
	_pm_top_vb.anchor_right = 0.94
	_pm_top_vb.anchor_top = 0.03
	_pm_top_vb.anchor_bottom = 0.30
	_pm_top_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pm_top_vb.add_theme_constant_override("separation", 2)
	_prematch_layer.add_child(_pm_top_vb)

	_lbl_pm_div = _make_label("J.LEAGUE  DIVISION 2", 32, Color(0.76, 0.88, 1.0, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 4)
	_lbl_pm_stage = _make_label("1st STAGE", 24, Color(0.45, 0.72, 1.0, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 3)
	_lbl_pm_round = _make_label("第 1 節", 19, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3)
	_pm_top_vb.add_child(_lbl_pm_div)
	_pm_top_vb.add_child(_lbl_pm_stage)
	_pm_top_vb.add_child(_lbl_pm_round)

	var mid_hb: HBoxContainer = HBoxContainer.new()
	mid_hb.anchor_left = 0.04
	mid_hb.anchor_right = 0.96
	mid_hb.anchor_top = 0.28
	mid_hb.anchor_bottom = 0.69
	mid_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid_hb.add_theme_constant_override("separation", 12)
	_prematch_layer.add_child(mid_hb)

	_pm_home_vb = VBoxContainer.new()
	_pm_home_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pm_home_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	var hf_wrap: PanelContainer = PanelContainer.new()
	hf_wrap.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.14, 0.78), Color.WHITE, 3, 2, 4, 4))
	_pm_home_flag = ClubFlagControl.new()
	_pm_home_flag.custom_minimum_size = Vector2(180, 92)
	hf_wrap.add_child(_pm_home_flag)
	_pm_home_vb.add_child(hf_wrap)
	_lbl_pm_home_name = _make_label("九龍FC", 21, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 3)
	_pm_home_vb.add_child(_lbl_pm_home_name)
	_pm_home_vb.add_child(_make_label("HOME (綠線)", 14, Color(0.32, 1.0, 0.64, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 2))
	mid_hb.add_child(_pm_home_vb)

	var vs_vb: VBoxContainer = VBoxContainer.new()
	vs_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vs_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vs_vb.add_theme_constant_override("separation", 2)
	_pm_vs_lbl = _make_label("VS", 28, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 4)
	vs_vb.add_child(_pm_vs_lbl)
	var vs_hex_card: PanelContainer = PanelContainer.new()
	vs_hex_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vs_hex_card.add_theme_stylebox_override("panel", _make_box(Color(0.03, 0.08, 0.18, 0.84), COL_GOLD, 2, 4, 4, 2))
	_pm_vs_hex = RadarChartControl.new()
	_pm_vs_hex.custom_minimum_size = Vector2(182, 152)
	vs_hex_card.add_child(_pm_vs_hex)
	vs_vb.add_child(vs_hex_card)
	mid_hb.add_child(vs_vb)

	_pm_away_vb = VBoxContainer.new()
	_pm_away_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pm_away_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	var af_wrap: PanelContainer = PanelContainer.new()
	af_wrap.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.14, 0.78), Color.WHITE, 3, 2, 4, 4))
	_pm_away_flag = ClubFlagControl.new()
	_pm_away_flag.custom_minimum_size = Vector2(180, 92)
	af_wrap.add_child(_pm_away_flag)
	_pm_away_vb.add_child(af_wrap)
	_lbl_pm_away_name = _make_label("札幌紅鷹", 21, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 3)
	_pm_away_vb.add_child(_lbl_pm_away_name)
	_pm_away_vb.add_child(_make_label("AWAY (橙線)", 14, Color(1.0, 0.62, 0.28, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 2))
	mid_hb.add_child(_pm_away_vb)

	var bot_vb: VBoxContainer = VBoxContainer.new()
	bot_vb.anchor_left = 0.08
	bot_vb.anchor_right = 0.92
	bot_vb.anchor_top = 0.70
	bot_vb.anchor_bottom = 0.985
	bot_vb.add_theme_constant_override("separation", 6)
	_prematch_layer.add_child(bot_vb)

	_lbl_pm_details = _make_label("九龍競技場  |  12400 人入場\n晴朗  15:00 開波", 15, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 3)
	bot_vb.add_child(_lbl_pm_details)

	var mode_hb: HBoxContainer = HBoxContainer.new()
	mode_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	mode_hb.add_theme_constant_override("separation", 10)
	bot_vb.add_child(mode_hb)

	var btn_full: Button = Button.new()
	btn_full.text = "▶ 全場直擊"
	btn_full.custom_minimum_size = Vector2(180, 48)
	btn_full.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_v7_button(btn_full, "v7_blue_tab", "v7_ribbon", Color.WHITE, 17, 12, 6)
	btn_full.pressed.connect(func() -> void:
		_play_sfx("whistle")
		_launch_live_match_from_prematch("full")
	)
	mode_hb.add_child(btn_full)

	var btn_hl: Button = Button.new()
	btn_hl.text = "★ 精彩精華"
	btn_hl.custom_minimum_size = Vector2(180, 48)
	btn_hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_v7_button(btn_hl, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 18, 12, 6)
	btn_hl.pressed.connect(func() -> void:
		_play_sfx("whistle")
		_launch_live_match_from_prematch("highlights")
	)
	mode_hb.add_child(btn_hl)

	var btn_inst: Button = Button.new()
	btn_inst.text = "» 即時結果"
	btn_inst.custom_minimum_size = Vector2(180, 48)
	btn_inst.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_v7_button(btn_inst, "v7_silver_tab", "v7_pearl", Color(0.08, 0.14, 0.28, 1.0), 17, 12, 6)
	btn_inst.pressed.connect(func() -> void:
		_play_sfx("whistle")
		_launch_live_match_from_prematch("instant")
	)
	mode_hb.add_child(btn_inst)


func _start_prematch_intro(fix: Dictionary) -> void:
	_screen_mode = "prematch"
	_current_fixture = fix
	_prematch_timer = 0.0
	_hide_all_layers()
	_prematch_layer.visible = true
	_flash_screen_wipe(Color(0.02, 0.10, 0.24, 0.72))

	var is_home: bool = bool(fix.get("is_home", fix.get("home", true)))
	var opp_id: String = String(fix.get("opp_id", "j2_sapporo"))
	var opp_name: String = String(fix.get("opp_name", "對手"))
	var opp_pwr: int = int(fix.get("opp_power", 56))
	var comp: String = String(fix.get("comp", state.division))
	var is_acl_m: bool = bool(fix.get("is_acl", false))
	var is_derby_m: bool = bool(fix.get("is_derby", false))
	_lbl_pm_div.text = "J.LEAGUE  DIVISION 1" if state.division == "J1" else "J.LEAGUE  DIVISION 2"
	if is_acl_m:
		_lbl_pm_div.text = "★ 亞洲冠軍聯賽 (ACL) 巔峰對決 ★"
	elif comp.contains("盃"):
		_lbl_pm_div.text = "J.LEAGUE  聯賽盃決賽 (和波即射 12 碼)"
	elif is_derby_m:
		_lbl_pm_div.text = "★ 同區宿敵打吡大戰 (門票 1.4倍・雙倍獎金) ★"
	_lbl_pm_stage.text = "亞洲之巔決戰" if is_acl_m else ("宿敵恩怨對決" if is_derby_m else ("上半季賽事" if state.month <= 6 else "下半季賽事"))
	_lbl_pm_round.text = "%d月 第%d週" % [state.month, state.week]

	var home_id: String = "player" if is_home else opp_id
	var away_id: String = opp_id if is_home else "player"
	var home_col: Color = state.kit_color if is_home else Color("#cc2222")
	var away_col: Color = Color("#cc2222") if is_home else state.kit_color
	_lbl_pm_home_name.text = state.club_name if is_home else opp_name
	_lbl_pm_away_name.text = opp_name if is_home else state.club_name
	if _pm_home_flag != null and _pm_home_flag.has_method("set_club"):
		_pm_home_flag.call("set_club", home_id, home_col, state.player_flag_style)
	if _pm_away_flag != null and _pm_away_flag.has_method("set_club"):
		_pm_away_flag.call("set_club", away_id, away_col, state.player_flag_style)

	# 雙方總實力六角形即場對比！
	if _pm_vs_hex != null:
		var home_hex: Array[int] = state.get_club_hex_stats(home_id, opp_pwr)
		var away_hex: Array[int] = state.get_club_hex_stats(away_id, opp_pwr)
		var hp: int = state.get_team_power() if is_home else opp_pwr
		var ap: int = opp_pwr if is_home else state.get_team_power()
		_pm_vs_hex.set_comparison(
			home_hex,
			away_hex,
			Color(0.12, 0.86, 0.52, 0.44),
			Color(0.24, 1.0, 0.64, 0.98),
			Color(0.98, 0.36, 0.22, 0.34),
			Color(1.0, 0.58, 0.26, 0.96),
			"%s級 vs %s級" % [GameState.calc_team_power_grade(hp), GameState.calc_team_power_grade(ap)]
		)

	var att_est: int = mini(state.get_stadium_capacity(), maxi(2800, int(float(state.fans) * 1.15)))
	var stad_name: String = "%s 競技場" % state.hometown if is_home else "%s 主場" % opp_name
	_lbl_pm_details.text = "%s  |  %d 人入場  ・  晴朗 15:00 開波（請揀選觀賽模式）" % [stad_name, att_est]

	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_prematch_club_flags(home_id, home_col, state.player_flag_style, away_id, away_col)
		world_3d.set_camera_mode("prematch")

	SegaUIAnim.fade_slide_control(_pm_top_vb, 0.0, 0.92, 0.30)
	SegaUIAnim.punch_banner(_pm_vs_lbl, 1.65, 0.36)
	SegaUIAnim.fade_slide_control(_pm_home_vb, 0.0, 0.88, 0.32)
	SegaUIAnim.fade_slide_control(_pm_away_vb, 0.0, 0.88, 0.32)


# ==============================================================================
# 8) 全 3D 電視實況比賽畫面 (v4.1 拉絲金屬頂帶 + 光プレイ戲劇暗角 + iPhone 大字體)
# ==============================================================================
func _build_match_layer() -> void:
	_match_layer = Control.new()
	_match_layer.name = "MatchLayer"
	_match_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_match_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_match_layer.visible = false
	_root.add_child(_match_layer)

	# 光プレイ戲劇壓暗遮罩 (放於比賽圖層最底，絕唔遮住頂帶、GOAL 或按鈕點擊！)
	_hikari_vignette = ColorRect.new()
	_hikari_vignette.name = "HikariScreenDimmer"
	_hikari_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hikari_vignette.color = Color(0.0, 0.02, 0.08, 0.0)
	_hikari_vignette.visible = false
	_hikari_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_match_layer.add_child(_hikari_vignette)

	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 8
	top_bar.offset_top = 4
	top_bar.offset_right = -8
	top_bar.offset_bottom = 60
	top_bar.add_theme_stylebox_override("panel", _make_tex_box("match_top", COL_MATCH_GREEN, 8, 3))
	_match_layer.add_child(top_bar)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 6)
	top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(top_hb)

	top_hb.add_child(_make_3d_portrait("coach", Vector2(48, 48), true))

	_btn_m_tactic = Button.new()
	_btn_m_tactic.text = "平衡"
	_btn_m_tactic.custom_minimum_size = Vector2(80, 38)
	_style_tex_button(_btn_m_tactic, "strip_blue", "strip_blue_hi", COL_MENU_BLUE, Color.WHITE, 16)
	_btn_m_tactic.pressed.connect(_on_match_tactic_cycle)
	top_hb.add_child(_btn_m_tactic)

	top_hb.add_child(_make_label("主隊", 12, COL_GOLD))
	_m_home_flag = ClubFlagControl.new()
	_m_home_flag.custom_minimum_size = Vector2(40, 26)
	top_hb.add_child(_m_home_flag)

	# 主隊紅黃牌顯示（純幾何色塊，零 emoji！）
	var h_card_hb: HBoxContainer = HBoxContainer.new()
	h_card_hb.add_theme_constant_override("separation", 3)
	h_card_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var hy_sq: ColorRect = ColorRect.new()
	hy_sq.color = Color(0.98, 0.84, 0.12, 1.0)
	hy_sq.custom_minimum_size = Vector2(9, 13)
	h_card_hb.add_child(hy_sq)
	_lbl_m_home_yc = _make_label("0", 12, Color(1.0, 0.94, 0.56, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 1)
	h_card_hb.add_child(_lbl_m_home_yc)
	var hr_sq: ColorRect = ColorRect.new()
	hr_sq.color = Color(0.94, 0.20, 0.18, 1.0)
	hr_sq.custom_minimum_size = Vector2(9, 13)
	h_card_hb.add_child(hr_sq)
	_lbl_m_home_rc = _make_label("0", 12, Color(1.0, 0.62, 0.58, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 1)
	h_card_hb.add_child(_lbl_m_home_rc)
	top_hb.add_child(h_card_hb)

	_lbl_m_home_score = _make_label("0", 34, COL_SCORE_ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 4)
	_lbl_m_home_score.custom_minimum_size = Vector2(34, 0)
	top_hb.add_child(_lbl_m_home_score)

	_m_clock_dial = MatchClockControl.new()
	top_hb.add_child(_m_clock_dial)

	_lbl_m_away_score = _make_label("0", 34, COL_SCORE_ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 4)
	_lbl_m_away_score.custom_minimum_size = Vector2(34, 0)
	top_hb.add_child(_lbl_m_away_score)

	# 客隊紅黃牌顯示
	var a_card_hb: HBoxContainer = HBoxContainer.new()
	a_card_hb.add_theme_constant_override("separation", 3)
	a_card_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var ay_sq: ColorRect = ColorRect.new()
	ay_sq.color = Color(0.98, 0.84, 0.12, 1.0)
	ay_sq.custom_minimum_size = Vector2(9, 13)
	a_card_hb.add_child(ay_sq)
	_lbl_m_away_yc = _make_label("0", 12, Color(1.0, 0.94, 0.56, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 1)
	a_card_hb.add_child(_lbl_m_away_yc)
	var ar_sq: ColorRect = ColorRect.new()
	ar_sq.color = Color(0.94, 0.20, 0.18, 1.0)
	ar_sq.custom_minimum_size = Vector2(9, 13)
	a_card_hb.add_child(ar_sq)
	_lbl_m_away_rc = _make_label("0", 12, Color(1.0, 0.62, 0.58, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 1)
	a_card_hb.add_child(_lbl_m_away_rc)
	top_hb.add_child(a_card_hb)

	_m_away_flag = ClubFlagControl.new()
	_m_away_flag.custom_minimum_size = Vector2(40, 26)
	top_hb.add_child(_m_away_flag)
	top_hb.add_child(_make_label("客隊", 12, COL_GOLD))

	# 右上金邊「控球球員 vs 對位防守」即時體力＆紅黃牌焦點卡！
	_carrier_bar = PanelContainer.new()
	_carrier_bar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_carrier_bar.offset_left = -334
	_carrier_bar.offset_top = 64
	_carrier_bar.offset_right = -10
	_carrier_bar.offset_bottom = 136
	_carrier_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_carrier_bar.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.13, 0.24, 0.84), COL_GOLD, 2, 5, 8, 4))
	_match_layer.add_child(_carrier_bar)

	var cb_vb: VBoxContainer = VBoxContainer.new()
	cb_vb.add_theme_constant_override("separation", 4)
	cb_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_carrier_bar.add_child(cb_vb)

	var cb_hb: HBoxContainer = HBoxContainer.new()
	cb_hb.add_theme_constant_override("separation", 6)
	cb_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cb_vb.add_child(cb_hb)
	_carrier_portrait = _make_3d_portrait("player", Vector2(34, 34), false, {"id": 100, "name": "陳浩南", "nat": "香港", "pos": "FW", "age": 18})
	cb_hb.add_child(_carrier_portrait)
	_carrier_pos_badge = _make_pos_badge("FW")
	_lbl_carrier_pos = _carrier_pos_badge.get_child(0) as Label
	cb_hb.add_child(_carrier_pos_badge)
	var c_info_vb: VBoxContainer = VBoxContainer.new()
	c_info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c_info_vb.add_theme_constant_override("separation", 2)
	cb_hb.add_child(c_info_vb)
	var c_top_r: HBoxContainer = HBoxContainer.new()
	c_top_r.add_theme_constant_override("separation", 5)
	c_info_vb.add_child(c_top_r)
	_lbl_carrier_name = _make_label("10 陳浩南", 13, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_lbl_carrier_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_carrier_name.clip_text = true
	c_top_r.add_child(_lbl_carrier_name)
	_carrier_card_icon = ColorRect.new()
	_carrier_card_icon.custom_minimum_size = Vector2(10, 14)
	_carrier_card_icon.color = Color(0.98, 0.84, 0.12, 1.0)
	_carrier_card_icon.visible = false
	c_top_r.add_child(_carrier_card_icon)
	_carrier_sta_bar = ProgressBar.new()
	_carrier_sta_bar.max_value = 100.0
	_carrier_sta_bar.value = 100.0
	_carrier_sta_bar.show_percentage = false
	_carrier_sta_bar.custom_minimum_size = Vector2(0, 7)
	c_info_vb.add_child(_carrier_sta_bar)

	# 對位防守球員（體力條＋紅黃牌）
	_marker_row = HBoxContainer.new()
	_marker_row.add_theme_constant_override("separation", 6)
	_marker_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cb_vb.add_child(_marker_row)
	_marker_row.add_child(_make_label("對位", 11, Color(0.70, 0.90, 1.0, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 1))
	_lbl_marker_name = _make_label("--", 12, Color(0.92, 0.95, 1.0, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_lbl_marker_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_marker_name.clip_text = true
	_marker_row.add_child(_lbl_marker_name)
	_marker_card_icon = ColorRect.new()
	_marker_card_icon.custom_minimum_size = Vector2(9, 13)
	_marker_card_icon.color = Color(0.98, 0.84, 0.12, 1.0)
	_marker_card_icon.visible = false
	_marker_row.add_child(_marker_card_icon)
	_marker_sta_bar = ProgressBar.new()
	_marker_sta_bar.max_value = 100.0
	_marker_sta_bar.value = 100.0
	_marker_sta_bar.show_percentage = false
	_marker_sta_bar.custom_minimum_size = Vector2(88, 7)
	_marker_row.add_child(_marker_sta_bar)

	# 中央巨型銀字 GOAL 橫幅
	_goal_banner = PanelContainer.new()
	_goal_banner.set_anchors_preset(Control.PRESET_CENTER)
	_goal_banner.offset_left = -280
	_goal_banner.offset_top = -68
	_goal_banner.offset_right = 280
	_goal_banner.offset_bottom = 68
	_goal_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_goal_banner.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.10, 0.22, 0.68), COL_CHROME_EDGE, 3, 6, 14, 8))
	_goal_banner.visible = false
	_match_layer.add_child(_goal_banner)
	var g_vb: VBoxContainer = VBoxContainer.new()
	g_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	g_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_goal_banner.add_child(g_vb)
	_lbl_goal_text = _make_label("G  O  A  L !!", 56, Color(0.92, 0.96, 1.0, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 6)
	_lbl_goal_sub = _make_label("破網得分！", 18, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3)
	g_vb.add_child(_lbl_goal_text)
	g_vb.add_child(_lbl_goal_sub)

	# 比賽焦點廣播狀態條（置於左上比數牌正下方，預留 iPhone Safe Area 左邊距）
	_hl_badge_panel = PanelContainer.new()
	_hl_badge_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_hl_badge_panel.offset_left = 18
	_hl_badge_panel.offset_top = 66
	_hl_badge_panel.offset_right = 418
	_hl_badge_panel.offset_bottom = 104
	_hl_badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hl_badge_panel.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.16, 0.30, 0.84), COL_GOLD, 2, 5, 12, 4))
	_match_layer.add_child(_hl_badge_panel)
	_lbl_hl_badge = _make_label("▶ 精彩精華・中場推進中…", 13, Color(0.96, 0.98, 1.0, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 2)
	_lbl_hl_badge.clip_text = true
	_hl_badge_panel.add_child(_lbl_hl_badge)

	# 天氣／場地時段電視廣播徽章 (晴朗日間 / 黃昏夕陽 / 夜戰射燈 / 暴雨濕地)
	var w_pill: PanelContainer = PanelContainer.new()
	w_pill.set_anchors_preset(Control.PRESET_TOP_LEFT)
	w_pill.offset_left = 18
	w_pill.offset_top = 108
	w_pill.offset_right = 172
	w_pill.offset_bottom = 136
	w_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w_pill.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.12, 0.24, 0.82), COL_DIGITAL_CYAN, 1, 5, 10, 3))
	_match_layer.add_child(w_pill)
	_lbl_m_weather = _make_label("◆ 場地：晴朗日間", 12, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 1)
	w_pill.add_child(_lbl_m_weather)

	# 必殺絕技特寫條
	_hikari_banner = PanelContainer.new()
	_hikari_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_hikari_banner.offset_left = -260
	_hikari_banner.offset_top = 104
	_hikari_banner.offset_right = 260
	_hikari_banner.offset_bottom = 170
	_hikari_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hikari_banner.add_theme_stylebox_override("panel", _make_tex_box("hikari_bar", Color(0.12, 0.24, 0.62, 0.88), 14, 6))
	_hikari_banner.visible = false
	_match_layer.add_child(_hikari_banner)
	var hk_vb: VBoxContainer = VBoxContainer.new()
	hk_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hikari_banner.add_child(hk_vb)
	_lbl_hikari_title = _make_label("★ 必殺絕技發動！", 19, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3)
	_lbl_hikari_sub = _make_label("王牌突破！", 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 2)
	hk_vb.add_child(_lbl_hikari_title)
	hk_vb.add_child(_lbl_hikari_sub)

	# 電視轉播級即時 2D 小雷達 (22人走位＋控球光圈＋實時皮球，置於解說條正上方中央)
	_match_radar = MatchRadarControl.new()
	_match_radar.anchor_left = 0.5
	_match_radar.anchor_right = 0.5
	_match_radar.anchor_top = 1.0
	_match_radar.anchor_bottom = 1.0
	_match_radar.offset_left = -86
	_match_radar.offset_right = 86
	_match_radar.offset_top = -172
	_match_radar.offset_bottom = -80
	_match_layer.add_child(_match_radar)

	# 電視台體育直播斜切金屬資訊條 (Lower-Third Broadcast Graphic：入波／紅黃牌／絕招／換人彈出！)
	_lt_banner = PanelContainer.new()
	_lt_banner.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_lt_banner.offset_left = 18
	_lt_banner.offset_top = -126
	_lt_banner.offset_right = 376
	_lt_banner.offset_bottom = -82
	_lt_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lt_banner.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.10, 0.22, 0.90), COL_GOLD, 2, 4, 8, 4))
	_lt_banner.visible = false
	_match_layer.add_child(_lt_banner)
	var lt_hb: HBoxContainer = HBoxContainer.new()
	lt_hb.add_theme_constant_override("separation", 8)
	lt_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lt_banner.add_child(lt_hb)
	_lt_accent = ColorRect.new()
	_lt_accent.custom_minimum_size = Vector2(6, 30)
	_lt_accent.color = COL_GOLD
	_lt_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lt_hb.add_child(_lt_accent)
	var lt_vb: VBoxContainer = VBoxContainer.new()
	lt_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lt_vb.add_theme_constant_override("separation", 1)
	lt_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lt_hb.add_child(lt_vb)
	_lbl_lt_tag = _make_label("★ LIVE BROADCAST", 11, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 1)
	_lbl_lt_msg = _make_label("", 13, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1)
	_lbl_lt_msg.clip_text = true
	lt_vb.add_child(_lbl_lt_tag)
	lt_vb.add_child(_lbl_lt_msg)

	# 底部纖薄半透明電視轉播實況解說條 (留出更闊落嘅 3D 球場視角！)
	var bot_bar: PanelContainer = PanelContainer.new()
	bot_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot_bar.offset_left = 14
	bot_bar.offset_top = -76
	bot_bar.offset_right = -14
	bot_bar.offset_bottom = -2
	var bot_sb: StyleBox = _make_box(Color(0.05, 0.14, 0.24, 0.78), Color(0.56, 0.84, 0.96, 0.74), 1, 6, 8, 4)
	bot_bar.add_theme_stylebox_override("panel", bot_sb)
	_match_layer.add_child(bot_bar)

	var bot_hb: HBoxContainer = HBoxContainer.new()
	bot_hb.add_theme_constant_override("separation", 8)
	bot_bar.add_child(bot_hb)

	bot_hb.add_child(_make_3d_portrait("commentator", Vector2(86, 62), true))

	var comm_vb: VBoxContainer = VBoxContainer.new()
	comm_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comm_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	comm_vb.add_theme_constant_override("separation", 1)
	bot_hb.add_child(comm_vb)
	_lbl_m_comm_speaker = _make_label("現場評述", 12, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_lbl_m_comm_text = _make_label("球證鳴笛！比賽正式開波，雙方迅速展開中場爭奪！", 14, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_lbl_m_comm_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	comm_vb.add_child(_lbl_m_comm_speaker)
	comm_vb.add_child(_lbl_m_comm_text)

	var ctrl_vb: VBoxContainer = VBoxContainer.new()
	ctrl_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	ctrl_vb.add_theme_constant_override("separation", 3)
	bot_hb.add_child(ctrl_vb)

	var spd_hb: HBoxContainer = HBoxContainer.new()
	spd_hb.add_theme_constant_override("separation", 4)
	ctrl_vb.add_child(spd_hb)

	_btn_m_mode = Button.new()
	_btn_m_mode.text = "精華"
	_style_link_button(_btn_m_mode, Color(0.16, 0.36, 0.56, 0.92), Color(0.24, 0.52, 0.78, 0.96), COL_GOLD, Color.WHITE, 13)
	_btn_m_mode.pressed.connect(func() -> void:
		_play_sfx("click")
		if world_3d == null or world_3d.is_match_finished():
			return
		var cur_m: String = world_3d.get_match_view_mode()
		var nxt_m: String = "full" if cur_m == "highlights" else "highlights"
		world_3d.set_match_view_mode(nxt_m)
		_selected_match_mode = nxt_m
		_btn_m_mode.text = "全場" if nxt_m == "full" else "精華"
		_show_toast("已切換至【%s】模式！" % ("全場直擊" if nxt_m == "full" else "精彩精華"))
	)
	spd_hb.add_child(_btn_m_mode)

	_m_speed_btns.clear()
	for sp_v: int in [1, 2, 4]:
		var b: Button = Button.new()
		b.text = "%dx" % sp_v
		_style_link_button(b, COL_OFFICE_CRIMSON if sp_v == 1 else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 13)
		var csp: int = sp_v
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			if world_3d != null:
				world_3d.set_speed(csp)
			_update_match_speed_buttons(csp)
		)
		spd_hb.add_child(b)
		_m_speed_btns[sp_v] = b

	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 4)
	ctrl_vb.add_child(act_hb)

	_btn_m_subs = Button.new()
	_btn_m_subs.text = "換人(3)"
	_style_link_button(_btn_m_subs, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD, Color.WHITE, 13)
	_btn_m_subs.pressed.connect(_toggle_subs_panel)
	act_hb.add_child(_btn_m_subs)

	_btn_m_skip = Button.new()
	_btn_m_skip.text = "即時完場"
	_style_link_button(_btn_m_skip, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, Color.WHITE, 13)
	_btn_m_skip.pressed.connect(func() -> void:
		if not _in_match or (world_3d != null and world_3d.is_match_finished()):
			_play_sfx("click")
			_return_from_match_to_office()
			return
		_play_sfx("whistle")
		if world_3d != null:
			world_3d.skip_to_fulltime()
	)
	act_hb.add_child(_btn_m_skip)

	_subs_panel = PanelContainer.new()
	_subs_panel.anchor_left = 0.56
	_subs_panel.anchor_right = 0.985
	_subs_panel.anchor_top = 0.22
	_subs_panel.anchor_bottom = 0.79
	_subs_panel.add_theme_stylebox_override("panel", _make_box(COL_DEEP_NAVY, COL_GOLD, 2, 3, 8, 8))
	_subs_panel.visible = false
	_match_layer.add_child(_subs_panel)
	var sub_sc: ScrollContainer = ScrollContainer.new()
	sub_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_subs_panel.add_child(sub_sc)
	_subs_body = VBoxContainer.new()
	_subs_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_subs_body.add_theme_constant_override("separation", 5)
	sub_sc.add_child(_subs_body)


func _launch_live_match_from_prematch(mode: String = "highlights") -> void:
	if _screen_mode != "prematch":
		return
	_selected_match_mode = mode
	_screen_mode = "match"
	_in_match = true
	_prematch_timer = 0.0
	_sub_pick_starter_slot = -1
	_last_home_score = 0
	_last_away_score = 0
	_last_match_summary.clear()
	_subs_panel.visible = false
	_goal_banner.visible = false
	_hikari_banner.visible = false
	if _hikari_vignette != null:
		_hikari_vignette.visible = false
	if _btn_m_skip != null:
		_btn_m_skip.text = "即時完場"
	if _btn_m_mode != null:
		_btn_m_mode.text = "全場" if mode == "full" else "精華"

	_hide_all_layers()
	_match_layer.visible = true
	_flash_screen_wipe(Color(0.06, 0.22, 0.06, 0.55))

	var is_home: bool = bool(_current_fixture.get("is_home", _current_fixture.get("home", true)))
	var opp_id: String = String(_current_fixture.get("opp_id", "j2_sapporo"))
	var home_id: String = "player" if is_home else opp_id
	var away_id: String = opp_id if is_home else "player"
	var home_col: Color = state.kit_color if is_home else Color("#cc2222")
	var away_col: Color = Color("#cc2222") if is_home else state.kit_color
	if _m_home_flag != null and _m_home_flag.has_method("set_club"):
		_m_home_flag.call("set_club", home_id, home_col, state.player_flag_style)
	if _m_away_flag != null and _m_away_flag.has_method("set_club"):
		_m_away_flag.call("set_club", away_id, away_col, state.player_flag_style)
	_lbl_m_home_score.text = "0"
	_lbl_m_away_score.text = "0"
	if _lbl_m_home_yc != null:
		_lbl_m_home_yc.text = "0"
		_lbl_m_home_rc.text = "0"
		_lbl_m_away_yc.text = "0"
		_lbl_m_away_rc.text = "0"
	_m_clock_dial.set_clock(0, "上半場")
	_btn_m_tactic.text = String(MENTALITY_SHORT.get(state.mentality, "平衡"))
	_btn_m_subs.text = "換人(3)"
	_lbl_m_comm_speaker.text = "現場評述"
	_lbl_m_comm_text.text = "球證鳴笛！%s 迎戰 %s 正式開波！" % [
		state.club_name if is_home else String(_current_fixture.get("opp_name", "對手")),
		String(_current_fixture.get("opp_name", "對手")) if is_home else state.club_name,
	]
	if state.squad.size() > 0:
		var captain: Dictionary = state.squad[mini(9, state.squad.size() - 1)]
		_on_match_carrier_changed(String(captain.get("pos", "FW")), 10, String(captain.get("name", "王牌")), true)

	_update_match_speed_buttons(_default_match_speed)
	if _lt_banner != null:
		_lt_banner.visible = false
	if world_3d != null:
		world_3d.set_speed(_default_match_speed)
		world_3d.start_match(state, _current_fixture, mode)
		var wi: Dictionary = world_3d.get_match_weather()
		var envi: Dictionary = world_3d.get_match_env_summary() if world_3d.has_method("get_match_env_summary") else {}
		var env_tag: String = "｜爆棚主場" if bool(envi.get("packed_home", false)) else ("｜主場" if bool(envi.get("is_home", true)) else "｜作客")
		if _lbl_m_weather != null:
			_lbl_m_weather.text = "◆ %s%s (%d%%)" % [String(wi.get("label", "晴朗日間")), env_tag, int(envi.get("fill_pct", 70))]
			_lbl_m_weather.add_theme_color_override("font_color", wi.get("accent", COL_GOLD) as Color)
		if _match_radar != null:
			_match_radar.update_radar(world_3d.get_radar_snapshot())
		var eff_s: String = String(envi.get("effect_text", ""))
		_show_broadcast_lower_third("★ LIVE 現場直播｜%s%s" % [String(wi.get("label", "晴朗日間")), env_tag], "%s vs %s%s" % [
			state.club_name if is_home else String(_current_fixture.get("opp_name", "對手")),
			String(_current_fixture.get("opp_name", "對手")) if is_home else state.club_name,
			("｜" + eff_s) if not eff_s.is_empty() else "",
		], wi.get("accent", COL_GOLD) as Color, 4.2)


func _on_match_tactic_cycle() -> void:
	_play_sfx("click")
	var idx: int = MENTALITY_LIST.find(state.mentality)
	if idx == -1:
		idx = 0
	idx = (idx + 1) % MENTALITY_LIST.size()
	state.mentality = MENTALITY_LIST[idx]
	_btn_m_tactic.text = String(MENTALITY_SHORT.get(state.mentality, "平衡"))
	SegaUIAnim.punch_banner(_btn_m_tactic, 1.18, 0.18)
	if world_3d != null:
		world_3d.set_mentality(state.mentality)
	_show_toast("領隊臨場變陣：%s" % String(MENTALITY_NAMES.get(state.mentality, "攻守平衡")))


func _update_match_speed_buttons(spd: int) -> void:
	for k: Variant in _m_speed_btns.keys():
		var kv: int = int(k)
		var b: Button = _m_speed_btns[k] as Button
		_style_link_button(b, COL_OFFICE_CRIMSON if kv == spd else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD if kv == spd else COL_CHROME_EDGE, Color.WHITE, 12)


func _toggle_subs_panel() -> void:
	if not _in_match or (world_3d != null and world_3d.is_match_finished()):
		_subs_panel.visible = false
		_return_from_match_to_office()
		return
	_play_sfx("click")
	_subs_panel.visible = not _subs_panel.visible
	if _subs_panel.visible:
		_rebuild_subs_panel()
		SegaUIAnim.fade_slide_control(_subs_panel, 0.0, 0.94, 0.20)


func _rebuild_subs_panel() -> void:
	_clear_container(_subs_body)
	if world_3d == null:
		return
	var left_cnt: int = world_3d.get_subs_left()
	_btn_m_subs.text = "換人(%d)" % left_cnt
	var sh_hb: HBoxContainer = HBoxContainer.new()
	sh_hb.add_theme_constant_override("separation", 6)
	_subs_body.add_child(sh_hb)
	var sh_l: Label = _make_label("臨場換人（餘 %d 個名額）" % left_cnt, 14, COL_GOLD)
	sh_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sh_hb.add_child(sh_l)
	var b_cls: Button = Button.new()
	b_cls.text = "關閉"
	_style_link_button(b_cls, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_CHROME_EDGE, Color.WHITE, 12)
	b_cls.pressed.connect(func() -> void:
		_play_sfx("click")
		_subs_panel.visible = false
	)
	sh_hb.add_child(b_cls)
	if left_cnt <= 0:
		_subs_body.add_child(_make_label("本場換人名額已用完。", 13, Color.WHITE))
		return
	var starters: Array = world_3d.get_live_starters()
	var bench: Array = world_3d.get_live_bench()
	if _sub_pick_starter_slot == -1:
		_subs_body.add_child(_make_label("1. 選擇退場嘅場上球員：", 13, COL_DIGITAL_CYAN))
		for i: int in range(starters.size()):
			var sp: Dictionary = starters[i] as Dictionary
			var b: Button = Button.new()
			b.text = "[%s] %s（體力 %d%%）" % [String(sp.get("pos", "MF")), String(sp.get("name", "球員")), int(sp.get("stamina", 80))]
			_style_link_button(b, COL_NAVY_ROW, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 12)
			var cs: int = i
			b.pressed.connect(func() -> void:
				_play_sfx("click")
				_sub_pick_starter_slot = cs
				_rebuild_subs_panel()
			)
			_subs_body.add_child(b)
	else:
		_subs_body.add_child(_make_label("2. 選擇入替嘅後備球員：", 13, COL_GOLD))
		var b_bk: Button = Button.new()
		b_bk.text = "重選換下球員"
		_style_link_button(b_bk, COL_OFFICE_DARK, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 12)
		b_bk.pressed.connect(func() -> void:
			_sub_pick_starter_slot = -1
			_rebuild_subs_panel()
		)
		_subs_body.add_child(b_bk)
		for j: int in range(bench.size()):
			var bp: Dictionary = bench[j] as Dictionary
			var b: Button = Button.new()
			b.text = "[%s] %s（%s級）" % [String(bp.get("pos", "MF")), String(bp.get("name", "後備")), GameState.calc_overall_grade(bp)]
			_style_link_button(b, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD, Color.WHITE, 12)
			var cb: int = j
			b.pressed.connect(func() -> void:
				var r: Dictionary = world_3d.make_substitution(_sub_pick_starter_slot, cb)
				_play_sfx("coin" if bool(r.get("ok", false)) else "fail")
				_sub_pick_starter_slot = -1
				_subs_panel.visible = false
				_btn_m_subs.text = "換人(%d)" % world_3d.get_subs_left()
				_show_toast(String(r.get("msg", "換人調動完成！")))
			)
			_subs_body.add_child(b)


func _on_match_score_changed(home_score: int, away_score: int, h_sc: Array, a_sc: Array) -> void:
	var scored: bool = (home_score > _last_home_score) or (away_score > _last_away_score)
	var home_scored: bool = home_score > _last_home_score
	_last_home_score = home_score
	_last_away_score = away_score
	_lbl_m_home_score.text = str(home_score)
	_lbl_m_away_score.text = str(away_score)
	if scored and _in_match:
		var who: String = ""
		if home_scored and not h_sc.is_empty():
			who = String(h_sc[h_sc.size() - 1])
		elif not home_scored and not a_sc.is_empty():
			who = String(a_sc[a_sc.size() - 1])
		_lbl_goal_sub.text = "%s 精彩破網！(%d - %d)" % [who if who != "" else "入球", home_score, away_score]
		SegaUIAnim.punch_banner(_goal_banner, 1.55, 0.30)
		_goal_timer = 2.2


func _on_match_clock_changed(minute: int, half_label: String) -> void:
	_m_clock_dial.set_clock(minute, half_label)


func _on_match_carrier_changed(pos_code: String, jersey_num: int, player_name: String, is_mine: bool) -> void:
	if _lbl_carrier_pos != null:
		_lbl_carrier_pos.text = pos_code
	var c: Color = Color(0.14, 0.58, 0.42, 1.0)
	if pos_code == "GK":
		c = Color(0.84, 0.62, 0.14, 1.0)
	elif pos_code == "DF":
		c = Color(0.18, 0.44, 0.78, 1.0)
	elif pos_code == "FW":
		c = Color(0.82, 0.22, 0.30, 1.0)
	if _carrier_pos_badge != null:
		_carrier_pos_badge.add_theme_stylebox_override("panel", _make_box(c, Color.WHITE, 1, 3, 4, 1))
	if _lbl_carrier_name != null:
		_lbl_carrier_name.text = "%02d  %s" % [jersey_num, player_name]
		_lbl_carrier_name.add_theme_color_override("font_color", Color.WHITE if is_mine else Color(1.0, 0.86, 0.72, 1.0))
	if _carrier_portrait != null and _carrier_portrait.has_method("set_player"):
		var match_p: Dictionary = {"id": jersey_num, "name": player_name, "nat": "日本", "pos": pos_code, "age": 22}
		if is_mine and state != null:
			for sp: Dictionary in state.squad:
				if String(sp["name"]) == player_name:
					match_p = sp
					break
		var c_kit: Color = state.kit_color if (is_mine and state != null) else Color("#8e1d36")
		_carrier_portrait.call("set_player", match_p, c_kit, COL_GOLD)
	if _carrier_bar != null and _carrier_bar.is_visible_in_tree():
		SegaUIAnim.fade_slide_control(_carrier_bar, 0.45, 0.96, 0.16)


func _style_stamina_bar(bar: ProgressBar, sta_val: float) -> void:
	if bar == null:
		return
	var v: float = clampf(sta_val, 0.0, 100.0)
	bar.value = v
	var fill_c: Color = Color(0.20, 0.88, 0.38, 1.0) if v >= 60.0 else (Color(0.96, 0.76, 0.16, 1.0) if v >= 35.0 else Color(0.94, 0.24, 0.20, 1.0))
	var bg_sb: StyleBoxFlat = StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.06, 0.09, 0.16, 0.92)
	bg_sb.set_corner_radius_all(3)
	var fg_sb: StyleBoxFlat = StyleBoxFlat.new()
	fg_sb.bg_color = fill_c
	fg_sb.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg_sb)
	bar.add_theme_stylebox_override("fill", fg_sb)


func _on_match_hud_updated(carrier_info: Dictionary, marker_info: Dictionary, card_summary: Dictionary) -> void:
	if not carrier_info.is_empty():
		var c_sta: float = float(carrier_info.get("stamina", 100.0))
		_style_stamina_bar(_carrier_sta_bar, c_sta)
		if _carrier_card_icon != null:
			var cy: int = int(carrier_info.get("yellows", 0))
			var cr: bool = bool(carrier_info.get("red", false))
			_carrier_card_icon.visible = (cy > 0 or cr)
			if _carrier_card_icon.visible:
				_carrier_card_icon.color = Color(0.94, 0.20, 0.18, 1.0) if (cr or cy >= 2) else Color(0.98, 0.84, 0.12, 1.0)
	if _marker_row != null:
		if marker_info.is_empty():
			_marker_row.visible = false
		else:
			_marker_row.visible = true
			if _lbl_marker_name != null:
				var m_pos: String = String(marker_info.get("pos", "DF"))
				var m_name: String = String(marker_info.get("name", "防守"))
				var m_sta_i: int = int(roundf(float(marker_info.get("stamina", 100.0))))
				_lbl_marker_name.text = "[%s] %s %d%%" % [m_pos, m_name, m_sta_i]
			_style_stamina_bar(_marker_sta_bar, float(marker_info.get("stamina", 100.0)))
			if _marker_card_icon != null:
				var my_c: int = int(marker_info.get("yellows", 0))
				var mr_c: bool = bool(marker_info.get("red", false))
				_marker_card_icon.visible = (my_c > 0 or mr_c)
				if _marker_card_icon.visible:
					_marker_card_icon.color = Color(0.94, 0.20, 0.18, 1.0) if (mr_c or my_c >= 2) else Color(0.98, 0.84, 0.12, 1.0)
	if not card_summary.is_empty() and _lbl_m_home_yc != null:
		var is_home: bool = bool(_current_fixture.get("is_home", _current_fixture.get("home", true)))
		var my_y: int = int(card_summary.get("my_yellows", 0))
		var my_r: int = int(card_summary.get("my_reds", 0))
		var op_y: int = int(card_summary.get("opp_yellows", 0))
		var op_r: int = int(card_summary.get("opp_reds", 0))
		_lbl_m_home_yc.text = str(my_y if is_home else op_y)
		_lbl_m_home_rc.text = str(my_r if is_home else op_r)
		_lbl_m_away_yc.text = str(op_y if is_home else my_y)
		_lbl_m_away_rc.text = str(op_r if is_home else my_r)


func _show_broadcast_lower_third(tag_s: String, msg_s: String, accent_c: Color = COL_GOLD, dur: float = 3.2) -> void:
	if _lt_banner == null or _lbl_lt_tag == null or _lbl_lt_msg == null:
		return
	_lbl_lt_tag.text = tag_s
	_lbl_lt_tag.add_theme_color_override("font_color", accent_c)
	_lbl_lt_msg.text = msg_s
	if _lt_accent != null:
		_lt_accent.color = accent_c
	_lt_banner.visible = true
	_lt_timer = dur
	SegaUIAnim.fade_slide_control(_lt_banner, -24.0, 0.94, 0.22)


func _on_match_commentary(tag: String, text_str: String) -> void:
	_lbl_m_comm_speaker.text = "現場評述【%s】" % (tag if tag != "" else "比賽")
	_lbl_m_comm_text.text = text_str
	if tag == "進球":
		_show_broadcast_lower_third("★ GOAL FLASH — 電視即時重播資訊", text_str, COL_GOLD, 4.0)
	elif tag == "紅牌":
		_show_broadcast_lower_third("■ RED CARD — 紅牌直接被逐！", text_str, Color(1.0, 0.30, 0.28, 1.0), 3.8)
	elif tag == "黃牌":
		_show_broadcast_lower_third("■ YELLOW CARD — 球證出示黃牌", text_str, Color(1.0, 0.86, 0.18, 1.0), 3.0)
	elif tag == "傷患":
		_show_broadcast_lower_third("+ MEDICAL ALERT — 場上突發傷情", text_str, Color(1.0, 0.44, 0.40, 1.0), 3.6)
	elif tag == "絕招":
		_show_broadcast_lower_third("★ SPECIAL SKILL — 絕技覺醒發動", text_str, COL_DIGITAL_CYAN, 3.4)
	elif tag == "神勇撲救" or tag == "鐵壁攔截" or tag == "換人":
		_show_broadcast_lower_third("◆ MATCH EVENT — %s" % tag, text_str, COL_DIGITAL_CYAN, 2.8)


func _on_match_highlight_state_changed(active: bool, pattern_name: String, detail_text: String) -> void:
	if _hl_badge_panel == null or _lbl_hl_badge == null:
		return
	if active:
		var is_def_badge: bool = pattern_name in ["精彩防守", "鐵壁攔截", "門線救險"]
		if pattern_name == "紅牌被逐":
			_hl_badge_panel.add_theme_stylebox_override("panel", _make_box(Color(0.66, 0.08, 0.12, 0.94), Color(1.0, 0.86, 0.24, 1.0), 2, 8, 12, 4))
			_lbl_hl_badge.text = "【紅牌】%s" % detail_text
			_lbl_hl_badge.add_theme_color_override("font_color", Color.WHITE)
		elif is_def_badge:
			_hl_badge_panel.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.34, 0.56, 0.90), COL_DIGITAL_CYAN, 2, 8, 12, 4))
			_lbl_hl_badge.text = "◆ 防守焦點【%s】%s" % [pattern_name, detail_text]
			_lbl_hl_badge.add_theme_color_override("font_color", Color(0.84, 0.98, 1.0, 1.0))
		else:
			_hl_badge_panel.add_theme_stylebox_override("panel", _make_box(Color(0.56, 0.12, 0.18, 0.88), COL_GOLD, 2, 8, 12, 4))
			_lbl_hl_badge.text = "★ 攻勢焦點【%s】%s" % [pattern_name, detail_text]
			_lbl_hl_badge.add_theme_color_override("font_color", COL_GOLD)
		SegaUIAnim.punch_banner(_hl_badge_panel, 1.15, 0.20)
	else:
		_hl_badge_panel.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.14, 0.30, 0.78), COL_DIGITAL_CYAN, 1, 8, 12, 4))
		var prefix: String = ("【%s】" % pattern_name) if pattern_name != "" else "▶ "
		_lbl_hl_badge.text = "%s%s" % [prefix, detail_text]
		_lbl_hl_badge.add_theme_color_override("font_color", COL_DIGITAL_CYAN)


func _on_match_hikari(title: String, subtitle: String) -> void:
	_lbl_hikari_title.text = "★ %s ★" % title
	_lbl_hikari_sub.text = subtitle
	SegaUIAnim.punch_banner(_hikari_banner, 1.35, 0.26)
	_hikari_timer = 2.4


func _on_world_sfx(sfx_name: String) -> void:
	_play_sfx(sfx_name)


func _on_match_finished(summary: Dictionary) -> void:
	_in_match = false
	_last_match_summary = summary.duplicate(true)
	_subs_panel.visible = false
	_goal_banner.visible = false
	_hikari_banner.visible = false
	if _hikari_vignette != null:
		_hikari_vignette.visible = false
	if _btn_m_skip != null:
		_btn_m_skip.text = "返回社長室"
	var my_g: int = int(summary.get("my_goals", 0))
	var op_g: int = int(summary.get("opp_goals", 0))
	var att: int = int(summary.get("attendance", mini(state.get_stadium_capacity(), state.fans)))
	var res: Dictionary = state.apply_match_result(
		_current_fixture,
		my_g,
		op_g,
		att,
		summary.get("goal_scorers", []) as Array,
		summary.get("assisters", []) as Array,
		summary.get("starters_used", []) as Array
	)
	var cup_trophy: String = String(res.get("trophy_won", ""))
	if cup_trophy != "":
		_play_ceremony_animation("champion", {
			"title": cup_trophy,
			"subtitle": "%s 決戰封王！全場球迷起立高呼冠軍！" % state.club_name,
			"prize": int(res.get("cup_prize", 12000)),
			"score_line": "%s  %d - %d  %s" % [state.club_name, my_g, op_g, String(_current_fixture.get("opp_name", "對手"))],
		}, func() -> void:
			_open_post_match_modal(my_g, op_g, att, res)
		)
	else:
		_open_post_match_modal(my_g, op_g, att, res)


func _return_from_match_to_office() -> void:
	_in_match = false
	_close_modal()
	if world_3d != null:
		world_3d.stop_match()
	_enter_office_screen()


# ==============================================================================
# 日程進行與所有彈窗 (月結秘書報告、奪冠/升降班動畫、突發事件連環演出！)
# ==============================================================================
func _on_office_advance_clicked() -> void:
	var cur_fix: Dictionary = state.get_current_fixture()
	if not cur_fix.is_empty():
		_play_sfx("whistle")
		_start_prematch_intro(cur_fix)
		return

	_play_sfx("click")
	var adv: Dictionary = state.advance_half_month()
	var t_msg: String = String(adv.get("toast", ""))
	if t_msg != "":
		_show_toast(t_msg)

	_refresh_office_screen()
	if world_3d != null:
		world_3d.trigger_office_secretary_walk_in()
	SegaUIAnim.punch_banner(_lbl_off_date, 1.16, 0.22)

	var monthly_rep: Dictionary = adv.get("monthly_report", {}) as Dictionary
	var year_ended: bool = bool(adv.get("year_ended", false))
	var year_sum: Dictionary = adv.get("year_summary", {}) as Dictionary
	var incident: Dictionary = adv.get("incident", {}) as Dictionary
	var exp_rep: Dictionary = adv.get("expedition_report", {}) as Dictionary
	var poach: Dictionary = adv.get("poach_offer", {}) as Dictionary

	var after_month_cb: Callable = func() -> void:
		if year_ended:
			_run_year_end_sequence(year_sum)
		elif not exp_rep.is_empty():
			_open_expedition_report_modal(exp_rep)
		elif not poach.is_empty():
			_open_poach_offer_modal(poach)
		elif not incident.is_empty():
			_open_incident_modal(incident)

	if not monthly_rep.is_empty():
		_play_monthly_secretary_report(monthly_rep, after_month_cb)
	else:
		after_month_cb.call()


func _run_year_end_sequence(summary: Dictionary) -> void:
	var is_champ: bool = bool(summary.get("champion", false))
	var is_promo: bool = bool(summary.get("promoted", false))
	var is_releg: bool = bool(summary.get("relegated", false))
	var yr: int = int(summary.get("year", state.year - 1))
	var old_div: String = String(summary.get("division", state.division))
	var rank_i: int = int(summary.get("rank", 1))
	var prize_v: int = int(summary.get("prize", 0))
	var retired_arr: Array = summary.get("retired", []) as Array

	var new_year_cb: Callable = func() -> void:
		_close_modal()
		_refresh_office_screen()
		if state.pending_sponsor_pick:
			_open_new_year_sponsor_modal(func() -> void:
				if not state.pending_renewals.is_empty():
					_open_new_year_renewals_modal()
			)
		elif not state.pending_renewals.is_empty():
			_open_new_year_renewals_modal()

	var show_modal_cb: Callable = func() -> void:
		_open_year_end_modal(summary, new_year_cb)

	var after_div_cb: Callable = show_modal_cb
	if not retired_arr.is_empty():
		var ret_names: String = "、".join(retired_arr)
		after_div_cb = func() -> void:
			_play_ceremony_animation("retirement", {
				"title": "第 %d 年 — 功勳老將掛靴致敬儀式" % yr,
				"subtitle": "感謝【%s】多年來為 %s 鞠躬盡瘁！全場球迷起立鼓掌致敬！" % [ret_names, state.club_name],
				"score_line": "光榮退役名宿：%s  |  球會青訓／訓練傳承永久加成 +3%%！" % ret_names,
			}, show_modal_cb)

	var after_champ_cb: Callable = after_div_cb
	if is_promo:
		after_champ_cb = func() -> void:
			_play_ceremony_animation("promotion", {
				"title": "第 %d 年 — 歷史性升班 J1 頂級聯賽！" % yr,
				"subtitle": "%s 以 %s 第 %d 位強勢奪得升班資格，來季進軍日本最高舞台！" % [state.club_name, old_div, rank_i],
				"prize": prize_v,
				"from_div": "J2",
				"to_div": "J1",
			}, after_div_cb)
	elif is_releg:
		after_champ_cb = func() -> void:
			_play_ceremony_animation("relegation", {
				"title": "第 %d 年 — 降入 J2 聯賽重新出發" % yr,
				"subtitle": "%s 本季排 %s 第 %d 位未能護級，請重整軍容誓師來年殺返 J1！" % [state.club_name, old_div, rank_i],
				"prize": prize_v,
				"from_div": "J1",
				"to_div": "J2",
			}, after_div_cb)

	if is_champ:
		_play_ceremony_animation("champion", {
			"title": "第 %d 年 %s 聯賽總冠軍！" % [yr, old_div],
			"subtitle": "%s 稱霸整個球季！高舉冠軍銀碟接受萬人歡呼！" % state.club_name,
			"prize": prize_v,
			"score_line": "最終排名：第 1 名  |  隊內金靴：%s" % String(summary.get("top_scorer", "無")),
		}, after_champ_cb)
	else:
		after_champ_cb.call()


func _open_player_detail_modal(p: Dictionary) -> void:
	var ovr: int = GameState.calc_overall(p)
	var grd: String = GameState.stat_to_grade(ovr)
	var vb: VBoxContainer = _open_modal("選手詳細能力 — %s (%s・%s級)" % [String(p["name"]), String(p["pos"]), grd], 720, 480)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 8)
	vb.add_child(top_hb)

	top_hb.add_child(_make_3d_portrait("player", Vector2(108, 140), true, p))
	top_hb.add_child(_make_dual_atk_def_pillars(p, false))

	var radar: RadarChartControl = RadarChartControl.new()
	radar.custom_minimum_size = Vector2(180, 168)
	radar.set_stats_with_cap(
		p.get("stats", [50, 50, 50, 50, 50, 50]) as Array,
		p.get("cap", [80, 80, 80, 80, 80, 80]) as Array,
		"綜合 %s級" % grd
	)
	top_hb.add_child(radar)

	var r_vb: VBoxContainer = VBoxContainer.new()
	r_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_vb.add_theme_constant_override("separation", 4)
	top_hb.add_child(r_vb)

	var cd: Dictionary = _get_cond_arrow(int(p.get("cond", 70)))
	r_vb.add_child(_make_label("%s | %d歲 | %s | 性格:%s | 綜合 %s級" % [
		String(p["nat"]), int(p["age"]), String(p["growth"]), String(p["personality"]), grd
	], 13, COL_GOLD))
	r_vb.add_child(_make_label("球風:%s | 狀態:%s | 疲勞:%d | 年薪 %s (餘%d年)" % [
		String(p["style"]), String(cd["txt"]), int(p.get("fatigue", 0)),
		GameState.format_yen(int(p["salary"])), int(p["contract_years"])
	], 12, Color.WHITE))

	var st: Array = p.get("stats", [50, 50, 50, 50, 50, 50]) as Array
	var cp: Array = p.get("cap", [80, 80, 80, 80, 80, 80]) as Array
	for k: int in range(6):
		var val: int = int(st[k])
		var vg: String = GameState.stat_to_grade(val)
		var cg: String = GameState.stat_to_grade(int(cp[k]) if k < cp.size() else 80)
		var bh: HBoxContainer = HBoxContainer.new()
		bh.add_theme_constant_override("separation", 6)
		r_vb.add_child(bh)
		bh.add_child(_make_label("%s" % STAT_NAMES[k], 12, Color.WHITE))
		var pb: ProgressBar = ProgressBar.new()
		pb.min_value = 0
		pb.max_value = 100
		pb.value = val
		pb.show_percentage = false
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.custom_minimum_size = Vector2(0, 12)
		pb.add_theme_stylebox_override("background", _make_box(COL_OFFICE_DARK, COL_CHROME_EDGE, 1, 2, 0, 0))
		pb.add_theme_stylebox_override("fill", _make_box(GameState.grade_color(vg), Color.WHITE, 1, 2, 0, 0))
		bh.add_child(pb)
		bh.add_child(_make_label("現%s / 潛%s" % [vg, cg], 12, COL_GOLD if vg == "S" else Color.WHITE))

	vb.add_child(_make_skills_summary_box(p))
	var cmt: Dictionary = GameState.get_sega_comment(ovr)
	vb.add_child(_make_label("球探評語：「%s」" % String(cmt["text"]), 13, COL_DIGITAL_CYAN))

	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 10)
	vb.add_child(act_hb)
	var b_ren: Button = Button.new()
	b_ren.text = "合約續約交涉"
	b_ren.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_link_button(b_ren, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD, Color.WHITE, 14)
	b_ren.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_negotiation_modal(p, true)
	)
	act_hb.add_child(b_ren)

	var b_rel: Button = Button.new()
	b_rel.text = "解約釋出"
	_style_link_button(b_rel, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_CHROME_EDGE, Color.WHITE, 14)
	var pid: int = int(p["id"])
	b_rel.pressed.connect(func() -> void:
		if state.release_player(pid):
			_play_sfx("click")
			_close_modal()
			_show_toast("已完成解約。")
			if _screen_mode == "tactics":
				_refresh_tactics_screen()
		else:
			_play_sfx("fail")
			_show_toast("一線隊不可少於 %d 人！" % GameState.MIN_SQUAD_SIZE)
	)
	act_hb.add_child(b_rel)


func _open_negotiation_modal(p: Dictionary, is_renewal: bool) -> void:
	_neg_player = p
	_neg_is_renewal = is_renewal
	_neg_round = 1
	_neg_offer_salary = int(p.get("salary", 1200))
	_neg_years = 2
	_render_negotiation_modal("請提出合約報價（原版一次付清轉會費及多年總年薪）。")


func _render_negotiation_modal(reply_msg: String) -> void:
	var ttl: String = "續約交涉 — %s (第%d/3回)" if _neg_is_renewal else "移籍交涉 — %s (第%d/3回)"
	var vb: VBoxContainer = _open_modal(ttl % [String(_neg_player["name"]), _neg_round], 580, 410)
	var tfee: int = 0 if _neg_is_renewal else int(_neg_player.get("transfer_fee", 0))
	var tot: int = tfee + _neg_offer_salary * _neg_years

	var nhb: HBoxContainer = HBoxContainer.new()
	nhb.add_theme_constant_override("separation", 10)
	vb.add_child(nhb)
	var n_kit: Color = state.kit_color if _neg_is_renewal else Color(0.28, 0.34, 0.48)
	nhb.add_child(_make_3d_portrait("player", Vector2(78, 86), true, _neg_player, n_kit))

	var msg_l: Label = _make_label("%s (%s・%d歲・%s級)\n「%s」" % [
		String(_neg_player["name"]), String(_neg_player["pos"]),
		int(_neg_player["age"]), GameState.calc_overall_grade(_neg_player), reply_msg
	], 14, Color.WHITE)
	msg_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nhb.add_child(msg_l)

	var shb: HBoxContainer = HBoxContainer.new()
	shb.add_theme_constant_override("separation", 5)
	vb.add_child(shb)
	shb.add_child(_make_label("年薪：%s" % GameState.format_yen(_neg_offer_salary), 15, COL_GOLD))
	var spc: Control = Control.new()
	spc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shb.add_child(spc)
	for ds: int in [-300, -100, 100, 300, 800]:
		var b: Button = Button.new()
		b.text = "%+d萬" % ds
		_style_link_button(b, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 12)
		var cds: int = ds
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			_neg_offer_salary = maxi(200, _neg_offer_salary + cds)
			_render_negotiation_modal(reply_msg)
		)
		shb.add_child(b)

	var yhb: HBoxContainer = HBoxContainer.new()
	yhb.add_theme_constant_override("separation", 5)
	vb.add_child(yhb)
	yhb.add_child(_make_label("年期：", 14, Color.WHITE))
	for yv: int in [1, 2, 3, 4, 5]:
		var b: Button = Button.new()
		b.text = "%d年" % yv
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_link_button(b, COL_OFFICE_CRIMSON if _neg_years == yv else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD if _neg_years == yv else COL_CHROME_EDGE, Color.WHITE, 13)
		var cy: int = yv
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			_neg_years = cy
			_render_negotiation_modal(reply_msg)
		)
		yhb.add_child(b)

	vb.add_child(_make_label("轉會費 %s ＋ 年薪合計 %s ＝ 一次付清 %s\n球會資金：%s" % [
		GameState.format_yen(tfee), GameState.format_yen(_neg_offer_salary * _neg_years),
		GameState.format_yen(tot), GameState.format_yen(state.funds)
	], 13, Color(1.0, 0.45, 0.45, 1.0) if tot > state.funds else COL_DIGITAL_CYAN))

	var btn_go: Button = Button.new()
	btn_go.text = "★ 正式提出報價！"
	btn_go.custom_minimum_size = Vector2(0, 44)
	_style_link_button(btn_go, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, COL_GOLD, 16)
	btn_go.pressed.connect(func() -> void:
		var signed_p: Dictionary = _neg_player.duplicate(true)
		var was_renewal: bool = _neg_is_renewal
		var off_sal: int = _neg_offer_salary
		var off_yrs: int = _neg_years
		var r: Dictionary = state.negotiate_offer(_neg_player, _neg_is_renewal, _neg_offer_salary, _neg_years, _neg_round)
		var st_s: String = String(r.get("status", "failed"))
		var rm: String = String(r.get("msg", ""))
		if st_s == "signed":
			_play_sfx("hikari")
			_close_modal()
			if _screen_mode == "personnel":
				_refresh_personnel_screen()
			if not was_renewal:
				_play_signing_ceremony(signed_p, off_sal, off_yrs)
			else:
				_show_toast(rm)
		elif st_s == "counter":
			_play_sfx("click")
			_neg_round += 1
			_neg_offer_salary = int(r.get("counter_salary", _neg_offer_salary + 100))
			_render_negotiation_modal(rm)
		elif st_s == "insufficient":
			_play_sfx("fail")
			_render_negotiation_modal(rm)
		else:
			_play_sfx("fail")
			_close_modal()
			_show_toast(rm)
	)
	vb.add_child(btn_go)


func _open_study_picker_modal(dest_id: String, dest_name: String) -> void:
	var used_cnt: int = state.get_active_study_count()
	var vb: VBoxContainer = _open_modal("海外留學派遣：%s（名額 %d/%d）" % [dest_name, used_cnt, GameState.MAX_STUDY_ABROAD], 520, 410)
	if used_cnt >= GameState.MAX_STUDY_ABROAD:
		vb.add_child(_make_label("海外留學名額已滿（上限 %d 人）！請待現有球員完成 6 個月修業歸隊。" % GameState.MAX_STUDY_ABROAD, 14, COL_GOLD))
		return
	for p: Dictionary in state.squad:
		if int(p.get("study_left", 0)) > 0 or int(p.get("injured_left", 0)) > 0 or int(p["age"]) >= 29:
			continue
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		vb.add_child(hb)
		hb.add_child(_make_pos_badge(String(p["pos"])))
		hb.add_child(_make_grade_badge(GameState.calc_overall(p), 11))
		var l: Label = _make_label("%s (%d歲・%s)" % [String(p["name"]), int(p["age"]), String(p.get("growth", "普通"))], 13, Color.WHITE)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(l)
		hb.add_child(_make_dual_atk_def_pillars(p, true))
		var b: Button = Button.new()
		b.text = "出發"
		_style_link_button(b, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD, Color.WHITE, 12)
		var pid: int = int(p["id"])
		b.pressed.connect(func() -> void:
			var r: Dictionary = state.send_study_abroad(pid, dest_id)
			_play_sfx("coin" if bool(r.get("ok", false)) else "fail")
			_close_modal()
			_show_toast(String(r.get("msg", "")))
			if _screen_mode == "practice":
				_refresh_practice_screen()
		)
		hb.add_child(b)


func _open_post_match_modal(my_g: int, op_g: int, att: int, res: Dictionary) -> void:
	var vb: VBoxContainer = _open_modal(
		"★ 全場賽果 — %s" % String(res.get("verdict", "完場")),
		580.0,
		450.0,
		_return_from_match_to_office,
		"★ 返回球會社長室",
		_return_from_match_to_office
	)
	vb.add_child(_make_label("%s  %d - %d  %s" % [state.club_name, my_g, op_g, String(_current_fixture.get("opp_name", "對手"))], 26, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3))
	var my_y: int = int(_last_match_summary.get("my_yellows", 0))
	var my_r: int = int(_last_match_summary.get("my_reds", 0))
	var op_y: int = int(_last_match_summary.get("opp_yellows", 0))
	var op_r: int = int(_last_match_summary.get("opp_reds", 0))
	var lines: Array[String] = [
		"入場觀眾：%d 人  |  紅黃牌：我方 %d黃 %d紅 ／ 對手 %d黃 %d紅" % [att, my_y, my_r, op_y, op_r],
		"門票收入：%s  |  勝場獎金：%s" % [GameState.format_yen(int(res.get("gate_rev", 0))), GameState.format_yen(int(res.get("win_bonus", 0)))],
		"本場總收益：%s  |  支持者：%+d 人" % [GameState.format_yen(int(res.get("total_inc", 0))), int(res.get("fan_delta", 0))],
	]
	var c_ev: Array = _last_match_summary.get("card_events", []) as Array
	if not c_ev.is_empty():
		lines.append("紀律紀錄：" + "、".join(c_ev.slice(0, 4)))
	if String(res.get("trophy_won", "")) != "":
		lines.append("★ 勇奪冠軍：%s ★" % String(res["trophy_won"]))
	for gn: Variant in res.get("growth_notes", []) as Array:
		lines.append("▲ 成長：" + String(gn))
	for inote: Variant in res.get("injury_notes", []) as Array:
		lines.append("▼ 傷情：" + String(inote))
	var l: Label = _make_label("\n".join(lines), 15, Color.WHITE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(l)


func _open_year_end_modal(summary: Dictionary, on_done: Callable = Callable()) -> void:
	var foot_txt: String = "★ 進入新球季：揀選主贊助商 & 續約談判 ▶" if (state.pending_sponsor_pick or not state.pending_renewals.is_empty()) else "★ 確認年度報告・展開新賽季"
	var vb: VBoxContainer = _open_modal("★ 年度球季結算報告", 580.0, 420.0, on_done, foot_txt, on_done)
	var yr: int = int(summary.get("year", summary.get("finished_year", state.year - 1)))
	var old_div: String = String(summary.get("division", summary.get("old_div", state.division)))
	var new_div: String = String(summary.get("new_division", state.division))
	var rank_i: int = int(summary.get("rank", summary.get("final_rank", 1)))
	var lines: Array[String] = [
		"第 %d 年球季圓滿結束 — %s 最終排名：第 %d 位 (來季組別：%s)" % [yr, old_div, rank_i, new_div],
		"聯賽排名獎金：%s  |  年度贊助商結算：%s" % [
			GameState.format_yen(int(summary.get("prize", 0))),
			GameState.format_yen(int(summary.get("sponsor_income", 0))),
		],
		"待續約到期球員：%d 人  |  本季隊內金靴：%s" % [
			state.pending_renewals.size(),
			String(summary.get("top_scorer", "無")),
		],
	]
	if bool(summary.get("champion", false)):
		lines.append("★ 稱霸聯賽勇奪冠軍獎盃！全城狂歡！★")
	if state.acl_qualified:
		lines.append("★ 已解鎖【亞洲冠軍聯賽 (ACL)】參賽資格與頂級跨國贊助商！★")
	if bool(summary.get("promoted", false)):
		lines.append("▲ 恭喜歷史性升班 J1 頂級聯賽！▲")
	if bool(summary.get("relegated", false)):
		lines.append("▼ 遺憾降入 J2 聯賽，請重整軍容下季殺返 J1！")
	var retired_arr: Array = summary.get("retired", []) as Array
	if not retired_arr.is_empty():
		lines.append("・光榮掛靴退役球員：" + "、".join(retired_arr))
	for n: Variant in summary.get("notes", []) as Array:
		lines.append("・" + String(n))
	var l: Label = _make_label("\n".join(lines), 14, Color.WHITE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(l)


func _open_settings_modal() -> void:
	var vb: VBoxContainer = _open_modal("系統設定 — iPhone 字體・音樂音效・比賽預設", 640, 365)
	var ink_dark: Color = Color(0.08, 0.14, 0.28, 1.0)
	var ink_blue: Color = Color(0.08, 0.24, 0.56, 1.0)

	var cols: HBoxContainer = HBoxContainer.new()
	cols.add_theme_constant_override("separation", 12)
	cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(cols)

	# 左欄：字體閱讀大小 ＋ BGM/SFX 音效開關
	var left_c: VBoxContainer = VBoxContainer.new()
	left_c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_c.add_theme_constant_override("separation", 6)
	cols.add_child(left_c)

	left_c.add_child(_make_label("iPhone 字體閱讀大小（即時套用全畫面）：", 12, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
	var f_hb: HBoxContainer = HBoxContainer.new()
	f_hb.add_theme_constant_override("separation", 5)
	left_c.add_child(f_hb)
	for fd_v: Variant in [
		{"id": "normal", "t": "標準"},
		{"id": "large", "t": "大字"},
		{"id": "xlarge", "t": "特大"},
	]:
		var fd: Dictionary = fd_v as Dictionary
		var fid: String = String(fd["id"])
		var fb: Button = Button.new()
		fb.text = String(fd["t"])
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var is_cur_f: bool = (_font_scale_mode == fid)
		_style_v7_button(fb, "v7_hero" if is_cur_f else "v7_silver_tab", "v7_hero_hi", Color.WHITE if is_cur_f else ink_dark, 12, 6, 4)
		fb.pressed.connect(func() -> void:
			_play_sfx("click")
			_set_font_scale_mode(fid, true)
			_show_toast("已切換字體大小：%s" % String(fd["t"]))
			_open_settings_modal()
		)
		f_hb.add_child(fb)

	left_c.add_child(_make_label("背景音樂與遊戲音效：", 12, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
	var au_hb: HBoxContainer = HBoxContainer.new()
	au_hb.add_theme_constant_override("separation", 6)
	left_c.add_child(au_hb)
	var b_bgm: Button = Button.new()
	var bgm_on: bool = audio != null and audio.bgm_enabled
	b_bgm.text = "BGM：%s" % ("開" if bgm_on else "靜音")
	b_bgm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_v7_button(b_bgm, "v7_blue_tab" if bgm_on else "v7_silver_tab", "v7_hero", Color.WHITE if bgm_on else ink_dark, 12, 8, 5)
	b_bgm.pressed.connect(func() -> void:
		if audio != null:
			audio.set_bgm_enabled(not audio.bgm_enabled)
			_save_user_settings()
			_play_sfx("click")
			_open_settings_modal()
	)
	au_hb.add_child(b_bgm)

	var b_sfx: Button = Button.new()
	var sfx_on: bool = audio != null and audio.sfx_enabled
	b_sfx.text = "SFX：%s" % ("開" if sfx_on else "靜音")
	b_sfx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_v7_button(b_sfx, "v7_blue_tab" if sfx_on else "v7_silver_tab", "v7_hero", Color.WHITE if sfx_on else ink_dark, 12, 8, 5)
	b_sfx.pressed.connect(func() -> void:
		if audio != null:
			audio.set_sfx_enabled(not audio.sfx_enabled)
			_save_user_settings()
			if audio.sfx_enabled:
				_play_sfx("click")
			_open_settings_modal()
	)
	au_hb.add_child(b_sfx)

	# 右欄：比賽預設速度 ＋ 比賽預設視角模式
	var right_c: VBoxContainer = VBoxContainer.new()
	right_c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_c.add_theme_constant_override("separation", 6)
	cols.add_child(right_c)

	right_c.add_child(_make_label("比賽預設速度：", 12, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
	var sp_hb: HBoxContainer = HBoxContainer.new()
	sp_hb.add_theme_constant_override("separation", 5)
	right_c.add_child(sp_hb)
	for sp_v: int in [1, 2, 3]:
		var sb: Button = Button.new()
		sb.text = "%dx" % sp_v
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var is_cs: bool = (_default_match_speed == sp_v)
		_style_v7_button(sb, "v7_hero" if is_cs else "v7_silver_tab", "v7_hero_hi", Color.WHITE if is_cs else ink_dark, 12, 6, 4)
		var cap_sp: int = sp_v
		sb.pressed.connect(func() -> void:
			_play_sfx("click")
			_default_match_speed = cap_sp
			_save_user_settings()
			_open_settings_modal()
		)
		sp_hb.add_child(sb)

	right_c.add_child(_make_label("比賽預設視角模式：", 12, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
	var md_hb: HBoxContainer = HBoxContainer.new()
	md_hb.add_theme_constant_override("separation", 5)
	right_c.add_child(md_hb)
	for md_v: Variant in [
		{"id": "highlights", "t": "精華"},
		{"id": "full", "t": "全場"},
		{"id": "instant", "t": "速報"},
	]:
		var md: Dictionary = md_v as Dictionary
		var mid: String = String(md["id"])
		var mb: Button = Button.new()
		mb.text = String(md["t"])
		mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var is_cm: bool = (_selected_match_mode == mid)
		_style_v7_button(mb, "v7_hero" if is_cm else "v7_silver_tab", "v7_hero_hi", Color.WHITE if is_cm else ink_dark, 12, 6, 4)
		mb.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_match_mode = mid
			_save_user_settings()
			_open_settings_modal()
		)
		md_hb.add_child(mb)

	# 底部：儲存進度 & 3D 鏡頭預覽
	var b_save: Button = Button.new()
	b_save.text = "立即儲存目前球會進度 (SAVE)"
	b_save.custom_minimum_size = Vector2(0, 36)
	_style_v7_button(b_save, "v7_hero", "v7_hero_hi", Color.WHITE, 13, 12, 5)
	b_save.pressed.connect(func() -> void:
		_on_save_clicked()
		_close_modal()
	)
	vb.add_child(b_save)

	var cam_hb: HBoxContainer = HBoxContainer.new()
	cam_hb.add_theme_constant_override("separation", 6)
	vb.add_child(cam_hb)
	for cd: Variant in [
		{"k": "office", "t": "3D社長室"},
		{"k": "hub", "t": "園區全景"},
		{"k": "training", "t": "練習場"},
		{"k": "stadium", "t": "主場館"},
	]:
		var d: Dictionary = cd as Dictionary
		var cb: Button = Button.new()
		cb.text = String(d["t"])
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_v7_button(cb, "v7_blue_tab", "v7_hero", Color.WHITE, 11, 6, 4)
		var ck: String = String(d["k"])
		cb.pressed.connect(func() -> void:
			_play_sfx("click")
			if world_3d != null:
				world_3d.set_camera_mode(ck)
			_close_modal()
		)
		cam_hb.add_child(cb)


func _open_expedition_report_modal(rep: Dictionary) -> void:
	var vb: VBoxContainer = _open_modal("★ 海外球探遠征凱旋報告 — %s" % String(rep.get("region_short", "海外")), 600, 420)
	var ink_dark: Color = Color(0.08, 0.14, 0.28, 1.0)
	var ink_blue: Color = Color(0.08, 0.28, 0.64, 1.0)
	vb.add_child(_make_label("球探長 %s 已順利完成【%s】蹲點考察，帶返以下極秘目標並已加入移籍名單：" % [
		String(rep.get("scout_name", "球探長")), String(rep.get("region_short", "海外"))
	], 13, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))

	var players: Array = rep.get("players", []) as Array
	for p_v: Variant in players:
		if not (p_v is Dictionary):
			continue
		var p: Dictionary = p_v as Dictionary
		var row: PanelContainer = PanelContainer.new()
		row.add_theme_stylebox_override("panel", _make_box(Color(0.99, 0.96, 0.86, 0.98), Color(0.84, 0.62, 0.12, 1.0), 2, 7, 10, 7))
		vb.add_child(row)
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		row.add_child(hb)
		hb.add_child(_make_3d_portrait("player", Vector2(46, 46), false, p))
		var ivb: VBoxContainer = VBoxContainer.new()
		ivb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ivb.add_theme_constant_override("separation", 2)
		hb.add_child(ivb)
		ivb.add_child(_make_label("%s  %s (%s・%s・%d歲)  %s級" % [
			String(p.get("expedition_tag", "★ 未發掘奇才")), String(p["name"]), String(p["pos"]), String(p["nat"]), int(p["age"]), GameState.calc_overall_grade(p)
		], 13, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
		ivb.add_child(_make_label("成長型：%s  |  估算轉會費：%s  |  年薪：%s" % [
			String(p.get("growth", "普通")), GameState.format_yen(int(p.get("transfer_fee", 2000))), GameState.format_yen(int(p.get("salary", 900)))
		], 11, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
		hb.add_child(_make_dual_atk_def_pillars(p, true))
		var b_neg: Button = Button.new()
		b_neg.text = "立即談判"
		_style_v7_button(b_neg, "v7_hero", "v7_hero_hi", Color.WHITE, 12, 10, 5)
		var cap_p: Dictionary = p
		b_neg.pressed.connect(func() -> void:
			_play_sfx("click")
			_close_modal()
			_open_negotiation_modal(cap_p, false)
		)
		hb.add_child(b_neg)


func _open_poach_offer_modal(offer: Dictionary) -> void:
	var vb: VBoxContainer = _open_modal("★ %s — AI 豪門正式高價挖角報價！" % String(offer.get("window_label", "轉會窗")), 560, 360)
	var ink_dark: Color = Color(0.08, 0.14, 0.28, 1.0)
	var ink_blue: Color = Color(0.08, 0.28, 0.64, 1.0)

	var banner: PanelContainer = PanelContainer.new()
	banner.add_theme_stylebox_override("panel", _make_v7_panel("v7_ribbon", Color(0.08, 0.24, 0.56, 0.96), 12, 8))
	vb.add_child(banner)
	banner.add_child(_make_label("【%s】正式向我方核心【%s】提交高價收購傳真！" % [
		String(offer.get("buyer_club", "豪門球會")), String(offer.get("player_name", "主力"))
	], 14, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 1))

	var info_p: PanelContainer = PanelContainer.new()
	info_p.add_theme_stylebox_override("panel", _make_box(Color(0.95, 0.97, 1.0, 0.98), ink_blue, 2, 7, 12, 10))
	vb.add_child(info_p)
	var ivb: VBoxContainer = VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 5)
	info_p.add_child(ivb)
	ivb.add_child(_make_label("目標球員：%s（%s・%d歲・%s級）" % [
		String(offer.get("player_name", "")), String(offer.get("pos", "MF")), int(offer.get("age", 24)), GameState.stat_to_grade(int(offer.get("ovr", 65)))
	], 14, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
	ivb.add_child(_make_label("球會估值：%s   →   豪門正式報價：¥%s（溢價收購！）" % [
		GameState.format_yen(int(offer.get("market_value", 2000))),
		GameState.format_yen(int(offer.get("offer_fee", 3000)))
	], 14, Color(0.72, 0.14, 0.14, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0))
	var tip_l: Label = _make_label("社長決定：接受可即時套現巨額轉會費並刷新球會賣人紀錄；拒絕可令球員深受感動、狀態 +12 並死心塌地留隊！", 12, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0)
	tip_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ivb.add_child(tip_l)

	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 10)
	vb.add_child(act_hb)

	var b_acc: Button = Button.new()
	b_acc.text = "接受高價出售 (+%s)" % GameState.format_yen(int(offer.get("offer_fee", 3000)))
	b_acc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_acc.custom_minimum_size = Vector2(0, 44)
	_style_v7_button(b_acc, "v7_hero", "v7_hero_hi", Color.WHITE, 13, 10, 6)
	b_acc.pressed.connect(func() -> void:
		var res: Dictionary = state.resolve_poach_offer(offer, true)
		_play_sfx("coin" if bool(res.get("ok", false)) else "fail")
		_show_toast(String(res.get("msg", "")))
		_close_modal()
		_refresh_office_screen()
	)
	act_hb.add_child(b_acc)

	var b_rej: Button = Button.new()
	b_rej.text = "拒絕挖角・堅決留隊！"
	b_rej.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_rej.custom_minimum_size = Vector2(0, 44)
	_style_v7_button(b_rej, "v7_blue_tab", "v7_ribbon", Color.WHITE, 13, 10, 6)
	b_rej.pressed.connect(func() -> void:
		var res: Dictionary = state.resolve_poach_offer(offer, false)
		_play_sfx("hikari")
		_show_toast(String(res.get("msg", "")))
		_close_modal()
		_refresh_office_screen()
	)
	act_hb.add_child(b_rej)


func _on_save_clicked() -> void:
	if state.save_to_disk():
		_play_sfx("coin")
		_show_toast("已成功儲存球會進度！(%s)" % state.get_date_text())
	else:
		_play_sfx("fail")
		_show_toast("儲存進度失敗。")


func _build_modal_and_toast() -> void:
	_modal_layer = Control.new()
	_modal_layer.name = "ModalLayer"
	_modal_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_layer.visible = false
	_root.add_child(_modal_layer)

	_signing_layer = Control.new()
	_signing_layer.name = "SigningCeremonyLayer"
	_signing_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_signing_layer.visible = false
	_root.add_child(_signing_layer)

	_transition_curtain = ColorRect.new()
	_transition_curtain.name = "TransitionCurtain"
	_transition_curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
	_transition_curtain.color = Color(0.05, 0.16, 0.42, 0.6)
	_transition_curtain.visible = false
	_transition_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_transition_curtain)

	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast_panel.offset_left = -270
	_toast_panel.offset_top = 60
	_toast_panel.offset_right = 270
	_toast_panel.offset_bottom = 98
	_toast_panel.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.12, 0.24, 0.90), COL_GOLD, 2, 5, 14, 6))
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_toast_panel)
	_toast_label = _make_label("", 14, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 2)
	_toast_panel.add_child(_toast_label)


# ==============================================================================
# 9) 球員正式加盟記者會 3D 動畫過場 (閃光燈 + 旋轉 3D 球星穿新波衫登場 + 六角展示 + 致詞！)
# ==============================================================================
func _play_signing_ceremony(p: Dictionary, offer_salary: int, offer_years: int) -> void:
	if _signing_layer == null:
		return
	_clear_container(_signing_layer)
	_signing_layer.visible = true

	# 記者閃光燈白光爆閃 + 歡呼音效！
	_play_sfx("hikari")
	_play_sfx("goal")
	_flash_screen_wipe(Color(1.0, 0.97, 0.88, 0.88))

	# 半透明深邃發佈會漸變背景板
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.05, 0.12, 0.78)
	_signing_layer.add_child(dim)

	var stage: PanelContainer = PanelContainer.new()
	stage.anchor_left = 0.06
	stage.anchor_right = 0.94
	stage.anchor_top = 0.06
	stage.anchor_bottom = 0.94
	stage.add_theme_stylebox_override("panel", _make_box(Color(0.12, 0.16, 0.36, 0.90), COL_GOLD, 3, 8, 16, 12))
	_signing_layer.add_child(stage)

	var svb: VBoxContainer = VBoxContainer.new()
	svb.add_theme_constant_override("separation", 8)
	stage.add_child(svb)

	# 頂部盛大歡迎橫額 ＋ 球會專屬旗幟
	var hdr_hb: HBoxContainer = HBoxContainer.new()
	hdr_hb.add_theme_constant_override("separation", 12)
	hdr_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	svb.add_child(hdr_hb)

	var cf1: Control = ClubFlagControl.new()
	cf1.custom_minimum_size = Vector2(64, 40)
	cf1.call("set_club", "player", state.kit_color, state.player_flag_style)
	hdr_hb.add_child(cf1)

	var ttl_vb: VBoxContainer = VBoxContainer.new()
	ttl_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	var lbl_top: Label = _make_label("★ NEW SIGNING — 球員正式加盟發表會 ★", 22, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3)
	var lbl_sub: Label = _make_label("「%s」重磅簽約！披上 %s 戰袍登場！" % [String(p["name"]), state.club_name], 15, COL_DIGITAL_CYAN, HORIZONTAL_ALIGNMENT_CENTER, 2)
	ttl_vb.add_child(lbl_top)
	ttl_vb.add_child(lbl_sub)
	hdr_hb.add_child(ttl_vb)

	var cf2: Control = ClubFlagControl.new()
	cf2.custom_minimum_size = Vector2(64, 40)
	cf2.call("set_club", "player", state.kit_color, state.player_flag_style)
	hdr_hb.add_child(cf2)

	# 中央舞台：左邊旋轉 3D 球星穿本會戰袍 ＋ 中間球員資料與加盟致詞 ＋ 右邊六角能力圖！
	var mid_hb: HBoxContainer = HBoxContainer.new()
	mid_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_hb.add_theme_constant_override("separation", 12)
	svb.add_child(mid_hb)

	var bust_card: PanelContainer = PanelContainer.new()
	bust_card.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.24, 0.46, 0.80), COL_GOLD, 2, 8, 6, 6))
	var bust_3d: Control = _make_3d_portrait("player", Vector2(196, 224), true, p, state.kit_color)
	bust_3d.call("set_celebrate_mode", true)
	bust_card.add_child(bust_3d)
	mid_hb.add_child(bust_card)

	var bio_vb: VBoxContainer = VBoxContainer.new()
	bio_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bio_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	bio_vb.add_theme_constant_override("separation", 6)
	mid_hb.add_child(bio_vb)

	var ovr: int = GameState.calc_overall(p)
	var grd: String = GameState.stat_to_grade(ovr)
	var name_hb: HBoxContainer = HBoxContainer.new()
	name_hb.add_theme_constant_override("separation", 8)
	name_hb.add_child(_make_pos_badge(String(p["pos"])))
	name_hb.add_child(_make_grade_badge(ovr, 16))
	name_hb.add_child(_make_label("%s  (綜合 %s級)" % [String(p["name"]), grd], 22, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 3))
	bio_vb.add_child(name_hb)

	bio_vb.add_child(_make_label("國籍：%s  |  %d歲  |  成長型：%s  |  球風：%s" % [
		String(p["nat"]), int(p["age"]), String(p["growth"]), String(p["style"])
	], 14, Color.WHITE))
	bio_vb.add_child(_make_label("簽約條件：年薪 %s × %d年合約  |  轉會費 %s" % [
		GameState.format_yen(offer_salary), offer_years, GameState.format_yen(int(p.get("transfer_fee", 0)))
	], 13, COL_DIGITAL_CYAN))

	var pers: String = String(p.get("personality", "冷靜"))
	var speech: String = "「好榮幸可以加盟 %s！我會全力以赴幫球會衝擊冠軍！」" % state.club_name
	if pers == "熱血":
		speech = "「聽講 %s 嘅球迷好狂熱！我一定會用入球同拼勁點燃成個球場！」" % state.club_name
	elif pers == "天才":
		speech = "「%s 嘅藍圖好有吸引力，大家拭目以待我喺球場上嘅魔法演出啦！」" % state.club_name
	elif pers == "孤高":
		speech = "「我唔會講多餘廢話，我會用場上表現證明自己係 %s 最強王牌。」" % state.club_name
	elif pers == "努力":
		speech = "「多謝代表信任！由今日練習開始，我會比任何人都更加刻苦！」"
	var sp_card: PanelContainer = PanelContainer.new()
	sp_card.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.14, 0.28, 0.84), COL_DIGITAL_CYAN, 1, 6, 10, 8))
	var sp_lbl: Label = _make_label("%s 入團宣言：\n%s" % [String(p["name"]), speech], 14, Color(0.98, 0.96, 0.88, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 1)
	sp_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sp_card.add_child(sp_lbl)
	bio_vb.add_child(sp_card)
	bio_vb.add_child(_make_skills_summary_box(p))

	mid_hb.add_child(_make_dual_atk_def_pillars(p, false))

	var hex_card: PanelContainer = PanelContainer.new()
	hex_card.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.14, 0.28, 0.82), COL_GOLD, 1, 6, 6, 4))
	var hex_r: RadarChartControl = RadarChartControl.new()
	hex_r.custom_minimum_size = Vector2(188, 184)
	hex_r.set_stats_with_cap(
		p.get("stats", [50, 50, 50, 50, 50, 50]) as Array,
		p.get("cap", [80, 80, 80, 80, 80, 80]) as Array,
		"綜合 %s級" % grd
	)
	hex_card.add_child(hex_r)
	mid_hb.add_child(hex_card)

	# 底部固定確認鍵
	var btn_ok: Button = Button.new()
	btn_ok.text = "★ 歡迎 %s 加入 %s！(返回管理畫面)" % [String(p["name"]), state.club_name]
	btn_ok.custom_minimum_size = Vector2(0, 48)
	_style_tex_button(btn_ok, "strip_crimson", "strip_crimson", COL_OFFICE_CRIMSON, COL_GOLD, 17)
	btn_ok.pressed.connect(_close_signing_ceremony)
	svb.add_child(btn_ok)

	# 戲劇入場動畫：舞台彈出 + 標題炸裂 + 3D 球星登場 + 記者閃光燈與彩帶噴射！
	SegaUIAnim.fade_slide_control(stage, 0.0, 0.86, 0.34)
	SegaUIAnim.punch_banner(lbl_top, 1.38, 0.36)
	SegaUIAnim.punch_banner(bust_card, 1.18, 0.38)
	_spawn_ceremony_particles(_signing_layer, [COL_GOLD, COL_DIGITAL_CYAN, state.kit_color, Color(1.0, 0.42, 0.32, 1.0), Color.WHITE], 34, false)
	if world_3d != null:
		world_3d.sync_club_visuals(state)


func _close_signing_ceremony() -> void:
	_play_sfx("click")
	if _signing_layer != null:
		_clear_container(_signing_layer)
		_signing_layer.visible = false


# ==============================================================================
# 10) 慶典彩帶／雨絲粒子動畫 + 奪冠／升班／降班過場 + 秘書月結報告 + 突發事件彈窗！
# ==============================================================================
func _spawn_ceremony_particles(parent: Control, colors: Array, count: int = 36, is_rain: bool = false) -> void:
	if parent == null or colors.is_empty():
		return
	var vp_sz: Vector2 = Vector2(960.0, 540.0)
	if get_viewport() != null:
		var vr: Vector2 = get_viewport().get_visible_rect().size
		if vr.x >= 100.0 and vr.y >= 100.0:
			vp_sz = vr
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(holder)

	for i: int in range(count):
		var cr: ColorRect = ColorRect.new()
		cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var c: Color = colors[i % colors.size()] as Color
		cr.color = c
		if is_rain:
			cr.size = Vector2(2.5, randf_range(18.0, 34.0))
			cr.rotation = deg_to_rad(14.0)
		else:
			cr.size = Vector2(randf_range(8.0, 16.0), randf_range(5.0, 10.0))
			cr.pivot_offset = cr.size * 0.5
			cr.rotation = randf_range(-1.8, 1.8)
		var sx: float = randf_range(20.0, vp_sz.x - 20.0)
		var sy: float = randf_range(-120.0, -16.0)
		cr.position = Vector2(sx, sy)
		holder.add_child(cr)

		var delay: float = randf_range(0.0, 1.15)
		var dur: float = randf_range(1.15, 1.85) if is_rain else randf_range(2.2, 3.8)
		var drift_x: float = (-70.0 if is_rain else randf_range(-90.0, 90.0))
		var tw: Tween = cr.create_tween()
		tw.set_loops()
		tw.tween_interval(delay)
		tw.tween_property(cr, "position", Vector2(sx + drift_x, vp_sz.y + 40.0), dur).set_trans(Tween.TRANS_SINE if not is_rain else Tween.TRANS_LINEAR)
		if not is_rain:
			tw.parallel().tween_property(cr, "rotation", cr.rotation + randf_range(-6.0, 6.0), dur)
		tw.tween_callback(func() -> void:
			cr.position = Vector2(randf_range(20.0, vp_sz.x - 20.0), -28.0)
		)


func _play_ceremony_animation(kind: String, data: Dictionary, on_done: Callable = Callable()) -> void:
	if _signing_layer == null:
		if on_done.is_valid():
			on_done.call()
		return
	_clear_container(_signing_layer)
	_signing_layer.visible = true

	var is_champ: bool = (kind == "champion")
	var is_promo: bool = (kind == "promotion")
	var is_releg: bool = (kind == "relegation")
	var is_retire: bool = (kind == "retirement")

	if is_champ or is_retire:
		_play_sfx("hikari")
		_play_sfx("goal" if is_champ else "coin")
		_flash_screen_wipe(Color(1.0, 0.92, 0.48, 0.90))
	elif is_promo:
		_play_sfx("hikari")
		_play_sfx("coin")
		_flash_screen_wipe(Color(0.55, 0.92, 1.0, 0.84))
	else:
		_play_sfx("fail")
		_flash_screen_wipe(Color(0.16, 0.24, 0.42, 0.72))

	var bg_col: Color = Color(0.06, 0.05, 0.14, 0.84) if (is_champ or is_retire) else (Color(0.04, 0.10, 0.22, 0.84) if is_promo else Color(0.04, 0.06, 0.10, 0.88))
	var panel_col: Color = Color(0.18, 0.13, 0.04, 0.93) if is_champ else (Color(0.16, 0.12, 0.22, 0.94) if is_retire else (Color(0.06, 0.18, 0.36, 0.93) if is_promo else Color(0.10, 0.12, 0.18, 0.94)))
	var edge_col: Color = COL_GOLD if (is_champ or is_retire) else (COL_DIGITAL_CYAN if is_promo else Color(0.54, 0.64, 0.78, 0.92))

	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = bg_col
	_signing_layer.add_child(dim)

	var stage: PanelContainer = PanelContainer.new()
	stage.anchor_left = 0.08
	stage.anchor_right = 0.92
	stage.anchor_top = 0.07
	stage.anchor_bottom = 0.93
	stage.add_theme_stylebox_override("panel", _make_box(panel_col, edge_col, 3, 10, 18, 14))
	_signing_layer.add_child(stage)

	var svb: VBoxContainer = VBoxContainer.new()
	svb.add_theme_constant_override("separation", 10)
	svb.alignment = BoxContainer.ALIGNMENT_CENTER
	stage.add_child(svb)

	# 頂部劇院橫額
	var top_tag: String = "★ CHAMPIONS — 勇奪冠軍榮耀頒獎典禮 ★" if is_champ else ("★ HALL OF FAME — 功勳老將掛靴致敬儀式 ★" if is_retire else ("▲ PROMOTION — 歷史性升班慶典 ▲" if is_promo else "▼ RELEGATION — 降班檢討與誓師重生 ▼"))
	var lbl_tag: Label = _make_label(top_tag, 16, edge_col, HORIZONTAL_ALIGNMENT_CENTER, 2)
	svb.add_child(lbl_tag)

	var lbl_title: Label = _make_label(String(data.get("title", "球會榮耀時刻")), 28, COL_GOLD if not is_releg else Color(0.86, 0.90, 0.98, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 4)
	lbl_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	svb.add_child(lbl_title)

	# 中央視覺舞台：球會會旗 + 3D 領銜人物 + 獎盃／組別徽章
	var mid_hb: HBoxContainer = HBoxContainer.new()
	mid_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_hb.add_theme_constant_override("separation", 18)
	svb.add_child(mid_hb)

	# 左側：3D 隊長 (奪冠) / 3D 教練 (掛靴致敬) / 3D 秘書 (升班/降班)
	var p_card: PanelContainer = PanelContainer.new()
	p_card.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.14, 0.28, 0.82), edge_col, 2, 8, 6, 6))
	var bust: Control = null
	if is_champ and not state.squad.is_empty():
		var captain: Dictionary = state.squad[0]
		var best_ov: int = -1
		for sp: Dictionary in state.squad:
			var ov: int = GameState.calc_overall(sp)
			if ov > best_ov:
				best_ov = ov
				captain = sp
		bust = _make_3d_portrait("player", Vector2(182, 206), true, captain, state.kit_color)
		bust.call("set_celebrate_mode", true)
	elif is_retire:
		bust = _make_3d_portrait("coach", Vector2(182, 206), true)
		bust.call("set_celebrate_mode", true)
	else:
		bust = _make_3d_portrait("secretary", Vector2(182, 206), true)
		if is_promo:
			bust.call("set_celebrate_mode", true)
	p_card.add_child(bust)
	mid_hb.add_child(p_card)

	# 右側：獎盃／升降班／掛靴徽章動態視覺卡 + 獎金／感言
	var r_vb: VBoxContainer = VBoxContainer.new()
	r_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	r_vb.add_theme_constant_override("separation", 10)
	mid_hb.add_child(r_vb)

	var crest_hb: HBoxContainer = HBoxContainer.new()
	crest_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	crest_hb.add_theme_constant_override("separation", 14)
	r_vb.add_child(crest_hb)

	var flag_c: Control = ClubFlagControl.new()
	flag_c.custom_minimum_size = Vector2(92, 58)
	flag_c.call("set_club", "player", state.kit_color, state.player_flag_style)
	crest_hb.add_child(flag_c)

	var emblem_box: PanelContainer = PanelContainer.new()
	var emb_bg: Color = Color(0.42, 0.30, 0.04, 0.94) if (is_champ or is_retire) else (Color(0.06, 0.34, 0.56, 0.94) if is_promo else Color(0.24, 0.14, 0.20, 0.94))
	emblem_box.add_theme_stylebox_override("panel", _make_box(emb_bg, edge_col, 2, 8, 18, 10))
	var emb_txt: String = "★ CHAMPION CUP ★" if is_champ else ("★ LEGEND SALUTE ★" if is_retire else ("%s  ▶▶  %s" % [String(data.get("from_div", "J2")), String(data.get("to_div", "J1"))]))
	var emb_lbl: Label = _make_label(emb_txt, 24, COL_GOLD if not is_releg else Color(1.0, 0.62, 0.62, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 3)
	emblem_box.add_child(emb_lbl)
	crest_hb.add_child(emblem_box)

	var sub_lbl: Label = _make_label(String(data.get("subtitle", "")), 16, Color(0.98, 0.97, 0.92, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 2)
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r_vb.add_child(sub_lbl)

	var extra_lines: Array[String] = []
	var sc_line: String = String(data.get("score_line", ""))
	if sc_line != "":
		extra_lines.append(sc_line)
	var prize_v: int = int(data.get("prize", 0))
	if prize_v > 0:
		extra_lines.append("榮譽獎金入帳：+%s" % GameState.format_yen(prize_v))
	if is_releg:
		extra_lines.append("秘書勉勵：「老闆唔好灰心！留住骨幹班底再強化青訓，我哋一定會強勢重返 J1！」")
	elif is_retire:
		extra_lines.append("名宿轉任球會技術顧問，為全隊年輕球員留下寶貴嘅實戰傳承！（永久訓練成長加成已啟用）")
	elif is_promo:
		extra_lines.append("秘書歡呼：「下季可以簽入更高層次球星同 J1 頂級贊助商，球會邁入全新時代！」")
	else:
		extra_lines.append("獎盃已永久陳列於「球會數據室・光輝獎盃殿堂」！")

	var info_card: PanelContainer = PanelContainer.new()
	info_card.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.09, 0.18, 0.84), edge_col, 1, 6, 12, 8))
	var info_lbl: Label = _make_label("\n".join(extra_lines), 14, Color(0.95, 0.96, 1.0, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 1)
	info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_card.add_child(info_lbl)
	r_vb.add_child(info_card)

	var btn_ok: Button = Button.new()
	btn_ok.text = "★ 舉盃慶祝・繼續行程" if is_champ else ("★ 鼓掌致敬・傳承榮耀" if is_retire else ("▲ 邁向 J1 新賽季！" if is_promo else "▼ 誓師重整・繼續前進"))
	btn_ok.custom_minimum_size = Vector2(0, 48)
	_style_v7_button(btn_ok, "v7_hero" if (is_champ or is_retire) else "v7_blue_tab", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 17, 14, 6)
	btn_ok.pressed.connect(func() -> void:
		_close_signing_ceremony()
		if on_done.is_valid():
			on_done.call()
	)
	svb.add_child(btn_ok)

	# 粒子特效與彈跳入場動畫
	if is_champ or is_retire:
		_spawn_ceremony_particles(_signing_layer, [COL_GOLD, Color(1.0, 0.96, 0.72, 1.0), state.kit_color, Color(1.0, 0.45, 0.25, 1.0), COL_DIGITAL_CYAN], 46, false)
	elif is_promo:
		_spawn_ceremony_particles(_signing_layer, [COL_DIGITAL_CYAN, COL_GOLD, Color(0.40, 0.96, 0.62, 1.0), Color.WHITE], 40, false)
	else:
		_spawn_ceremony_particles(_signing_layer, [Color(0.58, 0.72, 0.92, 0.65), Color(0.42, 0.56, 0.78, 0.55)], 36, true)

	SegaUIAnim.fade_slide_control(stage, 0.0, 0.86, 0.34)
	SegaUIAnim.punch_banner(lbl_title, 1.32, 0.38)
	SegaUIAnim.punch_banner(emblem_box, 1.24, 0.42)


func _play_monthly_secretary_report(rep: Dictionary, on_done: Callable = Callable()) -> void:
	if _signing_layer == null:
		if on_done.is_valid():
			on_done.call()
		return
	_clear_container(_signing_layer)
	_signing_layer.visible = true
	_play_sfx("coin")

	if world_3d != null:
		world_3d.trigger_office_secretary_walk_in()

	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.06, 0.14, 0.76)
	_signing_layer.add_child(dim)

	var stage: PanelContainer = PanelContainer.new()
	stage.anchor_left = 0.07
	stage.anchor_right = 0.93
	stage.anchor_top = 0.07
	stage.anchor_bottom = 0.93
	stage.add_theme_stylebox_override("panel", _make_box(Color(0.07, 0.14, 0.30, 0.94), COL_GOLD, 3, 10, 16, 12))
	_signing_layer.add_child(stage)

	var svb: VBoxContainer = VBoxContainer.new()
	svb.add_theme_constant_override("separation", 10)
	stage.add_child(svb)

	# 標題列 + 秘書月度評級印章
	var hdr_hb: HBoxContainer = HBoxContainer.new()
	hdr_hb.add_theme_constant_override("separation", 12)
	hdr_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	svb.add_child(hdr_hb)

	var yr_m: int = int(rep.get("year", state.year))
	var mo_m: int = int(rep.get("month", state.month))
	var grade_s: String = String(rep.get("grade", "B"))
	var grade_col: Color = COL_GOLD if grade_s == "S" else (Color(0.40, 0.96, 0.60, 1.0) if grade_s == "A" else (COL_DIGITAL_CYAN if grade_s == "B" else Color(1.0, 0.50, 0.50, 1.0)))

	var lbl_hdr: Label = _make_label("★ 第 %d 年 %d 月 — 秘書月度戰績及財政總結報告 ★" % [yr_m, mo_m], 20, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 3)
	lbl_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_hb.add_child(lbl_hdr)

	var stamp_box: PanelContainer = PanelContainer.new()
	stamp_box.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.12, 0.04, 0.94), grade_col, 2, 6, 12, 4))
	stamp_box.add_child(_make_label("月度評價：%s" % grade_s, 17, grade_col, HORIZONTAL_ALIGNMENT_CENTER, 2))
	hdr_hb.add_child(stamp_box)

	# 中央主區：左邊 3D 秘書匯報 + 右邊三張月結 KPI 卡片
	var mid_hb: HBoxContainer = HBoxContainer.new()
	mid_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_hb.add_theme_constant_override("separation", 14)
	svb.add_child(mid_hb)

	var sec_col: VBoxContainer = VBoxContainer.new()
	sec_col.custom_minimum_size = Vector2(215, 0)
	sec_col.add_theme_constant_override("separation", 6)
	mid_hb.add_child(sec_col)

	var sec_card: PanelContainer = PanelContainer.new()
	sec_card.add_theme_stylebox_override("panel", _make_box(Color(0.12, 0.20, 0.40, 0.86), COL_DIGITAL_CYAN, 2, 8, 6, 6))
	var sec_3d: Control = _make_3d_portrait("secretary", Vector2(198, 200), true)
	if grade_s == "S" or grade_s == "A":
		sec_3d.call("set_celebrate_mode", true)
	sec_card.add_child(sec_3d)
	sec_col.add_child(sec_card)

	var speech_p: PanelContainer = PanelContainer.new()
	speech_p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	speech_p.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.10, 0.22, 0.88), COL_GOLD, 1, 6, 8, 6))
	var sp_l: Label = _make_label("秘書 結衣：\n「%s」" % String(rep.get("comment", "今個月球會運作暢順！")), 12, Color(0.98, 0.96, 0.88, 1.0))
	sp_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech_p.add_child(sp_l)
	sec_col.add_child(speech_p)

	var kpi_vb: VBoxContainer = VBoxContainer.new()
	kpi_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kpi_vb.add_theme_constant_override("separation", 10)
	mid_hb.add_child(kpi_vb)

	# KPI 卡 1：本月戰績與排名
	var c1: PanelContainer = PanelContainer.new()
	c1.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.16, 0.34, 0.90), COL_DIGITAL_CYAN, 2, 8, 12, 8))
	var c1_vb: VBoxContainer = VBoxContainer.new()
	c1_vb.add_theme_constant_override("separation", 4)
	c1.add_child(c1_vb)
	c1_vb.add_child(_make_label("◆ 本月賽事戰績與聯賽排名", 15, COL_DIGITAL_CYAN))
	var m_cnt: int = int(rep.get("matches", 0))
	if m_cnt == 0:
		c1_vb.add_child(_make_label("本月無正式賽事 (冬訓／球會經營強化期)", 15, Color.WHITE))
	else:
		c1_vb.add_child(_make_label("本月戰績：%d 勝  %d 和  %d 負  (入 %d 球 / 失 %d 球)" % [
			int(rep.get("w", 0)), int(rep.get("d", 0)), int(rep.get("l", 0)), int(rep.get("gf", 0)), int(rep.get("ga", 0))
		], 16, COL_GOLD))
	c1_vb.add_child(_make_label("目前組別排名：%s 第 %d 名 / 共 %d 隊" % [
		String(rep.get("division", state.division)), int(rep.get("rank", 1)), int(rep.get("team_count", 12))
	], 14, Color(0.90, 0.95, 1.0, 1.0)))
	kpi_vb.add_child(c1)

	# KPI 卡 2：本月財政收支結算
	var inc_v: int = int(rep.get("income", 0))
	var exp_v: int = int(rep.get("expense", 0))
	var net_v: int = int(rep.get("net", 0))
	var net_col: Color = Color(0.45, 0.98, 0.58, 1.0) if net_v >= 0 else Color(1.0, 0.48, 0.48, 1.0)
	var net_sign: String = "+" if net_v >= 0 else "-"
	var c2: PanelContainer = PanelContainer.new()
	c2.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.16, 0.34, 0.90), COL_GOLD, 2, 8, 12, 8))
	var c2_vb: VBoxContainer = VBoxContainer.new()
	c2_vb.add_theme_constant_override("separation", 4)
	c2.add_child(c2_vb)
	c2_vb.add_child(_make_label("◆ 本月財政收支報表", 15, COL_GOLD))
	c2_vb.add_child(_make_label("月度總收入：+%s    |    月度總支出：-%s" % [
		GameState.format_yen(inc_v), GameState.format_yen(exp_v)
	], 14, Color.WHITE))
	c2_vb.add_child(_make_label("本月淨收支：%s%s    |    現有總資金：%s" % [
		net_sign, GameState.format_yen(absi(net_v)), GameState.format_yen(int(rep.get("funds", state.funds)))
	], 16, net_col))
	kpi_vb.add_child(c2)

	# KPI 卡 3：球迷支持度與人氣動向
	var fd_v: int = int(rep.get("fan_delta", 0))
	var c3: PanelContainer = PanelContainer.new()
	c3.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.16, 0.34, 0.90), Color(0.42, 0.90, 0.62, 0.92), 2, 8, 12, 8))
	var c3_vb: VBoxContainer = VBoxContainer.new()
	c3_vb.add_theme_constant_override("separation", 4)
	c3.add_child(c3_vb)
	c3_vb.add_child(_make_label("◆ 球會人氣與支持者動向", 15, Color(0.48, 0.96, 0.68, 1.0)))
	c3_vb.add_child(_make_label("支持者總數：%d 人  (本月變動：%+d 人)  |  團隊實力：%s級" % [
		int(rep.get("fans", state.fans)), fd_v, GameState.calc_team_power_grade(state.get_team_power())
	], 15, Color.WHITE))
	kpi_vb.add_child(c3)

	# 視覺化財政收支柱狀圖 ＋ 近 5 場勝負圓徽
	var m_chart: FinanceChartControl = FinanceChartControl.new()
	m_chart.custom_minimum_size = Vector2(0, 108)
	m_chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_chart.set_from_state(state)
	kpi_vb.add_child(m_chart)

	# 底部確認按鈕
	var btn_next: Button = Button.new()
	btn_next.text = "★ 閱畢月度報告・進入下月行程"
	btn_next.custom_minimum_size = Vector2(0, 46)
	_style_tex_button(btn_next, "strip_blue", "strip_crimson", COL_MENU_BLUE, COL_GOLD, 16)
	btn_next.pressed.connect(func() -> void:
		_close_signing_ceremony()
		if on_done.is_valid():
			on_done.call()
	)
	svb.add_child(btn_next)

	SegaUIAnim.fade_slide_control(stage, 0.0, 0.88, 0.30)
	SegaUIAnim.punch_banner(stamp_box, 1.28, 0.36)
	SegaUIAnim.cascade_children(kpi_vb, Vector2.ZERO, 0.08, 0.24)


func _open_incident_modal(inc: Dictionary) -> void:
	if inc.is_empty():
		return
	_play_sfx("whistle")
	var accent_hex: String = String(inc.get("accent", "#f2be42"))
	var accent_col: Color = Color.html(accent_hex) if Color.html_is_valid(accent_hex) else COL_GOLD
	var tag_s: String = String(inc.get("tag", "【球會突發事件】"))
	var title_s: String = String(inc.get("title", "突發事件"))
	var vb: VBoxContainer = _open_modal("%s %s" % [tag_s, title_s], 660.0, 420.0)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 12)
	vb.add_child(top_hb)

	var sec_box: PanelContainer = PanelContainer.new()
	sec_box.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.14, 0.28, 0.88), accent_col, 2, 6, 4, 4))
	sec_box.add_child(_make_3d_portrait("secretary", Vector2(118, 134), true))
	top_hb.add_child(sec_box)

	var desc_vb: VBoxContainer = VBoxContainer.new()
	desc_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	desc_vb.add_theme_constant_override("separation", 6)
	top_hb.add_child(desc_vb)

	var t_lbl: Label = _make_label(title_s, 19, accent_col, HORIZONTAL_ALIGNMENT_LEFT, 2)
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_vb.add_child(t_lbl)

	var d_lbl: Label = _make_label(String(inc.get("desc", "")), 14, Color(0.95, 0.97, 1.0, 1.0))
	d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_vb.add_child(d_lbl)

	var sep_lbl: Label = _make_label("請老闆即時拍板決定：", 14, COL_GOLD)
	vb.add_child(sep_lbl)

	var res_lbl: Label = _make_label("", 15, Color(0.48, 0.98, 0.62, 1.0))
	res_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_lbl.visible = false

	var btn_a: Button = Button.new()
	btn_a.text = "A) " + String(inc.get("choice_a", "採取積極應對"))
	btn_a.custom_minimum_size = Vector2(0, 48)
	_style_link_button(btn_a, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD, Color.WHITE, 14)

	var btn_b: Button = Button.new()
	btn_b.text = "B) " + String(inc.get("choice_b", "採取穩健方案"))
	btn_b.custom_minimum_size = Vector2(0, 48)
	_style_link_button(btn_b, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 14)

	var btn_done: Button = Button.new()
	btn_done.text = "★ 確認結果・返回社長室"
	btn_done.custom_minimum_size = Vector2(0, 44)
	_style_tex_button(btn_done, "strip_crimson", "strip_crimson", COL_OFFICE_CRIMSON, COL_GOLD, 15)
	btn_done.visible = false
	btn_done.pressed.connect(func() -> void:
		_close_modal()
		_refresh_office_screen()
	)

	var pick_fn: Callable = func(choice_i: int) -> void:
		var out: Dictionary = state.resolve_incident(inc, choice_i)
		var pos_ok: bool = bool(out.get("positive", true))
		_play_sfx("coin" if pos_ok else "fail")
		btn_a.visible = false
		btn_b.visible = false
		sep_lbl.text = "★ 決策結果："
		res_lbl.text = String(out.get("summary", "事件已處理。"))
		res_lbl.add_theme_color_override("font_color", Color(0.48, 0.98, 0.62, 1.0) if pos_ok else Color(1.0, 0.54, 0.54, 1.0))
		res_lbl.visible = true
		btn_done.visible = true
		_show_toast(String(out.get("summary", "")))
		_refresh_office_screen()
		SegaUIAnim.punch_banner(res_lbl, 1.14, 0.28)

	btn_a.pressed.connect(func() -> void: pick_fn.call(0))
	btn_b.pressed.connect(func() -> void: pick_fn.call(1))

	vb.add_child(btn_a)
	vb.add_child(btn_b)
	vb.add_child(res_lbl)
	vb.add_child(btn_done)
	SegaUIAnim.punch_banner(t_lbl, 1.18, 0.28)


func _open_modal(
	title_text: String,
	w: float = 540.0,
	h: float = 410.0,
	on_close_cb: Callable = Callable(),
	footer_btn_text: String = "",
	footer_cb: Callable = Callable()
) -> VBoxContainer:
	_clear_container(_modal_layer)
	_modal_layer.visible = true
	var mw: float = minf(w, 860.0)
	var mh: float = minf(h, 476.0)

	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.05, 0.12, 0.60)
	_modal_layer.add_child(dim)

	var win: PanelContainer = PanelContainer.new()
	win.set_anchors_preset(Control.PRESET_CENTER)
	win.offset_left = -mw * 0.5
	win.offset_top = -mh * 0.5
	win.offset_right = mw * 0.5
	win.offset_bottom = mh * 0.5
	win.add_theme_stylebox_override("panel", _make_box(Color(0.07, 0.15, 0.32, 0.96), Color(0.76, 0.86, 0.98, 0.98), 2, 8, 0, 0))
	_modal_layer.add_child(win)

	var ovb: VBoxContainer = VBoxContainer.new()
	ovb.add_theme_constant_override("separation", 0)
	win.add_child(ovb)

	var hdr: PanelContainer = PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", _make_v7_panel("v7_ribbon", Color(0.08, 0.24, 0.56, 0.98), 14, 7))
	ovb.add_child(hdr)
	var hhb: HBoxContainer = HBoxContainer.new()
	hhb.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr.add_child(hhb)
	var tl: Label = _make_label(title_text, 16, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 2)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hhb.add_child(tl)
	var bx: Button = Button.new()
	bx.text = "關閉"
	_style_v7_button(bx, "v7_silver_tab", "v7_pearl", Color(0.08, 0.14, 0.28, 1.0), 12, 10, 3)
	bx.pressed.connect(func() -> void:
		_play_sfx("click")
		if on_close_cb.is_valid():
			on_close_cb.call()
		else:
			_close_modal()
	)
	hhb.add_child(bx)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ovb.add_child(sc)
	var pad: MarginContainer = MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 14)
	pad.add_theme_constant_override("margin_right", 14)
	pad.add_theme_constant_override("margin_top", 12)
	pad.add_theme_constant_override("margin_bottom", 12)
	sc.add_child(pad)

	var body: VBoxContainer = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	pad.add_child(body)

	if footer_btn_text != "":
		var fpad: MarginContainer = MarginContainer.new()
		fpad.add_theme_constant_override("margin_left", 14)
		fpad.add_theme_constant_override("margin_right", 14)
		fpad.add_theme_constant_override("margin_top", 6)
		fpad.add_theme_constant_override("margin_bottom", 12)
		ovb.add_child(fpad)
		var fbtn: Button = Button.new()
		fbtn.text = footer_btn_text
		fbtn.custom_minimum_size = Vector2(0, 48)
		_style_v7_button(fbtn, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 16, 14, 6)
		fbtn.pressed.connect(func() -> void:
			_play_sfx("click")
			if footer_cb.is_valid():
				footer_cb.call()
			else:
				_close_modal()
		)
		fpad.add_child(fbtn)

	SegaUIAnim.fade_slide_control(win, 0.0, 0.90, 0.22)
	return body


func _close_modal() -> void:
	_clear_container(_modal_layer)
	_modal_layer.visible = false


# ==============================================================================
# 11) v7.0 開年主贊助商簽約、開年到期續約談判、半場更衣室喊話 & 盃賽 3D 十二碼大戰！
# ==============================================================================
func _open_new_year_sponsor_modal(on_done: Callable = Callable()) -> void:
	var close_fn: Callable = func() -> void:
		_close_modal()
		_refresh_office_screen()
		if on_done.is_valid():
			on_done.call()

	var vb: VBoxContainer = _open_modal(
		"★ 第 %d 年開年必辦：揀選年度主贊助商" % state.year,
		720.0,
		460.0,
		close_fn
	)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(top_hb)
	top_hb.add_child(_make_3d_portrait("secretary", Vector2(72, 72), true))
	var intro_l: Label = _make_label(
		"秘書 佐藤美咲：\n「新球季正式展開！請代表由以下贊助商之中揀選一間作為本年度主贊助商，簽約後立即預支 30%% 首期簽約金入帳！」",
		14, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1
	)
	intro_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(intro_l)

	var pool: Array[Dictionary] = state.get_available_new_year_sponsors()
	var reg_s: Dictionary = state.get_region_def()
	var sp_mult: float = float(reg_s.get("sponsor_mult", 1.0))
	var ink_dark: Color = Color(0.08, 0.14, 0.28, 1.0)
	var ink_blue: Color = Color(0.08, 0.28, 0.64, 1.0)

	for sd: Dictionary in pool:
		var sid: String = String(sd["id"])
		var ann: int = int(sd.get("annual", 14000))
		var adv_pay: int = int(round(float(ann) * 0.30 * sp_mult))
		var wbon: int = int(sd.get("win_bonus", 350))

		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.96, 0.98, 1.0, 0.98), 12, 8))
		vb.add_child(card)

		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(hb)

		var info_v: VBoxContainer = VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 3)
		hb.add_child(info_v)

		info_v.add_child(_make_label("★ %s  [%s]" % [String(sd["name"]), String(sd.get("min_div", "J2"))], 16, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
		info_v.add_child(_make_label("年費 %s  |  簽約即收首期 +%s  |  勝場獎金 +%s" % [
			GameState.format_yen(ann), GameState.format_yen(adv_pay), GameState.format_yen(wbon)
		], 13, ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
		var dl: Label = _make_label(String(sd.get("desc", "")), 12, Color(0.24, 0.32, 0.44, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_v.add_child(dl)

		var btn_sign: Button = Button.new()
		btn_sign.text = "簽約合作\n+%s" % GameState.format_yen(adv_pay)
		btn_sign.custom_minimum_size = Vector2(138, 56)
		_style_v7_button(btn_sign, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 13, 10, 5)
		btn_sign.pressed.connect(func() -> void:
			var r: Dictionary = state.choose_new_year_sponsor(sid)
			_play_sfx("hikari" if bool(r.get("ok", false)) else "fail")
			_show_toast(String(r.get("msg", "")))
			_close_modal()
			_refresh_office_screen()
			if on_done.is_valid():
				on_done.call()
		)
		hb.add_child(btn_sign)


func _open_new_year_renewals_modal(on_done: Callable = Callable()) -> void:
	if state.pending_renewals.is_empty():
		_close_modal()
		_refresh_office_screen()
		if on_done.is_valid():
			on_done.call()
		return

	var auto_all_fn: Callable = func() -> void:
		state.finish_pending_renewals_auto()
		_play_sfx("coin")
		_show_toast("已完成所有到期球員開年續約手續！")
		_close_modal()
		_refresh_office_screen()
		if on_done.is_valid():
			on_done.call()

	var vb: VBoxContainer = _open_modal(
		"★ 第 %d 年開年續約談判 (%d 位到期球員)" % [state.year, state.pending_renewals.size()],
		780.0,
		466.0,
		func() -> void:
			_close_modal()
			_refresh_office_screen(),
		"★ 一鍵全部照價續約 (2年約)",
		auto_all_fn
	)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(top_hb)
	top_hb.add_child(_make_3d_portrait("secretary", Vector2(68, 68), true))
	var intro_l: Label = _make_label(
		"目前資金：¥%s\n提示：可選擇「照價續約」直接留人、「壓價 -15%%」博取慳薪（約 65%% 成功，失敗經理人會加價），或「和平放行」騰出薪酬空間！" % GameState.format_yen(state.funds),
		13, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1
	)
	intro_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(intro_l)

	var ink_dark: Color = Color(0.08, 0.14, 0.28, 1.0)
	var ink_blue: Color = Color(0.08, 0.28, 0.64, 1.0)

	for i: int in range(state.pending_renewals.size()):
		var req: Dictionary = state.pending_renewals[i] as Dictionary
		var pid: int = int(req["id"])
		var p_full: Dictionary = state.get_player_by_id(pid)
		var old_s: int = int(req.get("old_salary", 700))
		var ask_s: int = int(req.get("ask_salary", 800))

		var row_bg: Color = Color(0.97, 0.99, 1.0, 0.98) if i % 2 == 0 else Color(0.89, 0.94, 0.99, 0.98)
		var row: PanelContainer = PanelContainer.new()
		row.add_theme_stylebox_override("panel", _make_box(row_bg, Color(0.64, 0.74, 0.88), 1, 6, 8, 6))
		vb.add_child(row)

		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(hb)

		hb.add_child(_make_3d_portrait("player", Vector2(40, 40), false, p_full if not p_full.is_empty() else req, state.kit_color))
		hb.add_child(_make_pos_badge(String(req.get("pos", "MF"))))

		var info_v: VBoxContainer = VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 1)
		hb.add_child(info_v)
		info_v.add_child(_make_label("%s  (%d歲・%s級)" % [String(req["name"]), int(req["age"]), GameState.stat_to_grade(int(req["ovr"]))], 14, ink_dark, HORIZONTAL_ALIGNMENT_LEFT, 0))
		info_v.add_child(_make_label("舊薪 %s  ▶  要求年薪 %s" % [GameState.format_yen(old_s), GameState.format_yen(ask_s)], 12, Color(0.72, 0.16, 0.16, 1.0) if ask_s > old_s else ink_blue, HORIZONTAL_ALIGNMENT_LEFT, 0))
		if not p_full.is_empty():
			hb.add_child(_make_dual_atk_def_pillars(p_full, true))

		var b_acc: Button = Button.new()
		b_acc.text = "照價續約"
		_style_v7_button(b_acc, "v7_blue_tab", "v7_ribbon", Color.WHITE, 12, 8, 4)
		b_acc.pressed.connect(func() -> void:
			var r: Dictionary = state.negotiate_renewal(pid, "accept")
			_play_sfx("hikari" if bool(r.get("ok", false)) else "fail")
			_show_toast(String(r.get("msg", "")))
			_open_new_year_renewals_modal(on_done)
		)
		hb.add_child(b_acc)

		var b_bar: Button = Button.new()
		b_bar.text = "壓價(-15%)"
		_style_v7_button(b_bar, "v7_silver_tab", "v7_pearl", ink_dark, 12, 8, 4)
		b_bar.pressed.connect(func() -> void:
			var r: Dictionary = state.negotiate_renewal(pid, "bargain")
			_play_sfx("coin" if bool(r.get("ok", false)) else "fail")
			_show_toast(String(r.get("msg", "")))
			_open_new_year_renewals_modal(on_done)
		)
		hb.add_child(b_bar)

		var b_rel: Button = Button.new()
		b_rel.text = "放行"
		_style_v7_button(b_rel, "v7_hero", "v7_hero_hi", Color.WHITE, 12, 8, 4)
		b_rel.pressed.connect(func() -> void:
			var r: Dictionary = state.negotiate_renewal(pid, "release")
			_play_sfx("click" if bool(r.get("ok", false)) else "fail")
			_show_toast(String(r.get("msg", "")))
			_open_new_year_renewals_modal(on_done)
		)
		hb.add_child(b_rel)


func _open_halftime_talk_modal(my_g: int, opp_g: int) -> void:
	_play_sfx("whistle")
	var default_cb: Callable = func() -> void:
		_close_modal()
		if world_3d != null:
			world_3d.apply_halftime_talk("control")

	var opp_name: String = String(_current_fixture.get("opp_name", "對手"))
	var vb: VBoxContainer = _open_modal(
		"★ 半場更衣室喊話 — HALF TIME (%s %d - %d %s)" % [state.club_name, my_g, opp_g, opp_name],
		660.0,
		410.0,
		default_cb
	)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 12)
	top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(top_hb)
	top_hb.add_child(_make_3d_portrait("coach", Vector2(88, 96), true))
	var sit_msg: String = "上半場我方領先，切忌鬆懈！" if my_g > opp_g else ("上半場落後，係時候激勵士氣全力反撲！" if my_g < opp_g else "雙方半場打成平手，下半場部署將決定勝負！")
	var intro_l: Label = _make_label("領隊 戰術室報告：\n「%s 請老闆作出半場更衣室訓話！」" % sit_msg, 15, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1)
	intro_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(intro_l)

	var choices: Array = [
		{"id": "attack", "skin": "v7_hero", "skin_hi": "v7_hero_hi", "col": Color(1.0, 0.98, 0.88, 1.0), "title": "★ 熱血激勵：全軍壓上反撲！", "desc": "下半場進攻火力大幅飆升，但球員體力消耗加快、後防略見空檔！"},
		{"id": "defend", "skin": "v7_blue_tab", "skin_hi": "v7_ribbon", "col": Color.WHITE, "title": "◆ 鐵血防反：守住防線打突擊！", "desc": "下半場後防壓迫與攔截大幅強化，專心保住勝局並伺機反擊！"},
		{"id": "control", "skin": "v7_silver_tab", "skin_hi": "v7_pearl", "col": Color(0.08, 0.14, 0.28, 1.0), "title": "● 沉著調整：控球節奏＋回復體力！", "desc": "即時為全場正選回復體力，下半場穩健控制中場節奏減少失誤！"},
	]
	for ch_v: Variant in choices:
		var ch: Dictionary = ch_v as Dictionary
		var tid: String = String(ch["id"])
		var btn: Button = Button.new()
		btn.text = "%s\n%s" % [String(ch["title"]), String(ch["desc"])]
		btn.custom_minimum_size = Vector2(0, 62)
		_style_v7_button(btn, String(ch["skin"]), String(ch["skin_hi"]), ch["col"] as Color, 14, 14, 6)
		btn.pressed.connect(func() -> void:
			_play_sfx("hikari")
			_close_modal()
			if world_3d != null:
				world_3d.apply_halftime_talk(tid)
			_show_broadcast_lower_third("★ HALF-TIME TALK — 下半場部署", String(ch["title"]), COL_GOLD, 3.2)
		)
		vb.add_child(btn)


func _open_penalty_shootout_modal(my_g: int, opp_g: int, comp_name: String) -> void:
	_play_sfx("whistle")
	var opp_name: String = String(_current_fixture.get("opp_name", "對手"))
	var pk_state: Dictionary = {
		"my_p": 0,
		"opp_p": 0,
		"my_kicks": 0,
		"opp_kicks": 0,
		"my_log": [],
		"opp_log": [],
		"phase": "shoot", # "shoot" | "save" | "done"
		"msg": "法定時間 %d-%d 打和！進入【%s】緊張刺激 3D 十二碼大戰！請先揀選我方射門方向：" % [my_g, opp_g, comp_name],
	}

	var check_decided: Callable = func() -> bool:
		var mk: int = int(pk_state["my_kicks"])
		var ok: int = int(pk_state["opp_kicks"])
		var mp: int = int(pk_state["my_p"])
		var op: int = int(pk_state["opp_p"])
		if mk <= 5 and ok <= 5:
			var m_rem: int = 5 - mk
			var o_rem: int = 5 - ok
			if mp > op + o_rem or op > mp + m_rem:
				return true
			if mk == 5 and ok == 5 and mp != op:
				return true
			return false
		return mk == ok and mp != op

	var finish_pk: Callable = func() -> void:
		if int(pk_state["my_p"]) == int(pk_state["opp_p"]):
			if randf() < 0.55:
				pk_state["my_p"] = int(pk_state["my_p"]) + 1
			else:
				pk_state["opp_p"] = int(pk_state["opp_p"]) + 1
		var mp_f: int = int(pk_state["my_p"])
		var op_f: int = int(pk_state["opp_p"])
		_close_modal()
		if world_3d != null:
			world_3d.finish_penalty_shootout(mp_f, op_f)

	var render_ref: Array = []
	var render_fn: Callable = func() -> void:
		var vb: VBoxContainer = _open_modal(
			"★ %s 3D 十二碼生死大戰 (PK SHOOTOUT)" % comp_name,
			680.0,
			430.0,
			finish_pk
		)

		var sc_card: PanelContainer = PanelContainer.new()
		sc_card.add_theme_stylebox_override("panel", _make_v7_panel("v7_pearl", Color(0.96, 0.98, 1.0, 0.98), 14, 10))
		vb.add_child(sc_card)
		var sc_vb: VBoxContainer = VBoxContainer.new()
		sc_vb.add_theme_constant_override("separation", 6)
		sc_card.add_child(sc_vb)

		var ink_dark: Color = Color(0.08, 0.14, 0.28, 1.0)
		sc_vb.add_child(_make_label("%s   %d  -  %d   %s" % [state.club_name, int(pk_state["my_p"]), int(pk_state["opp_p"]), opp_name], 26, ink_dark, HORIZONTAL_ALIGNMENT_CENTER, 0))
		var my_dots: String = " ".join(pk_state["my_log"] as Array) if not (pk_state["my_log"] as Array).is_empty() else "準備主射"
		var op_dots: String = " ".join(pk_state["opp_log"] as Array) if not (pk_state["opp_log"] as Array).is_empty() else "準備主射"
		sc_vb.add_child(_make_label("我方紀錄：%s    ｜    對手紀錄：%s" % [my_dots, op_dots], 14, Color(0.08, 0.28, 0.64, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0))

		var msg_l: Label = _make_label(String(pk_state["msg"]), 15, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 2)
		msg_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(msg_l)

		var ph: String = String(pk_state["phase"])
		if ph == "done":
			var won: bool = int(pk_state["my_p"]) > int(pk_state["opp_p"])
			var res_l: Label = _make_label("★ %s 以 %d - %d 勝出十二碼大戰！ ★" % [state.club_name if won else opp_name, int(pk_state["my_p"]), int(pk_state["opp_p"])], 20, COL_GOLD if won else Color(1.0, 0.56, 0.56, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 3)
			vb.add_child(res_l)
			var b_end: Button = Button.new()
			b_end.text = "★ 確認賽果・進入頒獎／賽後結算 ▶"
			b_end.custom_minimum_size = Vector2(0, 52)
			_style_v7_button(b_end, "v7_hero", "v7_hero_hi", Color(1.0, 0.98, 0.90, 1.0), 17, 14, 6)
			b_end.pressed.connect(finish_pk)
			vb.add_child(b_end)
		else:
			var dirs: Array = [
				{"idx": 0, "s_txt": "◀ 勁射左角", "g_txt": "◀ 飛撲左邊"},
				{"idx": 1, "s_txt": "▲ 爆射中路", "g_txt": "▲ 企穩中路"},
				{"idx": 2, "s_txt": "▶ 勁射右角", "g_txt": "▶ 飛撲右邊"},
			]
			var d_hb: HBoxContainer = HBoxContainer.new()
			d_hb.add_theme_constant_override("separation", 10)
			vb.add_child(d_hb)
			for dv: Variant in dirs:
				var dd: Dictionary = dv as Dictionary
				var di: int = int(dd["idx"])
				var db: Button = Button.new()
				db.text = String(dd["s_txt"]) if ph == "shoot" else String(dd["g_txt"])
				db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				db.custom_minimum_size = Vector2(0, 62)
				_style_v7_button(db, "v7_hero" if ph == "shoot" else "v7_blue_tab", "v7_hero_hi" if ph == "shoot" else "v7_ribbon", Color.WHITE, 16, 10, 6)
				db.pressed.connect(func() -> void:
					var ai_dir: int = randi() % 3
					if ph == "shoot":
						var scored: bool = (di != ai_dir) or (randf() < 0.36)
						pk_state["my_kicks"] = int(pk_state["my_kicks"]) + 1
						if scored:
							pk_state["my_p"] = int(pk_state["my_p"]) + 1
							(pk_state["my_log"] as Array).append("●")
							pk_state["msg"] = "★ GOAL!! 我方第 %d 輪冷靜射入！輪到我方門將防守，請揀選撲救方向：" % int(pk_state["my_kicks"])
						else:
							(pk_state["my_log"] as Array).append("×")
							pk_state["msg"] = "可惜！對方門將捉到路撲出！輪到我方門將防守，請揀選撲救方向："
						if world_3d != null:
							world_3d.trigger_penalty_kick_visual(true, scored, di)
						pk_state["phase"] = "done" if check_decided.call() else "save"
					else:
						var saved: bool = (di == ai_dir and randf() < 0.72) or (randf() < 0.14)
						var opp_scored: bool = not saved
						pk_state["opp_kicks"] = int(pk_state["opp_kicks"]) + 1
						if opp_scored:
							pk_state["opp_p"] = int(pk_state["opp_p"]) + 1
							(pk_state["opp_log"] as Array).append("●")
							pk_state["msg"] = "對手第 %d 輪射入！輪到我方主射，請揀選射門方向：" % int(pk_state["opp_kicks"])
						else:
							(pk_state["opp_log"] as Array).append("×")
							pk_state["msg"] = "★ 神救!! 我方門將飛身單手托出！輪到我方主射，請揀選射門方向："
						if world_3d != null:
							world_3d.trigger_penalty_kick_visual(false, opp_scored, ai_dir)
						pk_state["phase"] = "done" if check_decided.call() else "shoot"
					(render_ref[0] as Callable).call()
				)
				d_hb.add_child(db)

			var b_auto: Button = Button.new()
			b_auto.text = "» 一鍵自動完成十二碼互射"
			b_auto.custom_minimum_size = Vector2(0, 38)
			_style_v7_button(b_auto, "v7_silver_tab", "v7_pearl", Color(0.08, 0.14, 0.28, 1.0), 13, 10, 4)
			b_auto.pressed.connect(func() -> void:
				while not check_decided.call():
					if String(pk_state["phase"]) == "shoot":
						pk_state["my_kicks"] = int(pk_state["my_kicks"]) + 1
						if randf() < 0.76:
							pk_state["my_p"] = int(pk_state["my_p"]) + 1
							(pk_state["my_log"] as Array).append("●")
						else:
							(pk_state["my_log"] as Array).append("×")
						pk_state["phase"] = "save"
					else:
						pk_state["opp_kicks"] = int(pk_state["opp_kicks"]) + 1
						if randf() < 0.72:
							pk_state["opp_p"] = int(pk_state["opp_p"]) + 1
							(pk_state["opp_log"] as Array).append("●")
						else:
							(pk_state["opp_log"] as Array).append("×")
						pk_state["phase"] = "shoot"
				pk_state["phase"] = "done"
				pk_state["msg"] = "十二碼大戰結果出爐！"
				(render_ref[0] as Callable).call()
			)
			vb.add_child(b_auto)

	render_ref.append(render_fn)
	render_fn.call()

