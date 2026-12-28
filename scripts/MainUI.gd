extends CanvasLayer
class_name MainUI

## Authentic SEGA 2002 PC Beveled UI for 創造球會特大號 2002 加強版
## - Bundled hk_arcade_bold.otf (0 missing glyphs, 0 color emojis for iPhone Xogot!)
## - Automatic iPhone Safe Area top inset
## - Interactive Aerial Clubhouse Hub + Secretary Dialogue + 12-Month Calendar
## - 6 Full Management Tabs + 3-Round Salary Negotiation Modal + Live 3D Stadium Match Overlay

var state: GameState
var audio: AudioSFX
var match_view: Match3DView

var _root: Control
var _safe_top: int = 20
var _current_tab: String = "hub"
var _selected_squad_idx: int = -1

# Top-level screen containers
var _title_panel: Control
var _game_vbox: VBoxContainer
var _content_scroll: ScrollContainer
var _content_box: VBoxContainer

# Title inputs
var _inp_club_name: LineEdit
var _inp_hometown: OptionButton
var _inp_kit_color: OptionButton
var _inp_edit_name: LineEdit
var _inp_edit_pos: OptionButton
var _inp_edit_growth: OptionButton
var _btn_load_save: Button

# Top bar labels
var _lbl_club: Label
var _lbl_div: Label
var _lbl_sub: Label
var _lbl_date: Label
var _lbl_funds: Label
var _lbl_fans: Label
var _btn_sfx: Button
var _tab_buttons: Dictionary = {}

# Generic Modal & Toast
var _modal_bg: ColorRect
var _modal_body: VBoxContainer
var _modal_title: Label
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_ttl: float = 0.0

# 3D Match Overlay
var _match_bg: ColorRect
var _m_comp_lbl: Label
var _m_home_lbl: Label
var _m_away_lbl: Label
var _m_score_lbl: Label
var _m_clock_lbl: Label
var _m_att_lbl: Label
var _m_scorers_lbl: Label
var _m_comm_tag: Label
var _m_comm_lbl: Label
var _m_hikari_panel: PanelContainer
var _m_hikari_title: Label
var _m_hikari_sub: Label
var _m_hikari_ttl: float = 0.0
var _m_controls_box: VBoxContainer
var _m_sub_box: VBoxContainer
var _m_result_box: VBoxContainer
var _m_btn_sub: Button
var _m_spd_btns: Dictionary = {}
var _m_ment_btns: Dictionary = {}
var _m_active_fix: Dictionary = {}
var _m_current_speed: int = 2
var _m_current_ment: String = "balanced"

# Cached Textures
var _tex_clubhouse: Texture2D
var _tex_secretary: Texture2D
var _tex_coach: Texture2D

# Colors (Authentic Sega 2002 Navy / Silver / Gold / Emerald)
const COL_NAVY := Color(0.05, 0.14, 0.34, 1.0)
const COL_BLUE := Color(0.11, 0.31, 0.65, 1.0)
const COL_SKY := Color(0.17, 0.44, 0.84, 1.0)
const COL_GOLD := Color(0.96, 0.72, 0.04, 1.0)
const COL_GOLD_DARK := Color(0.70, 0.47, 0.0, 1.0)
const COL_BG := Color(0.84, 0.90, 0.98, 1.0)
const COL_PANEL := Color(0.96, 0.98, 1.0, 1.0)
const COL_PANEL_ALT := Color(0.89, 0.94, 1.0, 1.0)
const COL_BORDER := Color(0.45, 0.62, 0.86, 1.0)
const COL_TEXT := Color(0.06, 0.12, 0.25, 1.0)
const COL_MUTED := Color(0.28, 0.38, 0.54, 1.0)
const COL_GREEN := Color(0.09, 0.52, 0.24, 1.0)
const COL_RED := Color(0.80, 0.14, 0.16, 1.0)


func setup(p_state: GameState, p_audio: AudioSFX) -> void:
	state = p_state
	audio = p_audio
	_safe_top = _compute_safe_top()
	_load_textures()
	_build_root_ui()
	_build_title_screen()
	_build_game_shell()
	_build_generic_modal()
	_build_match_overlay()
	_build_toast()
	_show_title_screen()


func _compute_safe_top() -> int:
	var is_mobile := DisplayServer.is_touchscreen_available() or OS.has_feature("mobile") or OS.has_feature("ios") or OS.has_feature("android")
	var min_pad := 28 if is_mobile else 10
	var safe := DisplayServer.get_display_safe_area()
	var win_sz := DisplayServer.window_get_size()
	var vp := get_viewport()
	if win_sz.y > 0 and vp != null:
		var vp_h := vp.get_visible_rect().size.y
		if vp_h > 0.0 and safe.position.y > 0:
			var scaled := int(round(float(safe.position.y) * (vp_h / float(win_sz.y))))
			return clampi(maxi(min_pad, scaled), min_pad, 96)
	return min_pad


func _load_textures() -> void:
	if ResourceLoader.exists("res://assets/textures/clubhouse_hub.jpg"):
		_tex_clubhouse = load("res://assets/textures/clubhouse_hub.jpg") as Texture2D
	if ResourceLoader.exists("res://assets/textures/secretary.jpg"):
		_tex_secretary = load("res://assets/textures/secretary.jpg") as Texture2D
	if ResourceLoader.exists("res://assets/textures/coach.jpg"):
		_tex_coach = load("res://assets/textures/coach.jpg") as Texture2D


func _make_box(bg: Color, border: Color, radius: int = 8, bw: int = 2, pad_x: int = 10, pad_y: int = 7) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _style_btn(btn: Button, bg: Color, border: Color, txt_col: Color = Color.WHITE, font_sz: int = 16) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", txt_col)
	btn.add_theme_color_override("font_pressed_color", txt_col)
	btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.60, 0.68))
	btn.add_theme_stylebox_override("normal", _make_box(bg, border, 7, 2, 10, 7))
	btn.add_theme_stylebox_override("hover", _make_box(bg.lightened(0.08), border, 7, 2, 10, 7))
	btn.add_theme_stylebox_override("pressed", _make_box(bg.darkened(0.10), COL_GOLD, 7, 2, 10, 7))
	btn.add_theme_stylebox_override("disabled", _make_box(Color(0.75, 0.80, 0.86), Color(0.60, 0.66, 0.75), 7, 1, 10, 7))


func _make_lbl(txt: String, sz: int = 16, col: Color = COL_TEXT, wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _make_sega_window(title_text: String, right_text: String = "") -> Dictionary:
	var outer := PanelContainer.new()
	outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer.add_theme_stylebox_override("panel", _make_box(COL_PANEL, COL_BORDER, 9, 2, 0, 0))

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 0)
	outer.add_child(vbox)

	var head := PanelContainer.new()
	head.add_theme_stylebox_override("panel", _make_box(COL_BLUE, COL_NAVY, 7, 1, 12, 7))
	vbox.add_child(head)

	var hrow := HBoxContainer.new()
	head.add_child(hrow)
	var tl := _make_lbl(title_text, 16, Color.WHITE)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hrow.add_child(tl)
	if right_text != "":
		hrow.add_child(_make_lbl(right_text, 14, COL_GOLD))

	var body_pad := MarginContainer.new()
	body_pad.add_theme_constant_override("margin_left", 10)
	body_pad.add_theme_constant_override("margin_right", 10)
	body_pad.add_theme_constant_override("margin_top", 10)
	body_pad.add_theme_constant_override("margin_bottom", 10)
	vbox.add_child(body_pad)

	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	body_pad.add_child(body)

	return {"panel": outer, "body": body, "head_row": hrow}


func _pos_color(pos: String) -> Color:
	if pos == "FW":
		return Color(0.84, 0.16, 0.18)
	if pos == "MF":
		return Color(0.10, 0.60, 0.28)
	if pos == "DF":
		return Color(0.14, 0.39, 0.88)
	return Color(0.76, 0.54, 0.04)


func _build_root_ui() -> void:
	layer = 5
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if ResourceLoader.exists("res://assets/fonts/hk_arcade_bold.otf"):
		var f := load("res://assets/fonts/hk_arcade_bold.otf") as Font
		if f != null:
			var th := Theme.new()
			th.default_font = f
			th.default_font_size = 16
			_root.theme = th
	add_child(_root)

	var bg := ColorRect.new()
	bg.color = COL_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)


# ==============================================================================
# TITLE / NEW CLUB CREATION SCREEN
# ==============================================================================
func _build_title_screen() -> void:
	_title_panel = Control.new()
	_title_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_title_panel)

	var bg := ColorRect.new()
	bg.color = COL_NAVY
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_panel.add_child(bg)

	var sc := ScrollContainer.new()
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.offset_top = _safe_top
	sc.offset_left = 14
	sc.offset_right = -14
	sc.offset_bottom = -14
	_title_panel.add_child(sc)

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _make_box(COL_PANEL, COL_GOLD, 12, 3, 14, 14))
	sc.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	# Hero banner image
	if _tex_clubhouse != null:
		var tr := TextureRect.new()
		tr.texture = _tex_clubhouse
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size = Vector2(0, 220)
		vb.add_child(tr)

	vb.add_child(_make_lbl("SEGA 創造球會特大號 2002 加強版", 26, COL_NAVY, true))
	vb.add_child(_make_lbl("Godot 4.3 3D 球場還原版 · J2 升班 J1 · 連攜線 · 海外留學 · 3 回合年俸交涉 · 4 倍速光之演出", 15, COL_BLUE, true))

	# Form fields
	vb.add_child(_make_lbl("球會名稱", 15, COL_NAVY))
	_inp_club_name = LineEdit.new()
	_inp_club_name.text = "九龍聯隊 FC"
	_inp_club_name.max_length = 16
	vb.add_child(_inp_club_name)

	vb.add_child(_make_lbl("主場城市", 15, COL_NAVY))
	_inp_hometown = OptionButton.new()
	for h in ["香港九龍", "橫濱市", "大阪市", "札幌市", "福岡市"]:
		_inp_hometown.add_item(h)
	vb.add_child(_inp_hometown)

	vb.add_child(_make_lbl("球衣主色", 15, COL_NAVY))
	_inp_kit_color = OptionButton.new()
	_inp_kit_color.add_item("經典藍白 (SEGA Blue)")
	_inp_kit_color.add_item("熱血紅黑 (Crimson)")
	_inp_kit_color.add_item("翠綠白衫 (Emerald)")
	_inp_kit_color.add_item("烈焰橙黑 (Orange)")
	_inp_kit_color.add_item("黃金黑間 (Gold)")
	vb.add_child(_inp_kit_color)

	vb.add_child(_make_lbl("自創分身球員姓名（留空不設分身）", 15, COL_NAVY))
	_inp_edit_name = LineEdit.new()
	_inp_edit_name.text = "阿傑"
	_inp_edit_name.max_length = 10
	vb.add_child(_inp_edit_name)

	var edit_row := HBoxContainer.new()
	edit_row.add_theme_constant_override("separation", 8)
	vb.add_child(edit_row)

	_inp_edit_pos = OptionButton.new()
	_inp_edit_pos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for p in ["FW", "MF", "DF", "GK"]:
		_inp_edit_pos.add_item("位置: " + p)
	edit_row.add_child(_inp_edit_pos)

	_inp_edit_growth = OptionButton.new()
	_inp_edit_growth.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for g in ["普通", "早熟", "晚成"]:
		_inp_edit_growth.add_item("成長: " + g)
	edit_row.add_child(_inp_edit_growth)

	_btn_load_save = Button.new()
	_btn_load_save.text = "★ 繼續上次球會存檔"
	_style_btn(_btn_load_save, COL_GOLD, COL_GOLD_DARK, Color(0.12, 0.08, 0.0), 18)
	_btn_load_save.pressed.connect(_on_load_save_pressed)
	vb.add_child(_btn_load_save)

	var btn_start := Button.new()
	btn_start.text = "▶ 創立新球會 · 進軍 J2 聯賽！"
	_style_btn(btn_start, COL_GREEN, Color(0.55, 0.92, 0.65), Color.WHITE, 19)
	btn_start.custom_minimum_size = Vector2(0, 52)
	btn_start.pressed.connect(_on_start_new_pressed)
	vb.add_child(btn_start)


func _show_title_screen() -> void:
	_title_panel.visible = true
	_game_vbox.visible = false
	_btn_load_save.visible = GameState.has_save_file()


func _on_load_save_pressed() -> void:
	if state.load_from_disk():
		audio.play("coin")
		_title_panel.visible = false
		_game_vbox.visible = true
		_current_tab = "hub"
		refresh_all()


func _on_start_new_pressed() -> void:
	audio.play("goal")
	var hex_list := ["#1d4ed8", "#dc2626", "#15803d", "#ea580c", "#ca8a04"]
	var pos_list := ["FW", "MF", "DF", "GK"]
	var gro_list := ["普通", "早熟", "晚成"]
	var cname := _inp_club_name.text.strip_edges()
	if cname == "":
		cname = "九龍聯隊 FC"
	state.init_new_game(
		cname,
		_inp_hometown.get_item_text(_inp_hometown.selected),
		hex_list[clampi(_inp_kit_color.selected, 0, hex_list.size() - 1)],
		_inp_edit_name.text.strip_edges(),
		pos_list[clampi(_inp_edit_pos.selected, 0, 3)],
		gro_list[clampi(_inp_edit_growth.selected, 0, 2)]
	)
	state.save_to_disk()
	_title_panel.visible = false
	_game_vbox.visible = true
	_current_tab = "hub"
	refresh_all()


# ==============================================================================
# MAIN GAME SHELL (TOP RIBBON + 6-TAB NAV + SCROLLABLE VIEWPORT)
# ==============================================================================
func _build_game_shell() -> void:
	_game_vbox = VBoxContainer.new()
	_game_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_game_vbox.offset_top = _safe_top
	_game_vbox.add_theme_constant_override("separation", 0)
	_game_vbox.visible = false
	_root.add_child(_game_vbox)

	# 1. Classic Sega Metallic Top Ribbon
	var top_bar := PanelContainer.new()
	top_bar.add_theme_stylebox_override("panel", _make_box(COL_NAVY, COL_GOLD, 0, 2, 10, 8))
	_game_vbox.add_child(top_bar)

	var top_v := VBoxContainer.new()
	top_v.add_theme_constant_override("separation", 5)
	top_bar.add_child(top_v)

	var r1 := HBoxContainer.new()
	r1.add_theme_constant_override("separation", 8)
	top_v.add_child(r1)

	_lbl_club = _make_lbl("九龍聯隊 FC", 19, Color.WHITE)
	r1.add_child(_lbl_club)

	_lbl_div = _make_lbl("J2", 14, Color(0.1, 0.06, 0.0))
	var div_wrap := PanelContainer.new()
	div_wrap.add_theme_stylebox_override("panel", _make_box(COL_GOLD, Color.WHITE, 5, 1, 7, 2))
	div_wrap.add_child(_lbl_div)
	r1.add_child(div_wrap)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r1.add_child(sp)

	_lbl_date = _make_lbl("第 1 年 3 月 前半", 16, COL_GOLD)
	r1.add_child(_lbl_date)

	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 8)
	top_v.add_child(r2)

	_lbl_sub = _make_lbl("戰力 55 · 第 1 名", 14, Color(0.70, 0.84, 1.0))
	_lbl_sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r2.add_child(_lbl_sub)

	_lbl_funds = _make_lbl("資金 3億5,000萬円", 15, COL_GOLD)
	r2.add_child(_lbl_funds)

	_lbl_fans = _make_lbl("球迷 9,500", 14, Color(0.85, 0.95, 1.0))
	r2.add_child(_lbl_fans)

	_btn_sfx = Button.new()
	_btn_sfx.text = "音效:開"
	_style_btn(_btn_sfx, COL_BLUE, COL_BORDER, Color.WHITE, 13)
	_btn_sfx.pressed.connect(func():
		audio.enabled = not audio.enabled
		_btn_sfx.text = "音效:開" if audio.enabled else "音效:關"
	)
	r2.add_child(_btn_sfx)

	var btn_save := Button.new()
	btn_save.text = "存檔"
	_style_btn(btn_save, COL_BLUE, COL_BORDER, Color.WHITE, 13)
	btn_save.pressed.connect(func():
		state.save_to_disk()
		audio.play("coin")
		show_toast("球會進度已存檔！")
	)
	r2.add_child(btn_save)

	# 2. Classic 6-Tab Sega Command Bar (2 rows of 3 on portrait mobile!)
	var nav_panel := PanelContainer.new()
	nav_panel.add_theme_stylebox_override("panel", _make_box(Color(0.78, 0.86, 0.97), COL_BORDER, 0, 1, 6, 6))
	_game_vbox.add_child(nav_panel)

	var nav_grid := GridContainer.new()
	nav_grid.columns = 3
	nav_grid.add_theme_constant_override("h_separation", 6)
	nav_grid.add_theme_constant_override("v_separation", 5)
	nav_panel.add_child(nav_grid)

	var tabs := [
		["hub", "大本營"],
		["squad", "陣型連攜"],
		["training", "練習留學"],
		["scout", "球探交涉"],
		["club", "設施經營"],
		["league", "聯賽數據"],
	]
	for t in tabs:
		var t_id: String = t[0]
		var t_name: String = t[1]
		var b := Button.new()
		b.text = t_name
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_btn(b, COL_PANEL, COL_BORDER, COL_NAVY, 15)
		b.pressed.connect(func():
			audio.play("click")
			_current_tab = t_id
			_selected_squad_idx = -1
			refresh_all()
		)
		nav_grid.add_child(b)
		_tab_buttons[t_id] = b

	# 3. Scrollable Main Content Viewport
	_content_scroll = ScrollContainer.new()
	_content_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_game_vbox.add_child(_content_scroll)

	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 10)
	pad.add_theme_constant_override("margin_right", 10)
	pad.add_theme_constant_override("margin_top", 10)
	pad.add_theme_constant_override("margin_bottom", 18)
	_content_scroll.add_child(pad)

	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 10)
	pad.add_child(_content_box)


func refresh_all() -> void:
	_lbl_club.text = state.club_name
	_lbl_div.text = state.division
	_lbl_sub.text = "%s · 戰力 %d · 第 %d 名" % [state.hometown, state.get_team_power(), state.get_player_rank()]
	_lbl_date.text = "第 %d 年 %d 月 %s" % [state.year, state.month, "前半" if state.half == 0 else "後半"]
	_lbl_funds.text = GameState.format_yen(state.funds)
	_lbl_fans.text = "球迷 %d" % state.fans

	for tid in _tab_buttons.keys():
		var btn: Button = _tab_buttons[tid]
		if tid == _current_tab:
			_style_btn(btn, COL_BLUE, COL_GOLD, Color.WHITE, 15)
		else:
			_style_btn(btn, COL_PANEL, COL_BORDER, COL_NAVY, 15)

	for c in _content_box.get_children():
		c.queue_free()

	if _current_tab == "hub":
		_render_hub()
	elif _current_tab == "squad":
		_render_squad()
	elif _current_tab == "training":
		_render_training()
	elif _current_tab == "scout":
		_render_scout()
	elif _current_tab == "club":
		_render_club()
	elif _current_tab == "league":
		_render_league()


# ==============================================================================
# TAB 1: CLUBHOUSE HUB (AERIAL COMPLEX + SECRETARY + CALENDAR)
# ==============================================================================
func _render_hub() -> void:
	var cur_fix := state.get_current_fixture()
	var next_fix := state.get_next_fixture()
	var is_match_day := not cur_fix.is_empty()

	# Aerial Clubhouse Interactive Map Panel
	var hub_panel := PanelContainer.new()
	hub_panel.add_theme_stylebox_override("panel", _make_box(COL_NAVY, COL_BLUE, 10, 2, 0, 0))
	hub_panel.custom_minimum_size = Vector2(0, 310)
	_content_box.add_child(hub_panel)

	var hub_ctrl := Control.new()
	hub_ctrl.custom_minimum_size = Vector2(0, 310)
	hub_panel.add_child(hub_ctrl)

	if _tex_clubhouse != null:
		var tr := TextureRect.new()
		tr.texture = _tex_clubhouse
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		hub_ctrl.add_child(tr)

	# Stadium & Turf Info Badge (top-left)
	var stad_def: Dictionary = GameState.FACILITIES_DEF[0]
	var turf_def: Dictionary = GameState.FACILITIES_DEF[1]
	var info_p := PanelContainer.new()
	info_p.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.11, 0.28, 0.88), COL_BORDER, 7, 1, 8, 5))
	info_p.position = Vector2(8, 8)
	hub_ctrl.add_child(info_p)
	var info_v := VBoxContainer.new()
	info_p.add_child(info_v)
	info_v.add_child(_make_lbl(str(stad_def["levels"][int(state.facilities.get("stadium", 0))]), 14, COL_GOLD))
	info_v.add_child(_make_lbl("%s · 連攜 %.0f" % [str(turf_def["levels"][int(state.facilities.get("turf", 0))]), state.get_avg_starter_chem()], 13, Color.WHITE))

	# Interactive Building Hotspot Buttons positioned across the complex
	var hotspots := [
		["會所經營", "club", Vector2(0.06, 0.36)],
		["練習・留學", "training", Vector2(0.38, 0.62)],
		["球場擴建", "club", Vector2(0.68, 0.28)],
		["陣型連攜", "squad", Vector2(0.14, 0.78)],
		["球探交涉", "scout", Vector2(0.66, 0.76)],
	]
	for hs in hotspots:
		var b := Button.new()
		b.text = "● " + str(hs[0])
		_style_btn(b, Color(0.06, 0.20, 0.48, 0.92), COL_GOLD, Color.WHITE, 14)
		var anc: Vector2 = hs[2]
		b.anchor_left = anc.x
		b.anchor_top = anc.y
		b.anchor_right = anc.x
		b.anchor_bottom = anc.y
		var target_tab: String = hs[1]
		b.pressed.connect(func():
			audio.play("click")
			_current_tab = target_tab
			refresh_all()
		)
		hub_ctrl.add_child(b)

	# Secretary Dialogue Box + BIG Proceed / Match Kickoff Button
	var sec_panel := PanelContainer.new()
	sec_panel.add_theme_stylebox_override("panel", _make_box(COL_PANEL, COL_BLUE, 10, 2, 10, 10))
	_content_box.add_child(sec_panel)

	var sec_v := VBoxContainer.new()
	sec_v.add_theme_constant_override("separation", 10)
	sec_panel.add_child(sec_v)

	var sec_row := HBoxContainer.new()
	sec_row.add_theme_constant_override("separation", 10)
	sec_v.add_child(sec_row)

	if _tex_secretary != null:
		var st := TextureRect.new()
		st.texture = _tex_secretary
		st.custom_minimum_size = Vector2(84, 84)
		st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		sec_row.add_child(st)

	var sec_txt_v := VBoxContainer.new()
	sec_txt_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sec_row.add_child(sec_txt_v)
	sec_txt_v.add_child(_make_lbl("秘書・結衣（球會事務報告）", 14, COL_BLUE))
	sec_txt_v.add_child(_make_lbl(state.secretary_msg, 15, COL_TEXT, true))

	var btn_go := Button.new()
	if is_match_day:
		var is_h: bool = bool(cur_fix.get("is_home", cur_fix.get("home", true)))
		btn_go.text = "★ 比賽開始！ %s vs %s (%s)" % [str(cur_fix.get("comp", "聯賽")), str(cur_fix.get("opp_name", "對手")), "主場" if is_h else "客場"]
		_style_btn(btn_go, COL_RED, COL_GOLD, Color.WHITE, 18)
	else:
		var next_hint := "進入下一半月 · 執行訓練"
		if not next_fix.is_empty():
			next_hint = "下場: %d月%s vs %s" % [int(next_fix["month"]), "前" if int(next_fix["half"]) == 0 else "後", str(next_fix["opp_name"])]
		btn_go.text = "▶ 進行 (%s)" % next_hint
		_style_btn(btn_go, COL_GREEN, Color(0.58, 0.94, 0.68), Color.WHITE, 18)
	btn_go.custom_minimum_size = Vector2(0, 54)
	btn_go.pressed.connect(_on_proceed_pressed)
	sec_v.add_child(btn_go)

	# 12-Month Calendar Grid (6 x 2 crisp cells)
	var cal_win := _make_sega_window("第 %d 年年度行事曆（一年 24 回合）" % state.year, "贊助: " + str(state.sponsor.get("name", "")))
	_content_box.add_child(cal_win["panel"])
	var cal_grid := GridContainer.new()
	cal_grid.columns = 6
	cal_grid.add_theme_constant_override("h_separation", 5)
	cal_grid.add_theme_constant_override("v_separation", 5)
	cal_win["body"].add_child(cal_grid)

	var ev_names := ["集訓", "備戰", "開幕", "聯賽", "聯盃", "聯賽", "夏訓", "後半", "聯盃", "衝刺", "決戰", "決算"]
	for m in range(1, 13):
		var is_now := (m == state.month)
		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_stylebox_override("panel", _make_box(COL_GOLD if is_now else COL_PANEL_ALT, COL_GOLD_DARK if is_now else COL_BORDER, 6, 1, 4, 4))
		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cell.add_child(cv)
		var ml := _make_lbl("%d月" % m, 14, COL_NAVY)
		ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(ml)
		var el := _make_lbl(ev_names[m - 1], 12, COL_TEXT if is_now else COL_MUTED)
		el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(el)
		cal_grid.add_child(cell)


# ==============================================================================
# TAB 2: SQUAD, FORMATION BOARD & CHEMISTRY LINKS
# ==============================================================================
func _render_squad() -> void:
	var form_win := _make_sega_window("正選陣型與連攜線（點兩名球員對調）", "平均連攜 %.0f" % state.get_avg_starter_chem())
	_content_box.add_child(form_win["panel"])

	var ctrl_row := HBoxContainer.new()
	ctrl_row.add_theme_constant_override("separation", 8)
	form_win["body"].add_child(ctrl_row)

	var f_opt := OptionButton.new()
	f_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var forms := ["4-4-2", "3-5-2", "4-3-3", "4-5-1"]
	for i in range(forms.size()):
		f_opt.add_item("陣型: " + forms[i])
		if forms[i] == state.formation:
			f_opt.selected = i
	f_opt.item_selected.connect(func(idx: int):
		audio.play("click")
		state.formation = forms[idx]
		_selected_squad_idx = -1
		refresh_all()
	)
	ctrl_row.add_child(f_opt)

	var btn_auto := Button.new()
	btn_auto.text = "★ 一鍵最強正選"
	_style_btn(btn_auto, COL_GOLD, COL_GOLD_DARK, COL_NAVY, 15)
	btn_auto.pressed.connect(func():
		audio.play("coin")
		state.auto_pick_best_xi()
		_selected_squad_idx = -1
		show_toast("已自動派出最強 11 人！")
		refresh_all()
	)
	ctrl_row.add_child(btn_auto)

	var board := FormationBoardControl.new()
	board.custom_minimum_size = Vector2(0, 310)
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var starters: Array = state.squad.slice(0, mini(11, state.squad.size()))
	board.set_board_data(state.formation, starters, _selected_squad_idx)
	board.slot_clicked.connect(_on_squad_slot_clicked)
	form_win["body"].add_child(board)

	form_win["body"].add_child(_make_lbl("連攜線：白線(陌生) → 黃線(普通) → 橙線(默契) → 紅粗線(黃金連攜，易出光之演出！)", 13, COL_MUTED, true))

	# Coach Tactics Card
	var coach_win := _make_sega_window("監督戰術設定（監督・武田）", "球隊戰力 %d" % state.get_team_power())
	_content_box.add_child(coach_win["panel"])
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 10)
	coach_win["body"].add_child(crow)
	if _tex_coach != null:
		var ct := TextureRect.new()
		ct.texture = _tex_coach
		ct.custom_minimum_size = Vector2(72, 72)
		ct.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ct.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		crow.add_child(ct)

	var cv := VBoxContainer.new()
	cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cv.add_theme_constant_override("separation", 6)
	crow.add_child(cv)

	var m_opt := OptionButton.new()
	var m_vals := ["attack", "balanced", "defend"]
	var m_lbls := ["攻守: 全力進攻", "攻守: 攻守平衡", "攻守: 防守反擊"]
	for i in range(3):
		m_opt.add_item(m_lbls[i])
		if m_vals[i] == state.mentality:
			m_opt.selected = i
	m_opt.item_selected.connect(func(idx: int):
		audio.play("click")
		state.mentality = m_vals[idx]
	)
	cv.add_child(m_opt)

	var p_opt := OptionButton.new()
	var p_vals := ["high", "medium", "low"]
	var p_lbls := ["逼搶: 高位壓迫", "逼搶: 中場攔截", "逼搶: 退守禁區"]
	for i in range(3):
		p_opt.add_item(p_lbls[i])
		if p_vals[i] == state.press:
			p_opt.selected = i
	p_opt.item_selected.connect(func(idx: int):
		audio.play("click")
		state.press = p_vals[idx]
	)
	cv.add_child(p_opt)

	# Full Squad List
	var list_win := _make_sega_window("全隊登錄名單（%d / 22 人）" % state.squad.size(), "點兩行可換位")
	_content_box.add_child(list_win["panel"])
	for i in range(state.squad.size()):
		var p: Dictionary = state.squad[i]
		var ovr := GameState.calc_overall(p)
		var is_sel := (i == _selected_squad_idx)
		var row_bg := Color(1.0, 0.95, 0.76) if is_sel else (COL_PANEL if i % 2 == 0 else COL_PANEL_ALT)
		var rp := PanelContainer.new()
		rp.add_theme_stylebox_override("panel", _make_box(row_bg, COL_GOLD if is_sel else COL_BORDER, 6, 1, 8, 6))
		list_win["body"].add_child(rp)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 7)
		rp.add_child(hb)

		var seat := "正%02d" % (i + 1) if i < 11 else "後備"
		hb.add_child(_make_lbl(seat, 13, COL_GREEN if i < 11 else COL_MUTED))

		var pos_lbl := _make_lbl(str(p["pos"]), 13, Color.WHITE)
		var pos_p := PanelContainer.new()
		pos_p.add_theme_stylebox_override("panel", _make_box(_pos_color(str(p["pos"])), Color.WHITE, 4, 1, 6, 2))
		pos_p.add_child(pos_lbl)
		hb.add_child(pos_p)

		var st_txt := ""
		if int(p.get("study_left", 0)) > 0:
			st_txt = "[留學%d]" % int(p["study_left"])
		elif int(p.get("injured_left", 0)) > 0:
			st_txt = "[傷%d]" % int(p["injured_left"])
		else:
			st_txt = "%s 疲%d%%" % [GameState.get_cond_tag(int(p.get("cond", 70))), int(p.get("fatigue", 0))]

		var btn_swap := Button.new()
		btn_swap.text = "%s (%d歲) 戰%d · %s" % [str(p["name"]), int(p["age"]), ovr, st_txt]
		btn_swap.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn_swap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_btn(btn_swap, row_bg, Color(0, 0, 0, 0), COL_TEXT, 14)
		var idx_capture := i
		btn_swap.pressed.connect(func(): _on_squad_slot_clicked(idx_capture))
		hb.add_child(btn_swap)

		var btn_det := Button.new()
		btn_det.text = "能力"
		_style_btn(btn_det, COL_SKY, COL_BLUE, Color.WHITE, 13)
		var pid_capture := int(p["id"])
		btn_det.pressed.connect(func():
			audio.play("click")
			_open_player_modal(pid_capture)
		)
		hb.add_child(btn_det)


func _on_squad_slot_clicked(idx: int) -> void:
	audio.play("click")
	if _selected_squad_idx < 0:
		_selected_squad_idx = idx
		refresh_all()
	elif _selected_squad_idx == idx:
		_selected_squad_idx = -1
		refresh_all()
	else:
		state.swap_squad(_selected_squad_idx, idx)
		_selected_squad_idx = -1
		show_toast("已對調球員位置！")
		refresh_all()


# ==============================================================================
# TAB 3: TRAINING, OVERSEAS STUDY ABROAD & SEASONAL CAMPS
# ==============================================================================
func _render_training() -> void:
	var t_win := _make_sega_window("全隊練習菜單", "體能館 Lv.%d" % (int(state.facilities.get("gym", 0)) + 1))
	_content_box.add_child(t_win["panel"])

	var menus := [
		["balanced", "綜合均衡練習 — 六圍穩定成長 · 疲勞+6"],
		["physical", "體能魔鬼特訓 — 體能・速度大幅提升 · 疲勞+11"],
		["technique", "盤控射門技術 — 進攻・技術大幅提升 · 疲勞+8"],
		["tactics", "戰術與連攜演練 — 防守・戰術＋全隊連攜大升 · 疲勞+7"],
		["rest", "恢復調整休息 — 疲勞大幅下降，狀態回升！"],
	]
	for m in menus:
		var mid: String = m[0]
		var b := Button.new()
		b.text = ("★ [執行中] " if state.training_menu == mid else "● ") + str(m[1])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_style_btn(b, COL_GOLD if state.training_menu == mid else COL_PANEL_ALT, COL_GOLD_DARK if state.training_menu == mid else COL_BORDER, COL_NAVY, 15)
		b.pressed.connect(func():
			audio.play("click")
			state.training_menu = mid
			show_toast("已更新全隊練習菜單！")
			refresh_all()
		)
		t_win["body"].add_child(b)

	# Overseas Study Abroad
	var s_win := _make_sega_window("海外留學派遣（24 歲以下 · 半年覺醒！）")
	_content_box.add_child(s_win["panel"])

	var studying: Array = []
	var eligible: Array = []
	for p in state.squad:
		if int(p.get("study_left", 0)) > 0:
			studying.append(p)
		elif int(p.get("age", 30)) <= 24 and int(p.get("injured_left", 0)) == 0:
			eligible.append(p)

	for sp in studying:
		s_win["body"].add_child(_make_lbl("★ 留學中：%s → %s（剩 %d 個半月歸隊）" % [str(sp["name"]), str(sp["study_dest"]), int(sp["study_left"])], 14, COL_BLUE, true))

	var p_opt := OptionButton.new()
	if eligible.is_empty():
		p_opt.add_item("暫無可派遣 24 歲以下球員")
	else:
		for ep in eligible:
			p_opt.add_item("[%s] %s (%d歲 · 戰%d · %s)" % [str(ep["pos"]), str(ep["name"]), int(ep["age"]), GameState.calc_overall(ep), str(ep["growth"])])
	s_win["body"].add_child(p_opt)

	for dest in GameState.STUDY_DESTS:
		var d: Dictionary = dest
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		s_win["body"].add_child(row)

		var dv := VBoxContainer.new()
		dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(dv)
		dv.add_child(_make_lbl("%s (%s)" % [str(d["name"]), GameState.format_yen(int(d["cost"]))], 15, COL_NAVY))
		dv.add_child(_make_lbl(str(d["desc"]), 13, COL_MUTED, true))

		var b := Button.new()
		b.text = "派遣留學"
		b.disabled = eligible.is_empty() or state.funds < int(d["cost"])
		_style_btn(b, COL_SKY, COL_BLUE, Color.WHITE, 14)
		var did: String = str(d["id"])
		b.pressed.connect(func():
			if eligible.is_empty():
				return
			var target_p: Dictionary = eligible[clampi(p_opt.selected, 0, eligible.size() - 1)]
			var res := state.send_study_abroad(int(target_p["id"]), did)
			audio.play("coin" if bool(res["ok"]) else "fail")
			show_toast(str(res["msg"]))
			refresh_all()
		)
		row.add_child(b)

	# Seasonal Overseas Camp (Jan & Jul)
	var can_camp := (state.month == 1 or state.month == 7) and state.camp_done_month != state.month
	var c_win := _make_sega_window("海外集訓營（每年 1 月・7 月開放）", "本月可出發！" if can_camp else "目前 %d 月" % state.month)
	_content_box.add_child(c_win["panel"])

	for cdef in GameState.CAMPS_DEF:
		var cd: Dictionary = cdef
		var crow := HBoxContainer.new()
		crow.add_theme_constant_override("separation", 8)
		c_win["body"].add_child(crow)
		var cv := VBoxContainer.new()
		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		crow.add_child(cv)
		cv.add_child(_make_lbl("%s (%s)" % [str(cd["name"]), GameState.format_yen(int(cd["cost"]))], 15, COL_NAVY))
		cv.add_child(_make_lbl(str(cd["desc"]), 13, COL_MUTED, true))
		var cb := Button.new()
		cb.text = "出發集訓" if can_camp else "未開放"
		cb.disabled = (not can_camp) or state.funds < int(cd["cost"])
		_style_btn(cb, COL_GREEN, Color(0.55, 0.92, 0.65), Color.WHITE, 14)
		var cid: String = str(cd["id"])
		cb.pressed.connect(func():
			var res := state.run_camp(cid)
			audio.play("goal" if bool(res["ok"]) else "fail")
			show_toast(str(res["msg"]))
			refresh_all()
		)
		crow.add_child(cb)


# ==============================================================================
# TAB 4: SCOUTING & 3-ROUND CONTRACT NEGOTIATION
# ==============================================================================
func _render_scout() -> void:
	var cur_sc: Dictionary = GameState.SCOUTS_DEF[clampi(state.scout_level - 1, 0, GameState.SCOUTS_DEF.size() - 1)]
	var sc_win := _make_sega_window("球探推薦名單（每月自動更新）", str(cur_sc["name"]))
	_content_box.add_child(sc_win["panel"])

	sc_win["body"].add_child(_make_lbl("現任球探：%s — %s" % [str(cur_sc["name"]), str(cur_sc["desc"])], 14, COL_MUTED, true))

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	sc_win["body"].add_child(btn_row)

	var btn_ref := Button.new()
	btn_ref.text = "緊急搜羅新名單 (1,000萬円)"
	btn_ref.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_ref.disabled = state.funds < 1000
	_style_btn(btn_ref, COL_GOLD, COL_GOLD_DARK, COL_NAVY, 14)
	btn_ref.pressed.connect(func():
		var res := state.refresh_scout_list(true)
		audio.play("coin" if bool(res["ok"]) else "fail")
		show_toast(str(res["msg"]))
		refresh_all()
	)
	btn_row.add_child(btn_ref)

	for sdef in GameState.SCOUTS_DEF:
		var sd: Dictionary = sdef
		if int(sd["level"]) > state.scout_level:
			var hb := Button.new()
			hb.text = "聘 %s (%s)" % [str(sd["name"]), GameState.format_yen(int(sd["hire_cost"]))]
			hb.disabled = state.funds < int(sd["hire_cost"])
			_style_btn(hb, COL_SKY, COL_BLUE, Color.WHITE, 13)
			var lvl_cap := int(sd["level"])
			hb.pressed.connect(func():
				var res := state.hire_scout(lvl_cap)
				audio.play("goal" if bool(res["ok"]) else "fail")
				show_toast(str(res["msg"]))
				refresh_all()
			)
			sc_win["body"].add_child(hb)

	# Scout Player Cards
	for sp in state.scout_list:
		var p: Dictionary = sp
		var ovr := GameState.calc_overall(p)
		var eva := GameState.get_sega_comment(ovr)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(COL_PANEL_ALT, COL_BORDER, 8, 2, 10, 8))
		sc_win["body"].add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var radar := RadarChartControl.new()
		radar.custom_minimum_size = Vector2(138, 132)
		radar.set_stats(p["stats"])
		row.add_child(radar)

		var iv := VBoxContainer.new()
		iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		iv.add_theme_constant_override("separation", 4)
		row.add_child(iv)

		iv.add_child(_make_lbl("[%s] %s (%s · %d歲)" % [str(p["pos"]), str(p["name"]), str(p["nat"]), int(p["age"])], 17, COL_NAVY))
		iv.add_child(_make_lbl("「%s」" % str(eva["text"]), 14, eva["color"], true))
		iv.add_child(_make_lbl("%s · 成長:%s · 性格:%s" % [str(p["style"]), str(p["growth"]), str(p["personality"])], 13, COL_MUTED, true))
		iv.add_child(_make_lbl("移籍金 %s · 預計年俸 %s" % [GameState.format_yen(int(p.get("transfer_fee", 1000))), GameState.format_yen(int(p.get("desired_salary", 1000)))], 13, COL_TEXT, true))

		var bneg := Button.new()
		var already := bool(p.get("negotiated_this_month", false))
		var full := state.squad.size() >= 22
		bneg.text = "本月已交涉" if already else ("名單已滿 (22人)" if full else "▶ 開始 3 回合年俸交涉")
		bneg.disabled = already or full
		_style_btn(bneg, COL_GREEN, Color(0.55, 0.92, 0.65), Color.WHITE, 14)
		var p_ref := p
		bneg.pressed.connect(func():
			audio.play("click")
			_open_negotiation_modal(p_ref, false)
		)
		iv.add_child(bneg)


# ==============================================================================
# TAB 5: FACILITIES, STADIUM, TICKETS & SPONSORS
# ==============================================================================
func _render_club() -> void:
	var fac_win := _make_sega_window("球會設施與球場擴建", "資金 " + GameState.format_yen(state.funds))
	_content_box.add_child(fac_win["panel"])

	for fdef in GameState.FACILITIES_DEF:
		var f: Dictionary = fdef
		var fkey: String = str(f["key"])
		var lvl: int = int(state.facilities.get(fkey, 0))
		var lvls: Array = f["levels"]
		var costs: Array = f["costs"]
		var is_max := lvl >= lvls.size() - 1
		var next_cost := 0 if is_max else int(costs[lvl + 1])

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		fac_win["body"].add_child(row)

		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(v)
		v.add_child(_make_lbl("%s：%s" % [str(f["name"]), str(lvls[lvl])], 15, COL_NAVY))
		v.add_child(_make_lbl(str(f["desc"]), 13, COL_MUTED, true))

		var b := Button.new()
		b.text = "已滿級" if is_max else "升級 " + GameState.format_yen(next_cost)
		b.disabled = is_max or state.funds < next_cost
		_style_btn(b, COL_GOLD if not is_max else COL_PANEL_ALT, COL_GOLD_DARK, COL_NAVY, 13)
		b.pressed.connect(func():
			var res := state.upgrade_facility(fkey)
			audio.play("goal" if bool(res["ok"]) else "fail")
			show_toast(str(res["msg"]))
			refresh_all()
		)
		row.add_child(b)

	# Ticket & Sponsors
	var biz_win := _make_sega_window("門票定價與主贊助商合約")
	_content_box.add_child(biz_win["panel"])

	var t_lbl := _make_lbl("主場門票價格：¥%d（平價吸客／高價賺錢）" % state.ticket_price, 15, COL_NAVY)
	biz_win["body"].add_child(t_lbl)
	var t_slider := HSlider.new()
	t_slider.min_value = 1500
	t_slider.max_value = 5000
	t_slider.step = 100
	t_slider.value = state.ticket_price
	t_slider.value_changed.connect(func(val: float):
		state.ticket_price = int(val)
		t_lbl.text = "主場門票價格：¥%d（平價吸客／高價賺錢）" % state.ticket_price
	)
	biz_win["body"].add_child(t_slider)

	biz_win["body"].add_child(_make_lbl("現任主贊助：%s（年度 %s · 奪冠獎金 %s）" % [
		str(state.sponsor.get("name", "")),
		GameState.format_yen(int(state.sponsor.get("annual", 14000))),
		GameState.format_yen(int(state.sponsor.get("bonus", 4000)))
	], 14, COL_BLUE, true))

	for sdef in GameState.SPONSORS_DEF:
		var sp: Dictionary = sdef
		if str(sp["id"]) != str(state.sponsor.get("id", "")) and (str(sp["req_div"]) == "J2" or state.division == "J1"):
			var sb := Button.new()
			sb.text = "轉簽 %s（%s/年）" % [str(sp["name"]), GameState.format_yen(int(sp["annual"]))]
			_style_btn(sb, COL_PANEL_ALT, COL_BORDER, COL_NAVY, 14)
			var sp_id: String = str(sp["id"])
			sb.pressed.connect(func():
				var res := state.switch_sponsor(sp_id)
				audio.play("coin")
				show_toast(str(res["msg"]))
				refresh_all()
			)
			biz_win["body"].add_child(sb)

	# Ledger
	var led_win := _make_sega_window("球會收支帳簿（最近 10 筆）")
	_content_box.add_child(led_win["panel"])
	for i in range(mini(10, state.ledger.size())):
		var item: Dictionary = state.ledger[i]
		var amt: int = int(item.get("amount", 0))
		var lr := HBoxContainer.new()
		led_win["body"].add_child(lr)
		var l1 := _make_lbl("%s · %s" % [str(item.get("date", "")), str(item.get("label", ""))], 13, COL_TEXT, true)
		l1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lr.add_child(l1)
		lr.add_child(_make_lbl(("%s%s" % ["+" if amt >= 0 else "", GameState.format_yen(amt)]), 13, COL_GREEN if amt >= 0 else COL_RED))


# ==============================================================================
# TAB 6: LEAGUE TABLE, SCORERS & TROPHIES
# ==============================================================================
func _render_league() -> void:
	var tbl_win := _make_sega_window("第 %d 年 %s 聯賽積分榜" % [state.year, state.division], "頭 2 名升班 J1" if state.division == "J2" else "爭奪 J1 總冠軍")
	_content_box.add_child(tbl_win["panel"])

	var sorted := state.get_sorted_table()
	for i in range(sorted.size()):
		var t: Dictionary = sorted[i]
		var is_me := bool(t.get("is_player", false))
		var is_rv := bool(t.get("rival", false))
		var bg := Color(0.84, 0.96, 0.88) if is_me else (Color(1.0, 0.90, 0.91) if is_rv else (COL_PANEL if i % 2 == 0 else COL_PANEL_ALT))
		var rp := PanelContainer.new()
		rp.add_theme_stylebox_override("panel", _make_box(bg, COL_GREEN if is_me else COL_BORDER, 5, 1, 8, 4))
		tbl_win["body"].add_child(rp)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		rp.add_child(hb)
		var promo := "▲" if (state.division == "J2" and i < 2) else " "
		hb.add_child(_make_lbl("%2d%s" % [i + 1, promo], 14, COL_NAVY))
		var nm := _make_lbl(str(t["name"]) + (" [宿敵]" if is_rv else ""), 14, COL_TEXT)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(nm)
		var gd: int = int(t["gf"]) - int(t["ga"])
		hb.add_child(_make_lbl("%d賽 %d勝%d和%d負 淨%s%d · %d分" % [int(t["p"]), int(t["w"]), int(t["d"]), int(t["l"]), "+" if gd >= 0 else "", gd, int(t["pts"])], 13, COL_NAVY))

	# Scorers
	var sc_win := _make_sega_window("隊內射手榜與助攻榜")
	_content_box.add_child(sc_win["panel"])
	var ranked: Array = state.squad.duplicate()
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ga := int(a["goals"])
		var gb := int(b["goals"])
		if ga != gb:
			return ga > gb
		return int(a["assists"]) > int(b["assists"])
	)
	for i in range(mini(6, ranked.size())):
		var p: Dictionary = ranked[i]
		sc_win["body"].add_child(_make_lbl("%d. [%s] %s — 出場 %d · 入球 %d · 助攻 %d" % [i + 1, str(p["pos"]), str(p["name"]), int(p["apps"]), int(p["goals"]), int(p["assists"])], 14, COL_TEXT))

	# Trophies & Reset
	var tr_win := _make_sega_window("球會榮譽陳列室")
	_content_box.add_child(tr_win["panel"])
	if state.trophies.is_empty():
		tr_win["body"].add_child(_make_lbl("暫未奪得冠軍獎盃——今年衝擊 J2 升班同 J聯賽盃！", 14, COL_MUTED, true))
	else:
		for tr in state.trophies:
			tr_win["body"].add_child(_make_lbl("★ " + tr, 15, COL_GOLD_DARK, true))

	var btn_rst := Button.new()
	btn_rst.text = "刪除存檔並重開新球會"
	_style_btn(btn_rst, COL_RED, Color(1.0, 0.7, 0.7), Color.WHITE, 14)
	btn_rst.pressed.connect(func():
		GameState.delete_save_file()
		_show_title_screen()
		show_toast("已清除存檔，可創立新球會！")
	)
	tr_win["body"].add_child(btn_rst)


# ==============================================================================
# GENERIC MODAL (PLAYER PROFILE / 3-ROUND NEGOTIATION / YEAR END)
# ==============================================================================
func _build_generic_modal() -> void:
	_modal_bg = ColorRect.new()
	_modal_bg.color = Color(0.02, 0.06, 0.16, 0.80)
	_modal_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_bg.visible = false
	_root.add_child(_modal_bg)

	var center := MarginContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_theme_constant_override("margin_left", 16)
	center.add_theme_constant_override("margin_right", 16)
	center.add_theme_constant_override("margin_top", _safe_top + 28)
	center.add_theme_constant_override("margin_bottom", 28)
	_modal_bg.add_child(center)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _make_box(COL_PANEL, COL_GOLD, 12, 3, 0, 0))
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	panel.add_child(v)

	var head := PanelContainer.new()
	head.add_theme_stylebox_override("panel", _make_box(COL_BLUE, COL_NAVY, 9, 1, 12, 8))
	v.add_child(head)
	var hr := HBoxContainer.new()
	head.add_child(hr)
	_modal_title = _make_lbl("詳情", 18, Color.WHITE)
	_modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hr.add_child(_modal_title)
	var btn_x := Button.new()
	btn_x.text = "關閉"
	_style_btn(btn_x, COL_RED, Color.WHITE, Color.WHITE, 14)
	btn_x.pressed.connect(func():
		audio.play("click")
		_modal_bg.visible = false
	)
	hr.add_child(btn_x)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sc)

	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 14)
	pad.add_theme_constant_override("margin_right", 14)
	pad.add_theme_constant_override("margin_top", 12)
	pad.add_theme_constant_override("margin_bottom", 14)
	sc.add_child(pad)

	_modal_body = VBoxContainer.new()
	_modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_body.add_theme_constant_override("separation", 10)
	pad.add_child(_modal_body)


func _clear_modal(title: String) -> void:
	_modal_title.text = title
	for c in _modal_body.get_children():
		c.queue_free()
	_modal_bg.visible = true


func _open_player_modal(pid: int) -> void:
	var p: Dictionary = {}
	for item in state.squad:
		if int(item["id"]) == pid:
			p = item
			break
	if p.is_empty():
		return

	_clear_modal("球員檔案 · " + str(p["name"]))
	var ovr := GameState.calc_overall(p)
	var eva := GameState.get_sega_comment(ovr)

	var radar := RadarChartControl.new()
	radar.custom_minimum_size = Vector2(220, 200)
	radar.set_stats(p["stats"])
	_modal_body.add_child(radar)

	_modal_body.add_child(_make_lbl("[%s] %s (%s · %d歲) — 戰力 %d" % [str(p["pos"]), str(p["name"]), str(p["nat"]), int(p["age"]), ovr], 20, COL_NAVY))
	_modal_body.add_child(_make_lbl("球探評價：「%s」" % str(eva["text"]), 16, eva["color"], true))
	_modal_body.add_child(_make_lbl("成長:%s · 性格:%s · 風格:%s" % [str(p["growth"]), str(p["personality"]), str(p["style"])], 15, COL_TEXT, true))
	_modal_body.add_child(_make_lbl("本季：出場 %d · 入球 %d · 助攻 %d" % [int(p["apps"]), int(p["goals"]), int(p["assists"])], 15, COL_BLUE))
	_modal_body.add_child(_make_lbl("合約：年俸 %s · 剩餘 %d 年 · 疲勞 %d%%" % [GameState.format_yen(int(p["salary"])), int(p["contract_years"]), int(p["fatigue"])], 15, COL_TEXT))

	var st: Array = p["stats"]
	_modal_body.add_child(_make_lbl("進攻 %d | 防守 %d | 體能 %d | 技術 %d | 速度 %d | 戰術 %d" % [int(st[0]), int(st[1]), int(st[2]), int(st[3]), int(st[4]), int(st[5])], 14, COL_MUTED, true))

	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 10)
	_modal_body.add_child(brow)

	var b_ren := Button.new()
	b_ren.text = "▶ 續約年俸交涉"
	b_ren.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(b_ren, COL_GREEN, Color(0.55, 0.92, 0.65), Color.WHITE, 16)
	b_ren.pressed.connect(func(): _open_negotiation_modal(p, true))
	brow.add_child(b_ren)

	var b_rel := Button.new()
	b_rel.text = "解約放走"
	b_rel.disabled = state.squad.size() <= 13
	_style_btn(b_rel, COL_RED, Color(1.0, 0.7, 0.7), Color.WHITE, 16)
	b_rel.pressed.connect(func():
		if state.release_player(pid):
			audio.play("click")
			_modal_bg.visible = false
			show_toast("已與 %s 解約。" % str(p["name"]))
			refresh_all()
	)
	brow.add_child(b_rel)


func _open_negotiation_modal(player: Dictionary, is_renewal: bool) -> void:
	var neg_state := {
		"round": 1,
		"years": 3,
		"offer": maxi(400, int(round(float(player.get("desired_salary", player.get("salary", 1000))) * 0.85 / 100.0)) * 100),
		"reaction": "%s：「多謝誠意！請選擇契約年數同提示年俸，最多傾 3 回合。」" % str(player["name"]),
		"done": false,
	}
	_draw_negotiation_step(player, is_renewal, neg_state)


func _draw_negotiation_step(player: Dictionary, is_renewal: bool, ns: Dictionary) -> void:
	_clear_modal("%s（第 %d / 3 回合）" % ["契約延長交涉" if is_renewal else "移籍入團交涉", int(ns["round"])])
	var t_fee := 0 if is_renewal else int(player.get("transfer_fee", 1000))
	var offer: int = int(ns["offer"])
	var years: int = int(ns["years"])
	var total := t_fee + offer * years
	var target_ref := int(player.get("desired_salary", player.get("salary", 1000)))

	_modal_body.add_child(_make_lbl("[%s] %s (%d歲) · 球會資金：%s" % [str(player["pos"]), str(player["name"]), int(player["age"]), GameState.format_yen(state.funds)], 17, COL_NAVY, true))

	var rpanel := PanelContainer.new()
	rpanel.add_theme_stylebox_override("panel", _make_box(Color(1.0, 0.96, 0.82), COL_GOLD, 8, 2, 10, 10))
	rpanel.add_child(_make_lbl(str(ns["reaction"]), 16, Color(0.24, 0.14, 0.0), true))
	_modal_body.add_child(rpanel)

	if not bool(ns["done"]):
		var y_opt := OptionButton.new()
		for y in range(1, 6):
			y_opt.add_item("%d 年合約（一括支付年俸）" % y)
		y_opt.selected = clampi(years - 1, 0, 4)
		y_opt.item_selected.connect(func(idx: int):
			ns["years"] = idx + 1
			_draw_negotiation_step(player, is_renewal, ns)
		)
		_modal_body.add_child(y_opt)

		var o_lbl := _make_lbl("提示年俸：%s" % GameState.format_yen(offer), 16, COL_BLUE)
		_modal_body.add_child(o_lbl)

		var sl := HSlider.new()
		sl.min_value = maxi(300, int(round(float(target_ref) * 0.4 / 100.0)) * 100)
		sl.max_value = maxi(1500, int(round(float(target_ref) * 1.65 / 100.0)) * 100)
		sl.step = 100
		sl.value = clampi(offer, int(sl.min_value), int(sl.max_value))
		var tot_lbl := _make_lbl("總計即時支付（移籍金 %s + 年俸 × %d年）：%s" % [GameState.format_yen(t_fee), years, GameState.format_yen(total)], 16, COL_RED if total > state.funds else COL_GREEN, true)
		var btn_sub := Button.new()
		btn_sub.text = "資金不足" if total > state.funds else "▶ 提出交涉條件！"
		btn_sub.disabled = total > state.funds
		_style_btn(btn_sub, COL_GREEN, Color(0.55, 0.92, 0.65), Color.WHITE, 18)

		sl.value_changed.connect(func(v: float):
			ns["offer"] = int(v)
			var cur_tot := t_fee + int(v) * int(ns["years"])
			o_lbl.text = "提示年俸：%s" % GameState.format_yen(int(v))
			tot_lbl.text = "總計即時支付（移籍金 %s + 年俸 × %d年）：%s" % [GameState.format_yen(t_fee), int(ns["years"]), GameState.format_yen(cur_tot)]
			btn_sub.disabled = cur_tot > state.funds
			btn_sub.text = "資金不足" if cur_tot > state.funds else "▶ 提出交涉條件！"
		)
		_modal_body.add_child(sl)
		_modal_body.add_child(tot_lbl)

		btn_sub.pressed.connect(func():
			var res := state.negotiate_offer(player, is_renewal, int(ns["offer"]), int(ns["years"]), int(ns["round"]))
			ns["reaction"] = str(res["msg"])
			var st_str: String = str(res["status"])
			if st_str == "signed":
				audio.play("goal")
				ns["done"] = true
			elif st_str == "failed":
				audio.play("fail")
				ns["done"] = true
			else:
				audio.play("click")
				ns["round"] = int(ns["round"]) + 1
			_draw_negotiation_step(player, is_renewal, ns)
		)
		_modal_body.add_child(btn_sub)
	else:
		var b_ok := Button.new()
		b_ok.text = "返回球會"
		_style_btn(b_ok, COL_GOLD, COL_GOLD_DARK, COL_NAVY, 17)
		b_ok.pressed.connect(func():
			_modal_bg.visible = false
			refresh_all()
		)
		_modal_body.add_child(b_ok)


# ==============================================================================
# TURN ADVANCEMENT & LIVE 3D STADIUM MATCH OVERLAY
# ==============================================================================
func _on_proceed_pressed() -> void:
	var fix := state.get_current_fixture()
	if not fix.is_empty():
		_open_match_overlay(fix)
		return
	_run_advance_half_month()


func _run_advance_half_month() -> void:
	audio.play("click")
	var res := state.advance_half_month()
	var toast_txt: String = str(res.get("toast", ""))
	if toast_txt != "":
		show_toast(toast_txt)
	if bool(res.get("year_ended", false)):
		audio.play("goal")
		var ys: Dictionary = res["year_summary"]
		_clear_modal("第 %d 年賽季結算 · 邁向第 %d 年！" % [state.year - 1, state.year])
		_modal_body.add_child(_make_lbl(str(ys.get("promo_msg", "")), 17, COL_NAVY, true))
		_modal_body.add_child(_make_lbl("新球季主贊助 %s 已撥款 +%s！" % [str(state.sponsor.get("name", "")), GameState.format_yen(int(state.sponsor.get("annual", 14000)))], 15, COL_GREEN, true))
		if str(ys.get("youth_msg", "")) != "":
			_modal_body.add_child(_make_lbl(str(ys["youth_msg"]), 15, COL_BLUE, true))
		var b_go := Button.new()
		b_go.text = "▶ 展開第 %d 年新賽季！" % state.year
		_style_btn(b_go, COL_GREEN, Color(0.55, 0.92, 0.65), Color.WHITE, 18)
		b_go.pressed.connect(func():
			_modal_bg.visible = false
			state.save_to_disk()
			refresh_all()
		)
		_modal_body.add_child(b_go)
	else:
		state.save_to_disk()
		refresh_all()


func _build_match_overlay() -> void:
	_match_bg = ColorRect.new()
	_match_bg.color = Color(0.03, 0.08, 0.20, 0.96)
	_match_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_match_bg.visible = false
	_root.add_child(_match_bg)

	var mv := VBoxContainer.new()
	mv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mv.offset_top = _safe_top
	mv.offset_left = 8
	mv.offset_right = -8
	mv.offset_bottom = -8
	mv.add_theme_constant_override("separation", 6)
	_match_bg.add_child(mv)

	# Scoreboard Header
	var sb_panel := PanelContainer.new()
	sb_panel.add_theme_stylebox_override("panel", _make_box(COL_NAVY, COL_GOLD, 8, 2, 10, 8))
	mv.add_child(sb_panel)

	var sb_v := VBoxContainer.new()
	sb_v.add_theme_constant_override("separation", 4)
	sb_panel.add_child(sb_v)

	var meta_row := HBoxContainer.new()
	sb_v.add_child(meta_row)
	_m_comp_lbl = _make_lbl("J2 聯賽", 13, Color(0.65, 0.85, 1.0))
	_m_comp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meta_row.add_child(_m_comp_lbl)
	_m_att_lbl = _make_lbl("觀眾 9,200 人", 13, COL_GOLD)
	meta_row.add_child(_m_att_lbl)

	var score_row := HBoxContainer.new()
	score_row.alignment = BoxContainer.ALIGNMENT_CENTER
	score_row.add_theme_constant_override("separation", 12)
	sb_v.add_child(score_row)

	_m_home_lbl = _make_lbl("九龍聯隊 FC", 17, Color.WHITE)
	_m_home_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_row.add_child(_m_home_lbl)

	var mid_v := VBoxContainer.new()
	mid_v.alignment = BoxContainer.ALIGNMENT_CENTER
	score_row.add_child(mid_v)
	_m_score_lbl = _make_lbl("0 - 0", 26, COL_GOLD)
	_m_score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mid_v.add_child(_m_score_lbl)
	_m_clock_lbl = _make_lbl("前半 00'", 14, Color(0.55, 0.88, 1.0))
	_m_clock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mid_v.add_child(_m_clock_lbl)

	_m_away_lbl = _make_lbl("橫濱帝國FC", 17, Color.WHITE)
	_m_away_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_m_away_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_row.add_child(_m_away_lbl)

	_m_scorers_lbl = _make_lbl("", 12, Color(0.85, 0.92, 1.0), true)
	sb_v.add_child(_m_scorers_lbl)

	# REAL 3D STADIUM VIEWPORT!
	var vp_wrap := Control.new()
	vp_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vp_wrap.custom_minimum_size = Vector2(0, 320)
	mv.add_child(vp_wrap)

	var svc := SubViewportContainer.new()
	svc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	svc.stretch = true
	vp_wrap.add_child(svc)

	var svp := SubViewport.new()
	svp.size = Vector2i(640, 380)
	svp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	svp.own_world_3d = true
	svc.add_child(svp)

	match_view = Match3DView.new()
	svp.add_child(match_view)
	match_view.score_changed.connect(_on_match_score_changed)
	match_view.clock_changed.connect(_on_match_clock_changed)
	match_view.commentary_posted.connect(_on_match_commentary)
	match_view.hikari_triggered.connect(_on_match_hikari)
	match_view.sfx_requested.connect(func(s: String): audio.play(s))
	match_view.match_finished.connect(_on_match_finished)

	# Iconic Golden 光プレイ Overlay centered over 3D pitch!
	_m_hikari_panel = PanelContainer.new()
	_m_hikari_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_m_hikari_panel.offset_left = -260
	_m_hikari_panel.offset_right = 260
	_m_hikari_panel.offset_top = -54
	_m_hikari_panel.offset_bottom = 54
	_m_hikari_panel.add_theme_stylebox_override("panel", _make_box(Color(0.98, 0.78, 0.08, 0.94), Color.WHITE, 14, 3, 14, 10))
	_m_hikari_panel.visible = false
	vp_wrap.add_child(_m_hikari_panel)

	var hv := VBoxContainer.new()
	hv.alignment = BoxContainer.ALIGNMENT_CENTER
	_m_hikari_panel.add_child(hv)
	_m_hikari_title = _make_lbl("★ 光プレイ發動！！", 24, COL_NAVY)
	_m_hikari_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hv.add_child(_m_hikari_title)
	_m_hikari_sub = _make_lbl("", 16, Color(0.45, 0.06, 0.06))
	_m_hikari_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hv.add_child(_m_hikari_sub)

	# Live Commentary Ticker
	var comm_p := PanelContainer.new()
	comm_p.add_theme_stylebox_override("panel", _make_box(Color(0.03, 0.07, 0.18), COL_SKY, 7, 2, 10, 8))
	mv.add_child(comm_p)
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 8)
	comm_p.add_child(crow)
	_m_comm_tag = _make_lbl("實況", 13, Color.WHITE)
	var tag_p := PanelContainer.new()
	tag_p.add_theme_stylebox_override("panel", _make_box(COL_RED, Color.WHITE, 4, 1, 7, 2))
	tag_p.add_child(_m_comm_tag)
	crow.add_child(tag_p)
	_m_comm_lbl = _make_lbl("球證鳴笛！比賽開始！", 15, Color(0.92, 0.96, 1.0), true)
	_m_comm_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	crow.add_child(_m_comm_lbl)

	# Speed & Live Tactics Controls
	_m_controls_box = VBoxContainer.new()
	_m_controls_box.add_theme_constant_override("separation", 6)
	mv.add_child(_m_controls_box)

	var r_spd := HBoxContainer.new()
	r_spd.add_theme_constant_override("separation", 6)
	_m_controls_box.add_child(r_spd)
	for spd in [1, 2, 4]:
		var b := Button.new()
		b.text = "%dx%s" % [spd, " (PC)" if spd == 4 else ""]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var spd_cap: int = spd
		b.pressed.connect(func():
			audio.play("click")
			_m_current_speed = spd_cap
			match_view.set_speed(spd_cap)
			_sync_match_btns()
		)
		r_spd.add_child(b)
		_m_spd_btns[spd] = b

	var b_skip := Button.new()
	b_skip.text = "跳至完場"
	b_skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(b_skip, COL_BLUE, COL_BORDER, Color.WHITE, 14)
	b_skip.pressed.connect(func():
		audio.play("click")
		match_view.skip_to_fulltime()
	)
	r_spd.add_child(b_skip)

	var r_ment := HBoxContainer.new()
	r_ment.add_theme_constant_override("separation", 6)
	_m_controls_box.add_child(r_ment)
	for mpair in [["attack", "全力進攻"], ["balanced", "平衡"], ["defend", "死守反擊"]]:
		var mk: String = mpair[0]
		var b := Button.new()
		b.text = str(mpair[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			audio.play("click")
			_m_current_ment = mk
			match_view.set_mentality(mk)
			_sync_match_btns()
		)
		r_ment.add_child(b)
		_m_ment_btns[mk] = b

	_m_btn_sub = Button.new()
	_m_btn_sub.text = "換人(剩3)"
	_style_btn(_m_btn_sub, COL_GREEN, Color(0.55, 0.92, 0.65), Color.WHITE, 14)
	_m_btn_sub.pressed.connect(_toggle_sub_drawer)
	r_ment.add_child(_m_btn_sub)

	# Live Substitution Drawer
	_m_sub_box = VBoxContainer.new()
	_m_sub_box.visible = false
	mv.add_child(_m_sub_box)

	# Post-Match Result Drawer
	_m_result_box = VBoxContainer.new()
	_m_result_box.visible = false
	mv.add_child(_m_result_box)


func _sync_match_btns() -> void:
	for k in _m_spd_btns.keys():
		var b: Button = _m_spd_btns[k]
		if int(k) == _m_current_speed:
			_style_btn(b, COL_GOLD, Color.WHITE, COL_NAVY, 14)
		else:
			_style_btn(b, COL_NAVY, COL_BORDER, Color.WHITE, 14)
	for k in _m_ment_btns.keys():
		var b: Button = _m_ment_btns[k]
		if str(k) == _m_current_ment:
			_style_btn(b, COL_GOLD, Color.WHITE, COL_NAVY, 14)
		else:
			_style_btn(b, COL_NAVY, COL_BORDER, Color.WHITE, 14)


func _open_match_overlay(fix: Dictionary) -> void:
	_m_active_fix = fix
	_m_current_speed = 2
	_m_current_ment = state.mentality
	var is_h_open: bool = bool(fix.get("is_home", fix.get("home", true)))
	_m_comp_lbl.text = "%s · %s" % [str(fix.get("comp", "聯賽")), "主場" if is_h_open else "客場"]
	_m_home_lbl.text = state.club_name if is_h_open else str(fix.get("opp_name", "對手"))
	_m_away_lbl.text = str(fix.get("opp_name", "對手")) if is_h_open else state.club_name
	_m_score_lbl.text = "0 - 0"
	_m_clock_lbl.text = "前半 00'"
	_m_scorers_lbl.text = ""
	_m_comm_tag.text = "實況"
	_m_comm_lbl.text = "八塚實況：球證鳴笛！%s 對 %s 正式開波！！" % [state.club_name, str(fix.get("opp_name", "對手"))]
	_m_hikari_panel.visible = false
	_m_sub_box.visible = false
	_m_result_box.visible = false
	_m_controls_box.visible = true
	_m_btn_sub.text = "換人(剩3)"
	_sync_match_btns()
	_match_bg.visible = true

	match_view.start_match(state, fix)
	match_view.set_speed(_m_current_speed)
	match_view.set_mentality(_m_current_ment)
	_m_att_lbl.text = "觀眾 %d 人" % int(fix.get("last_attendance", state.fans))


func _toggle_sub_drawer() -> void:
	if match_view.get_subs_left() <= 0:
		show_toast("本場 3 個換人名額已用完！")
		return
	audio.play("click")
	_m_sub_box.visible = not _m_sub_box.visible
	if not _m_sub_box.visible:
		return
	for c in _m_sub_box.get_children():
		c.queue_free()

	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _make_box(COL_PANEL, COL_GOLD, 8, 2, 10, 8))
	_m_sub_box.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)

	var starters := match_view.get_live_starters()
	var bench := match_view.get_live_bench()
	var out_opt := OptionButton.new()
	for i in range(starters.size()):
		var sp: Dictionary = starters[i]
		out_opt.add_item("換出: [%s] %s (戰%d)" % [str(sp["pos"]), str(sp["name"]), GameState.calc_overall(sp)])
	v.add_child(out_opt)

	var in_opt := OptionButton.new()
	if bench.is_empty():
		in_opt.add_item("無可用後備")
	else:
		for bp in bench:
			in_opt.add_item("換入: [%s] %s (戰%d)" % [str(bp["pos"]), str(bp["name"]), GameState.calc_overall(bp)])
	v.add_child(in_opt)

	var b_ok := Button.new()
	b_ok.text = "確認現場換人"
	b_ok.disabled = bench.is_empty()
	_style_btn(b_ok, COL_GREEN, Color(0.55, 0.92, 0.65), Color.WHITE, 15)
	b_ok.pressed.connect(func():
		var res := match_view.make_substitution(out_opt.selected, in_opt.selected)
		if bool(res["ok"]):
			audio.play("click")
			_m_btn_sub.text = "換人(剩%d)" % int(res["subs_left"])
			_m_sub_box.visible = false
	)
	v.add_child(b_ok)


func _on_match_score_changed(home_s: int, away_s: int, home_sc: Array, away_sc: Array) -> void:
	var is_home := bool(_m_active_fix.get("is_home", _m_active_fix.get("home", true)))
	var left_s := home_s if is_home else away_s
	var right_s := away_s if is_home else home_s
	_m_score_lbl.text = "%d - %d" % [left_s, right_s]
	var parts: Array[String] = []
	for s in home_sc:
		parts.append(str(s))
	for s in away_sc:
		parts.append(str(s))
	_m_scorers_lbl.text = " / ".join(parts)


func _on_match_clock_changed(minute: int, half_label: String) -> void:
	_m_clock_lbl.text = "%s %02d'" % [half_label, minute]


func _on_match_commentary(tag: String, text: String) -> void:
	_m_comm_tag.text = tag
	_m_comm_lbl.text = text


func _on_match_hikari(title: String, subtitle: String) -> void:
	_m_hikari_title.text = title
	_m_hikari_sub.text = subtitle
	_m_hikari_panel.visible = true
	_m_hikari_ttl = 1.6


func _on_match_finished(summary: Dictionary) -> void:
	_m_controls_box.visible = false
	_m_sub_box.visible = false
	_m_hikari_panel.visible = false

	var my_g: int = int(summary.get("my_goals", 0))
	var opp_g: int = int(summary.get("opp_goals", 0))
	var att: int = int(summary.get("attendance", state.fans))
	_m_att_lbl.text = "觀眾 %d 人" % att

	var fix_to_apply: Dictionary = _m_active_fix
	if fix_to_apply.is_empty():
		fix_to_apply = state.get_next_fixture()
	var res := state.apply_match_result(
		fix_to_apply,
		my_g,
		opp_g,
		att,
		summary.get("goal_scorers", []),
		summary.get("assisters", []),
		summary.get("starters_used", [])
	)

	for c in _m_result_box.get_children():
		c.queue_free()

	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _make_box(COL_PANEL, COL_GOLD, 10, 2, 12, 12))
	_m_result_box.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)

	var verdict_s: String = str(res.get("verdict", "★ 勝利！！" if my_g > opp_g else ("握手言和" if my_g == opp_g else "遺憾落敗")))
	var total_inc: int = int(res.get("total_inc", int(res.get("gate_rev", 0)) + int(res.get("win_bonus", 0)) + int(res.get("cup_prize", 0))))
	v.add_child(_make_lbl("%s（%d - %d）· 收入 +%s" % [verdict_s, my_g, opp_g, GameState.format_yen(total_inc)], 19, COL_GREEN if my_g > opp_g else COL_NAVY, true))
	var notes: Array = res.get("growth_notes", [])
	var note_txt := "全隊實戰連攜默契提升！" if notes.is_empty() else " ／ ".join(notes)
	v.add_child(_make_lbl("試合成長：%s" % note_txt, 14, COL_BLUE, true))

	var b_exit := Button.new()
	b_exit.text = "▶ 返回球會並推進日程"
	b_exit.custom_minimum_size = Vector2(0, 48)
	_style_btn(b_exit, COL_GREEN, Color(0.55, 0.92, 0.65), Color.WHITE, 18)
	b_exit.pressed.connect(func():
		match_view.stop_match()
		_match_bg.visible = false
		_run_advance_half_month()
	)
	v.add_child(b_exit)
	_m_result_box.visible = true


# ==============================================================================
# TOAST BANNER
# ==============================================================================
func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_toast_panel.offset_left = 24
	_toast_panel.offset_right = -24
	_toast_panel.offset_top = -78
	_toast_panel.offset_bottom = -24
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.14, 0.34, 0.96), COL_GOLD, 22, 2, 14, 8))
	_toast_panel.visible = false
	_root.add_child(_toast_panel)

	_toast_label = _make_lbl("", 15, COL_GOLD, true)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_panel.add_child(_toast_label)


func show_toast(msg: String) -> void:
	_toast_label.text = msg
	_toast_panel.visible = true
	_toast_ttl = 2.6


func _process(delta: float) -> void:
	if _toast_ttl > 0.0:
		_toast_ttl -= delta
		if _toast_ttl <= 0.0:
			_toast_panel.visible = false
	if _m_hikari_ttl > 0.0:
		_m_hikari_ttl -= delta
		if _m_hikari_ttl <= 0.0:
			_m_hikari_panel.visible = false
