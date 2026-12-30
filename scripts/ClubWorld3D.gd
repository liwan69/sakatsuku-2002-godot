class_name ClubWorld3D
extends Node3D

const ClubFlagControl = preload("res://scripts/ClubFlagControl.gd")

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
signal highlight_state_changed(active: bool, pattern_name: String, detail_text: String)
signal match_hud_updated(carrier_info: Dictionary, marker_info: Dictionary, card_summary: Dictionary)
signal halftime_talk_requested(my_goals: int, opp_goals: int)
signal penalty_shootout_requested(my_goals: int, opp_goals: int, comp_name: String)

# 15 種立體 3D 精彩鏡頭套路 (12 種多段組織進攻/入波方式 + 3 種防守關鍵化解；依真實賽事權重抽樣，減少罰球泛濫！)
const ATTACK_PATTERNS: Array = [
	{
		"id": "through_ball",
		"name": "直塞單刀推射",
		"tag": "直塞單刀",
		"weight": 12,
		"is_defensive": false,
		"is_set_piece": false,
		"setup_txt": "%s 接應中場組織後觀察跑位，送出致命直線劏穿防線！",
		"shot_txt": "%s 反越位單刀殺入禁區，推射遠柱！！",
		"goal_txt": "冷靜致命！%s 單刀推射死角入網！！",
		"bonus": 2.0,
		"shot_spd": 19.5,
		"loft": 1.4,
		"curve_z": 0.0,
	},
	{
		"id": "wing_cross_header",
		"name": "邊路下底傳中頭槌",
		"tag": "邊路傳中",
		"weight": 12,
		"is_defensive": false,
		"is_set_piece": false,
		"setup_txt": "%s 接應分邊沿右路高速推進落底，起腳傳中斬入小禁區！",
		"shot_txt": "%s 禁區內高高躍起，泰山壓頂頭槌攻門！！",
		"goal_txt": "霸王頭槌！%s 門前力壓中堅頂入網頂！！",
		"bonus": 1.5,
		"shot_spd": 17.8,
		"loft": 2.4,
		"curve_z": 1.6,
	},
	{
		"id": "one_two_tiki_taka",
		"name": "撞牆二過一滲透",
		"tag": "二過一滲透",
		"weight": 11,
		"is_defensive": false,
		"is_set_piece": false,
		"setup_txt": "%s 同前場拍檔連續撞牆二過一，層層推進撕開禁區防線！",
		"shot_txt": "%s 接應回撞不停球第一時間推射近柱！！",
		"goal_txt": "行雲流水！%s 二過一默契配合敲開大門！！",
		"bonus": 2.5,
		"shot_spd": 19.2,
		"loft": 1.6,
		"curve_z": -0.8,
	},
	{
		"id": "cutback_finish",
		"name": "底線倒三角回傳推射",
		"tag": "倒三角回敲",
		"weight": 10,
		"is_defensive": false,
		"is_set_piece": false,
		"setup_txt": "%s 配合推進殺到底線吸引兩名守衛，冷靜倒三角回傳十二碼點！",
		"shot_txt": "%s 後上無人看管，迎球勁射龍門下角！！",
		"goal_txt": "經典倒三角配合！%s 輕鬆推射建功！！",
		"bonus": 2.5,
		"shot_spd": 20.0,
		"loft": 1.5,
		"curve_z": -0.5,
	},
	{
		"id": "counter_attack",
		"name": "高速防反長傳突擊",
		"tag": "閃電防反",
		"weight": 10,
		"is_defensive": false,
		"is_set_piece": false,
		"setup_txt": "%s 後場搶斷後迅速斜長傳策動反擊，前線三箭頭全速推進！",
		"shot_txt": "%s 甩開回防中堅殺到禁區角，迎球抽射！！",
		"goal_txt": "教科書式反擊！%s 高速推進一箭穿心！！",
		"bonus": 2.0,
		"shot_spd": 20.8,
		"loft": 2.4,
		"curve_z": 0.6,
	},
	{
		"id": "long_range_screamer",
		"name": "禁區外重砲遠射",
		"tag": "禁區重砲",
		"weight": 8,
		"is_defensive": false,
		"is_set_piece": false,
		"setup_txt": "%s 接應中場橫敲調整步點，於禁區弧頂空出起腳角度！",
		"shot_txt": "%s 30 碼外拉弓勁射！皮球似出膛砲彈直飛上角！！",
		"goal_txt": "世界波！！%s 禁區外超遠重砲轟破十指關！！",
		"bonus": -1.5,
		"shot_spd": 24.0,
		"loft": 4.2,
		"curve_z": -1.4,
	},
	{
		"id": "dribble_chip",
		"name": "禁區內連過兩人挑射",
		"tag": "連過挑射",
		"weight": 6,
		"is_defensive": false,
		"is_set_piece": false,
		"setup_txt": "%s 接球後連續假動作變向，連過兩名守衛強行殺入禁區！",
		"shot_txt": "門將衝出封位！%s 腳尖靈巧挑出一記彩虹吊射！！",
		"goal_txt": "藝術級入球！%s 輕巧挑射笠過門將緩緩墜入網窩！！",
		"bonus": 1.5,
		"shot_spd": 13.8,
		"loft": 6.4,
		"curve_z": 0.4,
	},
	{
		"id": "rebound_tap_in",
		"name": "門前補射撿漏",
		"tag": "門前補射",
		"weight": 6,
		"is_defensive": false,
		"is_set_piece": false,
		"setup_txt": "%s 接應配合禁區邊重砲轟門，門將單手撲出不遠！",
		"shot_txt": "%s 門前嗅覺靈敏，搶點衝前補射！！",
		"goal_txt": "門前殺手本色！%s 機警補射將皮球送入網底！！",
		"bonus": 3.0,
		"shot_spd": 18.0,
		"loft": 1.1,
		"curve_z": 0.0,
	},
	{
		"id": "bicycle_volley",
		"name": "側身倒掛金鉤",
		"tag": "倒掛金鉤",
		"weight": 5,
		"is_defensive": false,
		"is_set_piece": false,
		"setup_txt": "%s 邊路拉出空間挑傳禁區中央，高空球落點極佳！",
		"shot_txt": "%s 背對龍門騰空躍起！側身倒掛金鉤凌空抽射！！",
		"goal_txt": "年度最佳入球誕生！！%s 倒掛金鉤飛入網窩！！",
		"bonus": 0.5,
		"shot_spd": 21.5,
		"loft": 3.5,
		"curve_z": 1.2,
	},
	{
		"id": "corner_header",
		"name": "角球前柱衝頂",
		"tag": "角球攻勢",
		"weight": 6,
		"is_defensive": false,
		"is_set_piece": true,
		"setup_txt": "右路角球機會！禁區內人頭湧湧，%s 開出強烈內旋高球！",
		"shot_txt": "%s 擺脫盯防衝搶前柱，狠狠甩頭攻門！！",
		"goal_txt": "精準角球戰術！%s 前柱衝頂破網，全場沸騰！！",
		"bonus": 1.0,
		"shot_spd": 17.5,
		"loft": 2.1,
		"curve_z": 2.2,
	},
	{
		"id": "free_kick_curve",
		"name": "弧線罰球彎入死角",
		"tag": "黃金罰球",
		"weight": 3,
		"is_defensive": false,
		"is_set_piece": true,
		"setup_txt": "禁區前沿獲得珍貴罰球！對方排出三人人牆，%s 深呼吸助跑…",
		"shot_txt": "%s 內腳背兜出一記香蕉弧線，繞過人牆急墜龍門！！",
		"goal_txt": "完美圓月彎刀！%s 罰球直掛死角，門將望門興嘆！！",
		"bonus": 0.5,
		"shot_spd": 18.8,
		"loft": 4.9,
		"curve_z": 5.8,
	},
	{
		"id": "penalty_kick",
		"name": "十二碼極刑操刀",
		"tag": "十二碼極刑",
		"weight": 2,
		"is_defensive": false,
		"is_set_piece": true,
		"setup_txt": "球證直指十二碼點！禁區內犯規博得極刑，%s 親自操刀！",
		"shot_txt": "%s 瞄準龍門角落大力轟出十二碼！！",
		"goal_txt": "十二碼一蹴而就！%s 頂住壓力穩穩射入！！",
		"bonus": 7.5,
		"shot_spd": 22.5,
		"loft": 2.2,
		"curve_z": 0.0,
	},
	{
		"id": "sliding_tackle_block",
		"name": "關鍵飛鏟截擊",
		"tag": "精彩防守",
		"weight": 7,
		"is_defensive": true,
		"is_set_piece": false,
		"setup_txt": "對手前場連續配合殺到禁區邊！危機一觸即發，%s 高速回追補位！",
		"shot_txt": "絕命飛鏟！！%s 於對手起腳前一剎精準鏟走皮球化解險情！！",
		"goal_txt": "世界級防守！%s 飛鏟成功，全場響起雷動掌聲！！",
		"bonus": 0.0,
		"shot_spd": 14.0,
		"loft": 1.2,
		"curve_z": 0.0,
	},
	{
		"id": "midfield_intercept_stop",
		"name": "預判攔截化解殺機",
		"tag": "鐵壁攔截",
		"weight": 6,
		"is_defensive": true,
		"is_set_piece": false,
		"setup_txt": "對手於中前場組織滲透準備直塞單刀！%s 緊盯傳球路線伺機而動！",
		"shot_txt": "神級預判！！%s 一個箭步殺出直接斷走對手致命直線！！",
		"goal_txt": "銅牆鐵壁！%s 精準攔截穩住局勢，即刻策動反擊！！",
		"bonus": 0.0,
		"shot_spd": 13.0,
		"loft": 0.8,
		"curve_z": 0.0,
	},
	{
		"id": "goal_line_clearance",
		"name": "門線護空門解圍",
		"tag": "門線救險",
		"weight": 5,
		"is_defensive": true,
		"is_set_piece": false,
		"setup_txt": "門將已失位！對手近距離攻門滾向白界線，%s 拼命飛奔回門線！",
		"shot_txt": "千鈞一髮！！%s 喺白界線前飛身剷出解圍，硬生生救回一球！！",
		"goal_txt": "價值連城嘅門線解圍！%s 成為防線英雄！！",
		"bonus": 0.0,
		"shot_spd": 17.5,
		"loft": 5.2,
		"curve_z": 0.0,
	},
	{
		"id": "volley_strike",
		"name": "禁區凌空窩利抽射",
		"tag": "窩利抽射",
		"weight": 8,
		"is_defensive": false,
		"is_set_piece": false,
		"setup_txt": "邊路高波斜傳至禁區頂！%s 睇準落點唔等波跌地直接起腳！",
		"shot_txt": "一腳凌空窩利！！%s 側身抽射炮彈直轟龍門上角！！",
		"goal_txt": "世界級窩利入球！！%s 凌空抽射完美破網！！",
		"bonus": 1.8,
		"shot_spd": 22.8,
		"loft": 3.0,
		"curve_z": -0.9,
	},
	{
		"id": "header_clearance",
		"name": "禁區高空頭槌解圍",
		"tag": "頭槌解圍",
		"weight": 7,
		"is_defensive": true,
		"is_set_piece": false,
		"setup_txt": "對手邊路吊出危險高空傳中直飛小禁區！%s 搶佔制空點準備迎頂！",
		"shot_txt": "制空霸權！！%s 騰空躍起力壓前鋒，一記強勁頭槌將皮球頂出禁區外！！",
		"goal_txt": "漂亮頭槌解圍！%s 高空防守滴水不漏！！",
		"bonus": 0.0,
		"shot_spd": 16.0,
		"loft": 6.0,
		"curve_z": 0.0,
	},
]

# Stadium Pitch Dimensions (centered at X=0, Z=0)
const PITCH_W: float = 34.0
const PITCH_D: float = 22.0
const GOAL_X: float = 15.6
const GOAL_HALF_W: float = 2.05
const GOAL_H: float = 1.56
const GOAL_DEPTH: float = 1.32
const PLAY_Z_LIMIT: float = 9.6
const MATCH_ACTOR_SCALE: float = 0.54
const BALL_R: float = 0.145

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
var _tex_ad_boards: Texture2D = null
var _tex_stadium_skyline: Texture2D = null
var _tex_training_campus: Texture2D = null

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
var _office_sec_l_leg: Node3D
var _office_sec_r_leg: Node3D
var _office_sec_l_shin: Node3D
var _office_sec_r_shin: Node3D
var _office_sec_l_arm: Node3D
var _office_sec_r_arm: Node3D
var _office_sec_walk_progress: float = 0.0
var _office_sec_bow_timer: float = 0.0
var _office_sec_sit_progress: float = 0.0
var _office_sec_greet_timer: float = 0.0
var _office_bg_tex: Texture2D = null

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

# Highlight-Reel Match State Machine (v5.3: 11v11 全隊動態跑位 + 多段組織傳導 + 12 進攻/3 防守套路 + 真實撲救/中柱/封堵)
var _hl_mode: String = "fast_forward"  # "fast_forward" | "highlight" | "aftermath"
var _hl_schedule: Array[float] = []
var _hl_index: int = 0
var _hl_used_patterns: Array[String] = []
var _hl_cur: Dictionary = {}  # Active choreographed highlight descriptor
var _hl_stage: int = 0        # 0=buildup_chain, 1=final_delivery, 2=shot_flight, 3=rebound_followup, 4=defensive_climax
var _hl_stage_timer: float = 0.0
var _hl_aftermath_timer: float = 0.0
var _hl_ball_curve_z: float = 0.0
var _hl_rebound_pending: bool = false
var _hl_hikari_count: int = 0
var _hl_buildup_steps: Array = []   # Array of {from_idx, to_idx, to_pos, hold_t, flight_t, loft, text}
var _hl_buildup_idx: int = 0
var _hl_pass_flying: bool = false
var _hl_pass_timer: float = 0.0
var _hl_set_piece_used: bool = false
var _hl_saves_count: int = 0
var _hl_def_highlights_count: int = 0
var _hl_woodwork_count: int = 0
var _hl_shot_block_checked: bool = false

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
var _ball_pos: Vector3 = Vector3(0.0, BALL_R, 0.0)
var _ball_vel: Vector3 = Vector3.ZERO
var _ball_owner_idx: int = -1
var _ball_last_team: int = 0
var _ball_last_toucher_idx: int = -1
var _ball_assist_idx: int = -1
var _ball_is_shot: bool = false
var _ball_shot_power: float = 0.0
var _ball_shot_hikari: bool = false
var _ball_shot_team: int = 0

# Match Viewing Mode ("full" | "highlights" | "instant"), Stamina, Cards & Broadcast Camera Feel
var _match_view_mode: String = "highlights"
var _active_marker_idx: int = -1
var _my_yellows: int = 0
var _opp_yellows: int = 0
var _my_reds: int = 0
var _opp_reds: int = 0
var _card_events: Array = []
var _hud_emit_cd: float = 0.0
var _full_play_pass_cd: float = 0.0
var _full_play_foul_cd: float = 0.0
var _cam_lead_x: float = 0.0
var _cam_lead_z: float = 0.0

# v6.2 Graphics, Weather, Stadium Atmosphere & Office Trophy Showcase
var _sun_light: DirectionalLight3D = null
var _sky_fill_light: DirectionalLight3D = null
var _sky_mat: ProceduralSkyMaterial = null
var _office_key_light: OmniLight3D = null
var _office_rim_light: OmniLight3D = null
var _office_trophy_root: Node3D = null
var _last_trophy_count: int = -1
var _net_left_back: MeshInstance3D = null
var _net_right_back: MeshInstance3D = null
var _net_ripple_left: float = 0.0
var _net_ripple_right: float = 0.0
var _ad_board_mat_n: StandardMaterial3D = null
var _ad_board_mat_e: StandardMaterial3D = null
var _floodlight_beams: Array[MeshInstance3D] = []
var _stadium_jumbotron_label: Label3D = null
var _rain_particles: CPUParticles3D = null
var _turf_burst: CPUParticles3D = null
var _ball_trail_nodes: Array[MeshInstance3D] = []
var _ball_trail_pos: Array[Vector3] = []
var _match_weather: String = "sunny"
var _awaiting_halftime_talk: bool = false
var _awaiting_penalties: bool = false
var _halftime_atk_bonus: float = 0.0
var _halftime_def_bonus: float = 0.0
# v8.0/v8.1 Real 3D MultiMesh Crowd (+ Waving Scarves), Deformable Goal Net & Match Physics
var _crowd_torso_mm: MultiMeshInstance3D = null
var _crowd_head_mm: MultiMeshInstance3D = null
var _crowd_scarf_mm: MultiMeshInstance3D = null
var _crowd_seats: Array[Dictionary] = []
var _crowd_roar_timer: float = 0.0
var _crowd_anim_tick: float = 0.0
var _crowd_flash_particles: CPUParticles3D = null
var _office_stadium_tiers: Array[Node3D] = []
var _is_home_match: bool = true
var _home_crowd_fill: float = 0.65
var _match_home_boost: float = 0.0
var _ball_shot_is_long: bool = false
var _last_stadium_lv: int = 0
var _coach_match_atk_bonus: float = 0.0
var _coach_match_sta_mult: float = 1.0
var _ball_in_goal_side: int = 0 # -1 = left goal, +1 = right goal, 0 = on pitch
var _net_hit_left: Vector2 = Vector2(1.1, 0.0) # (y, z) impact coordinate on left back net
var _net_hit_right: Vector2 = Vector2(1.1, 0.0) # (y, z) impact coordinate on right back net
var _net_left_top: MeshInstance3D = null
var _net_right_top: MeshInstance3D = null
var _net_left_side_a: MeshInstance3D = null
var _net_left_side_b: MeshInstance3D = null
var _net_right_side_a: MeshInstance3D = null
var _net_right_side_b: MeshInstance3D = null
var _tex_goal_net: Texture2D = null
var _tex_stand_tiers: Texture2D = null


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
	var img: Image = Image.new()
	var abs_p: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path) and img.load(abs_p) == OK:
		return ImageTexture.create_from_image(img)
	return null


func _load_textures() -> void:
	_tex_pitch = _load_tex_safe("res://assets/textures/pitch_grass.png")
	_tex_crowd = _load_tex_safe("res://assets/textures/crowd_stands.jpg")
	_tex_city_window = _load_tex_safe("res://assets/textures/city_window.jpg")
	_office_bg_tex = _load_tex_safe("res://assets/textures/office_room_bg.jpg")
	_tex_ad_boards = _load_tex_safe("res://assets/textures/ad_boards.jpg")
	_tex_stadium_skyline = _load_tex_safe("res://assets/textures/stadium_skyline_bg.jpg")
	_tex_training_campus = _load_tex_safe("res://assets/textures/training_campus_bg.jpg")
	_tex_goal_net = _make_goal_net_texture()
	_tex_stand_tiers = _make_tiered_seating_texture()


func _make_goal_net_texture() -> Texture2D:
	# Crisp white diagonal-diamond football goal net cord pattern (100% visible cords on grass/crowd!)
	var sz: int = 64
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 1.0, 1.0, 0.04))
	for y: int in range(sz):
		for x: int in range(sz):
			var d1: int = (x + y) % 16
			var d2: int = (x - y + 64) % 16
			var on_cord: bool = (d1 <= 1 or d1 >= 15) or (d2 <= 1 or d2 >= 15)
			var on_knot: bool = (d1 == 0 and d2 == 0)
			if on_knot:
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, 0.96))
			elif on_cord:
				img.set_pixel(x, y, Color(0.95, 0.97, 1.0, 0.86))
	return ImageTexture.create_from_image(img)


func _make_tiered_seating_texture() -> Texture2D:
	# Clean tiered stadium concrete steps + blue/slate stadium seat strips (no messy flat crowd photo!)
	var w: int = 128
	var h: int = 128
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var step_h: int = 16
	for y: int in range(h):
		var ly: int = y % step_h
		var row_idx: int = y / step_h
		for x: int in range(w):
			var lx: int = x % 8
			var is_aisle: bool = (x >= 56 and x <= 68)
			var c: Color
			if is_aisle:
				# Concrete stairs with subtle yellow edge line
				c = Color(0.68, 0.71, 0.76, 1.0) if (ly < 11) else Color(0.42, 0.46, 0.52, 1.0)
				if x == 56 or x == 68:
					c = Color(0.92, 0.84, 0.28, 1.0)
			elif ly < 4:
				# Concrete step riser shadow
				c = Color(0.30, 0.35, 0.44, 1.0)
			elif ly < 11:
				# Molded stadium seat backs (subtle club blue/slate variation per seat)
				var seat_col: Color = Color(0.18, 0.34, 0.62, 1.0) if ((row_idx % 2) == 0) else Color(0.22, 0.38, 0.66, 1.0)
				if lx == 0 or lx == 7:
					seat_col = seat_col.darkened(0.26)
				c = seat_col
			else:
				# Concrete walkway tread
				c = Color(0.56, 0.60, 0.66, 1.0)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _make_std_mat(col: Color, rough: float = 0.78, unshaded: bool = false) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _make_crowd_ramp_mat(uv_scale: Vector3) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.roughness = 0.86
	if _tex_stand_tiers != null:
		m.albedo_texture = _tex_stand_tiers
		m.uv1_scale = Vector3(maxf(uv_scale.x * 1.4, 2.0), maxf(uv_scale.y * 1.2, 1.0), 1.0)
	else:
		m.albedo_color = Color(0.26, 0.36, 0.54, 1.0)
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
	_mat_pitch_tex.roughness = 0.86
	if _tex_pitch != null:
		_mat_pitch_tex.albedo_texture = _tex_pitch
		_mat_pitch_tex.albedo_color = Color(0.94, 0.98, 0.94, 1.0)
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
	sky_mat.sky_top_color = Color(0.07, 0.36, 0.84, 1.0)
	sky_mat.sky_horizon_color = Color(0.76, 0.86, 0.96, 1.0)
	sky_mat.ground_bottom_color = Color(0.14, 0.30, 0.16, 1.0)
	sky_mat.ground_horizon_color = Color(0.56, 0.76, 0.86, 1.0)
	sky_mat.sun_angle_max = 18.0
	_sky_mat = sky_mat
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.90, 0.98, 1.0)
	env.ambient_light_energy = 0.60
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.04
	env.glow_enabled = true
	env.glow_intensity = 0.24
	env.glow_bloom = 0.10
	env.glow_hdr_threshold = 1.08
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.02
	env.adjustment_contrast = 1.07
	env.adjustment_saturation = 1.12
	_world_env = env

	var we: WorldEnvironment = WorldEnvironment.new()
	we.name = "WorldEnv"
	we.environment = env
	add_child(we)

	# Warm golden-afternoon DirectionalLight3D, shadowless for locked 60fps on iPhone Xogot
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.name = "SunLight"
	sun.light_color = Color(1.0, 0.94, 0.84, 1.0)
	sun.light_energy = 1.32
	sun.shadow_enabled = false
	sun.rotation_degrees = Vector3(-42.0, 34.0, 0.0)
	_sun_light = sun
	add_child(sun)

	# Soft cool sky bounce fill so shadow sides of 3D players & jerseys stay luminous and crisp
	var sky_fill: DirectionalLight3D = DirectionalLight3D.new()
	sky_fill.name = "SkyBounceFill"
	sky_fill.light_color = Color(0.76, 0.88, 1.0, 1.0)
	sky_fill.light_energy = 0.34
	sky_fill.shadow_enabled = false
	sky_fill.rotation_degrees = Vector3(-24.0, -142.0, 0.0)
	_sky_fill_light = sky_fill
	add_child(sky_fill)


# ==============================================================================
# 0. AUTHENTIC 3D PRESIDENT'S OFFICE ("office" at Vector3(0, 0, 120))
#    Dreamcast/PC 2002 Pre-Rendered HD Room Backdrop + Live Articulated 3D Secretary
#    + Dual Desks + Live 3D Championship Trophy Shelf + Seasonal Window Lighting!
# ==============================================================================
func _build_office_interior() -> void:
	_office_root = Node3D.new()
	_office_root.name = "PresidentOffice3D"
	_office_root.position = OFFICE_CENTER
	add_child(_office_root)

	# 1. Pre-rendered Dreamcast/PC 2002 President's Office HD Backdrop Plane (16:9)
	#    Mounted INSIDE the 3D scene behind the 3D Secretary so she walks out live in foreground!
	var bg_plane: MeshInstance3D = MeshInstance3D.new()
	bg_plane.name = "OfficeBackdropHD"
	var bg_quad: QuadMesh = QuadMesh.new()
	bg_quad.size = Vector2(16.8, 9.45)
	bg_plane.mesh = bg_quad
	var bg_mat: StandardMaterial3D = StandardMaterial3D.new()
	bg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if _office_bg_tex != null:
		bg_mat.albedo_texture = _office_bg_tex
	else:
		bg_mat.albedo_color = Color(0.78, 0.68, 0.54, 1.0)
	bg_plane.material_override = bg_mat
	bg_plane.position = Vector3(0.0, 1.38, -3.4)
	_office_root.add_child(bg_plane)

	# 2. Balanced Studio Key Light, Warm Window Rim & Soft Sky Fill (prevents blown-out bright faces!)
	var sec_key: OmniLight3D = OmniLight3D.new()
	sec_key.position = Vector3(-0.9, 2.60, 2.50)
	sec_key.light_color = Color(1.0, 0.95, 0.89, 1.0)
	sec_key.light_energy = 0.82
	sec_key.omni_range = 12.0
	_office_key_light = sec_key
	_office_root.add_child(sec_key)

	var sec_rim: OmniLight3D = OmniLight3D.new()
	sec_rim.position = Vector3(1.9, 2.35, 0.85)
	sec_rim.light_color = Color(1.0, 0.90, 0.74, 1.0)
	sec_rim.light_energy = 0.38
	sec_rim.omni_range = 10.0
	_office_rim_light = sec_rim
	_office_root.add_child(sec_rim)

	var sec_fill: OmniLight3D = OmniLight3D.new()
	sec_fill.position = Vector3(-2.1, 1.65, 1.8)
	sec_fill.light_color = Color(0.84, 0.92, 1.0, 1.0)
	sec_fill.light_energy = 0.26
	sec_fill.omni_range = 10.0
	_office_root.add_child(sec_fill)

	# 3. Executive 3D Secretary Desk + Sleek Low Trophy Credenza + Grounded Stadium Scale Model!
	_build_office_secretary_desk()
	_build_office_trophy_cabinet()
	_build_office_stadium_model()

	# 4. Live Articulated 3D Secretary who walks out from the left open oak doorway behind her desk!
	_build_office_secretary()


func _build_office_stadium_model() -> void:
	# 社長室窗邊實木展示台 3D 主場球場縮影模型 — 落地穩固不浮空、唔遮擋陽光窗景，隨球場擴建 Lv0..Lv3 同步升級！
	var base: Node3D = Node3D.new()
	base.name = "OfficeStadiumVista3D"
	base.position = Vector3(1.18, 0.76, -1.25)
	base.rotation_degrees = Vector3(0.0, -28.0, 0.0)
	base.scale = Vector3(0.76, 0.76, 0.76)
	_office_root.add_child(base)

	var plinth_mat: StandardMaterial3D = _make_std_mat(Color(0.32, 0.18, 0.10, 1.0), 0.34)
	var leg_mat: StandardMaterial3D = _make_std_mat(Color(0.24, 0.13, 0.08, 1.0), 0.42)
	var grass_mat: StandardMaterial3D = _make_std_mat(Color(0.18, 0.56, 0.24, 1.0), 0.85)
	var concrete_m: StandardMaterial3D = _make_std_mat(Color(0.84, 0.87, 0.92, 1.0), 0.55)
	var dome_m: StandardMaterial3D = _make_std_mat(Color(0.96, 0.98, 1.0, 1.0), 0.26)
	var glow_m: StandardMaterial3D = _make_std_mat(Color(1.0, 0.95, 0.65, 1.0), 0.1, true)

	# Grounded mahogany architectural display pedestal with 4 legs reaching floor y=0
	_add_box(base, Vector3(1.22, 0.08, 0.90), Vector3(0.0, -0.04, 0.0), plinth_mat)
	for lx: float in [-0.52, 0.52]:
		for lz: float in [-0.36, 0.36]:
			_add_box(base, Vector3(0.07, 0.96, 0.07), Vector3(lx, -0.52, lz), leg_mat)
	_add_box(base, Vector3(0.92, 0.03, 0.62), Vector3(0.0, 0.015, 0.0), grass_mat)

	_office_stadium_tiers.clear()
	for lv: int in range(4):
		var t: Node3D = Node3D.new()
		t.name = "OfficeStadTier_%d" % lv
		base.add_child(t)
		_office_stadium_tiers.append(t)

	# Lv0: 小型露天看台 (單邊看台 + 矮圍欄)
	var t0: Node3D = _office_stadium_tiers[0]
	_add_box(t0, Vector3(0.82, 0.14, 0.14), Vector3(0.0, 0.08, -0.34), concrete_m)
	_add_box(t0, Vector3(0.84, 0.03, 0.10), Vector3(0.0, 0.16, -0.34), _mat_club_accent)
	_add_box(t0, Vector3(0.10, 0.09, 0.50), Vector3(-0.48, 0.055, 0.0), concrete_m)
	_add_box(t0, Vector3(0.10, 0.09, 0.50), Vector3(0.48, 0.055, 0.0), concrete_m)

	# Lv1: 擴建三面看台 + 四角照明燈塔
	var t1: Node3D = _office_stadium_tiers[1]
	_add_box(t1, Vector3(0.92, 0.22, 0.18), Vector3(0.0, 0.12, -0.36), concrete_m)
	_add_box(t1, Vector3(0.94, 0.04, 0.18), Vector3(0.0, 0.25, -0.34), dome_m)
	_add_box(t1, Vector3(0.15, 0.16, 0.56), Vector3(-0.50, 0.09, 0.0), concrete_m)
	_add_box(t1, Vector3(0.15, 0.16, 0.56), Vector3(0.50, 0.09, 0.0), concrete_m)
	for cx: float in [-0.52, 0.52]:
		for cz: float in [-0.36, 0.34]:
			_add_box(t1, Vector3(0.025, 0.38, 0.025), Vector3(cx, 0.19, cz), _mat_steel)
			_add_box(t1, Vector3(0.07, 0.04, 0.04), Vector3(cx, 0.39, cz), glow_m)

	# Lv2: 雙層環形看台 + 懸臂頂棚 + 巨型記分牌
	var t2: Node3D = _office_stadium_tiers[2]
	_add_box(t2, Vector3(1.02, 0.34, 0.22), Vector3(0.0, 0.18, -0.38), _mat_club_dark)
	_add_box(t2, Vector3(1.04, 0.05, 0.28), Vector3(0.0, 0.37, -0.32), dome_m)
	_add_box(t2, Vector3(1.04, 0.03, 0.06), Vector3(0.0, 0.35, -0.18), _mat_club_accent)
	for sx: float in [-1.0, 1.0]:
		_add_box(t2, Vector3(0.20, 0.28, 0.64), Vector3(sx * 0.52, 0.15, 0.0), _mat_club_dark)
		_add_box(t2, Vector3(0.22, 0.04, 0.66), Vector3(sx * 0.48, 0.31, 0.0), dome_m)
	_add_box(t2, Vector3(0.84, 0.14, 0.12), Vector3(0.0, 0.08, 0.34), concrete_m)
	_add_box(t2, Vector3(0.22, 0.14, 0.04), Vector3(0.42, 0.38, -0.34), glow_m)

	# Lv3: 頂棚夜間巨蛋 (拱形屋頂骨架 + 全圈發光光環 + 巨型場館!)
	var t3: Node3D = _office_stadium_tiers[3]
	for arch_x: float in [-0.36, -0.12, 0.12, 0.36]:
		_add_box(t3, Vector3(0.045, 0.46, 0.045), Vector3(arch_x, 0.24, -0.42), dome_m)
		_add_box(t3, Vector3(0.045, 0.045, 0.72), Vector3(arch_x, 0.46, -0.06), dome_m)
		_add_box(t3, Vector3(0.045, 0.40, 0.045), Vector3(arch_x, 0.22, 0.30), dome_m)
	_add_box(t3, Vector3(1.12, 0.06, 0.26), Vector3(0.0, 0.48, -0.26), dome_m)
	_add_box(t3, Vector3(1.12, 0.06, 0.22), Vector3(0.0, 0.45, 0.20), dome_m)
	_add_box(t3, Vector3(1.10, 0.035, 0.06), Vector3(0.0, 0.44, -0.10), glow_m)
	_add_box(t3, Vector3(1.10, 0.035, 0.06), Vector3(0.0, 0.43, 0.08), _mat_club_accent)
	for sx3: float in [-1.0, 1.0]:
		_add_box(t3, Vector3(0.24, 0.38, 0.74), Vector3(sx3 * 0.54, 0.20, -0.04), _mat_club_dark)
		_add_box(t3, Vector3(0.26, 0.05, 0.76), Vector3(sx3 * 0.50, 0.43, -0.04), dome_m)

	for lv2: int in range(4):
		_office_stadium_tiers[lv2].visible = (lv2 == 0)


func _build_office_trophy_cabinet() -> void:
	# 社長室右側低身紅木榮譽陳列矮櫃 — 優雅乾淨、徹底移除遮窗大藍盒，冠軍獎盃整齊排喺紅木枱面！
	var cab: Node3D = Node3D.new()
	cab.name = "OfficeTrophyCabinet3D"
	cab.position = Vector3(2.02, 0.02, -0.32)
	cab.rotation_degrees = Vector3(0.0, -38.0, 0.0)
	_office_root.add_child(cab)

	var wood_dark: StandardMaterial3D = _make_std_mat(Color(0.32, 0.17, 0.10, 1.0), 0.36)
	var wood_shelf: StandardMaterial3D = _make_std_mat(Color(0.46, 0.26, 0.14, 1.0), 0.28)
	var brass_trim: StandardMaterial3D = _make_std_mat(Color(0.92, 0.76, 0.30, 1.0), 0.22)
	brass_trim.metallic = 0.78

	# Low executive mahogany credenza (height 0.76m — keeps entire office window open!)
	_add_box(cab, Vector3(1.36, 0.72, 0.42), Vector3(0.0, 0.36, 0.0), wood_dark)
	_add_box(cab, Vector3(1.42, 0.05, 0.48), Vector3(0.0, 0.745, 0.0), wood_shelf)
	_add_box(cab, Vector3(0.44, 0.04, 0.02), Vector3(-0.32, 0.56, 0.215), brass_trim)
	_add_box(cab, Vector3(0.44, 0.04, 0.02), Vector3(0.32, 0.56, 0.215), brass_trim)

	_office_trophy_root = Node3D.new()
	_office_trophy_root.name = "TrophiesHolder"
	cab.add_child(_office_trophy_root)
	_sync_office_trophies(0)


func _sync_office_trophies(trophy_count: int) -> void:
	if _office_trophy_root == null or trophy_count == _last_trophy_count:
		return
	_last_trophy_count = trophy_count
	for ch: Node in _office_trophy_root.get_children():
		ch.queue_free()

	var gold_m: StandardMaterial3D = _make_std_mat(Color(0.96, 0.80, 0.22, 1.0), 0.20)
	gold_m.metallic = 0.84
	var silver_m: StandardMaterial3D = _make_std_mat(Color(0.86, 0.90, 0.96, 1.0), 0.20)
	silver_m.metallic = 0.84
	var base_m: StandardMaterial3D = _make_std_mat(Color(0.14, 0.08, 0.06, 1.0), 0.38)

	# Display club founding emblem or gleaming 3D championship trophies cleanly atop the mahogany credenza
	var show_n: int = mini(trophy_count, 6)
	if show_n == 0:
		_add_box(_office_trophy_root, Vector3(0.24, 0.05, 0.16), Vector3(0.0, 0.795, 0.0), base_m)
		_add_cyl(_office_trophy_root, 0.072, 0.072, 0.022, Vector3(0.0, 0.90, 0.0), gold_m, 14, Vector3(90.0, 0.0, 0.0))
		return

	for i: int in range(show_n):
		var tx: float = -0.52 + float(i) * (1.04 / float(maxi(1, show_n - 1))) if show_n > 1 else 0.0
		var tz: float = -0.04 if (i % 2 == 0) else 0.06
		var cup_mat: StandardMaterial3D = gold_m if (i % 2 == 0) else silver_m
		var cup: Node3D = Node3D.new()
		cup.position = Vector3(tx, 0.77, tz)
		_office_trophy_root.add_child(cup)
		_add_box(cup, Vector3(0.13, 0.06, 0.13), Vector3(0.0, 0.03, 0.0), base_m)
		_add_cyl(cup, 0.022, 0.040, 0.11, Vector3(0.0, 0.115, 0.0), cup_mat, 10)
		_add_cyl(cup, 0.078, 0.038, 0.16, Vector3(0.0, 0.245, 0.0), cup_mat, 12)
		_add_box(cup, Vector3(0.20, 0.022, 0.022), Vector3(0.0, 0.27, 0.0), cup_mat)


func _apply_office_season_lighting(month_num: int) -> void:
	if _office_key_light == null or _office_rim_light == null:
		return
	if month_num >= 3 and month_num <= 5:
		# 春季櫻花暖陽 (Spring Warm)
		_office_key_light.light_color = Color(1.0, 0.96, 0.92, 1.0)
		_office_rim_light.light_color = Color(1.0, 0.88, 0.84, 1.0)
	elif month_num >= 6 and month_num <= 8:
		# 盛夏清爽日光 (Summer Bright)
		_office_key_light.light_color = Color(0.98, 0.99, 1.0, 1.0)
		_office_rim_light.light_color = Color(1.0, 0.94, 0.72, 1.0)
	elif month_num >= 9 and month_num <= 11:
		# 秋季黃昏金光 (Autumn Golden Sunset)
		_office_key_light.light_color = Color(1.0, 0.90, 0.78, 1.0)
		_office_rim_light.light_color = Color(1.0, 0.72, 0.44, 1.0)
	else:
		# 冬季清冽藍調 (Winter Crisp)
		_office_key_light.light_color = Color(0.90, 0.95, 1.0, 1.0)
		_office_rim_light.light_color = Color(0.76, 0.88, 1.0, 1.0)


func _build_office_secretary_desk() -> void:
	# 1. Left-Center: Secretary's Executive Desk + Ergonomic Swivel Office Chair (特大號經典左側秘書枱！)
	var desk: Node3D = Node3D.new()
	desk.name = "SecretaryDesk3D"
	desk.position = Vector3(-0.92, 0.02, 0.92)
	desk.rotation_degrees = Vector3(0.0, 24.0, 0.0)
	_office_root.add_child(desk)

	var oak_top: StandardMaterial3D = _make_std_mat(Color(0.58, 0.37, 0.21, 1.0), 0.28)
	var walnut_body: StandardMaterial3D = _make_std_mat(Color(0.36, 0.22, 0.13, 1.0), 0.48)
	var leather_pad: StandardMaterial3D = _make_std_mat(Color(0.10, 0.22, 0.17, 1.0), 0.54)
	var brass_mat: StandardMaterial3D = _make_std_mat(Color(0.96, 0.80, 0.30, 1.0), 0.18)
	brass_mat.metallic = 0.75
	var pc_case: StandardMaterial3D = _make_std_mat(Color(0.86, 0.88, 0.91, 1.0), 0.40)
	var pc_screen: StandardMaterial3D = _make_std_mat(Color(0.24, 0.68, 0.98, 1.0), 0.12, true)
	var paper_mat: StandardMaterial3D = _make_std_mat(Color(0.98, 0.96, 0.92, 1.0), 0.72)
	var folder_blue: StandardMaterial3D = _make_std_mat(Color(0.16, 0.38, 0.78, 1.0), 0.50)
	var folder_red: StandardMaterial3D = _make_std_mat(Color(0.80, 0.22, 0.24, 1.0), 0.50)
	var mug_mat: StandardMaterial3D = _make_std_mat(Color(0.96, 0.92, 0.84, 1.0), 0.32)
	var chair_leather: StandardMaterial3D = _make_std_mat(Color(0.28, 0.13, 0.18, 1.0), 0.44)
	var chrome_mat: StandardMaterial3D = _make_std_mat(Color(0.78, 0.82, 0.86, 1.0), 0.22)
	chrome_mat.metallic = 0.82

	# Polished wooden desk top, front modesty panel & twin side drawer pedestals
	_add_box(desk, Vector3(1.66, 0.072, 0.72), Vector3(0.0, 0.76, 0.0), oak_top)
	_add_box(desk, Vector3(1.54, 0.70, 0.055), Vector3(0.0, 0.38, 0.28), walnut_body)
	_add_box(desk, Vector3(0.38, 0.72, 0.64), Vector3(-0.60, 0.37, 0.0), walnut_body)
	_add_box(desk, Vector3(0.38, 0.72, 0.64), Vector3(0.60, 0.37, 0.0), walnut_body)
	for dy: float in [0.22, 0.42, 0.60]:
		_add_box(desk, Vector3(0.11, 0.020, 0.026), Vector3(-0.60, dy, -0.33), brass_mat)
		_add_box(desk, Vector3(0.11, 0.020, 0.026), Vector3(0.60, dy, -0.33), brass_mat)
	_add_box(desk, Vector3(0.32, 0.078, 0.028), Vector3(0.0, 0.835, 0.25), brass_mat, Vector3(-16.0, 0.0, 0.0))

	# Green leather blotter + keyboard + 2002 LCD monitor
	_add_box(desk, Vector3(0.60, 0.012, 0.36), Vector3(0.0, 0.802, -0.02), leather_pad)
	_add_box(desk, Vector3(0.38, 0.018, 0.13), Vector3(0.02, 0.815, -0.14), pc_case)

	var mon_pivot: Node3D = Node3D.new()
	mon_pivot.position = Vector3(0.46, 0.80, -0.02)
	mon_pivot.rotation_degrees = Vector3(0.0, -34.0, 0.0)
	desk.add_child(mon_pivot)
	_add_box(mon_pivot, Vector3(0.15, 0.024, 0.13), Vector3(0.0, 0.012, 0.0), pc_case)
	_add_box(mon_pivot, Vector3(0.052, 0.13, 0.052), Vector3(0.0, 0.08, 0.0), pc_case)
	_add_box(mon_pivot, Vector3(0.38, 0.28, 0.052), Vector3(0.0, 0.25, 0.0), pc_case)
	_add_box(mon_pivot, Vector3(0.33, 0.22, 0.012), Vector3(0.0, 0.25, -0.026), pc_screen)

	# Stacked club scouting folders + desk calendar + coffee mug
	_add_box(desk, Vector3(0.25, 0.022, 0.30), Vector3(-0.48, 0.81, -0.06), folder_blue, Vector3(0.0, 8.0, 0.0))
	_add_box(desk, Vector3(0.23, 0.018, 0.28), Vector3(-0.46, 0.832, -0.05), folder_red, Vector3(0.0, -6.0, 0.0))
	_add_box(desk, Vector3(0.20, 0.012, 0.25), Vector3(-0.45, 0.848, -0.05), paper_mat, Vector3(0.0, -2.0, 0.0))
	_add_box(desk, Vector3(0.14, 0.11, 0.08), Vector3(-0.28, 0.855, 0.14), paper_mat, Vector3(-18.0, 14.0, 0.0))
	_add_cyl(desk, 0.042, 0.038, 0.095, Vector3(0.22, 0.85, 0.15), mug_mat, 10)
	_add_cyl(desk, 0.034, 0.034, 0.012, Vector3(0.22, 0.892, 0.15), walnut_body, 10)

	# Secretary's Swivel Office Chair positioned neatly behind her desk
	var chair: Node3D = Node3D.new()
	chair.name = "SecretaryChair3D"
	chair.position = Vector3(0.0, 0.0, -0.56)
	desk.add_child(chair)
	_add_cyl(chair, 0.032, 0.032, 0.44, Vector3(0.0, 0.22, 0.0), chrome_mat, 10)
	for leg_i: int in range(5):
		var a_deg: float = float(leg_i) * 72.0
		var rad: float = deg_to_rad(a_deg)
		_add_box(chair, Vector3(0.035, 0.028, 0.26), Vector3(sin(rad) * 0.13, 0.04, cos(rad) * 0.13), chrome_mat, Vector3(0.0, a_deg, 0.0))
	_add_box(chair, Vector3(0.46, 0.075, 0.44), Vector3(0.0, 0.46, 0.0), chair_leather)
	_add_box(chair, Vector3(0.44, 0.56, 0.075), Vector3(0.0, 0.78, -0.20), chair_leather, Vector3(-7.0, 0.0, 0.0))
	_add_box(chair, Vector3(0.05, 0.04, 0.34), Vector3(-0.24, 0.64, -0.02), walnut_body)
	_add_box(chair, Vector3(0.05, 0.04, 0.34), Vector3(0.24, 0.64, -0.02), walnut_body)

	# 2. Right Side: President's (My) Executive Desk Corner (另一邊係社長自己張枱，遙望秘書同窗外景色！)
	var my_desk: Node3D = Node3D.new()
	my_desk.name = "PresidentDesk3D"
	my_desk.position = Vector3(1.62, 0.0, 2.12)
	my_desk.rotation_degrees = Vector3(0.0, -24.0, 0.0)
	_office_root.add_child(my_desk)
	var mahog_top: StandardMaterial3D = _make_std_mat(Color(0.44, 0.24, 0.14, 1.0), 0.24)
	_add_box(my_desk, Vector3(1.90, 0.085, 0.92), Vector3(0.0, 0.76, 0.0), mahog_top)
	_add_box(my_desk, Vector3(1.78, 0.72, 0.76), Vector3(0.0, 0.36, 0.06), walnut_body)
	_add_box(my_desk, Vector3(0.76, 0.014, 0.44), Vector3(-0.18, 0.81, 0.04), leather_pad)
	_add_box(my_desk, Vector3(0.38, 0.088, 0.032), Vector3(-0.32, 0.848, -0.34), brass_mat, Vector3(16.0, 0.0, 0.0))
	_add_box(my_desk, Vector3(0.26, 0.016, 0.34), Vector3(-0.22, 0.822, 0.06), paper_mat, Vector3(0.0, 12.0, 0.0))
	_add_cyl(my_desk, 0.048, 0.052, 0.06, Vector3(0.36, 0.835, -0.18), brass_mat, 10)
	_add_cyl(my_desk, 0.009, 0.009, 0.18, Vector3(0.36, 0.92, -0.18), walnut_body, 8, Vector3(14.0, 0.0, -18.0))


func _build_office_secretary() -> void:
	_office_secretary = Node3D.new()
	_office_secretary.name = "OfficeSecretary3D"
	_office_secretary.position = Vector3(-2.55, 0.04, -0.52)
	_office_secretary.rotation_degrees = Vector3(0.0, 78.0, 0.0)
	_office_secretary.scale = Vector3(1.06, 1.06, 1.06)
	_office_root.add_child(_office_secretary)

	var blazer_charcoal: StandardMaterial3D = _make_std_mat(Color(0.20, 0.24, 0.34, 1.0), 0.46)
	var skirt_charcoal: StandardMaterial3D = _make_std_mat(Color(0.15, 0.19, 0.28, 1.0), 0.52)
	var blouse_cream: StandardMaterial3D = _make_std_mat(Color(0.98, 0.96, 0.91, 1.0), 0.40)
	var gold_btn: StandardMaterial3D = _make_std_mat(Color(0.98, 0.84, 0.34, 1.0), 0.20)
	gold_btn.metallic = 0.78
	var skin_mat: StandardMaterial3D = RTWHeadBuilder.make_skin_material("face_secretary", Color.WHITE, 0.96)
	var shoe_mat: StandardMaterial3D = _make_std_mat(Color(0.12, 0.12, 0.16, 1.0), 0.36)
	var board_mat: StandardMaterial3D = _make_std_mat(Color(0.46, 0.28, 0.16, 1.0), 0.58)

	# Grounded contact floor shadow oval on the Persian rug
	_add_cyl(_office_secretary, 0.36, 0.36, 0.014, Vector3(0.0, 0.01, 0.0), _mat_shadow_disc, 14)

	# Articulated Left & Right Legs with real knee hinges so she walks smoothly AND sits naturally on her swivel chair!
	_office_sec_l_leg = Node3D.new()
	_office_sec_l_leg.position = Vector3(-0.080, 0.72, 0.0)
	_office_secretary.add_child(_office_sec_l_leg)
	_add_cyl(_office_sec_l_leg, 0.058, 0.044, 0.34, Vector3(0.0, -0.17, 0.0), skin_mat, 12)
	_office_sec_l_shin = Node3D.new()
	_office_sec_l_shin.position = Vector3(0.0, -0.34, 0.0)
	_office_sec_l_leg.add_child(_office_sec_l_shin)
	_add_cyl(_office_sec_l_shin, 0.046, 0.030, 0.33, Vector3(0.0, -0.165, 0.0), skin_mat, 12)
	_add_sphere(_office_sec_l_shin, 0.044, Vector3(0.0, -0.34, 0.03), shoe_mat, 10, 6, Vector3(0.95, 0.72, 2.05))

	_office_sec_r_leg = Node3D.new()
	_office_sec_r_leg.position = Vector3(0.080, 0.72, 0.0)
	_office_secretary.add_child(_office_sec_r_leg)
	_add_cyl(_office_sec_r_leg, 0.058, 0.044, 0.34, Vector3(0.0, -0.17, 0.0), skin_mat, 12)
	_office_sec_r_shin = Node3D.new()
	_office_sec_r_shin.position = Vector3(0.0, -0.34, 0.0)
	_office_sec_r_leg.add_child(_office_sec_r_shin)
	_add_cyl(_office_sec_r_shin, 0.046, 0.030, 0.33, Vector3(0.0, -0.165, 0.0), skin_mat, 12)
	_add_sphere(_office_sec_r_shin, 0.044, Vector3(0.0, -0.34, 0.03), shoe_mat, 10, 6, Vector3(0.95, 0.72, 2.05))

	# Upper body pivot at waist (Y=0.72)
	_office_sec_body = Node3D.new()
	_office_sec_body.position = Vector3(0.0, 0.72, 0.0)
	_office_secretary.add_child(_office_sec_body)

	# Flared tailored skirt + sculpted waist-to-bust blazer + rounded shoulders
	_add_cyl(_office_sec_body, 0.145, 0.188, 0.39, Vector3(0.0, 0.07, 0.0), skirt_charcoal, 16, Vector3.ZERO)
	_add_cyl(_office_sec_body, 0.168, 0.125, 0.40, Vector3(0.0, 0.44, 0.0), blazer_charcoal, 16, Vector3.ZERO)
	_add_sphere(_office_sec_body, 0.155, Vector3(0.0, 0.56, 0.01), blazer_charcoal, 14, 10, Vector3(1.12, 0.62, 0.68))
	_add_sphere(_office_sec_body, 0.068, Vector3(-0.185, 0.58, 0.0), blazer_charcoal, 10, 8)
	_add_sphere(_office_sec_body, 0.068, Vector3(0.185, 0.58, 0.0), blazer_charcoal, 10, 8)
	_add_cyl(_office_sec_body, 0.088, 0.052, 0.24, Vector3(0.0, 0.52, 0.085), blouse_cream, 12)
	_add_sphere(_office_sec_body, 0.016, Vector3(-0.048, 0.35, 0.122), gold_btn, 8, 5)
	_add_sphere(_office_sec_body, 0.016, Vector3(0.048, 0.35, 0.122), gold_btn, 8, 5)

	# Articulated Left Arm (smooth tapered sleeves holding clipboard)
	_office_sec_l_arm = Node3D.new()
	_office_sec_l_arm.position = Vector3(-0.195, 0.58, 0.0)
	_office_sec_body.add_child(_office_sec_l_arm)
	_add_cyl(_office_sec_l_arm, 0.046, 0.036, 0.35, Vector3(0.0, -0.17, 0.04), blazer_charcoal, 10, Vector3(-24.0, 0.0, 8.0))
	_add_sphere(_office_sec_l_arm, 0.038, Vector3(0.03, -0.32, 0.12), skin_mat, 10, 6)
	_add_box(_office_sec_l_arm, Vector3(0.22, 0.30, 0.018), Vector3(0.11, -0.28, 0.18), board_mat, Vector3(-22.0, 14.0, 0.0))
	_add_box(_office_sec_l_arm, Vector3(0.17, 0.23, 0.022), Vector3(0.11, -0.28, 0.188), blouse_cream, Vector3(-22.0, 14.0, 0.0))

	# Articulated Right Arm (slender smooth sleeve + hand)
	_office_sec_r_arm = Node3D.new()
	_office_sec_r_arm.position = Vector3(0.195, 0.58, 0.0)
	_office_sec_body.add_child(_office_sec_r_arm)
	_add_cyl(_office_sec_r_arm, 0.046, 0.036, 0.36, Vector3(0.0, -0.18, 0.0), blazer_charcoal, 10, Vector3(0.0, 0.0, -8.0))
	_add_sphere(_office_sec_r_arm, 0.038, Vector3(0.02, -0.37, 0.02), skin_mat, 10, 6)

	# Slender Neck & Realistic Proportioned 3D Secretary Head
	_add_cyl(_office_sec_body, 0.042, 0.048, 0.11, Vector3(0.0, 0.67, 0.0), skin_mat, 12)
	_office_sec_head = Node3D.new()
	_office_sec_head.position = Vector3(0.0, 0.86, 0.0)
	_office_sec_head.scale = Vector3(0.54, 0.54, 0.54)
	_office_sec_body.add_child(_office_sec_head)

	var sec_rtw_head: Node3D = RTWHeadBuilder.build_rtw_head_node(
		"face_secretary", 99, Color(0.34, 0.21, 0.17), Color.WHITE, false, Color.WHITE, true
	)
	_office_sec_head.add_child(sec_rtw_head)

	_office_sec_walk_progress = 0.0
	_office_sec_bow_timer = 0.0
	_office_sec_sit_progress = 0.0
	_office_sec_greet_timer = 0.0


func trigger_office_secretary_walk_in() -> void:
	_office_sec_walk_progress = 0.0
	_office_sec_bow_timer = 0.0
	_office_sec_sit_progress = 0.0
	_office_sec_greet_timer = 0.0
	if _office_secretary != null:
		_office_secretary.position = Vector3(-2.55, 0.04, -0.52)
		_office_secretary.rotation_degrees = Vector3(0.0, 78.0, 0.0)
	if _office_sec_body != null:
		_office_sec_body.position.y = 0.72
		_office_sec_body.rotation = Vector3.ZERO
	if _office_sec_l_leg != null:
		_office_sec_l_leg.rotation = Vector3.ZERO
	if _office_sec_r_leg != null:
		_office_sec_r_leg.rotation = Vector3.ZERO
	if _office_sec_l_shin != null:
		_office_sec_l_shin.rotation = Vector3.ZERO
	if _office_sec_r_shin != null:
		_office_sec_r_shin.rotation = Vector3.ZERO
	if _office_sec_l_arm != null:
		_office_sec_l_arm.rotation = Vector3.ZERO
	if _office_sec_r_arm != null:
		_office_sec_r_arm.rotation = Vector3.ZERO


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

	# ★ Clean Eye-Level 360° Japanese Park, Tokyo/Yokohama Skyline & Mt Fuji Horizon Panorama
	# Encloses both Stadium & Clubhouse/Training Ground seamlessly with sky-fade top & treeline base (NO weird flat walls!)
	if _tex_stadium_skyline != null:
		var sky_cyl: CylinderMesh = CylinderMesh.new()
		sky_cyl.top_radius = 96.0
		sky_cyl.bottom_radius = 96.0
		sky_cyl.height = 38.0
		sky_cyl.radial_segments = 48
		sky_cyl.cap_top = false
		sky_cyl.cap_bottom = false
		var sky_mat: StandardMaterial3D = StandardMaterial3D.new()
		sky_mat.albedo_texture = _tex_stadium_skyline
		sky_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sky_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		sky_mat.uv1_scale = Vector3(2.0, 1.0, 1.0)
		var sky_mi: MeshInstance3D = MeshInstance3D.new()
		sky_mi.name = "StadiumSkylinePanorama360"
		sky_mi.mesh = sky_cyl
		sky_mi.material_override = sky_mat
		sky_mi.position = Vector3(0.0, 16.0, 10.0)
		land_root.add_child(sky_mi)

	# Soft floating 3D foreground clouds drifting gently across the upper sky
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

	# Outer stadium perimeter apron (clean dark asphalt/track surround)
	var track_mesh: PlaneMesh = PlaneMesh.new()
	track_mesh.size = Vector2(68.0, 48.0)
	var track_mi: MeshInstance3D = MeshInstance3D.new()
	track_mi.mesh = track_mesh
	track_mi.position = Vector3(0.0, -0.07, 0.0)
	track_mi.material_override = _make_std_mat(Color(0.28, 0.30, 0.34, 1.0), 0.94)
	_stadium_root.add_child(track_mi)

	# Wide lush grass apron reaching cleanly to perimeter ad boards & retaining walls
	var apron_mesh: PlaneMesh = PlaneMesh.new()
	apron_mesh.size = Vector2(44.0, 29.0)
	var apron_mi: MeshInstance3D = MeshInstance3D.new()
	apron_mi.mesh = apron_mesh
	apron_mi.position = Vector3(0.0, -0.03, 0.0)
	apron_mi.material_override = _make_std_mat(Color(0.16, 0.46, 0.18, 1.0), 0.90)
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

	# Crisp J-League sponsor ad boards + Concrete lower parapet wall & handrail + Low South barrier
	_build_stadium_ad_boards(_stadium_root)
	_build_supporter_banners(_stadium_root)
	_add_box(_stadium_root, Vector3(40.0, 0.55, 0.35), Vector3(0.0, 0.28, 12.2), _mat_club_dark)

	# 4 Tall Corner Floodlight Towers visible across all stadium tiers
	_build_floodlight_towers(_stadium_root)

	# 4 Toggleable 3D Stadium Upgrade Tiers (Lv 0..3) using dead-level straight-on crowd_stands.jpg!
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

	# Giant Illuminated Stadium Jumbotron Scoreboard mounted above North Stand
	_build_stadium_jumbotron(_stadium_root)

	# 3D Match Weather Rain Streaks & Slide-Tackle Turf Spray + Ball Shot Trail
	_build_match_vfx_nodes(_stadium_root)

	# v8.0 真實 3D 立體觀眾群 (MultiMeshInstance3D: 軀幹球衣＋頭像＋人浪歡呼＋入波閃光燈)
	_build_live_3d_crowd(_stadium_root)


func _build_live_3d_crowd(parent: Node3D) -> void:
	_crowd_seats.clear()
	var rng_c: RandomNumberGenerator = RandomNumberGenerator.new()
	rng_c.seed = 20020808

	# 1. North Main Stand Lower (tier 0: 6 rows x 44 seats)
	for r: int in range(6):
		var t: float = float(r) / 5.0
		var z_row: float = lerpf(-13.8, -19.5, t)
		var y_row: float = lerpf(1.45, 4.95, t)
		for c: int in range(44):
			var x_seat: float = lerpf(-20.4, 20.4, float(c) / 43.0) + rng_c.randf_range(-0.18, 0.18)
			_crowd_seats.append({
				"pos": Vector3(x_seat, y_row, z_row),
				"yaw": 0.0,
				"tier": 0,
				"away": false,
				"phase": float(c) * 0.22 + float(r) * 0.55 + rng_c.randf_range(0.0, 1.5),
				"seed": rng_c.randf(),
				"active": true,
			})

	# 2. North Main Stand Upper (tier 2: 4 rows x 42 seats)
	for r2: int in range(4):
		var t2: float = float(r2) / 3.0
		var z_row2: float = lerpf(-22.2, -26.2, t2)
		var y_row2: float = lerpf(7.85, 10.65, t2)
		for c2: int in range(42):
			var x_seat2: float = lerpf(-20.6, 20.6, float(c2) / 41.0) + rng_c.randf_range(-0.18, 0.18)
			_crowd_seats.append({
				"pos": Vector3(x_seat2, y_row2, z_row2),
				"yaw": 0.0,
				"tier": 2,
				"away": false,
				"phase": float(c2) * 0.24 + float(r2) * 0.60 + rng_c.randf_range(0.0, 1.5),
				"seed": rng_c.randf(),
				"active": true,
			})

	# 3. West Behind-Goal Stand Lower (tier 0: Home Ultras! 5 rows x 24 seats)
	for rw: int in range(5):
		var tw: float = float(rw) / 4.0
		var x_roww: float = lerpf(-20.1, -24.5, tw)
		var y_roww: float = lerpf(1.45, 4.10, tw)
		for cw: int in range(24):
			var z_sw: float = lerpf(-11.8, 11.8, float(cw) / 23.0) + rng_c.randf_range(-0.16, 0.16)
			_crowd_seats.append({
				"pos": Vector3(x_roww, y_roww, z_sw),
				"yaw": PI * 0.5,
				"tier": 0,
				"away": false,
				"phase": float(cw) * 0.28 + float(rw) * 0.50 + rng_c.randf_range(0.0, 1.5),
				"seed": rng_c.randf(),
				"active": true,
			})

	# 4. East Behind-Goal Stand Lower (tier 0: Away Fan Section! 5 rows x 24 seats)
	for re: int in range(5):
		var te: float = float(re) / 4.0
		var x_rowe: float = lerpf(20.1, 24.5, te)
		var y_rowe: float = lerpf(1.45, 4.10, te)
		for ce: int in range(24):
			var z_se: float = lerpf(-11.8, 11.8, float(ce) / 23.0) + rng_c.randf_range(-0.16, 0.16)
			_crowd_seats.append({
				"pos": Vector3(x_rowe, y_rowe, z_se),
				"yaw": -PI * 0.5,
				"tier": 0,
				"away": (ce >= 4 and ce <= 20),
				"phase": float(ce) * 0.28 + float(re) * 0.50 + rng_c.randf_range(0.0, 1.5),
				"seed": rng_c.randf(),
				"active": true,
			})

	# 5. West & East Upper Decks (tier 2: 3 rows x 20 seats each)
	for side_s: float in [-1.0, 1.0]:
		for ru: int in range(3):
			var tu: float = float(ru) / 2.0
			var x_ru: float = side_s * lerpf(27.3, 30.1, tu)
			var y_ru: float = lerpf(7.15, 9.15, tu)
			for cu: int in range(20):
				var z_su: float = lerpf(-11.4, 11.4, float(cu) / 19.0) + rng_c.randf_range(-0.16, 0.16)
				_crowd_seats.append({
					"pos": Vector3(x_ru, y_ru, z_su),
					"yaw": -side_s * PI * 0.5,
					"tier": 2,
					"away": (side_s > 0.0 and cu >= 5 and cu <= 15),
					"phase": float(cu) * 0.30 + float(ru) * 0.65 + rng_c.randf_range(0.0, 1.5),
					"seed": rng_c.randf(),
					"active": true,
				})

	var total_n: int = _crowd_seats.size()

	# Torso MultiMesh (rounded shoulder/jersey capsule silhouette with vertex instance colors)
	var torso_mesh: CapsuleMesh = CapsuleMesh.new()
	torso_mesh.radius = 0.175
	torso_mesh.height = 0.56
	torso_mesh.radial_segments = 8
	torso_mesh.rings = 4
	var torso_mat: StandardMaterial3D = StandardMaterial3D.new()
	torso_mat.vertex_color_use_as_albedo = true
	torso_mat.roughness = 0.80
	torso_mesh.material = torso_mat

	var mm_torso: MultiMesh = MultiMesh.new()
	mm_torso.transform_format = MultiMesh.TRANSFORM_3D
	mm_torso.use_colors = true
	mm_torso.mesh = torso_mesh
	mm_torso.instance_count = total_n

	_crowd_torso_mm = MultiMeshInstance3D.new()
	_crowd_torso_mm.name = "LiveCrowdTorsos3D"
	_crowd_torso_mm.multimesh = mm_torso
	parent.add_child(_crowd_torso_mm)

	# Head MultiMesh (human head spheres with varied skin/hair tones)
	var head_mesh: SphereMesh = SphereMesh.new()
	head_mesh.radius = 0.14
	head_mesh.height = 0.28
	head_mesh.radial_segments = 7
	head_mesh.rings = 4
	var head_mat: StandardMaterial3D = StandardMaterial3D.new()
	head_mat.vertex_color_use_as_albedo = true
	head_mat.roughness = 0.78
	head_mesh.material = head_mat

	var mm_head: MultiMesh = MultiMesh.new()
	mm_head.transform_format = MultiMesh.TRANSFORM_3D
	mm_head.use_colors = true
	mm_head.mesh = head_mesh
	mm_head.instance_count = total_n

	_crowd_head_mm = MultiMeshInstance3D.new()
	_crowd_head_mm.name = "LiveCrowdHeads3D"
	_crowd_head_mm.multimesh = mm_head
	parent.add_child(_crowd_head_mm)

	# Waving Club Scarves / Raised Cheering Arms MultiMesh (bursts high overhead during goals & cheers!)
	var scarf_mesh: BoxMesh = BoxMesh.new()
	scarf_mesh.size = Vector3(0.58, 0.10, 0.05)
	var scarf_mat: StandardMaterial3D = StandardMaterial3D.new()
	scarf_mat.vertex_color_use_as_albedo = true
	scarf_mat.roughness = 0.72
	scarf_mesh.material = scarf_mat

	var mm_scarf: MultiMesh = MultiMesh.new()
	mm_scarf.transform_format = MultiMesh.TRANSFORM_3D
	mm_scarf.use_colors = true
	mm_scarf.mesh = scarf_mesh
	mm_scarf.instance_count = total_n

	_crowd_scarf_mm = MultiMeshInstance3D.new()
	_crowd_scarf_mm.name = "LiveCrowdScarves3D"
	_crowd_scarf_mm.multimesh = mm_scarf
	parent.add_child(_crowd_scarf_mm)

	# Stadium Camera Flashes in stands during goals & Hikari moments!
	var flash_quad: BoxMesh = BoxMesh.new()
	flash_quad.size = Vector3(0.32, 0.32, 0.32)
	var flash_mat: StandardMaterial3D = StandardMaterial3D.new()
	flash_mat.albedo_color = Color(1.0, 0.99, 0.88, 1.0)
	flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash_quad.material = flash_mat
	_crowd_flash_particles = CPUParticles3D.new()
	_crowd_flash_particles.name = "CrowdCameraFlashes"
	_crowd_flash_particles.position = Vector3(0.0, 4.6, -16.8)
	_crowd_flash_particles.emitting = false
	_crowd_flash_particles.amount = 28
	_crowd_flash_particles.lifetime = 0.22
	_crowd_flash_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_crowd_flash_particles.emission_box_extents = Vector3(20.0, 2.8, 3.2)
	_crowd_flash_particles.gravity = Vector3.ZERO
	_crowd_flash_particles.initial_velocity_min = 0.0
	_crowd_flash_particles.initial_velocity_max = 0.2
	_crowd_flash_particles.mesh = flash_quad
	parent.add_child(_crowd_flash_particles)

	_sync_live_crowd(0.72, 0, Color(0.10, 0.38, 0.86, 1.0), Color(0.84, 0.16, 0.20, 1.0))


func _sync_live_crowd(fill_ratio: float, stad_lv: int, home_col: Color, away_col: Color) -> void:
	if _crowd_torso_mm == null or _crowd_head_mm == null:
		return
	var mm_t: MultiMesh = _crowd_torso_mm.multimesh
	var mm_h: MultiMesh = _crowd_head_mm.multimesh
	var mm_s: MultiMesh = _crowd_scarf_mm.multimesh if _crowd_scarf_mm != null else null
	var clamped_fill: float = clampf(fill_ratio, 0.28, 1.0)
	var civ_palette: Array[Color] = [
		Color(0.92, 0.93, 0.96, 1.0),
		Color(0.22, 0.26, 0.34, 1.0),
		Color(0.86, 0.72, 0.22, 1.0),
		Color(0.32, 0.48, 0.38, 1.0),
		Color(0.74, 0.32, 0.28, 1.0),
		Color(0.55, 0.62, 0.74, 1.0),
	]
	var head_palette: Array[Color] = [
		Color(0.88, 0.73, 0.60, 1.0),
		Color(0.82, 0.66, 0.53, 1.0),
		Color(0.20, 0.15, 0.12, 1.0),
		Color(0.12, 0.11, 0.12, 1.0),
		Color(0.66, 0.46, 0.33, 1.0),
	]
	for i: int in range(_crowd_seats.size()):
		var sd: Dictionary = _crowd_seats[i]
		var tier_req: int = int(sd["tier"])
		var s_val: float = float(sd["seed"])
		var visible_seat: bool = (stad_lv >= tier_req) and (s_val <= clamped_fill)
		sd["active"] = visible_seat
		if not visible_seat:
			var hide_xf: Transform3D = Transform3D(Basis.from_scale(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0))
			mm_t.set_instance_transform(i, hide_xf)
			mm_h.set_instance_transform(i, hide_xf)
			if mm_s != null:
				mm_s.set_instance_transform(i, hide_xf)
			continue
		var is_away: bool = bool(sd["away"])
		var torso_c: Color
		var r_pick: float = fmod(s_val * 17.31, 1.0)
		if is_away:
			torso_c = away_col.lightened(0.08) if r_pick < 0.72 else civ_palette[i % civ_palette.size()]
		else:
			if r_pick < 0.58:
				torso_c = home_col.lightened(fmod(s_val * 3.7, 0.18))
			elif r_pick < 0.76:
				torso_c = Color(0.95, 0.96, 0.99, 1.0)
			else:
				torso_c = civ_palette[i % civ_palette.size()]
		mm_t.set_instance_color(i, torso_c)
		mm_h.set_instance_color(i, head_palette[i % head_palette.size()])
		if mm_s != null:
			var scarf_c: Color = away_col.lightened(0.22) if is_away else (home_col.lightened(0.26) if (i % 3 != 0) else Color(1.0, 0.86, 0.20, 1.0))
			mm_s.set_instance_color(i, scarf_c)
	_update_live_crowd(0.016, true)


func _update_live_crowd(dt: float, force: bool = false) -> void:
	if _crowd_torso_mm == null or _crowd_head_mm == null or _crowd_seats.is_empty():
		return
	if _crowd_roar_timer > 0.0:
		_crowd_roar_timer = maxf(0.0, _crowd_roar_timer - dt)
		if _crowd_flash_particles != null:
			_crowd_flash_particles.emitting = (_crowd_roar_timer > 0.6)
	elif _crowd_flash_particles != null and _crowd_flash_particles.emitting:
		_crowd_flash_particles.emitting = false

	_crowd_anim_tick += dt
	# 15Hz smooth crowd update keeps iPhone locked at 60fps with zero CPU spike!
	if not force and _crowd_anim_tick < 0.065:
		return
	_crowd_anim_tick = 0.0
	var mm_t: MultiMesh = _crowd_torso_mm.multimesh
	var mm_h: MultiMesh = _crowd_head_mm.multimesh
	var mm_s: MultiMesh = _crowd_scarf_mm.multimesh if _crowd_scarf_mm != null else null
	var roaring: bool = _crowd_roar_timer > 0.0
	var roar_amp: float = 0.36 if roaring else 0.08
	var freq: float = 11.5 if roaring else 3.2
	var hide_scarf_xf: Transform3D = Transform3D(Basis.from_scale(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0))
	for i: int in range(_crowd_seats.size()):
		var sd: Dictionary = _crowd_seats[i]
		if not bool(sd["active"]):
			continue
		var bp: Vector3 = sd["pos"] as Vector3
		var ph: float = float(sd["phase"])
		var yaw: float = float(sd["yaw"])
		# Stadium Mexican wave + enthusiastic jump during goals!
		var wave: float = maxf(0.0, sin(_world_time * freq + ph))
		var jump_y: float = wave * roar_amp
		var sway_z: float = sin(_world_time * (freq * 0.5) + ph) * (0.14 if roaring else 0.04)
		var b_rot: Basis = Basis(Vector3.UP, yaw) * Basis(Vector3.FORWARD, sway_z)
		mm_t.set_instance_transform(i, Transform3D(b_rot, Vector3(bp.x, bp.y + 0.27 + jump_y, bp.z)))
		mm_h.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(bp.x, bp.y + 0.67 + jump_y * 1.08, bp.z)))
		if mm_s != null:
			# Ultras & cheering fans hold club scarves overhead (35% ambient, 80% during goal roar!)
			var show_scarf: bool = ((i % 3 == 0) and wave > 0.35) or (roaring and (i % 5 != 0))
			if show_scarf:
				var sc_tilt: float = sin(_world_time * (freq * 1.1) + ph * 1.3) * 0.26
				var sc_rot: Basis = Basis(Vector3.UP, yaw) * Basis(Vector3.FORWARD, sc_tilt)
				mm_s.set_instance_transform(i, Transform3D(sc_rot, Vector3(bp.x, bp.y + 0.90 + jump_y * 1.25, bp.z)))
			else:
				mm_s.set_instance_transform(i, hide_scarf_xf)


func _build_stadium_jumbotron(parent: Node3D) -> void:
	var jb: Node3D = Node3D.new()
	jb.name = "StadiumJumbotron"
	jb.position = Vector3(0.0, 12.6, -21.2)
	parent.add_child(jb)
	var frame_m: StandardMaterial3D = _make_std_mat(Color(0.10, 0.14, 0.22, 1.0), 0.35)
	var led_bg: StandardMaterial3D = _make_std_mat(Color(0.04, 0.09, 0.18, 1.0), 0.15, true)
	_add_box(jb, Vector3(13.8, 3.6, 0.65), Vector3.ZERO, frame_m)
	_add_box(jb, Vector3(12.8, 2.8, 0.12), Vector3(0.0, 0.0, 0.34), led_bg)
	_add_box(jb, Vector3(13.4, 0.14, 0.16), Vector3(0.0, 1.65, 0.35), _mat_gold_unshaded)
	_add_box(jb, Vector3(13.4, 0.14, 0.16), Vector3(0.0, -1.65, 0.35), _mat_gold_unshaded)
	# Twin steel truss supports
	_add_cyl(jb, 0.28, 0.36, 12.6, Vector3(-5.2, -6.3, -0.2), _mat_steel, 8)
	_add_cyl(jb, 0.28, 0.36, 12.6, Vector3(5.2, -6.3, -0.2), _mat_steel, 8)
	_stadium_jumbotron_label = Label3D.new()
	_stadium_jumbotron_label.name = "JumbotronText"
	_stadium_jumbotron_label.position = Vector3(0.0, 0.0, 0.46)
	_stadium_jumbotron_label.font_size = 56
	_stadium_jumbotron_label.outline_size = 10
	_stadium_jumbotron_label.pixel_size = 0.022
	_stadium_jumbotron_label.modulate = Color(1.0, 0.92, 0.38, 1.0)
	_stadium_jumbotron_label.outline_modulate = Color(0.02, 0.06, 0.14, 0.95)
	if ResourceLoader.exists("res://assets/fonts/hk_arcade_bold.otf"):
		var f_res: Resource = ResourceLoader.load("res://assets/fonts/hk_arcade_bold.otf")
		if f_res is Font:
			_stadium_jumbotron_label.font = f_res as Font
	_stadium_jumbotron_label.text = "SAKATSUKU 2002 STADIUM"
	jb.add_child(_stadium_jumbotron_label)


func _build_match_vfx_nodes(parent: Node3D) -> void:
	# 1. Falling 3D Rain Streaks (activated in rain weather matches)
	_rain_particles = CPUParticles3D.new()
	_rain_particles.name = "MatchRain3D"
	_rain_particles.position = Vector3(0.0, 14.0, 0.0)
	_rain_particles.emitting = false
	_rain_particles.amount = 110
	_rain_particles.lifetime = 0.85
	_rain_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain_particles.emission_box_extents = Vector3(20.0, 0.5, 14.0)
	_rain_particles.direction = Vector3(-0.18, -1.0, 0.06)
	_rain_particles.spread = 4.0
	_rain_particles.initial_velocity_min = 18.0
	_rain_particles.initial_velocity_max = 24.0
	_rain_particles.gravity = Vector3.ZERO
	var r_mesh: BoxMesh = BoxMesh.new()
	r_mesh.size = Vector3(0.03, 0.72, 0.03)
	var r_mat: StandardMaterial3D = StandardMaterial3D.new()
	r_mat.albedo_color = Color(0.76, 0.88, 1.0, 0.42)
	r_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	r_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	r_mesh.material = r_mat
	_rain_particles.mesh = r_mesh
	parent.add_child(_rain_particles)

	# 2. Slide-Tackle & Power-Shot Grass/Dirt Turf Spray
	_turf_burst = CPUParticles3D.new()
	_turf_burst.name = "TurfSpray3D"
	_turf_burst.emitting = false
	_turf_burst.one_shot = true
	_turf_burst.explosiveness = 0.90
	_turf_burst.amount = 16
	_turf_burst.lifetime = 0.52
	_turf_burst.direction = Vector3(0.0, 1.0, 0.0)
	_turf_burst.spread = 68.0
	_turf_burst.initial_velocity_min = 2.6
	_turf_burst.initial_velocity_max = 5.4
	_turf_burst.gravity = Vector3(0.0, -11.0, 0.0)
	var t_mesh: BoxMesh = BoxMesh.new()
	t_mesh.size = Vector3(0.11, 0.06, 0.14)
	var t_mat: StandardMaterial3D = _make_std_mat(Color(0.24, 0.54, 0.18, 1.0), 0.9)
	t_mesh.material = t_mat
	_turf_burst.mesh = t_mesh
	parent.add_child(_turf_burst)

	# 3. Ball High-Speed Air / Fire Shot Trail (6 translucent glowing trail orbs)
	_ball_trail_nodes.clear()
	_ball_trail_pos.clear()
	var tr_sphere: SphereMesh = SphereMesh.new()
	tr_sphere.radius = 0.11
	tr_sphere.height = 0.22
	tr_sphere.radial_segments = 8
	tr_sphere.rings = 4
	for i: int in range(6):
		var tm: StandardMaterial3D = StandardMaterial3D.new()
		var alpha_v: float = clampf(0.54 - float(i) * 0.08, 0.08, 0.60)
		tm.albedo_color = Color(1.0, 0.86, 0.28, alpha_v)
		tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var t_mi: MeshInstance3D = MeshInstance3D.new()
		t_mi.name = "BallTrail_%d" % i
		t_mi.mesh = tr_sphere
		t_mi.material_override = tm
		var sc: float = maxf(0.28, 0.92 - float(i) * 0.12)
		t_mi.scale = Vector3(sc, sc, sc)
		t_mi.visible = false
		parent.add_child(t_mi)
		_ball_trail_nodes.append(t_mi)
		_ball_trail_pos.append(Vector3(0.0, BALL_R, 0.0))


func _build_supporter_banners(parent: Node3D) -> void:
	# Clean concrete lower retaining parapet + silver safety handrail separating pitch from stands!
	var wall_dark: StandardMaterial3D = _make_std_mat(Color(0.32, 0.36, 0.42, 1.0), 0.85)
	var rail_silver: StandardMaterial3D = _make_std_mat(Color(0.84, 0.88, 0.92, 1.0), 0.35)
	# North lower retaining wall & handrail (flush with stand front Z = -13.1)
	_add_box(parent, Vector3(44.0, 1.05, 0.45), Vector3(0.0, 0.525, -13.1), wall_dark)
	_add_box(parent, Vector3(44.0, 0.08, 0.08), Vector3(0.0, 1.24, -12.92), rail_silver)
	# West & East lower retaining walls & handrails (flush with stand fronts X = +-19.4)
	for side_sign in [-1.0, 1.0]:
		_add_box(parent, Vector3(0.45, 1.05, 26.6), Vector3(side_sign * 19.4, 0.525, 0.0), wall_dark)
		_add_box(parent, Vector3(0.08, 0.08, 26.6), Vector3(side_sign * 19.22, 1.24, 0.0), rail_silver)


func _build_floodlight_towers(parent: Node3D) -> void:
	_floodlight_beams.clear()
	var frame_mat: StandardMaterial3D = _make_std_mat(Color(0.16, 0.22, 0.32, 1.0), 0.50)
	var lamp_mat: StandardMaterial3D = _make_std_mat(Color(1.0, 0.97, 0.84, 1.0), 0.1, true)
	var beam_mat: StandardMaterial3D = StandardMaterial3D.new()
	beam_mat.albedo_color = Color(1.0, 0.96, 0.78, 0.09)
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var beam_mesh: CylinderMesh = CylinderMesh.new()
	beam_mesh.top_radius = 1.6
	beam_mesh.bottom_radius = 6.2
	beam_mesh.height = 24.0
	beam_mesh.radial_segments = 12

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
		# Volumetric night/dusk floodlight cone
		var b_mi: MeshInstance3D = MeshInstance3D.new()
		b_mi.mesh = beam_mesh
		b_mi.material_override = beam_mat
		b_mi.position = Vector3(0.0, 0.0, 12.2)
		b_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		b_mi.visible = false
		head.add_child(b_mi)
		_floodlight_beams.append(b_mi)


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


func _build_deformable_net_mesh(outward_sign: float, half_w: float, goal_h: float, ripple: float, hit_pt: Vector2) -> ArrayMesh:
	# Subdivided 10x6 cloth back-net grid: radially bulges outward at the exact impact (y, z) point!
	var cols: int = 10
	var rows: int = 6
	var h_net: float = goal_h * 0.96
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var verts: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	for r: int in range(rows + 1):
		var fy: float = float(r) / float(rows)
		var y_v: float = fy * h_net
		for c: int in range(cols + 1):
			var fz: float = float(c) / float(cols)
			var z_v: float = lerpf(-half_w, half_w, fz)
			var bulge: float = 0.0
			if ripple > 0.001:
				# Edge pins at frame posts/crossbar/ground stay anchored; interior billows dramatically!
				var edge_pin: float = sin(fz * PI) * sin(clampf(fy, 0.05, 0.98) * PI)
				var dy: float = y_v - hit_pt.x
				var dz: float = z_v - hit_pt.y
				var dist2: float = dy * dy + dz * dz
				var gauss: float = exp(-dist2 / 2.2)
				var wave: float = sin(ripple * 24.0 - sqrt(dist2) * 2.4) * 0.34 + 0.72
				bulge = outward_sign * ripple * edge_pin * (0.28 + 1.05 * gauss) * wave
			verts.append(Vector3(bulge, y_v, z_v))
			uvs.append(Vector2(fz * 6.0, fy * 3.0))

	var stride: int = cols + 1
	for r2: int in range(rows):
		for c2: int in range(cols):
			var i0: int = r2 * stride + c2
			var i1: int = i0 + 1
			var i2: int = i0 + stride
			var i3: int = i2 + 1
			st.set_uv(uvs[i0])
			st.add_vertex(verts[i0])
			st.set_uv(uvs[i1])
			st.add_vertex(verts[i1])
			st.set_uv(uvs[i3])
			st.add_vertex(verts[i3])

			st.set_uv(uvs[i0])
			st.add_vertex(verts[i0])
			st.set_uv(uvs[i3])
			st.add_vertex(verts[i3])
			st.set_uv(uvs[i2])
			st.add_vertex(verts[i2])

	st.generate_normals()
	return st.commit()


func _build_goal(parent: Node3D, g_pos: Vector3, outward_sign: float, half_w: float, goal_h: float, depth: float) -> void:
	var g_root: Node3D = Node3D.new()
	g_root.position = g_pos
	parent.add_child(g_root)

	var net_mat: StandardMaterial3D = StandardMaterial3D.new()
	net_mat.albedo_color = Color(0.98, 0.99, 1.0, 0.92)
	if _tex_goal_net != null:
		net_mat.albedo_texture = _tex_goal_net
	else:
		net_mat.albedo_color = Color(0.95, 0.98, 1.0, 0.42)
	net_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	net_mat.roughness = 0.72
	net_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var side_net_mat: StandardMaterial3D = net_mat.duplicate() as StandardMaterial3D
	side_net_mat.uv1_scale = Vector3(2.4, 2.8, 1.0)
	var top_net_mat: StandardMaterial3D = net_mat.duplicate() as StandardMaterial3D
	top_net_mat.uv1_scale = Vector3(2.2, 6.0, 1.0)

	var post_r: float = 0.085
	var back_x: float = outward_sign * depth

	for z_sign in [-1.0, 1.0]:
		_add_cyl(g_root, post_r, post_r, goal_h, Vector3(0.0, goal_h * 0.5, z_sign * half_w), _mat_white, 8)
		_add_cyl(g_root, 0.055, 0.055, goal_h * 0.94, Vector3(back_x, goal_h * 0.47, z_sign * half_w), _mat_white, 6)
		_add_box(g_root, Vector3(depth, 0.09, 0.09), Vector3(back_x * 0.5, goal_h - 0.04, z_sign * half_w), _mat_white)
		_add_box(g_root, Vector3(depth, 0.07, 0.07), Vector3(back_x * 0.5, 0.04, z_sign * half_w), _mat_white)

	_add_cyl(g_root, post_r, post_r, half_w * 2.0 + post_r * 2.0, Vector3(0.0, goal_h, 0.0), _mat_white, 8, Vector3(90.0, 0.0, 0.0))
	_add_box(g_root, Vector3(0.08, 0.08, half_w * 2.0), Vector3(back_x, goal_h * 0.94, 0.0), _mat_white)
	_add_box(g_root, Vector3(0.08, 0.08, half_w * 2.0), Vector3(back_x, 0.04, 0.0), _mat_white)

	# Subdivided deformable back net (cloth wave ripples right where the ball hits!)
	var back_net_mi: MeshInstance3D = MeshInstance3D.new()
	back_net_mi.name = "GoalBackNet_%s" % ("L" if outward_sign < 0.0 else "R")
	back_net_mi.mesh = _build_deformable_net_mesh(outward_sign, half_w, goal_h, 0.0, Vector2(1.1, 0.0))
	back_net_mi.material_override = net_mat
	back_net_mi.position = Vector3(back_x, 0.0, 0.0)
	g_root.add_child(back_net_mi)

	# Roof & Side net panels with crisp white diamond cord pattern
	var top_q: PlaneMesh = PlaneMesh.new()
	top_q.size = Vector2(depth, half_w * 2.0)
	var top_mi: MeshInstance3D = MeshInstance3D.new()
	top_mi.mesh = top_q
	top_mi.material_override = top_net_mat
	top_mi.position = Vector3(back_x * 0.5, goal_h * 0.96, 0.0)
	g_root.add_child(top_mi)

	var side_q: QuadMesh = QuadMesh.new()
	side_q.size = Vector2(depth, goal_h * 0.95)
	var side_a_mi: MeshInstance3D = MeshInstance3D.new()
	side_a_mi.mesh = side_q
	side_a_mi.material_override = side_net_mat
	side_a_mi.position = Vector3(back_x * 0.5, goal_h * 0.475, -half_w)
	g_root.add_child(side_a_mi)

	var side_b_mi: MeshInstance3D = MeshInstance3D.new()
	side_b_mi.mesh = side_q
	side_b_mi.material_override = side_net_mat
	side_b_mi.position = Vector3(back_x * 0.5, goal_h * 0.475, half_w)
	g_root.add_child(side_b_mi)

	if outward_sign < 0.0:
		_net_left_back = back_net_mi
		_net_left_top = top_mi
		_net_left_side_a = side_a_mi
		_net_left_side_b = side_b_mi
	else:
		_net_right_back = back_net_mi
		_net_right_top = top_mi
		_net_right_side_a = side_a_mi
		_net_right_side_b = side_b_mi


func _build_stadium_ad_boards(parent: Node3D) -> void:
	# Authentic J-League 2002 animated LED sponsor advertising boards (SEGA / J.LEAGUE / SAKATSUKU / DREAMCAST)
	var back_mat: StandardMaterial3D = _make_std_mat(Color(0.16, 0.20, 0.26, 1.0), 0.72)
	var mat_n: StandardMaterial3D = StandardMaterial3D.new()
	mat_n.roughness = 0.42
	if _tex_ad_boards != null:
		mat_n.albedo_texture = _tex_ad_boards
		mat_n.uv1_scale = Vector3(3.0, 1.0, 1.0)
		mat_n.emission_enabled = true
		mat_n.emission_texture = _tex_ad_boards
		mat_n.emission_energy_multiplier = 0.22
	else:
		mat_n.albedo_color = Color(0.08, 0.34, 0.76, 1.0)
	_ad_board_mat_n = mat_n

	var mat_e: StandardMaterial3D = StandardMaterial3D.new()
	mat_e.roughness = 0.42
	if _tex_ad_boards != null:
		mat_e.albedo_texture = _tex_ad_boards
		mat_e.uv1_scale = Vector3(2.0, 1.0, 1.0)
		mat_e.emission_enabled = true
		mat_e.emission_texture = _tex_ad_boards
		mat_e.emission_energy_multiplier = 0.22
	else:
		mat_e.albedo_color = Color(0.08, 0.34, 0.76, 1.0)
	_ad_board_mat_e = mat_e

	# North touchline sponsor wall (36.4m wide, 0.92m tall, cleanly facing South +Z)
	_add_box(parent, Vector3(36.4, 0.92, 0.16), Vector3(0.0, 0.46, -11.98), back_mat)
	var q_n: QuadMesh = QuadMesh.new()
	q_n.size = Vector2(36.4, 0.92)
	var mi_n: MeshInstance3D = MeshInstance3D.new()
	mi_n.mesh = q_n
	mi_n.material_override = mat_n
	mi_n.position = Vector3(0.0, 0.46, -11.88)
	parent.add_child(mi_n)

	# West & East goal-end sponsor walls (23.6m wide, cleanly facing inward)
	for side_sign in [-1.0, 1.0]:
		_add_box(parent, Vector3(0.16, 0.92, 23.6), Vector3(side_sign * 18.25, 0.46, 0.0), back_mat)
		var q_s: QuadMesh = QuadMesh.new()
		q_s.size = Vector2(23.6, 0.92)
		var mi_s: MeshInstance3D = MeshInstance3D.new()
		mi_s.mesh = q_s
		mi_s.material_override = mat_e
		mi_s.position = Vector3(side_sign * 18.14, 0.46, 0.0)
		mi_s.rotation_degrees = Vector3(0.0, -90.0 if side_sign > 0.0 else 90.0, 0.0)
		parent.add_child(mi_s)


# Stadium Lv 0 (1萬人 地方標準競技場): Solid dead-level North Main Stand + Roof + End Stands + Sealed Corners
func _build_stadium_tier0(parent: Node3D) -> void:
	# North Main Stand: flush with Z=-13.1 parapet, rises 30 deg to Z=-20.38, Y=5.25
	_add_crowd_slope(parent, 44.0, 8.4, Vector3(0.0, 3.15, -16.74), Vector3(30.0, 0.0, 0.0), Vector3(4.0, 1.0, 1.0))
	_add_box(parent, Vector3(44.8, 5.8, 0.7), Vector3(0.0, 2.9, -20.55), _mat_concrete)
	# Full-width clean white + club-accent stadium canopy roof + steel columns
	_add_box(parent, Vector3(45.2, 0.36, 7.6), Vector3(0.0, 6.75, -17.3), _mat_white, Vector3(6.0, 0.0, 0.0))
	_add_box(parent, Vector3(45.4, 0.38, 1.25), Vector3(0.0, 6.32, -13.6), _mat_club_accent, Vector3(6.0, 0.0, 0.0))
	for px_val in [-20.0, -10.0, 0.0, 10.0, 20.0]:
		_add_box(parent, Vector3(0.32, 6.9, 0.32), Vector3(px_val, 3.45, -20.1), _mat_steel)

	# West & East Behind-Goal Stands: flush with X=+-19.4 parapet, rises 30 deg outward + concrete back wall
	for side_sign in [-1.0, 1.0]:
		_add_crowd_slope(
			parent,
			26.6,
			6.6,
			Vector3(side_sign * 22.26, 2.70, 0.0),
			Vector3(30.0, -90.0 if side_sign > 0.0 else 90.0, 0.0),
			Vector3(2.0, 1.0, 1.0)
		)
		_add_box(parent, Vector3(0.7, 4.7, 27.2), Vector3(side_sign * 25.3, 2.35, 0.0), _mat_concrete)
		# Clean corner architectural connector walls sealing NW & NE stadium corners
		_add_box(parent, Vector3(6.4, 5.2, 7.6), Vector3(side_sign * 22.4, 2.6, -16.8), _mat_concrete)


# Stadium Lv 1 (2.2萬人): Expanded taller full-bowl straight-on stands + higher roofs
func _build_stadium_tier1(parent: Node3D) -> void:
	# Taller North Main Stand (flush with Z=-13.1 parapet, rises 33 deg to Z=-21.48, Y=6.48)
	_add_crowd_slope(parent, 44.4, 10.0, Vector3(0.0, 3.77, -17.29), Vector3(33.0, 0.0, 0.0), Vector3(4.0, 1.0, 1.0))
	_add_box(parent, Vector3(45.2, 7.0, 0.75), Vector3(0.0, 3.5, -21.7), _mat_club_dark)
	_add_box(parent, Vector3(45.8, 0.42, 9.2), Vector3(0.0, 8.2, -17.8), _mat_white, Vector3(6.0, 0.0, 0.0))
	_add_box(parent, Vector3(46.0, 0.44, 1.5), Vector3(0.0, 7.7, -13.4), _mat_club_accent, Vector3(6.0, 0.0, 0.0))

	# West & East Behind-Goal Stands (packed full height)
	for side_sign in [-1.0, 1.0]:
		_add_crowd_slope(
			parent,
			26.6,
			8.4,
			Vector3(side_sign * 22.92, 3.34, 0.0),
			Vector3(33.0, -90.0 if side_sign > 0.0 else 90.0, 0.0),
			Vector3(2.0, 1.0, 1.0)
		)
		_add_box(parent, Vector3(0.75, 6.2, 27.4), Vector3(side_sign * 26.6, 3.1, 0.0), _mat_club_dark)
		_add_box(parent, Vector3(7.2, 6.2, 8.8), Vector3(side_sign * 23.0, 3.1, -17.3), _mat_club_dark)

	# Low South Sideline Crowd Terrace (below camera line!)
	_add_crowd_slope(parent, 38.0, 3.6, Vector3(0.0, 1.35, 14.0), Vector3(26.0, 180.0, 0.0), Vector3(3.0, 0.5, 1.0))


# Stadium Lv 2 (3.8萬人): Upper double-tier decks + cantilevered roofs + glowing scoreboard
func _build_stadium_tier2(parent: Node3D) -> void:
	# Upper North Deck with dead-level straight-on crowd_stands.jpg
	_add_box(parent, Vector3(45.0, 0.85, 0.65), Vector3(0.0, 7.1, -21.5), _mat_concrete)
	_add_crowd_slope(parent, 45.0, 6.8, Vector3(0.0, 9.40, -24.28), Vector3(35.0, 0.0, 0.0), Vector3(4.0, 1.0, 1.0))
	_add_box(parent, Vector3(45.6, 12.0, 0.8), Vector3(0.0, 6.0, -27.2), _mat_club_dark)

	# Cantilevered White + Club-Color Roof Canopy over North Stand
	_add_box(parent, Vector3(46.6, 0.48, 12.0), Vector3(0.0, 12.8, -21.2), _mat_white, Vector3(7.0, 0.0, 0.0))
	_add_box(parent, Vector3(46.8, 0.52, 1.9), Vector3(0.0, 12.05, -15.3), _mat_club_accent, Vector3(7.0, 0.0, 0.0))
	for px_val in [-20.5, -6.8, 6.8, 20.5]:
		_add_box(parent, Vector3(0.48, 12.5, 0.48), Vector3(px_val, 6.25, -26.4), _mat_steel)

	# Upper West & East Decks + Roof Canopies
	for side_sign in [-1.0, 1.0]:
		_add_box(parent, Vector3(0.6, 0.75, 27.0), Vector3(side_sign * 26.5, 6.3, 0.0), _mat_concrete)
		_add_crowd_slope(
			parent,
			27.0,
			5.4,
			Vector3(side_sign * 28.72, 8.20, 0.0),
			Vector3(35.0, -90.0 if side_sign > 0.0 else 90.0, 0.0),
			Vector3(2.0, 1.0, 1.0)
		)
		_add_box(parent, Vector3(0.75, 10.4, 27.6), Vector3(side_sign * 31.1, 5.2, 0.0), _mat_club_dark)
		_add_box(parent, Vector3(9.6, 0.44, 28.2), Vector3(side_sign * 25.8, 11.0, 0.0), _mat_white, Vector3(0.0, 0.0, -side_sign * 7.5))
		_add_box(parent, Vector3(1.5, 0.48, 28.4), Vector3(side_sign * 21.1, 10.35, 0.0), _mat_club_accent, Vector3(0.0, 0.0, -side_sign * 7.5))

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


func set_prematch_club_flags(home_id: String, home_primary: Color, player_style: String, away_id: String, away_primary: Color) -> void:
	var h_spec: Dictionary = ClubFlagControl.get_spec_for_club(home_id, home_primary, player_style)
	var a_spec: Dictionary = ClubFlagControl.get_spec_for_club(away_id, away_primary, player_style)
	var hp: StandardMaterial3D = _make_std_mat(h_spec["primary"] as Color, 0.50)
	var hs: StandardMaterial3D = _make_std_mat(h_spec["secondary"] as Color, 0.50)
	var ha: StandardMaterial3D = _make_std_mat(h_spec["accent"] as Color, 0.35)
	var ap: StandardMaterial3D = _make_std_mat(a_spec["primary"] as Color, 0.50)
	var as2: StandardMaterial3D = _make_std_mat(a_spec["secondary"] as Color, 0.50)
	var aa: StandardMaterial3D = _make_std_mat(a_spec["accent"] as Color, 0.35)
	for i in range(_prematch_home_segs.size()):
		var h_m: Material = ha if i == 3 else (hs if (i == 2 or i == 4 or i == 6) else hp)
		_prematch_home_segs[i].material_override = h_m
	for i in range(_prematch_away_segs.size()):
		var a_m: Material = aa if i == 3 else (as2 if (i == 2 or i == 4 or i == 6) else ap)
		_prematch_away_segs[i].material_override = a_m


func _create_soccer_ball_mesh(radius: float = 0.22) -> MeshInstance3D:
	var ball_mi: MeshInstance3D = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = 14
	sm.rings = 8
	ball_mi.mesh = sm
	ball_mi.material_override = _mat_ball_white

	var patch_s: float = radius * 0.50
	var patch_d: float = radius * 0.85
	var pm: BoxMesh = BoxMesh.new()
	pm.size = Vector3(patch_s, patch_s, patch_s)
	var dirs: Array[Vector3] = [
		Vector3(0.0, patch_d, 0.0),
		Vector3(0.0, -patch_d, 0.0),
		Vector3(patch_d, 0.0, 0.0),
		Vector3(-patch_d, 0.0, 0.0),
		Vector3(0.0, 0.0, patch_d),
		Vector3(0.0, 0.0, -patch_d),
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
		var grd_str: String = GameState.stat_to_grade(ovr_val)
		var tag_str: String = "[%s] %s %s級" % [pos_str, p_name, grd_str]
		var atk_r: float = clampf(float(GameState.calc_atk_rating(p_dict)) / 99.0, 0.12, 1.0)
		var def_r: float = clampf(float(GameState.calc_def_rating(p_dict)) / 99.0, 0.12, 1.0)

		var is_gk: bool = (i == 0)
		actor.configure(gk_col if is_gk else home_col, shorts_col, is_gk, p_name, true, false)
		actor.set_formation_role_tint(role_str)
		actor.set_label_text(tag_str, true)
		actor.show_dual_stat_bars(atk_r, def_r)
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
	_ball_node.position = Vector3(0.0, BALL_R, 0.0)
	_match_root.add_child(_ball_node)

	_ball_mesh = _create_soccer_ball_mesh(BALL_R)
	_ball_node.add_child(_ball_mesh)

	# Grounded turf shadow disc under soccer ball
	_ball_shadow = MeshInstance3D.new()
	var bsm: CylinderMesh = CylinderMesh.new()
	bsm.top_radius = 0.18
	bsm.bottom_radius = 0.18
	bsm.height = 0.016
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
	spark_mesh.size = Vector3(0.08, 0.08, 0.08)
	spark_mesh.material = _mat_gold_unshaded
	_ball_sparks.mesh = spark_mesh
	_ball_node.add_child(_ball_sparks)

	_carrier_ring = MeshInstance3D.new()
	var crm: TorusMesh = TorusMesh.new()
	crm.inner_radius = 0.26
	crm.outer_radius = 0.36
	crm.rings = 16
	crm.ring_segments = 8
	_carrier_ring.mesh = crm
	var cr_mat: StandardMaterial3D = StandardMaterial3D.new()
	cr_mat.albedo_color = Color(1.0, 0.92, 0.24, 0.90)
	cr_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cr_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_carrier_ring.material_override = cr_mat
	_carrier_ring.position = Vector3(0.0, 0.04, 0.0)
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
			actor.scale = Vector3(MATCH_ACTOR_SCALE, MATCH_ACTOR_SCALE, MATCH_ACTOR_SCALE)
			actor.set_overhead_ui_scale(1.50)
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

	var club_pat: String = String(state.player_flag_style) if not String(state.player_flag_style).is_empty() else "stripes"
	for i in range(_train_actors.size()):
		var act: Player3DActor = _train_actors[i]
		var is_gk: bool = (i == 0)
		var p_name: String = "練習生%d" % i
		if i < state.squad.size():
			p_name = String((state.squad[i] as Dictionary).get("name", p_name))
		var j_col: Color = Color(0.95, 0.78, 0.12, 1.0) if is_gk else _club_kit_color
		act.configure(j_col, Color(0.96, 0.97, 0.99, 1.0), is_gk, p_name, false, club_pat == "stripes", i + 1, i == 1, club_pat)

	var fac_var: Variant = state.get("facilities")
	if fac_var is Dictionary:
		_apply_facility_tiers(fac_var as Dictionary)

	_sync_office_trophies(state.trophies.size())
	_apply_office_season_lighting(state.month)
	if _stadium_jumbotron_label != null and not _running:
		_stadium_jumbotron_label.text = "%s  STADIUM" % _club_name

	_rebuild_formation_display(state)


func _apply_facility_tiers(fac: Dictionary) -> void:
	var stad_lv: int = clampi(int(fac.get("stadium", 0)), 0, 3)
	_last_stadium_lv = stad_lv
	if _stadium_tiers.size() >= 4:
		_stadium_tiers[0].visible = (stad_lv == 0)
		_stadium_tiers[1].visible = (stad_lv >= 1)
		_stadium_tiers[2].visible = (stad_lv >= 2)
		_stadium_tiers[3].visible = (stad_lv >= 3)
	if _office_stadium_tiers.size() >= 4:
		for oi: int in range(4):
			_office_stadium_tiers[oi].visible = (oi == stad_lv)
	if not _running:
		var hc: Color = _mat_club_accent.albedo_color if _mat_club_accent != null else Color(0.10, 0.38, 0.86, 1.0)
		_sync_live_crowd(0.72, stad_lv, hc, _away_kit_color)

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
	var eff_pwr: float = clampf(power + 4.5, 42.0, 95.0)
	for i in range(11):
		var sd: Dictionary = slots[i] as Dictionary
		var role: String = String(sd.get("role", "MF"))
		var s_name: String = OPP_SURNAMES[_rng.randi_range(0, OPP_SURNAMES.size() - 1)]
		var g_name: String = OPP_GIVENS[_rng.randi_range(0, OPP_GIVENS.size() - 1)]
		var atk: float = clampf(eff_pwr + (9.0 if role == "FW" else (3.0 if role == "MF" else (-14.0 if role == "GK" else -2.0))) + _rng.randf_range(-3.0, 5.0), 28.0, 97.0)
		var def_v: float = clampf(eff_pwr + (10.0 if role == "GK" else (8.0 if role == "DF" else (-10.0 if role == "FW" else 2.0))) + _rng.randf_range(-3.0, 5.0), 28.0, 97.0)
		var sta: float = clampf(eff_pwr + 3.0 + _rng.randf_range(-3.0, 6.0), 42.0, 96.0)
		var tec: float = clampf(eff_pwr + (6.0 if role == "MF" else 2.0) + _rng.randf_range(-3.0, 5.0), 34.0, 97.0)
		var spd: float = clampf(eff_pwr + (4.0 if role == "FW" else 1.5) + _rng.randf_range(-3.0, 6.0), 36.0, 97.0)
		var tac: float = clampf(eff_pwr + (6.0 if role == "GK" else 3.0) + _rng.randf_range(-3.0, 5.0), 36.0, 96.0)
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


func start_match(state: GameState, fix: Dictionary, view_mode: String = "highlights") -> void:
	_ensure_world_built()
	sync_club_visuals(state)

	_state_ref = state
	_fix_ref = fix
	_match_view_mode = view_mode if (view_mode == "full" or view_mode == "instant") else "highlights"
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
	_my_yellows = 0
	_opp_yellows = 0
	_my_reds = 0
	_opp_reds = 0
	_card_events.clear()
	_active_marker_idx = -1
	_hud_emit_cd = 0.0
	_full_play_pass_cd = 0.85
	_full_play_foul_cd = 4.5
	_cam_lead_x = 0.0
	_cam_lead_z = 0.0

	_minute = 0.0
	_last_emitted_min = -1
	_last_emitted_carrier_idx = -2
	_halftime_done = false
	_awaiting_halftime_talk = false
	_awaiting_penalties = false
	_halftime_atk_bonus = 0.0
	_halftime_def_bonus = 0.0
	_phase_pause = 0.55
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
	_is_home_match = bool(fix.get("is_home", fix.get("home", true)))
	var stad_cap: int = 10000
	if state.has_method("get_stadium_capacity"):
		stad_cap = maxi(1000, int(state.call("get_stadium_capacity")))
	_home_crowd_fill = clampf(float(_attendance) / float(stad_cap), 0.28, 1.0)
	_match_home_boost = 0.0
	if _is_home_match:
		if _home_crowd_fill >= 0.85:
			_match_home_boost = 6.5
		elif _home_crowd_fill >= 0.65:
			_match_home_boost = 3.2
	_coach_match_atk_bonus = float(state.call("get_staff_match_atk_bonus")) if state.has_method("get_staff_match_atk_bonus") else 0.0
	_coach_match_sta_mult = float(state.call("get_staff_stamina_drain_mult")) if state.has_method("get_staff_stamina_drain_mult") else 1.0
	_sync_live_crowd(_home_crowd_fill, _last_stadium_lv, home_col, away_col)
	_crowd_roar_timer = 1.6 if (_is_home_match and _home_crowd_fill >= 0.80) else 0.0

	var form_name: String = String(state.formation)
	var home_slots: Array = FORMATIONS_FALLBACK.get(form_name, FORMATIONS_FALLBACK["4-4-2"]) as Array
	var opp_slots: Array = FORMATIONS_FALLBACK["4-4-2"] as Array
	var opp_squad: Array = _build_opponent_squad(_opp_power)

	var home_gk_col: Color = Color(0.95, 0.78, 0.12, 1.0)
	var away_gk_col: Color = Color(0.22, 0.86, 0.36, 1.0)
	var home_shorts: Color = Color(0.96, 0.97, 0.99, 1.0)
	var away_shorts: Color = Color(0.12, 0.16, 0.26, 1.0)

	# Pick club captain (highest OVR outfield starter) for golden Captain Armband!
	var cap_slot: int = 1
	var cap_ovr: int = -1
	for ci: int in range(1, 11):
		var ov_c: int = GameState.calc_overall(_live_starters[ci] as Dictionary)
		if ov_c > cap_ovr:
			cap_ovr = ov_c
			cap_slot = ci

	var home_pat: String = String(state.player_flag_style) if not String(state.player_flag_style).is_empty() else "stripes"
	var away_pats: Array[String] = ["stripes", "hoops", "sash", "halves", "solid"]
	var away_pat: String = away_pats[absi(_opp_name.hash()) % away_pats.size()]

	var home_sta_bonus: float = 9.0 if (_is_home_match and _home_crowd_fill >= 0.80) else (4.0 if _is_home_match else 0.0)
	for i in range(11):
		var a_home: Dictionary = _agents[i] as Dictionary
		var h_slot: Dictionary = home_slots[i] as Dictionary
		var hp: Dictionary = _live_starters[i] as Dictionary
		var h_fat: float = float(hp.get("fatigue", 0))
		a_home["role"] = String(h_slot.get("role", "MF"))
		a_home["player"] = hp
		a_home["base_pos"] = _formation_to_world(h_slot, 0)
		a_home["stamina"] = clampf(100.0 - h_fat * 0.45 + home_sta_bonus, 62.0, 100.0)
		a_home["yellow_cards"] = 0
		a_home["sent_off"] = false
		var h_actor: Player3DActor = a_home["actor"] as Player3DActor
		h_actor.visible = true
		var h_num: int = int(hp.get("num", i + 1))
		h_actor.configure(home_gk_col if i == 0 else home_col, home_shorts, i == 0, String(hp.get("name", "")), false, home_pat == "stripes", h_num, i == cap_slot, home_pat)
		h_actor.hide_stat_bar()

		var a_away: Dictionary = _agents[11 + i] as Dictionary
		var o_slot: Dictionary = opp_slots[i] as Dictionary
		var op: Dictionary = opp_squad[i] as Dictionary
		a_away["role"] = String(o_slot.get("role", "MF"))
		a_away["player"] = op
		a_away["base_pos"] = _formation_to_world(o_slot, 1)
		a_away["stamina"] = _rng.randf_range(88.0, 100.0)
		a_away["yellow_cards"] = 0
		a_away["sent_off"] = false
		var o_actor: Player3DActor = a_away["actor"] as Player3DActor
		o_actor.visible = true
		o_actor.configure(away_gk_col if i == 0 else away_col, away_shorts, i == 0, String(op.get("name", "")), false, away_pat == "stripes", i + 1, i == 5, away_pat)
		o_actor.hide_stat_bar()

	# Roll dynamic match weather & stadium time-of-day lighting (Cup Finals favor dramatic Night Floodlights!)
	var w_roll: float = _rng.randf()
	if bool(fix.get("is_cup", false)):
		_match_weather = "night" if w_roll < 0.72 else "rain"
	elif w_roll < 0.40:
		_match_weather = "sunny"
	elif w_roll < 0.60:
		_match_weather = "dusk"
	elif w_roll < 0.78:
		_match_weather = "night"
	else:
		_match_weather = "rain"
	_apply_match_weather(_match_weather)
	_net_ripple_left = 0.0
	_net_ripple_right = 0.0
	for bi: int in range(_ball_trail_nodes.size()):
		_ball_trail_nodes[bi].visible = false
		_ball_trail_pos[bi] = Vector3(0.0, BALL_R, 0.0)
	if _stadium_jumbotron_label != null:
		_stadium_jumbotron_label.text = "%s  0 - 0  %s" % [_club_name, _opp_name]

	_reset_kickoff(0)
	_build_highlight_schedule()
	_hl_mode = "fast_forward"
	_hl_index = 0
	_hl_used_patterns.clear()
	_hl_cur.clear()
	_hl_stage = 0
	_hl_stage_timer = 0.0
	_hl_aftermath_timer = 0.0
	_hl_ball_curve_z = 0.0
	_hl_rebound_pending = false
	_hl_hikari_count = 0
	_hl_buildup_steps.clear()
	_hl_buildup_idx = 0
	_hl_pass_flying = false
	_hl_pass_timer = 0.0
	_hl_set_piece_used = false
	_hl_saves_count = 0
	_hl_def_highlights_count = 0
	_hl_woodwork_count = 0
	_hl_shot_block_checked = false

	_running = true
	_finished = false
	set_camera_mode("match")
	_sync_match_visuals(0.016)
	_emit_carrier_if_changed(true)

	clock_changed.emit(0, "上半場")
	score_changed.emit(0, 0, [], [])
	var w_info: Dictionary = get_match_weather()
	var env_info: Dictionary = get_match_env_summary()
	var mode_hint: String = "全場直擊・實時比賽進行中" if _match_view_mode == "full" else "精彩精華・中場推進中…"
	highlight_state_changed.emit(false, "", mode_hint)
	sfx_requested.emit("whistle")
	var env_note: String = String(env_info.get("effect_text", ""))
	commentary_posted.emit("實況", "球證鳴笛！%s 迎戰 %s 正式開波！（%s｜%s%s）" % [
		_club_name, _opp_name, String(w_info["label"]),
		"主場 %d人" % _attendance if _is_home_match else "作客 %d人" % _attendance,
		("｜" + env_note) if not env_note.is_empty() else ""
	])

	if _match_view_mode == "instant":
		skip_to_fulltime()


func get_match_env_summary() -> Dictionary:
	var effects: Array[String] = []
	if _match_weather == "rain":
		effects.append("雨戰：短傳略滑・遠射更易令門將脫手")
	elif _match_weather == "night":
		effects.append("夜戰射燈：雙方節奏加快")
	if _is_home_match and _home_crowd_fill >= 0.85:
		effects.append("主場爆棚：士氣大振＋體力加成")
	elif _is_home_match and _home_crowd_fill >= 0.65:
		effects.append("主場氣勢：士氣＋小幅體力加成")
	elif not _is_home_match:
		effects.append("作客遠征：全場噓聲考驗抗壓")
	return {
		"is_home": _is_home_match,
		"attendance": _attendance,
		"fill_pct": int(roundf(_home_crowd_fill * 100.0)),
		"weather": _match_weather,
		"packed_home": _is_home_match and _home_crowd_fill >= 0.85,
		"effect_text": " ／ ".join(effects),
	}


func get_match_weather() -> Dictionary:
	match _match_weather:
		"night":
			return {"id": "night", "label": "夜戰射燈", "accent": Color(0.45, 0.80, 1.0, 1.0)}
		"dusk":
			return {"id": "dusk", "label": "黃昏夕陽", "accent": Color(1.0, 0.72, 0.34, 1.0)}
		"rain":
			return {"id": "rain", "label": "暴雨濕地", "accent": Color(0.42, 0.90, 0.98, 1.0)}
		_:
			return {"id": "sunny", "label": "晴朗日間", "accent": Color(1.0, 0.88, 0.32, 1.0)}


func _apply_match_weather(w_id: String) -> void:
	var beams_on: bool = (w_id == "night" or w_id == "dusk" or w_id == "rain")
	for bm: MeshInstance3D in _floodlight_beams:
		if is_instance_valid(bm):
			bm.visible = beams_on
	if _rain_particles != null:
		_rain_particles.emitting = (w_id == "rain")
	if _mat_pitch_tex != null:
		_mat_pitch_tex.roughness = 0.24 if w_id == "rain" else 0.78
	if _sun_light == null or _sky_mat == null or _world_env == null:
		return
	match w_id:
		"night":
			_sky_mat.sky_top_color = Color(0.02, 0.05, 0.14, 1.0)
			_sky_mat.sky_horizon_color = Color(0.08, 0.14, 0.28, 1.0)
			_sky_mat.ground_horizon_color = Color(0.06, 0.10, 0.20, 1.0)
			_sun_light.light_color = Color(0.84, 0.92, 1.0, 1.0)
			_sun_light.light_energy = 1.18
			_sun_light.rotation_degrees = Vector3(-56.0, 22.0, 0.0)
			_world_env.ambient_light_color = Color(0.46, 0.56, 0.78, 1.0)
			_world_env.ambient_light_energy = 0.68
		"dusk":
			_sky_mat.sky_top_color = Color(0.18, 0.22, 0.48, 1.0)
			_sky_mat.sky_horizon_color = Color(0.96, 0.56, 0.32, 1.0)
			_sky_mat.ground_horizon_color = Color(0.76, 0.44, 0.28, 1.0)
			_sun_light.light_color = Color(1.0, 0.76, 0.52, 1.0)
			_sun_light.light_energy = 1.30
			_sun_light.rotation_degrees = Vector3(-22.0, 58.0, 0.0)
			_world_env.ambient_light_color = Color(0.92, 0.76, 0.68, 1.0)
			_world_env.ambient_light_energy = 0.60
		"rain":
			_sky_mat.sky_top_color = Color(0.14, 0.20, 0.28, 1.0)
			_sky_mat.sky_horizon_color = Color(0.38, 0.46, 0.56, 1.0)
			_sky_mat.ground_horizon_color = Color(0.24, 0.32, 0.36, 1.0)
			_sun_light.light_color = Color(0.80, 0.88, 0.96, 1.0)
			_sun_light.light_energy = 1.08
			_sun_light.rotation_degrees = Vector3(-48.0, 18.0, 0.0)
			_world_env.ambient_light_color = Color(0.64, 0.72, 0.82, 1.0)
			_world_env.ambient_light_energy = 0.66
		_:
			_sky_mat.sky_top_color = Color(0.07, 0.36, 0.84, 1.0)
			_sky_mat.sky_horizon_color = Color(0.76, 0.86, 0.96, 1.0)
			_sky_mat.ground_horizon_color = Color(0.56, 0.76, 0.86, 1.0)
			_sun_light.light_color = Color(1.0, 0.94, 0.84, 1.0)
			_sun_light.light_energy = 1.32
			_sun_light.rotation_degrees = Vector3(-42.0, 34.0, 0.0)
			_world_env.ambient_light_color = Color(0.86, 0.90, 0.98, 1.0)
			_world_env.ambient_light_energy = 0.60


func get_radar_snapshot() -> Dictionary:
	var pts: Array = []
	var c_idx: int = _ball_owner_idx if (_ball_owner_idx >= 0 and _ball_owner_idx < _agents.size()) else _ball_last_toucher_idx
	for i: int in range(_agents.size()):
		var ag: Dictionary = _agents[i] as Dictionary
		if bool(ag.get("sent_off", false)):
			continue
		var p: Vector3 = ag["pos"] as Vector3
		pts.append({
			"nx": clampf(p.x / (PITCH_W * 0.5), -1.0, 1.0),
			"nz": clampf(p.z / (PITCH_D * 0.5), -1.0, 1.0),
			"team": int(ag.get("team", 0)),
			"carrier": (i == c_idx),
		})
	return {
		"players": pts,
		"bx": clampf(_ball_pos.x / (PITCH_W * 0.5), -1.0, 1.0),
		"bz": clampf(_ball_pos.z / (PITCH_D * 0.5), -1.0, 1.0),
		"home_col": _club_kit_color,
		"away_col": _away_kit_color,
	}


func _spawn_turf_burst(pos: Vector3) -> void:
	if _turf_burst != null and _turf_burst.is_inside_tree():
		_turf_burst.position = Vector3(pos.x, 0.08, pos.z)
		_turf_burst.restart()
		_turf_burst.emitting = true


func set_match_view_mode(mode: String) -> void:
	if mode == "full" or mode == "highlights":
		_match_view_mode = mode
		if _running and not _finished and _hl_mode == "fast_forward":
			highlight_state_changed.emit(false, "", "全場直擊・實時比賽進行中" if _match_view_mode == "full" else "精彩精華・中場推進中…")


func get_match_view_mode() -> String:
	return _match_view_mode


func get_card_summary() -> Dictionary:
	return {
		"my_yellows": _my_yellows,
		"my_reds": _my_reds,
		"opp_yellows": _opp_yellows,
		"opp_reds": _opp_reds,
	}


func _build_highlight_schedule() -> void:
	_hl_schedule.clear()
	# 每場節錄 7~8 個攻防焦點鏡頭（包含多段組織進攻、門將神撲、中柱及防守關鍵攔截！）
	var first_half: Array[float] = [
		float(_rng.randi_range(7, 12)),
		float(_rng.randi_range(18, 24)),
		float(_rng.randi_range(29, 34)),
		float(_rng.randi_range(38, 43)),
	]
	var second_half: Array[float] = [
		float(_rng.randi_range(49, 55)),
		float(_rng.randi_range(61, 67)),
		float(_rng.randi_range(73, 79)),
	]
	if _mentality == "attack" or _rng.randf() < 0.72:
		second_half.append(float(_rng.randi_range(83, 88)))
	for m: float in first_half:
		_hl_schedule.append(m)
	for m: float in second_half:
		_hl_schedule.append(m)


func get_highlight_patterns_used() -> Array[String]:
	return _hl_used_patterns.duplicate()


func get_hikari_trigger_count() -> int:
	return _hl_hikari_count


func get_match_highlight_stats() -> Dictionary:
	return {
		"patterns": _hl_used_patterns.duplicate(),
		"saves": _hl_saves_count,
		"def_stops": _hl_def_highlights_count,
		"woodwork": _hl_woodwork_count,
		"hikari": _hl_hikari_count,
		"my_yellows": _my_yellows,
		"my_reds": _my_reds,
		"opp_yellows": _opp_yellows,
		"opp_reds": _opp_reds,
	}


func set_speed(spd: int) -> void:
	_speed = clampi(spd, 1, 4)


func set_mentality(ment: String) -> void:
	_mentality = ment
	if _running and not _finished:
		var label: String = "攻守平衡"
		if ment == "attack":
			label = "全力強攻"
		elif ment == "defend":
			label = "穩守反擊"
		commentary_posted.emit("戰術", "領隊於場邊示意改踢【%s】戰術！" % label)


func make_substitution(starter_slot: int, bench_idx: int) -> Dictionary:
	if _subs_left <= 0:
		return {"ok": false, "subs_left": 0, "msg": "本場 3 個換人名額已經用完！"}
	if starter_slot < 0 or starter_slot >= _live_starters.size():
		return {"ok": false, "subs_left": _subs_left, "msg": "換出球員無效。"}
	if starter_slot < _agents.size() and bool((_agents[starter_slot] as Dictionary).get("sent_off", false)):
		return {"ok": false, "subs_left": _subs_left, "msg": "該球員已被紅牌逐出場，無法換人頂替！"}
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
		agent["yellow_cards"] = 0
		agent["sent_off"] = false
		agent["cooldown"] = 0.0
		var actor: Player3DActor = agent["actor"] as Player3DActor
		var is_gk: bool = (starter_slot == 0)
		actor.visible = true
		actor.configure(Color(0.95, 0.78, 0.12, 1.0) if is_gk else _club_kit_color, Color(0.96, 0.97, 0.99, 1.0), is_gk, String(in_p.get("name", "")), false, false)
		actor.hide_stat_bar()

	var msg: String = "換人（%d'）：%s 退下火線，%s 入替上陣！" % [int(_minute), String(out_p.get("name", "隊員")), String(in_p.get("name", "後備"))]
	commentary_posted.emit("換人", msg)
	return {"ok": true, "subs_left": _subs_left, "msg": msg}


func get_live_starters() -> Array:
	return _live_starters.duplicate()


func get_live_bench() -> Array:
	return _live_bench.duplicate()


func get_subs_left() -> int:
	return _subs_left


func is_match_finished() -> bool:
	return _finished


func skip_to_fulltime() -> void:
	if _finished or not _running:
		return
	_awaiting_halftime_talk = false
	_awaiting_penalties = false
	var guard: int = 0
	while not _finished and guard < 2400:
		guard += 1
		_step_match(0.10, true)
	if not _finished:
		_finish_match()


func apply_halftime_talk(talk_id: String) -> void:
	_awaiting_halftime_talk = false
	if talk_id == "attack":
		_halftime_atk_bonus = 7.5
		_halftime_def_bonus = -1.5
		_mentality = "attack"
		for i: int in range(11):
			var ag: Dictionary = _agents[i] as Dictionary
			if not bool(ag.get("sent_off", false)):
				ag["stamina"] = minf(100.0, float(ag.get("stamina", 80.0)) + 10.0)
		commentary_posted.emit("半場", "領隊更衣室激情喊話！全隊士氣爆燈，下半場全力進攻反撲！")
	elif talk_id == "defend":
		_halftime_atk_bonus = -1.0
		_halftime_def_bonus = 8.0
		_mentality = "defend"
		for i: int in range(11):
			var ag: Dictionary = _agents[i] as Dictionary
			if not bool(ag.get("sent_off", false)):
				ag["stamina"] = minf(100.0, float(ag.get("stamina", 80.0)) + 12.0)
		commentary_posted.emit("半場", "領隊半場部署鐵桶聯防！全隊集中專注穩守防反！")
	else:
		_halftime_atk_bonus = 3.0
		_halftime_def_bonus = 3.0
		_mentality = "balanced"
		for i: int in range(11):
			var ag: Dictionary = _agents[i] as Dictionary
			if not bool(ag.get("sent_off", false)):
				ag["stamina"] = minf(100.0, float(ag.get("stamina", 80.0)) + 24.0)
		commentary_posted.emit("半場", "領隊半場微調控球節奏，全隊體力迅速回勇，下半場開波！")
	sfx_requested.emit("whistle")
	_phase_pause = 0.45


func trigger_penalty_kick_visual(is_my_kick: bool, scored: bool, dir_idx: int) -> void:
	var target_x: float = GOAL_X if is_my_kick else -GOAL_X
	var spot_x: float = target_x - (4.8 if is_my_kick else -4.8)
	var target_z: float = -2.2 if dir_idx == 0 else (2.2 if dir_idx == 2 else 0.0)
	_ball_owner_idx = -1
	_ball_pos = Vector3(spot_x, BALL_R, 0.0)
	_ball_vel = Vector3((target_x - spot_x) * 3.8, 1.8 if scored else 2.5, target_z * 2.4)
	_ball_is_shot = true
	_goal_focus_pos = Vector3(target_x * 0.85, 0.65, 0.0)
	_goal_zoom_timer = 1.15
	var gk_idx: int = 11 if is_my_kick else 0
	if gk_idx < _agents.size():
		var gk_a: Dictionary = _agents[gk_idx] as Dictionary
		var dive_d: float = 1.0 if (dir_idx == 2 if not scored else dir_idx == 0) else -1.0
		(gk_a["actor"] as Player3DActor).trigger_dive(dive_d)
	sfx_requested.emit("kick")
	if scored:
		if is_my_kick:
			_net_ripple_right = 1.0
		else:
			_net_ripple_left = 1.0
		sfx_requested.emit("goal")
	else:
		sfx_requested.emit("crowd_roar")


func finish_penalty_shootout(my_pens: int, opp_pens: int) -> void:
	_awaiting_penalties = false
	if my_pens > opp_pens:
		_my_goals += 1
		_my_scorers_display.append("十二碼勝 (%d-%d)" % [my_pens, opp_pens])
		if _fireworks_east != null and _fireworks_east.is_inside_tree():
			_fireworks_east.restart()
			_fireworks_east.emitting = true
	else:
		_opp_goals += 1
		_opp_scorers_display.append("十二碼勝 (%d-%d)" % [opp_pens, my_pens])
	score_changed.emit(_my_goals, _opp_goals, _my_scorers_display.duplicate(), _opp_scorers_display.duplicate())
	if _stadium_jumbotron_label != null:
		_stadium_jumbotron_label.text = "%s  %d - %d  %s" % [_club_name, _my_goals, _opp_goals, _opp_name]
	_finish_match()


func stop_match() -> void:
	_running = false
	_finished = false
	_awaiting_halftime_talk = false
	_awaiting_penalties = false
	_halftime_atk_bonus = 0.0
	_halftime_def_bonus = 0.0
	_hikari_timer = 0.0
	_goal_zoom_timer = 0.0
	_net_ripple_left = 0.0
	_net_ripple_right = 0.0
	if _ball_sparks != null:
		_ball_sparks.emitting = false
	if _fireworks_west != null:
		_fireworks_west.emitting = false
	if _fireworks_east != null:
		_fireworks_east.emitting = false
	for tn: MeshInstance3D in _ball_trail_nodes:
		tn.visible = false
	_apply_match_weather("sunny")
	_update_stage_visibility()


func _update_vfx_and_atmosphere(dt: float) -> void:
	# 1. Animated scrolling LED touchline sponsor boards
	if _ad_board_mat_n != null:
		_ad_board_mat_n.uv1_offset.x = fmod(_world_time * 0.055, 1.0)
	if _ad_board_mat_e != null:
		_ad_board_mat_e.uv1_offset.x = fmod(_world_time * 0.045, 1.0)

	# 2. Real Deformable Cloth Goal Net Ripple (vertex radial bulge at exact ball impact point!)
	if _net_ripple_left > 0.0 and _net_left_back != null:
		_net_ripple_left = maxf(0.0, _net_ripple_left - dt * 0.72)
		_net_left_back.mesh = _build_deformable_net_mesh(-1.0, GOAL_HALF_W, GOAL_H, _net_ripple_left, _net_hit_left)
		var sh_l: float = sin(_net_ripple_left * 24.0) * _net_ripple_left * 0.08
		if _net_left_top != null:
			_net_left_top.position.y = GOAL_H * 0.96 + absf(sh_l) * 1.4
		if _net_left_side_a != null:
			_net_left_side_a.position.z = -GOAL_HALF_W - sh_l
		if _net_left_side_b != null:
			_net_left_side_b.position.z = GOAL_HALF_W + sh_l
		if _net_ripple_left <= 0.0:
			_net_left_back.mesh = _build_deformable_net_mesh(-1.0, GOAL_HALF_W, GOAL_H, 0.0, Vector2(1.1, 0.0))
			if _net_left_top != null:
				_net_left_top.position.y = GOAL_H * 0.96
			if _net_left_side_a != null:
				_net_left_side_a.position.z = -GOAL_HALF_W
			if _net_left_side_b != null:
				_net_left_side_b.position.z = GOAL_HALF_W

	if _net_ripple_right > 0.0 and _net_right_back != null:
		_net_ripple_right = maxf(0.0, _net_ripple_right - dt * 0.72)
		_net_right_back.mesh = _build_deformable_net_mesh(1.0, GOAL_HALF_W, GOAL_H, _net_ripple_right, _net_hit_right)
		var sh_r: float = sin(_net_ripple_right * 24.0) * _net_ripple_right * 0.08
		if _net_right_top != null:
			_net_right_top.position.y = GOAL_H * 0.96 + absf(sh_r) * 1.4
		if _net_right_side_a != null:
			_net_right_side_a.position.z = -GOAL_HALF_W - sh_r
		if _net_right_side_b != null:
			_net_right_side_b.position.z = GOAL_HALF_W + sh_r
		if _net_ripple_right <= 0.0:
			_net_right_back.mesh = _build_deformable_net_mesh(1.0, GOAL_HALF_W, GOAL_H, 0.0, Vector2(1.1, 0.0))
			if _net_right_top != null:
				_net_right_top.position.y = GOAL_H * 0.96
			if _net_right_side_a != null:
				_net_right_side_a.position.z = -GOAL_HALF_W
			if _net_right_side_b != null:
				_net_right_side_b.position.z = GOAL_HALF_W

	# 3. High-speed Ball Air/Fire Shot Trail during shots, volleys, and special skills!
	if _running and not _ball_trail_nodes.is_empty():
		var spd: float = _ball_vel.length()
		var show_trail: bool = (_ball_is_shot or _ball_shot_hikari or spd > 13.5) and _ball_owner_idx == -1
		if show_trail:
			for i: int in range(_ball_trail_pos.size() - 1, 0, -1):
				_ball_trail_pos[i] = _ball_trail_pos[i].lerp(_ball_trail_pos[i - 1], clampf(dt * 30.0, 0.0, 1.0))
			_ball_trail_pos[0] = _ball_pos
			var t_col: Color = Color(1.0, 0.42, 0.14, 1.0) if _ball_shot_hikari else Color(0.55, 0.90, 1.0, 1.0)
			for i: int in range(_ball_trail_nodes.size()):
				var tn: MeshInstance3D = _ball_trail_nodes[i]
				tn.visible = true
				tn.position = _ball_trail_pos[i]
				var tm: StandardMaterial3D = tn.material_override as StandardMaterial3D
				if tm != null:
					tm.albedo_color = Color(t_col.r, t_col.g, t_col.b, clampf(0.55 - float(i) * 0.085, 0.06, 0.60))
		else:
			for i: int in range(_ball_trail_nodes.size()):
				_ball_trail_nodes[i].visible = false
				_ball_trail_pos[i] = _ball_pos


# ==============================================================================
# MAIN LOOP & MATCH SIMULATION ENGINE
# ==============================================================================
func _process(delta: float) -> void:
	if not _world_built:
		return
	var dt: float = minf(delta, 0.05)
	_world_time += dt
	_update_vfx_and_atmosphere(dt)

	# Live Articulated 3D Secretary: Walk in from left doorway -> Bow -> Sit down at her desk -> Seated Office Routine!
	if _office_secretary != null and _camera_mode == "office":
		var chair_pos: Vector3 = Vector3(-1.14, 0.04, 0.41)
		if _office_sec_walk_progress < 1.0:
			_office_sec_walk_progress = minf(1.0, _office_sec_walk_progress + dt * 0.65)
			var p: float = _office_sec_walk_progress
			var ease_p: float = 1.0 - pow(1.0 - p, 2.2)
			var stride: float = sin(p * PI * 7.0)
			var bob: float = absf(sin(p * PI * 7.0)) * 0.045
			_office_secretary.position = Vector3(
				lerpf(-2.55, chair_pos.x, ease_p),
				0.04 + bob,
				lerpf(-0.52, chair_pos.z, ease_p)
			)
			var turn_t: float = clampf((p - 0.68) / 0.32, 0.0, 1.0)
			var smooth_turn: float = turn_t * turn_t * (3.0 - 2.0 * turn_t)
			_office_secretary.rotation_degrees.y = lerpf(78.0, 24.0, smooth_turn)
			var swing_amp: float = 1.0 - smooth_turn * 0.85
			if _office_sec_l_leg != null:
				_office_sec_l_leg.rotation.x = stride * 0.48 * swing_amp
			if _office_sec_r_leg != null:
				_office_sec_r_leg.rotation.x = -stride * 0.48 * swing_amp
			if _office_sec_l_shin != null:
				_office_sec_l_shin.rotation.x = maxf(0.0, -stride) * 0.36 * swing_amp
			if _office_sec_r_shin != null:
				_office_sec_r_shin.rotation.x = maxf(0.0, stride) * 0.36 * swing_amp
			if _office_sec_r_arm != null:
				_office_sec_r_arm.rotation.x = stride * 0.40 * swing_amp
				_office_sec_r_arm.rotation.z = 0.0
			if _office_sec_l_arm != null:
				_office_sec_l_arm.rotation.x = -stride * 0.12 * swing_amp
				_office_sec_l_arm.rotation.z = 0.0
			_office_sec_body.position.y = 0.72 + bob * 0.40
			_office_sec_body.rotation.x = 0.05 * swing_amp
			_office_sec_body.rotation.z = stride * 0.025 * swing_amp
			_office_sec_head.rotation.y = lerpf(-0.18, 0.12, smooth_turn)
			_office_sec_head.rotation.x = 0.0
			_office_sec_head.rotation.z = 0.0
			if _office_sec_walk_progress >= 1.0:
				_office_sec_bow_timer = 0.82
				_office_sec_sit_progress = 0.0
		elif _office_sec_bow_timer > 0.0:
			# Stage 2: Respectful Japanese greeting bow beside her chair before sitting
			_office_sec_bow_timer = maxf(0.0, _office_sec_bow_timer - dt)
			var bow_phase: float = sin((_office_sec_bow_timer / 0.82) * PI)
			_office_secretary.position.y = lerpf(_office_secretary.position.y, 0.04, clampf(dt * 8.0, 0.0, 1.0))
			_office_secretary.rotation_degrees.y = lerpf(_office_secretary.rotation_degrees.y, 28.0, clampf(dt * 6.0, 0.0, 1.0))
			if _office_sec_l_leg != null:
				_office_sec_l_leg.rotation.x = lerpf(_office_sec_l_leg.rotation.x, 0.0, clampf(dt * 9.0, 0.0, 1.0))
			if _office_sec_r_leg != null:
				_office_sec_r_leg.rotation.x = lerpf(_office_sec_r_leg.rotation.x, 0.0, clampf(dt * 9.0, 0.0, 1.0))
			if _office_sec_l_shin != null:
				_office_sec_l_shin.rotation.x = lerpf(_office_sec_l_shin.rotation.x, 0.0, clampf(dt * 9.0, 0.0, 1.0))
			if _office_sec_r_shin != null:
				_office_sec_r_shin.rotation.x = lerpf(_office_sec_r_shin.rotation.x, 0.0, clampf(dt * 9.0, 0.0, 1.0))
			_office_sec_body.rotation.x = bow_phase * 0.34
			_office_sec_body.rotation.z = 0.0
			_office_sec_head.rotation.x = bow_phase * 0.16
			_office_sec_head.rotation.y = 0.14
			if _office_sec_r_arm != null:
				_office_sec_r_arm.rotation.x = -bow_phase * 0.25
				_office_sec_r_arm.rotation.z = 0.0
			if _office_sec_l_arm != null:
				_office_sec_l_arm.rotation.x = -bow_phase * 0.18
		elif _office_sec_sit_progress < 1.0:
			# Stage 3: Smoothly sitting down onto her leather swivel chair behind her desk!
			_office_sec_sit_progress = minf(1.0, _office_sec_sit_progress + dt * 1.45)
			var st: float = _office_sec_sit_progress * _office_sec_sit_progress * (3.0 - 2.0 * _office_sec_sit_progress)
			_office_secretary.position = Vector3(
				lerpf(chair_pos.x, chair_pos.x + 0.02, st),
				lerpf(0.04, -0.20, st),
				lerpf(chair_pos.z, chair_pos.z + 0.02, st)
			)
			_office_secretary.rotation_degrees.y = lerpf(28.0, 24.0, st)
			if _office_sec_l_leg != null:
				_office_sec_l_leg.rotation.x = lerpf(0.0, -1.42, st)
			if _office_sec_r_leg != null:
				_office_sec_r_leg.rotation.x = lerpf(0.0, -1.42, st)
			if _office_sec_l_shin != null:
				_office_sec_l_shin.rotation.x = lerpf(0.0, 1.38, st)
			if _office_sec_r_shin != null:
				_office_sec_r_shin.rotation.x = lerpf(0.0, 1.38, st)
			_office_sec_body.position.y = 0.72
			_office_sec_body.rotation.x = lerpf(0.0, 0.06, st)
			if _office_sec_r_arm != null:
				_office_sec_r_arm.rotation.x = lerpf(0.0, -0.78, st)
				_office_sec_r_arm.rotation.z = lerpf(0.0, -0.10, st)
			if _office_sec_l_arm != null:
				_office_sec_l_arm.rotation.x = lerpf(0.0, -0.64, st)
		else:
			# Stage 4: Seated at her desk — typing, reviewing folders & glancing warmly toward President's desk!
			_office_secretary.position = Vector3(chair_pos.x + 0.02, -0.20, chair_pos.z + 0.02)
			if _office_sec_l_leg != null:
				_office_sec_l_leg.rotation.x = -1.42
			if _office_sec_r_leg != null:
				_office_sec_r_leg.rotation.x = -1.42
			if _office_sec_l_shin != null:
				_office_sec_l_shin.rotation.x = 1.38
			if _office_sec_r_shin != null:
				_office_sec_r_shin.rotation.x = 1.38
			var cyc: float = fmod(_world_time, 14.0)
			_office_sec_body.position.y = 0.72 + sin(_world_time * 2.1) * 0.010
			var tgt_yaw: float = 24.0
			var tgt_body_x: float = 0.05
			var tgt_body_z: float = 0.0
			var tgt_head_x: float = 0.04 + sin(_world_time * 1.1) * 0.03
			var tgt_head_y: float = 0.14 + sin(_world_time * 0.7) * 0.10
			var tgt_head_z: float = 0.0
			var tgt_r_ax: float = -0.78 + sin(_world_time * 7.5) * 0.03
			var tgt_r_az: float = -0.10
			var tgt_l_ax: float = -0.66 + cos(_world_time * 7.5) * 0.03

			if cyc < 2.6:
				# (A) Glancing toward President's desk on the right with warm wave & smile
				var env_a: float = sin((cyc / 2.6) * PI)
				tgt_yaw = 24.0 + 18.0 * env_a
				tgt_body_x = 0.02
				tgt_head_y = 0.28 * env_a
				tgt_head_z = -0.09 * env_a
				tgt_r_ax = lerpf(-0.78, -0.52, env_a)
				tgt_r_az = lerpf(-0.10, 0.56 + sin(_world_time * 10.0) * 0.18, env_a)
			elif cyc < 6.4:
				# (B) Typing club reports at keyboard & looking at LCD monitor
				var env_b: float = sin(((cyc - 2.6) / 3.8) * PI)
				tgt_yaw = 24.0 - 12.0 * env_b
				tgt_body_x = 0.09 * env_b + 0.04
				tgt_head_x = 0.14 * env_b
				tgt_head_y = -0.20 * env_b
				tgt_r_ax = -0.82 + sin(_world_time * 13.0) * 0.05 * env_b
				tgt_l_ax = -0.76 + cos(_world_time * 13.0) * 0.05 * env_b
			elif cyc < 10.2:
				# (C) Checking schedule clipboard & nodding
				var env_c: float = sin(((cyc - 6.4) / 3.8) * PI)
				tgt_l_ax = -0.84 * env_c - 0.30 * (1.0 - env_c)
				tgt_head_x = 0.18 * env_c + sin((cyc - 6.4) * 4.5) * 0.06 * env_c
				tgt_head_y = -0.08 * env_c
			else:
				# (D) Looking back across toward President waiting for orders
				var env_d: float = sin(((cyc - 10.2) / 3.8) * PI)
				tgt_yaw = 24.0 + 14.0 * env_d
				tgt_head_y = 0.24 * env_d
				tgt_head_x = sin((cyc - 10.2) * 3.8) * 0.07 * env_d

			var blend: float = clampf(dt * 6.0, 0.0, 1.0)
			_office_secretary.rotation_degrees.y = lerpf(_office_secretary.rotation_degrees.y, tgt_yaw, blend)
			_office_sec_body.rotation.x = lerpf(_office_sec_body.rotation.x, tgt_body_x, blend)
			_office_sec_body.rotation.z = lerpf(_office_sec_body.rotation.z, tgt_body_z, blend)
			_office_sec_head.rotation.x = lerpf(_office_sec_head.rotation.x, tgt_head_x, blend)
			_office_sec_head.rotation.y = lerpf(_office_sec_head.rotation.y, tgt_head_y, blend)
			_office_sec_head.rotation.z = lerpf(_office_sec_head.rotation.z, tgt_head_z, blend)
			if _office_sec_r_arm != null:
				_office_sec_r_arm.rotation.x = lerpf(_office_sec_r_arm.rotation.x, tgt_r_ax, blend)
				_office_sec_r_arm.rotation.z = lerpf(_office_sec_r_arm.rotation.z, tgt_r_az, blend)
			if _office_sec_l_arm != null:
				_office_sec_l_arm.rotation.x = lerpf(_office_sec_l_arm.rotation.x, tgt_l_ax, blend)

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

	# Live 3D MultiMesh Stadium Crowd (Mexican wave + goal jump surges!)
	if _stadium_root != null and _stadium_root.visible:
		_update_live_crowd(dt)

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

	_ball_pos = Vector3(0.0, BALL_R, 0.0)
	_ball_vel = Vector3.ZERO
	_ball_in_goal_side = 0
	_ball_last_team = kickoff_team
	_ball_assist_idx = -1
	_ball_is_shot = false
	_ball_shot_power = 0.0
	_ball_shot_hikari = false
	_phase_pause = 0.6
	_emit_carrier_if_changed(true)


func _drain_match_stamina(min_delta: float) -> void:
	if min_delta <= 0.0:
		return
	var ment_mult: float = 1.18 if _mentality == "attack" else (0.94 if _mentality == "defend" else 1.0)
	var rain_mult: float = 1.10 if _match_weather == "rain" else 1.0
	var home_sta_mult: float = 0.84 if (_is_home_match and _home_crowd_fill >= 0.85) else (0.92 if _is_home_match else 1.0)
	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		if bool(a.get("sent_off", false)):
			continue
		var slot: int = int(a.get("slot", 0))
		if slot == 0:
			continue
		var p_dict: Dictionary = a.get("player", {}) as Dictionary
		var sta_stat: float = 55.0
		var stats_v: Variant = p_dict.get("stats", [])
		if stats_v is Array and (stats_v as Array).size() >= 3:
			sta_stat = clampf(float((stats_v as Array)[2]), 20.0, 99.0)
		var team: int = int(a.get("team", 0))
		var t_mult: float = (ment_mult * home_sta_mult * _coach_match_sta_mult) if team == 0 else 1.0
		var red_burden: float = 1.0 + float(_my_reds if team == 0 else _opp_reds) * 0.14
		var drain_per_min: float = (0.76 - (sta_stat - 50.0) * 0.0055) * t_mult * red_burden * rain_mult
		if i == _ball_owner_idx or i == _active_marker_idx:
			drain_per_min *= 1.25
		a["stamina"] = clampf(float(a.get("stamina", 100.0)) - min_delta * maxf(0.24, drain_per_min), 12.0, 100.0)


func _issue_card_to_agent(idx: int, straight_red: bool = false) -> void:
	if idx < 0 or idx >= _agents.size():
		return
	var a: Dictionary = _agents[idx] as Dictionary
	if bool(a.get("sent_off", false)) or int(a.get("slot", 0)) == 0:
		return
	var team: int = int(a.get("team", 0))
	# 單隊最多只逐離 2 名球員，避免場上太少人卡死
	if (team == 0 and _my_reds >= 2) or (team == 1 and _opp_reds >= 2):
		if straight_red or int(a.get("yellow_cards", 0)) >= 1:
			return
	var p_dict: Dictionary = a.get("player", {}) as Dictionary
	var p_name: String = String(p_dict.get("name", "隊員"))
	var team_lbl: String = _club_name if team == 0 else _opp_name
	var min_i: int = clampi(int(floorf(_minute)), 1, 90)
	var cur_y: int = int(a.get("yellow_cards", 0))

	if straight_red or cur_y >= 1:
		a["yellow_cards"] = cur_y + (0 if straight_red else 1)
		a["sent_off"] = true
		if team == 0:
			_my_reds += 1
			if not straight_red:
				_my_yellows += 1
		else:
			_opp_reds += 1
			if not straight_red:
				_opp_yellows += 1
		var actor: Player3DActor = a.get("actor", null) as Player3DActor
		if actor != null:
			actor.visible = false
		var reason: String = "惡意攔截直接領紅牌被逐！" if straight_red else "兩黃一紅被罰離場！"
		_card_events.append("%d' [紅牌] %s (%s)" % [min_i, p_name, team_lbl])
		sfx_requested.emit("whistle")
		commentary_posted.emit("紅牌", "【紅牌被逐 %d'】%s 嘅 %s %s %s 需要少打一人應戰！" % [min_i, team_lbl, p_name, reason, team_lbl])
		highlight_state_changed.emit(true, "紅牌被逐", "%d' %s %s 離場（少打一人）" % [min_i, team_lbl, p_name])
	else:
		a["yellow_cards"] = 1
		if team == 0:
			_my_yellows += 1
		else:
			_opp_yellows += 1
		_card_events.append("%d' [黃牌] %s (%s)" % [min_i, p_name, team_lbl])
		sfx_requested.emit("whistle")
		commentary_posted.emit("黃牌", "【黃牌警告 %d'】球證鳴笛！%s 嘅 %s 攔截過猛領取黃牌，之後防守要小心動作！" % [min_i, team_lbl, p_name])
	_emit_match_hud_snapshot()


func _maybe_trigger_foul_card(def_team: int, chance: float) -> void:
	# 偶發場上突發傷情／抽筋事件（特別喺下半場疲勞偏高時出現，增加臨場換人與比賽隨機張力！）
	if _minute >= 48.0 and _rng.randf() < 0.08:
		var victim_idx: int = _pick_role_agent(_rng.randi_range(0, 1), ["FW", "MF", "DF"])
		if victim_idx >= 0 and victim_idx < _agents.size():
			var va: Dictionary = _agents[victim_idx] as Dictionary
			if float(va.get("stamina", 100.0)) < 68.0 and not bool(va.get("sent_off", false)):
				va["stamina"] = minf(float(va.get("stamina", 50.0)), 22.0)
				var vp: Dictionary = va.get("player", {}) as Dictionary
				var vname: String = String(vp.get("name", "隊員"))
				var vteam: String = _club_name if int(va.get("team", 0)) == 0 else _opp_name
				var min_k: int = clampi(int(floorf(_minute)), 1, 90)
				var kind_s: String = "小腿抽筋" if _rng.randf() < 0.55 else "硬碰撞傷大腿"
				_card_events.append("%d' [傷情] %s %s" % [min_k, vname, kind_s])
				sfx_requested.emit("whistle")
				commentary_posted.emit("突發", "【突發傷情 %d'】%s 嘅 %s 拼搶後疑似%s，體力急跌！建議考慮換人調動！" % [min_k, vteam, vname, kind_s])
				_emit_match_hud_snapshot()
	if _rng.randf() > chance:
		return
	var idx: int = _pick_role_agent(def_team, ["DF", "MF"])
	if idx < 0 or idx >= _agents.size():
		return
	var a: Dictionary = _agents[idx] as Dictionary
	var low_sta_boost: float = 0.08 if float(a.get("stamina", 100.0)) < 40.0 else 0.0
	var straight_red: bool = _rng.randf() < (0.05 + low_sta_boost * 0.5)
	_issue_card_to_agent(idx, straight_red)


func _step_match(raw_dt: float, fast_skip: bool) -> void:
	if _finished or not _running:
		return

	if fast_skip:
		# 快速跳至完場：逐一即時結算餘下精彩鏡頭，保留完整陣容能力、體力消耗、紅黃牌與絕招影響
		if _hl_mode == "highlight" and not _hl_cur.is_empty():
			_resolve_highlight_instant(_hl_cur)
			_hl_cur.clear()
			_hl_mode = "fast_forward"
		while _hl_index < _hl_schedule.size():
			var next_m: float = _hl_schedule[_hl_index]
			_drain_match_stamina(maxf(0.0, next_m - _minute))
			if not _halftime_done and next_m >= 45.0:
				_halftime_done = true
				_minute = 45.0
				_last_emitted_min = 45
				clock_changed.emit(45, "下半場")
			_minute = next_m
			_last_emitted_min = int(_minute)
			_hl_index += 1
			_maybe_trigger_foul_card(_rng.randi_range(0, 1), 0.14)
			var hl: Dictionary = _build_highlight_event()
			_resolve_highlight_instant(hl)
		if not _halftime_done:
			_halftime_done = true
		_drain_match_stamina(maxf(0.0, 90.0 - _minute))
		_minute = 90.0
		if bool(_fix_ref.get("is_cup", false)) and _my_goals == _opp_goals:
			if _rng.randf() < 0.54:
				_my_goals += 1
				_my_scorers_display.append("十二碼險勝 (5-4)")
			else:
				_opp_goals += 1
				_opp_scorers_display.append("十二碼險勝 (5-4)")
			score_changed.emit(_my_goals, _opp_goals, _my_scorers_display.duplicate(), _opp_scorers_display.duplicate())
		_finish_match()
		return

	if _awaiting_halftime_talk or _awaiting_penalties:
		return

	var spd_mult: float = 1.0 if _speed == 1 else (1.55 if _speed == 2 else 2.45)
	var dt: float = raw_dt * spd_mult

	if _phase_pause > 0.0:
		_phase_pause = maxf(0.0, _phase_pause - raw_dt)
		return

	# 模式 1：全場直擊（實時傳控拉鋸）或 精彩精華（快進過渡），直至下一個攻防焦點！
	if _hl_mode == "fast_forward":
		var is_full: bool = (_match_view_mode == "full")
		var ff_rate: float = (1.65 if _speed == 1 else (2.85 if _speed == 2 else 4.65)) if is_full else (16.0 if _speed == 1 else (26.0 if _speed == 2 else 42.0))
		var min_step: float = raw_dt * ff_rate
		_minute += min_step
		_drain_match_stamina(min_step)

		if not _halftime_done and _minute >= 45.0:
			_halftime_done = true
			_minute = 45.0
			_last_emitted_min = 45
			# 半場稍作回復體力 (+9)
			for ag_v: Variant in _agents:
				var ag: Dictionary = ag_v as Dictionary
				if not bool(ag.get("sent_off", false)):
					ag["stamina"] = minf(100.0, float(ag.get("stamina", 80.0)) + 9.0)
			clock_changed.emit(45, "下半場")
			highlight_state_changed.emit(false, "半場休息", "上半場 %s %d - %d %s" % [_club_name, _my_goals, _opp_goals, _opp_name])
			sfx_requested.emit("whistle")
			commentary_posted.emit("半場", "上半場完！比數 %s %d - %d %s，進入更衣室半場部署！" % [_club_name, _my_goals, _opp_goals, _opp_name])
			_reset_kickoff(1)
			if _match_view_mode != "instant" and halftime_talk_requested.get_connections().size() > 0:
				_awaiting_halftime_talk = true
				halftime_talk_requested.emit(_my_goals, _opp_goals)
			else:
				_phase_pause = 0.85
			return

		if _hl_index < _hl_schedule.size() and _minute >= _hl_schedule[_hl_index]:
			_minute = _hl_schedule[_hl_index]
			_hl_index += 1
			var min_i: int = int(floorf(_minute))
			_last_emitted_min = min_i
			clock_changed.emit(min_i, "上半場" if min_i <= 45 else "下半場")
			_maybe_trigger_foul_card(_rng.randi_range(0, 1), 0.16)
			_start_next_highlight()
			return

		if _minute >= 90.0:
			_minute = 90.0
			if bool(_fix_ref.get("is_cup", false)) and _my_goals == _opp_goals and penalty_shootout_requested.get_connections().size() > 0:
				_awaiting_penalties = true
				sfx_requested.emit("whistle")
				commentary_posted.emit("十二碼", "90 分鐘激戰打成平手！立即進入生死 3D 十二碼大戰！")
				penalty_shootout_requested.emit(_my_goals, _opp_goals, String(_fix_ref.get("comp", "盃賽")))
				return
			_finish_match()
			return

		var cur_min_int: int = int(floorf(_minute))
		if cur_min_int != _last_emitted_min:
			_last_emitted_min = cur_min_int
			clock_changed.emit(cur_min_int, "上半場" if cur_min_int <= 45 else "下半場")

		if is_full:
			_step_full_match_open_play(dt)
		else:
			_step_fast_forward_ambient(dt)
		return

	# 模式 2：精彩鏡頭演出後短暫收尾（慶祝 / 撲救定格）
	if _hl_mode == "aftermath":
		_hl_aftermath_timer -= raw_dt
		_step_highlight_ambient_motion(dt * 0.45)
		if _hl_aftermath_timer <= 0.0:
			_hl_mode = "fast_forward"
			_hl_cur.clear()
			_hl_ball_curve_z = 0.0
			_hl_rebound_pending = false
			_reset_kickoff(1 - int(_ball_last_team))
			_phase_pause = 0.12
			highlight_state_changed.emit(false, "", "全場直擊・實時比賽進行中" if _match_view_mode == "full" else "精彩精華・中場推進中…")
		return

	# 模式 3：3D 精彩鏡頭 3 階段立體演繹 (Setup -> Buildup/Pass -> Shot/Rebound)
	_drain_match_stamina(raw_dt * 0.42)
	_step_active_highlight(dt)


func _step_full_match_open_play(dt: float) -> void:
	# 全場直擊實時傳控拉鋸：真實控球、隊友接應傳波、對手迫搶對位、偶發犯規紅黃牌！
	if _ball_owner_idx < 0 or _ball_owner_idx >= _agents.size() or bool((_agents[_ball_owner_idx] as Dictionary).get("sent_off", false)):
		_ball_owner_idx = _pick_role_agent(_ball_last_team, ["MF", "FW"])
		_ball_last_toucher_idx = _ball_owner_idx
		_emit_carrier_if_changed(true)

	_full_play_pass_cd -= dt
	_full_play_foul_cd -= dt
	var owner: Dictionary = _agents[_ball_owner_idx] as Dictionary
	var own_team: int = int(owner.get("team", 0))
	var dir: float = 1.0 if own_team == 0 else -1.0

	if _full_play_pass_cd <= 0.0:
		_full_play_pass_cd = _rng.randf_range(0.95, 1.85)
		# 32% 機會被對手積極壓迫斷波反搶，68% 順暢短傳轉邊！
		var sta_owner: float = float(owner.get("stamina", 80.0))
		var steal_prob: float = 0.28 + (0.14 if sta_owner < 38.0 else 0.0)
		if _rng.randf() < steal_prob:
			var opp_t: int = 1 - own_team
			var stealer: int = _pick_role_agent(opp_t, ["MF", "DF"])
			if _full_play_foul_cd <= 0.0 and _rng.randf() < 0.14:
				_full_play_foul_cd = 12.0
				_issue_card_to_agent(stealer, false)
			else:
				_ball_owner_idx = stealer
				_ball_last_team = opp_t
				_ball_last_toucher_idx = stealer
				_kick_spark_timer = 0.14
				sfx_requested.emit("kick")
				_emit_carrier_if_changed(true)
		else:
			var next_mate: int = _pick_role_agent(own_team, ["MF", "FW", "DF"], [_ball_owner_idx])
			_ball_owner_idx = next_mate
			_ball_last_toucher_idx = next_mate
			_kick_spark_timer = 0.12
			sfx_requested.emit("kick")
			_emit_carrier_if_changed(true)

	var c_agent: Dictionary = _agents[_ball_owner_idx] as Dictionary
	var c_pos: Vector3 = c_agent["pos"] as Vector3
	var c_bp: Vector3 = c_agent["base_pos"] as Vector3
	var c_sta: float = float(c_agent.get("stamina", 85.0))
	var c_spd_mul: float = lerpf(0.76, 1.04, clampf(c_sta / 100.0, 0.0, 1.0))
	var drift_t: Vector3 = Vector3(
		clampf(c_bp.x + dir * (2.6 + sin(_world_time * 1.4) * 3.2), -12.5, 12.5),
		0.0,
		clampf(c_bp.z + cos(_world_time * 1.1) * 2.8, -PLAY_Z_LIMIT + 1.0, PLAY_Z_LIMIT - 1.0)
	)
	var cd: Vector3 = drift_t - c_pos
	cd.y = 0.0
	var cvel: Vector3 = cd.normalized() * minf(cd.length() * 2.4, 4.6 * c_spd_mul) if cd.length() > 0.15 else Vector3.ZERO
	c_agent["pos"] = c_pos + cvel * dt
	c_agent["vel"] = cvel
	c_pos = c_agent["pos"] as Vector3

	var desired_ball: Vector3 = Vector3(c_pos.x + dir * 0.32, BALL_R, c_pos.z)
	var ball_diff: Vector3 = desired_ball - _ball_pos
	_ball_pos = _ball_pos.lerp(desired_ball, clampf(dt * 7.5, 0.0, 1.0))
	_ball_vel = ball_diff * 4.2

	# 搵出最接近控球者嘅對位防守球員上前壓迫！
	var opp_team: int = 1 - int(c_agent.get("team", 0))
	var opp_base: int = 0 if opp_team == 0 else 11
	var best_m: int = -1
	var best_md: float = 999.0
	for s: int in range(1, 11):
		var oi: int = opp_base + s
		if oi >= _agents.size():
			continue
		var oa: Dictionary = _agents[oi] as Dictionary
		if bool(oa.get("sent_off", false)):
			continue
		var op: Vector3 = oa["pos"] as Vector3
		var od: float = Vector2(op.x - c_pos.x, op.z - c_pos.z).length()
		if od < best_md:
			best_md = od
			best_m = oi

	for i in range(_agents.size()):
		if i == _ball_owner_idx:
			continue
		var a: Dictionary = _agents[i] as Dictionary
		if bool(a.get("sent_off", false)):
			a["vel"] = Vector3.ZERO
			continue
		var bp: Vector3 = a["base_pos"] as Vector3
		var pos: Vector3 = a["pos"] as Vector3
		var sta: float = float(a.get("stamina", 85.0))
		var spd_mul: float = lerpf(0.75, 1.02, clampf(sta / 100.0, 0.0, 1.0))
		var target: Vector3 = bp
		if i == best_m:
			target = Vector3(
				clampf(c_pos.x + dir * 1.35, -14.2, 14.2),
				0.0,
				clampf(c_pos.z, -PLAY_Z_LIMIT + 0.8, PLAY_Z_LIMIT - 0.8)
			)
		elif int(a["slot"]) != 0:
			target = Vector3(
				clampf(bp.x + _ball_pos.x * 0.36, -13.8, 13.8),
				0.0,
				clampf(bp.z + _ball_pos.z * 0.25, -PLAY_Z_LIMIT + 0.8, PLAY_Z_LIMIT - 0.8)
			)
		var diff: Vector3 = target - pos
		diff.y = 0.0
		var max_v: float = (5.4 if i == best_m else 4.4) * spd_mul
		var vel: Vector3 = diff.normalized() * minf(diff.length() * 2.8, max_v) if diff.length() > 0.12 else Vector3.ZERO
		a["pos"] = pos + vel * dt
		a["vel"] = vel


func _step_fast_forward_ambient(dt: float) -> void:
	var wave_x: float = sin(_world_time * 2.1) * 5.2
	var wave_z: float = cos(_world_time * 1.5) * 3.8
	_ball_owner_idx = -1
	_ball_pos = _ball_pos.lerp(Vector3(wave_x, BALL_R, wave_z), clampf(dt * 3.5, 0.0, 1.0))
	_ball_vel = Vector3(cos(_world_time * 2.1) * 5.0, 0.0, -sin(_world_time * 1.5) * 3.5)
	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		if bool(a.get("sent_off", false)):
			a["vel"] = Vector3.ZERO
			continue
		var bp: Vector3 = a["base_pos"] as Vector3
		var pos: Vector3 = a["pos"] as Vector3
		var target: Vector3 = bp
		if int(a["slot"]) != 0:
			target = Vector3(
				clampf(bp.x + wave_x * 0.42, -13.5, 13.5),
				0.0,
				clampf(bp.z + wave_z * 0.28, -PLAY_Z_LIMIT + 0.6, PLAY_Z_LIMIT - 0.6)
			)
		var diff: Vector3 = target - pos
		diff.y = 0.0
		var vel: Vector3 = diff * minf(3.2, 1.0 / maxf(dt, 0.016))
		if vel.length() > 5.5:
			vel = vel.normalized() * 5.5
		a["pos"] = pos + vel * dt
		a["vel"] = vel


func _find_matching_awakened_skill(p_dict: Dictionary, pattern_id: String, defensive_only: bool = false) -> Dictionary:
	# 嚴格檢查：只有已經達標並覺醒絕招嘅球員先可以發動必殺絕技！前期低能力球員絕唔會亂出！
	var skills: Array[Dictionary] = GameState.get_player_awakened_skills(p_dict)
	if skills.is_empty():
		return {}
	if defensive_only:
		for sdef: Dictionary in skills:
			if bool(sdef.get("is_defensive", false)):
				return sdef
		return {}
	for sdef: Dictionary in skills:
		if bool(sdef.get("is_defensive", false)):
			continue
		var atk_types: Array = sdef.get("attack_types", []) as Array
		if atk_types.has(pattern_id):
			return sdef
	for sdef: Dictionary in skills:
		if not bool(sdef.get("is_defensive", false)):
			return sdef
	return {}


func _get_team_avg_stamina(team: int) -> float:
	var base_i: int = 0 if team == 0 else 11
	var sum_s: float = 0.0
	var cnt: int = 0
	for s: int in range(1, 11):
		var idx: int = base_i + s
		if idx >= _agents.size():
			continue
		var a: Dictionary = _agents[idx] as Dictionary
		if bool(a.get("sent_off", false)):
			continue
		sum_s += float(a.get("stamina", 85.0))
		cnt += 1
	return sum_s / float(maxi(1, cnt))


func _pick_highlight_team() -> int:
	var my_p: float = float(_state_ref.get_team_power()) if _state_ref != null else 55.0
	var my_sta_mod: float = (_get_team_avg_stamina(0) - 70.0) * 0.14
	var opp_sta_mod: float = (_get_team_avg_stamina(1) - 70.0) * 0.14
	# 紅牌少打一人對全隊戰力造成實質重創 (-11.5 分 / 張)！
	var my_w: float = my_p + (_my_avg_chem - 45.0) * 0.22 + my_sta_mod - float(_my_reds) * 11.5
	var opp_w: float = _opp_power + opp_sta_mod - float(_opp_reds) * 11.5
	if _mentality == "attack":
		my_w += 7.5
		opp_w += 3.0
	elif _mentality == "defend":
		my_w -= 4.0
		opp_w -= 6.0
	var home_prob: float = clampf(0.50 + (my_w - opp_w) * 0.012, 0.22, 0.82)
	return 0 if _rng.randf() < home_prob else 1


func _pick_unique_pattern() -> Dictionary:
	var pool: Array[Dictionary] = []
	var weights: Array[int] = []
	var total_w: int = 0
	for item: Variant in ATTACK_PATTERNS:
		var pd: Dictionary = item as Dictionary
		var pid: String = String(pd["id"])
		if _hl_used_patterns.has(pid):
			continue
		if _hl_set_piece_used and (pid == "free_kick_curve" or pid == "penalty_kick"):
			continue
		var w: int = int(pd.get("weight", 6))
		if bool(pd.get("is_defensive", false)) and _mentality == "defend":
			w += 5
		pool.append(pd)
		weights.append(w)
		total_w += w
	if pool.is_empty():
		for item: Variant in ATTACK_PATTERNS:
			var pd: Dictionary = item as Dictionary
			if not bool(pd.get("is_set_piece", false)):
				pool.append(pd)
				weights.append(int(pd.get("weight", 6)))
				total_w += int(pd.get("weight", 6))
	var roll: int = _rng.randi_range(1, maxi(1, total_w))
	var acc: int = 0
	var chosen: Dictionary = pool[0]
	for i: int in range(pool.size()):
		acc += weights[i]
		if roll <= acc:
			chosen = pool[i]
			break
	var chosen_id: String = String(chosen["id"])
	_hl_used_patterns.append(chosen_id)
	if chosen_id == "free_kick_curve" or chosen_id == "penalty_kick":
		_hl_set_piece_used = true
	return chosen


func _pick_role_agent(team: int, preferred_roles: Array, exclude_list: Array = []) -> int:
	var base_i: int = 0 if team == 0 else 11
	var cands: Array[int] = []
	for s: int in range(1, 11):
		var idx: int = base_i + s
		if exclude_list.has(idx) or idx >= _agents.size():
			continue
		var a: Dictionary = _agents[idx] as Dictionary
		if bool(a.get("sent_off", false)):
			continue
		var r: String = String(a.get("role", "MF"))
		if preferred_roles.has(r):
			cands.append(idx)
	if not cands.is_empty():
		return cands[_rng.randi_range(0, cands.size() - 1)]
	for s: int in range(1, 11):
		var idx: int = base_i + s
		if not exclude_list.has(idx) and idx < _agents.size():
			var a: Dictionary = _agents[idx] as Dictionary
			if not bool(a.get("sent_off", false)):
				return idx
	return clampi(base_i + 8, base_i + 1, base_i + 10)


func _build_highlight_event() -> Dictionary:
	var pat: Dictionary = _pick_unique_pattern()
	var pat_id: String = String(pat["id"])
	var is_def_hl: bool = bool(pat.get("is_defensive", false))
	var team: int = _pick_highlight_team()
	# 若抽中防守精彩鏡頭，偏好展示我方球會防線嘅英勇化解 (72% 我方防守 / 28% 對手精彩防守)
	if is_def_hl:
		team = 1 if _rng.randf() < 0.72 else 0
	var flank: float = 1.0 if _rng.randf() < 0.5 else -1.0

	var builder_idx: int = _pick_role_agent(team, ["DF", "MF"])
	var playmaker_idx: int = _pick_role_agent(team, ["MF"], [builder_idx])
	var creator_idx: int = -1
	var shooter_idx: int = -1

	match pat_id:
		"free_kick_curve":
			shooter_idx = _pick_role_agent(team, ["MF", "FW"])
			creator_idx = shooter_idx
		"penalty_kick":
			shooter_idx = _pick_role_agent(team, ["FW", "MF"])
			creator_idx = shooter_idx
		"corner_header":
			creator_idx = _pick_role_agent(team, ["MF", "DF"])
			shooter_idx = _pick_role_agent(team, ["FW", "DF"], [creator_idx])
		"counter_attack":
			builder_idx = _pick_role_agent(team, ["DF"])
			playmaker_idx = _pick_role_agent(team, ["MF"], [builder_idx])
			creator_idx = _pick_role_agent(team, ["MF", "FW"], [builder_idx, playmaker_idx])
			shooter_idx = _pick_role_agent(team, ["FW", "MF"], [builder_idx, playmaker_idx, creator_idx])
		"dribble_chip":
			creator_idx = _pick_role_agent(team, ["FW", "MF"], [builder_idx, playmaker_idx])
			shooter_idx = creator_idx
		"wing_cross_header", "cutback_finish":
			creator_idx = _pick_role_agent(team, ["MF", "DF"], [builder_idx, playmaker_idx])
			shooter_idx = _pick_role_agent(team, ["FW", "MF"], [builder_idx, playmaker_idx, creator_idx])
		_:
			creator_idx = _pick_role_agent(team, ["MF", "FW"], [builder_idx, playmaker_idx])
			shooter_idx = _pick_role_agent(team, ["FW", "MF"], [builder_idx, playmaker_idx, creator_idx])

	var def_team: int = 1 - team
	var defender_idx: int = _pick_role_agent(def_team, ["DF"] if pat_id != "midfield_intercept_stop" else ["MF", "DF"])
	var presser_idx: int = _pick_role_agent(def_team, ["MF", "DF"], [defender_idx])
	var gk_idx: int = 0 if def_team == 0 else 11

	return {
		"team": team,
		"pat": pat,
		"pat_id": pat_id,
		"is_def_hl": is_def_hl,
		"flank": flank,
		"builder_idx": builder_idx,
		"playmaker_idx": playmaker_idx,
		"creator_idx": creator_idx,
		"shooter_idx": shooter_idx,
		"defender_idx": defender_idx,
		"presser_idx": presser_idx,
		"gk_idx": gk_idx,
		"creator_start": Vector3.ZERO,
		"shooter_target": Vector3.ZERO,
		"hikari_used": false,
		"skill_name": "",
		"def_phase": 0,
	}


func _start_next_highlight() -> void:
	var hl: Dictionary = _build_highlight_event()
	_hl_cur = hl
	_hl_mode = "highlight"
	_ball_in_goal_side = 0
	_hl_ball_curve_z = 0.0
	_hl_rebound_pending = false
	_hl_shot_block_checked = false
	_hl_buildup_steps.clear()
	_hl_buildup_idx = 0
	_hl_pass_flying = false
	_hl_pass_timer = 0.0

	var team: int = int(hl["team"])
	var dir: float = 1.0 if team == 0 else -1.0
	var flank: float = float(hl["flank"])
	var pat: Dictionary = hl["pat"] as Dictionary
	var pat_id: String = String(hl["pat_id"])
	var is_def_hl: bool = bool(hl["is_def_hl"])
	var builder_idx: int = int(hl["builder_idx"])
	var playmaker_idx: int = int(hl["playmaker_idx"])
	var creator_idx: int = int(hl["creator_idx"])
	var shooter_idx: int = int(hl["shooter_idx"])
	var defender_idx: int = int(hl["defender_idx"])
	var presser_idx: int = int(hl["presser_idx"])
	var gk_idx: int = int(hl["gk_idx"])

	# 全場 22 名球員置於自然中前場比賽陣型站位（之後每一幀全體 22 人都會動態跑位協防！）
	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		var bp: Vector3 = a["base_pos"] as Vector3
		var is_att: bool = (int(a["team"]) == team)
		var slot: int = int(a["slot"])
		if slot == 0:
			var g_x: float = -14.4 if int(a["team"]) == 0 else 14.4
			a["pos"] = Vector3(g_x, 0.0, 0.0)
		else:
			var shift: float = dir * (2.6 if is_att else 1.8)
			if pat_id == "counter_attack":
				shift = -dir * 2.2
			a["pos"] = Vector3(clampf(bp.x + shift, -13.0, 13.0), 0.0, clampf(bp.z * 0.92, -8.8, 8.8))
		a["vel"] = Vector3.ZERO
		a["cooldown"] = 0.0

	var b_pos: Vector3 = Vector3(-dir * 1.4, 0.0, -flank * 3.2)
	var pm_pos: Vector3 = Vector3(dir * 3.4, 0.0, flank * 2.4)
	var c_pos: Vector3 = Vector3(dir * 6.8, 0.0, flank * 3.6)
	var s_start: Vector3 = Vector3(dir * 7.6, 0.0, -flank * 1.8)
	var s_target: Vector3 = Vector3(dir * 11.4, 0.0, -flank * 0.7)
	var d_pos: Vector3 = Vector3(dir * 9.8, 0.0, -flank * 1.0)
	var pr_pos: Vector3 = Vector3(dir * 2.2, 0.0, -flank * 1.8)

	match pat_id:
		"through_ball":
			b_pos = Vector3(-dir * 1.2, 0.0, -flank * 2.8)
			pm_pos = Vector3(dir * 2.8, 0.0, flank * 1.6)
			c_pos = Vector3(dir * 5.2, 0.0, flank * 2.2)
			s_start = Vector3(dir * 7.2, 0.0, -flank * 1.4)
			s_target = Vector3(dir * 11.8, 0.0, -flank * 0.8)
			d_pos = Vector3(dir * 9.4, 0.0, -flank * 0.6)
		"wing_cross_header":
			b_pos = Vector3(-dir * 0.6, 0.0, -flank * 2.2)
			pm_pos = Vector3(dir * 4.4, 0.0, flank * 2.8)
			c_pos = Vector3(dir * 10.8, 0.0, flank * 8.2)
			s_start = Vector3(dir * 7.8, 0.0, -flank * 1.6)
			s_target = Vector3(dir * 12.2, 0.0, -flank * 0.4)
			d_pos = Vector3(dir * 11.4, 0.0, -flank * 1.1)
		"one_two_tiki_taka":
			b_pos = Vector3(-dir * 0.8, 0.0, flank * 2.8)
			pm_pos = Vector3(dir * 3.8, 0.0, -flank * 1.4)
			c_pos = Vector3(dir * 7.2, 0.0, flank * 2.0)
			s_start = Vector3(dir * 8.4, 0.0, -flank * 1.2)
			s_target = Vector3(dir * 11.4, 0.0, flank * 0.5)
			d_pos = Vector3(dir * 9.6, 0.0, 0.0)
		"cutback_finish":
			b_pos = Vector3(dir * 0.6, 0.0, -flank * 2.4)
			pm_pos = Vector3(dir * 6.4, 0.0, flank * 4.2)
			c_pos = Vector3(dir * 13.6, 0.0, flank * 6.6)
			s_start = Vector3(dir * 7.6, 0.0, -flank * 1.2)
			s_target = Vector3(dir * 11.0, 0.0, -flank * 0.4)
			d_pos = Vector3(dir * 12.4, 0.0, flank * 3.6)
		"counter_attack":
			b_pos = Vector3(-dir * 7.4, 0.0, flank * 2.2)
			pm_pos = Vector3(-dir * 2.6, 0.0, -flank * 2.0)
			c_pos = Vector3(dir * 3.2, 0.0, flank * 2.4)
			s_start = Vector3(dir * 4.0, 0.0, -flank * 1.4)
			s_target = Vector3(dir * 10.8, 0.0, -flank * 0.8)
			d_pos = Vector3(dir * 6.2, 0.0, -flank * 0.3)
		"long_range_screamer":
			b_pos = Vector3(-dir * 1.0, 0.0, flank * 3.4)
			pm_pos = Vector3(dir * 3.4, 0.0, -flank * 2.4)
			c_pos = Vector3(dir * 6.8, 0.0, flank * 3.4)
			s_start = Vector3(dir * 5.6, 0.0, -flank * 0.9)
			s_target = Vector3(dir * 6.8, 0.0, -flank * 0.4)
			d_pos = Vector3(dir * 9.8, 0.0, -flank * 0.5)
		"dribble_chip":
			b_pos = Vector3(-dir * 1.2, 0.0, -flank * 2.4)
			pm_pos = Vector3(dir * 2.8, 0.0, flank * 2.2)
			c_pos = Vector3(dir * 6.2, 0.0, flank * 1.8)
			s_start = c_pos
			s_target = Vector3(dir * 11.4, 0.0, flank * 0.3)
			d_pos = Vector3(dir * 9.2, 0.0, flank * 0.9)
		"rebound_tap_in":
			b_pos = Vector3(-dir * 0.6, 0.0, -flank * 3.0)
			pm_pos = Vector3(dir * 4.2, 0.0, flank * 2.2)
			c_pos = Vector3(dir * 8.2, 0.0, flank * 1.8)
			s_start = Vector3(dir * 10.2, 0.0, -flank * 2.4)
			s_target = Vector3(dir * 12.6, 0.0, -flank * 0.6)
			d_pos = Vector3(dir * 11.4, 0.0, flank * 0.9)
		"bicycle_volley":
			b_pos = Vector3(-dir * 0.8, 0.0, -flank * 2.8)
			pm_pos = Vector3(dir * 4.4, 0.0, flank * 3.2)
			c_pos = Vector3(dir * 8.2, 0.0, flank * 6.8)
			s_start = Vector3(dir * 9.6, 0.0, -flank * 0.9)
			s_target = Vector3(dir * 11.5, 0.0, 0.0)
			d_pos = Vector3(dir * 11.4, 0.0, -flank * 1.5)
		"free_kick_curve":
			c_pos = Vector3(dir * 7.2, 0.0, flank * 2.8)
			b_pos = c_pos
			pm_pos = c_pos
			s_start = c_pos
			s_target = c_pos
			d_pos = Vector3(dir * 10.6, 0.0, flank * 1.6)
			var def_base: int = 11 if team == 0 else 0
			for w: int in range(3):
				var w_idx: int = def_base + 2 + w
				if w_idx < _agents.size():
					(_agents[w_idx] as Dictionary)["pos"] = Vector3(dir * 10.5, 0.0, flank * 1.6 + float(w - 1) * 0.82)
		"corner_header":
			c_pos = Vector3(dir * 15.0, 0.0, flank * 9.0)
			b_pos = c_pos
			pm_pos = c_pos
			s_start = Vector3(dir * 9.8, 0.0, -flank * 1.8)
			s_target = Vector3(dir * 12.5, 0.0, flank * 0.4)
			d_pos = Vector3(dir * 12.2, 0.0, -flank * 0.5)
		"penalty_kick":
			c_pos = Vector3(dir * 10.8, 0.0, 0.0)
			b_pos = c_pos
			pm_pos = c_pos
			s_start = c_pos
			s_target = c_pos
			d_pos = Vector3(dir * 6.4, 0.0, 3.2)
			for i in range(_agents.size()):
				if i == shooter_idx or i == gk_idx:
					continue
				var pa: Dictionary = _agents[i] as Dictionary
				var ppos: Vector3 = pa["pos"] as Vector3
				if (dir > 0.0 and ppos.x > 6.8) or (dir < 0.0 and ppos.x < -6.8):
					pa["pos"] = Vector3(dir * 6.4, 0.0, clampf(ppos.z, -6.5, 6.5))
			sfx_requested.emit("whistle")
		"sliding_tackle_block":
			b_pos = Vector3(-dir * 0.8, 0.0, -flank * 2.8)
			pm_pos = Vector3(dir * 3.8, 0.0, flank * 2.2)
			c_pos = Vector3(dir * 7.6, 0.0, flank * 1.2)
			s_start = c_pos
			s_target = Vector3(dir * 11.4, 0.0, flank * 0.4)
			d_pos = Vector3(dir * 9.2, 0.0, -flank * 3.0)
		"midfield_intercept_stop":
			b_pos = Vector3(-dir * 1.6, 0.0, flank * 2.8)
			pm_pos = Vector3(dir * 2.6, 0.0, -flank * 2.0)
			c_pos = Vector3(dir * 5.4, 0.0, flank * 1.8)
			s_start = Vector3(dir * 9.8, 0.0, -flank * 1.2)
			s_target = Vector3(dir * 11.8, 0.0, -flank * 0.8)
			d_pos = Vector3(dir * 7.8, 0.0, flank * 2.2)
		"goal_line_clearance":
			b_pos = Vector3(dir * 0.8, 0.0, -flank * 2.6)
			pm_pos = Vector3(dir * 5.2, 0.0, flank * 2.4)
			c_pos = Vector3(dir * 9.6, 0.0, -flank * 1.4)
			s_start = c_pos
			s_target = Vector3(dir * 11.2, 0.0, -flank * 0.6)
			d_pos = Vector3(dir * 12.2, 0.0, flank * 2.8)

	var is_set_piece: bool = bool(pat.get("is_set_piece", false))
	if not is_set_piece:
		(_agents[builder_idx] as Dictionary)["pos"] = b_pos
		(_agents[playmaker_idx] as Dictionary)["pos"] = pm_pos
		(_agents[presser_idx] as Dictionary)["pos"] = pr_pos
	(_agents[creator_idx] as Dictionary)["pos"] = c_pos
	(_agents[shooter_idx] as Dictionary)["pos"] = s_start
	(_agents[defender_idx] as Dictionary)["pos"] = d_pos
	(_agents[gk_idx] as Dictionary)["pos"] = Vector3(dir * 14.45, 0.0, 0.0)

	hl["creator_start"] = c_pos
	hl["shooter_target"] = s_target

	var att_team_lbl: String = _club_name if team == 0 else _opp_name
	var def_team_lbl: String = _club_name if team == 1 else _opp_name
	var b_name: String = String(((_agents[builder_idx] as Dictionary)["player"] as Dictionary).get("name", "隊員"))
	var pm_name: String = String(((_agents[playmaker_idx] as Dictionary)["player"] as Dictionary).get("name", "中場"))
	var c_name: String = String(((_agents[creator_idx] as Dictionary)["player"] as Dictionary).get("name", "隊員"))
	var d_name: String = String(((_agents[defender_idx] as Dictionary)["player"] as Dictionary).get("name", "後衛"))
	var pat_name: String = String(pat["name"])
	var pat_tag: String = String(pat["tag"])

	if is_set_piece:
		# 死球（角球／罰球／十二碼）直接進入階段 1 準備操刀
		_hl_stage = 1
		_hl_stage_timer = 0.95 if pat_id != "penalty_kick" else 1.10
		_ball_owner_idx = creator_idx
		_ball_pos = Vector3(c_pos.x + dir * 0.30, BALL_R, c_pos.z)
		highlight_state_changed.emit(true, pat_tag, "%d' %s・%s" % [int(_minute), att_team_lbl, pat_name])
		commentary_posted.emit(pat_tag, "【精彩鏡頭 %d'】%s！" % [int(_minute), att_team_lbl] + (String(pat["setup_txt"]) % c_name))
	else:
		# 活球多段組織傳導鏈：先經過中後場 2 腳傳球推進組織，再到致命一擊或關鍵防守！
		_hl_buildup_steps = [
			{
				"from_idx": builder_idx,
				"to_idx": playmaker_idx,
				"to_pos": pm_pos + Vector3(dir * 1.4, 0.0, 0.0),
				"hold_t": 0.52,
				"flight_t": 0.50,
				"loft": 0.45 if pat_id != "counter_attack" else 4.2,
				"text": "%s 中後場控穩節奏，冷靜斜傳交予 %s 組織攻勢！" % [b_name, pm_name],
			},
			{
				"from_idx": playmaker_idx,
				"to_idx": creator_idx,
				"to_pos": c_pos + Vector3(dir * 1.1, 0.0, 0.0),
				"hold_t": 0.55,
				"flight_t": 0.52,
				"loft": 0.65 if pat_id != "counter_attack" else 5.0,
				"text": "%s 擺脫緊迫防守，精準分波予前場 %s 準備發難！" % [pm_name, c_name],
			},
		]
		_hl_stage = 0
		_hl_buildup_idx = 0
		_hl_stage_timer = 0.52
		_ball_owner_idx = builder_idx
		_ball_pos = Vector3(b_pos.x + dir * 0.30, BALL_R, b_pos.z)
		if is_def_hl:
			highlight_state_changed.emit(true, pat_tag, "%d' %s 防守焦點・%s" % [int(_minute), def_team_lbl, pat_name])
			commentary_posted.emit(pat_tag, "【防守焦點 %d'】%s 步步進逼組織攻勢，%s 防線嚴陣以待！" % [int(_minute), att_team_lbl, def_team_lbl])
		else:
			highlight_state_changed.emit(true, pat_tag, "%d' %s・%s" % [int(_minute), att_team_lbl, pat_name])
			commentary_posted.emit("組織", "【精彩鏡頭 %d'】%s 由中場 %s 發起層層推進組織！" % [int(_minute), att_team_lbl, b_name])

	_ball_last_team = team
	_ball_last_toucher_idx = _ball_owner_idx
	_ball_assist_idx = -1
	_ball_is_shot = false
	_ball_vel = Vector3.ZERO
	_emit_carrier_if_changed(true)


func _update_all_highlight_agents(dt: float, manual_indices: Array) -> void:
	# 每一幀都令全場 22 名球員自然動態跑位、協防、套邊與插上，徹底杜絕「企定定睇波」現象！
	if _hl_cur.is_empty():
		return
	var att_team: int = int(_hl_cur["team"])
	var def_team: int = 1 - att_team
	var dir: float = 1.0 if att_team == 0 else -1.0
	var pat_id: String = String(_hl_cur["pat_id"])
	var is_pk: bool = (pat_id == "penalty_kick")
	var is_fk: bool = (pat_id == "free_kick_curve")

	# 搵出防守方最接近皮球且未受手動劇本控制嘅球員主動上前壓迫！
	var auto_presser: int = -1
	var best_d: float = 999.0
	if not is_pk and not is_fk:
		var def_base: int = 0 if def_team == 0 else 11
		for s: int in range(1, 11):
			var idx: int = def_base + s
			if manual_indices.has(idx) or idx >= _agents.size():
				continue
			var p: Vector3 = (_agents[idx] as Dictionary)["pos"] as Vector3
			var d: float = Vector2(p.x - _ball_pos.x, p.z - _ball_pos.z).length()
			if d < best_d:
				best_d = d
				auto_presser = idx

	for i in range(_agents.size()):
		if manual_indices.has(i):
			continue
		var a: Dictionary = _agents[i] as Dictionary
		var team: int = int(a["team"])
		var slot: int = int(a["slot"])
		var bp: Vector3 = a["base_pos"] as Vector3
		var role: String = String(a.get("role", "MF"))

		if slot == 0:
			var g_x: float = -14.45 if team == 0 else 14.45
			var g_z: float = clampf(_ball_pos.z * 0.48, -GOAL_HALF_W * 0.85, GOAL_HALF_W * 0.85)
			if team == att_team:
				g_x = -dir * 12.8
				g_z = clampf(_ball_pos.z * 0.20, -1.2, 1.2)
			_move_agent_toward(i, Vector3(g_x, 0.0, g_z), 6.8, dt)
			continue

		if is_pk:
			# 十二碼期間禁區外球員微微左右晃動等待補射
			var pk_p: Vector3 = a["pos"] as Vector3
			var sway: float = sin(_world_time * 3.0 + float(i)) * 0.45
			_move_agent_toward(i, Vector3(pk_p.x, 0.0, clampf(pk_p.z + sway * dt * 2.0, -7.5, 7.5)), 1.8, dt)
			continue

		if is_fk and team == def_team and slot >= 2 and slot <= 4:
			# 三人人牆企穩於罰球路線前微微調整重心
			a["vel"] = Vector3.ZERO
			continue

		var target: Vector3
		var spd: float = 5.6
		if team == att_team:
			# 進攻方全隊隨球推進：前鋒插禁區、中場接應套邊、後衛壓上支援！
			var ball_push: float = clampf(_ball_pos.x * 0.58 + dir * 2.8, -12.6, 12.6)
			var role_x: float = bp.x * 0.52 + ball_push * 0.65
			if role == "FW":
				role_x = clampf(maxf(role_x * dir, 9.2) * dir, -13.2, 13.2)
			elif role == "MF":
				role_x = clampf(role_x + dir * 1.4, -12.5, 12.5)
			else:
				role_x = clampf(bp.x * 0.65 + _ball_pos.x * 0.35, -11.5, 11.5)
			var weave_z: float = sin(_world_time * 1.9 + float(i) * 1.3) * 1.15
			var role_z: float = clampf(bp.z * 0.82 + _ball_pos.z * 0.25 + weave_z, -PLAY_Z_LIMIT + 0.6, PLAY_Z_LIMIT - 0.6)
			target = Vector3(role_x, 0.0, role_z)
			spd = 5.9 if role != "DF" else 4.9
		else:
			# 防守方全隊區域聯防收縮＋最近球員主動逼搶持球人！
			if i == auto_presser:
				target = Vector3(_ball_pos.x + dir * 0.6, 0.0, _ball_pos.z)
				spd = 6.5
			else:
				var def_line_x: float = clampf(bp.x * 0.55 + _ball_pos.x * 0.45 + dir * 1.4, -13.2, 13.2)
				if role == "DF":
					def_line_x = clampf(maxf(def_line_x * dir, 7.6) * dir, -13.4, 13.4)
				var compact_z: float = clampf(bp.z * 0.68 + _ball_pos.z * 0.36 + cos(_world_time * 1.7 + float(i)) * 0.55, -PLAY_Z_LIMIT + 0.7, PLAY_Z_LIMIT - 0.7)
				target = Vector3(def_line_x, 0.0, compact_z)
				spd = 5.4
		_move_agent_toward(i, target, spd, dt)


func _step_active_highlight(dt: float) -> void:
	if _hl_cur.is_empty():
		_hl_mode = "fast_forward"
		return

	var team: int = int(_hl_cur["team"])
	var dir: float = 1.0 if team == 0 else -1.0
	var pat: Dictionary = _hl_cur["pat"] as Dictionary
	var pat_id: String = String(_hl_cur["pat_id"])
	var is_def_hl: bool = bool(_hl_cur["is_def_hl"])
	var creator_idx: int = int(_hl_cur["creator_idx"])
	var shooter_idx: int = int(_hl_cur["shooter_idx"])
	var defender_idx: int = int(_hl_cur["defender_idx"])
	var gk_idx: int = int(_hl_cur["gk_idx"])
	var s_target: Vector3 = _hl_cur["shooter_target"] as Vector3

	# 階段 0：多段中前場組織傳導鏈（2 腳連續傳導推進，全隊 22 人動態拉扯跑位！）
	if _hl_stage == 0:
		if _hl_buildup_idx < _hl_buildup_steps.size():
			var step_d: Dictionary = _hl_buildup_steps[_hl_buildup_idx] as Dictionary
			var f_idx: int = int(step_d["from_idx"])
			var t_idx: int = int(step_d["to_idx"])
			var t_pos: Vector3 = step_d["to_pos"] as Vector3
			var manual: Array[int] = [f_idx, t_idx, shooter_idx, defender_idx]
			_update_all_highlight_agents(dt, manual)

			if not _hl_pass_flying:
				# 持球者推進引開防守，接應隊友前插要波
				var f_pos: Vector3 = (_agents[f_idx] as Dictionary)["pos"] as Vector3
				_move_agent_toward(f_idx, f_pos + Vector3(dir * 2.2, 0.0, 0.0), 5.6, dt)
				_move_agent_toward(t_idx, t_pos, 6.4, dt)
				_move_agent_toward(shooter_idx, s_target.lerp((_agents[shooter_idx] as Dictionary)["pos"] as Vector3, 0.55), 5.2, dt)
				_move_agent_toward(defender_idx, ((_agents[shooter_idx] as Dictionary)["pos"] as Vector3) + Vector3(dir * 1.1, 0.0, 0.5), 5.4, dt)
				_ball_owner_idx = f_idx
				_attach_ball_to_owner()
				_hl_stage_timer -= dt
				if _hl_stage_timer <= 0.0:
					# 開出組織傳球！
					var cur_f: Vector3 = (_agents[f_idx] as Dictionary)["pos"] as Vector3
					var cur_t: Vector3 = (_agents[t_idx] as Dictionary)["pos"] as Vector3
					var fl_t: float = float(step_d["flight_t"])
					var d_vec: Vector3 = cur_t - cur_f
					d_vec.y = 0.0
					_ball_owner_idx = -1
					_ball_is_shot = false
					_ball_last_toucher_idx = f_idx
					_ball_vel = Vector3(d_vec.x / fl_t, float(step_d["loft"]), d_vec.z / fl_t)
					_hl_pass_flying = true
					_hl_pass_timer = fl_t
					_kick_spark_timer = 0.14
					((_agents[f_idx] as Dictionary)["actor"] as Player3DActor).trigger_kick()
					sfx_requested.emit("kick")
					commentary_posted.emit("組織", String(step_d["text"]))
			else:
				# 皮球飛往下一位組織球員
				_move_agent_toward(t_idx, t_pos, 6.8, dt)
				_move_agent_toward(shooter_idx, s_target, 5.4, dt)
				_move_agent_toward(defender_idx, ((_agents[shooter_idx] as Dictionary)["pos"] as Vector3) + Vector3(dir * 0.9, 0.0, 0.4), 5.6, dt)
				_ball_pos += _ball_vel * dt
				if _ball_pos.y > BALL_R or _ball_vel.y > 0.0:
					_ball_vel.y -= 12.5 * dt
					if _ball_pos.y < BALL_R:
						_ball_pos.y = BALL_R
						_ball_vel.y = 0.0
				_hl_pass_timer -= dt
				var recv_pos: Vector3 = (_agents[t_idx] as Dictionary)["pos"] as Vector3
				if _hl_pass_timer <= 0.0 or Vector2(recv_pos.x - _ball_pos.x, recv_pos.z - _ball_pos.z).length() < 0.95:
					_hl_pass_flying = false
					_ball_owner_idx = t_idx
					_ball_last_toucher_idx = t_idx
					((_agents[t_idx] as Dictionary)["actor"] as Player3DActor).trigger_trap()
					_emit_carrier_if_changed(true)
					_hl_buildup_idx += 1
					if _hl_buildup_idx < _hl_buildup_steps.size():
						_hl_stage_timer = float((_hl_buildup_steps[_hl_buildup_idx] as Dictionary)["hold_t"])
					else:
						# 組織傳導完成！切換至最終進攻套路（階段 1）或關鍵防守高潮（階段 4）！
						if is_def_hl:
							_hl_stage = 4
							_hl_stage_timer = 0.65
							_hl_cur["def_phase"] = 0
							var d_nm: String = String(((_agents[defender_idx] as Dictionary)["player"] as Dictionary).get("name", "後衛"))
							commentary_posted.emit(String(pat["tag"]), String(pat["setup_txt"]) % d_nm)
						else:
							_hl_stage = 1
							_hl_stage_timer = 0.58
							var c_nm: String = String(((_agents[creator_idx] as Dictionary)["player"] as Dictionary).get("name", "隊員"))
							commentary_posted.emit(String(pat["tag"]), String(pat["setup_txt"]) % c_nm)
			return
		else:
			_hl_stage = 4 if is_def_hl else 1
			_hl_stage_timer = 0.55
			return

	# 階段 4：專屬防守球員精彩鏡頭高潮（關鍵飛鏟 / 中場預判截斷 / 門線救險！）
	if _hl_stage == 4:
		var def_phase: int = int(_hl_cur.get("def_phase", 0))
		var def_p: Dictionary = (_agents[defender_idx] as Dictionary)["player"] as Dictionary
		var def_name: String = String(def_p.get("name", "中堅"))
		var manual_d: Array[int] = [creator_idx, shooter_idx, defender_idx]
		if pat_id == "goal_line_clearance":
			manual_d.append(gk_idx)
		_update_all_highlight_agents(dt, manual_d)

		if pat_id == "sliding_tackle_block":
			# 進攻球員加速殺向禁區，防守中堅斜刺飛剷斷波解圍！
			_move_agent_toward(creator_idx, s_target, 7.2, dt)
			var c_now: Vector3 = (_agents[creator_idx] as Dictionary)["pos"] as Vector3
			_move_agent_toward(defender_idx, c_now + Vector3(dir * 0.4, 0.0, 0.0), 9.4, dt)
			if def_phase == 0:
				_ball_owner_idx = creator_idx
				_attach_ball_to_owner()
				_hl_stage_timer -= dt
				var d_now: Vector3 = (_agents[defender_idx] as Dictionary)["pos"] as Vector3
				if _hl_stage_timer <= 0.0 or Vector2(d_now.x - c_now.x, d_now.z - c_now.z).length() < 1.25:
					_hl_cur["def_phase"] = 1
					_hl_def_highlights_count += 1
					_ball_owner_idx = -1
					_ball_last_team = 1 - team
					_ball_last_toucher_idx = defender_idx
					_ball_vel = Vector3(-dir * 12.5, 3.8, float(_hl_cur["flank"]) * 4.5)
					_kick_spark_timer = 0.42
					((_agents[defender_idx] as Dictionary)["actor"] as Player3DActor).trigger_slide_tackle()
					_spawn_turf_burst((_agents[defender_idx] as Dictionary)["pos"] as Vector3)
					sfx_requested.emit("kick")
					sfx_requested.emit("crowd_roar")
					var def_sk: Dictionary = _find_matching_awakened_skill(def_p, pat_id, true)
					if not def_sk.is_empty():
						_trigger_hikari(defender_idx, "★ 絕招發動・%s！" % String(def_sk["name"]), String(pat["shot_txt"]) % def_name)
					else:
						commentary_posted.emit(String(pat["tag"]), String(pat["shot_txt"]) % def_name)
					_enter_highlight_aftermath(1.45)
			return

		elif pat_id == "header_clearance":
			# 高空傳中飛入禁區，中堅騰空躍起頭槌解圍！
			var clear_pt: Vector3 = Vector3(dir * 11.4, 0.0, float(_hl_cur["flank"]) * 1.2)
			if def_phase == 0:
				_move_agent_toward(defender_idx, clear_pt, 8.6, dt)
				_move_agent_toward(shooter_idx, clear_pt + Vector3(-dir * 0.85, 0.0, 0.4), 7.0, dt)
				_ball_owner_idx = creator_idx
				_attach_ball_to_owner()
				_hl_stage_timer -= dt
				if _hl_stage_timer <= 0.0:
					var sp_c: Vector3 = (_agents[creator_idx] as Dictionary)["pos"] as Vector3
					_ball_owner_idx = -1
					_ball_vel = Vector3((clear_pt.x - sp_c.x) / 0.72, 6.2, (clear_pt.z - sp_c.z) / 0.72)
					((_agents[creator_idx] as Dictionary)["actor"] as Player3DActor).trigger_kick()
					sfx_requested.emit("kick")
					_hl_cur["def_phase"] = 1
					_hl_stage_timer = 0.72
			else:
				_move_agent_toward(defender_idx, clear_pt, 9.2, dt)
				_move_agent_toward(shooter_idx, clear_pt + Vector3(-dir * 0.7, 0.0, 0.3), 7.2, dt)
				_ball_pos += _ball_vel * dt
				_ball_vel.y -= 11.5 * dt
				_ball_pos.y = maxf(BALL_R, _ball_pos.y)
				_hl_stage_timer -= dt
				if _hl_stage_timer <= 0.0:
					_hl_def_highlights_count += 1
					_ball_owner_idx = -1
					_ball_last_team = 1 - team
					_ball_last_toucher_idx = defender_idx
					_ball_pos.y = 1.18
					_ball_vel = Vector3(-dir * 16.5, 5.2, float(_hl_cur["flank"]) * 4.2)
					_kick_spark_timer = 0.36
					((_agents[defender_idx] as Dictionary)["actor"] as Player3DActor).trigger_header_clearance()
					sfx_requested.emit("kick")
					sfx_requested.emit("crowd_roar")
					var def_sk: Dictionary = _find_matching_awakened_skill(def_p, pat_id, true)
					if not def_sk.is_empty():
						_trigger_hikari(defender_idx, "★ 絕招發動・%s！" % String(def_sk["name"]), String(pat["shot_txt"]) % def_name)
					else:
						commentary_posted.emit(String(pat["tag"]), String(pat["shot_txt"]) % def_name)
					_enter_highlight_aftermath(1.45)
			return

		elif pat_id == "midfield_intercept_stop":
			# 進攻方傳出直塞，防守中場／中堅高速殺出半途截走皮球！
			if def_phase == 0:
				_move_agent_toward(shooter_idx, s_target, 6.8, dt)
				_ball_owner_idx = creator_idx
				_attach_ball_to_owner()
				_hl_stage_timer -= dt
				if _hl_stage_timer <= 0.0:
					var f_p: Vector3 = (_agents[creator_idx] as Dictionary)["pos"] as Vector3
					var mid_pt: Vector3 = f_p.lerp(s_target, 0.55)
					_hl_cur["intercept_pt"] = mid_pt
					_ball_owner_idx = -1
					_ball_vel = Vector3((s_target.x - f_p.x) / 0.85, 0.4, (s_target.z - f_p.z) / 0.85)
					((_agents[creator_idx] as Dictionary)["actor"] as Player3DActor).trigger_kick()
					sfx_requested.emit("kick")
					_hl_cur["def_phase"] = 1
					_hl_stage_timer = 0.62
			else:
				var ipt: Vector3 = _hl_cur.get("intercept_pt", _ball_pos) as Vector3
				_move_agent_toward(defender_idx, ipt, 9.6, dt)
				_move_agent_toward(shooter_idx, s_target, 6.4, dt)
				_ball_pos += _ball_vel * dt
				_hl_stage_timer -= dt
				var d_p: Vector3 = (_agents[defender_idx] as Dictionary)["pos"] as Vector3
				if _hl_stage_timer <= 0.0 or Vector2(d_p.x - _ball_pos.x, d_p.z - _ball_pos.z).length() < 1.1:
					_hl_def_highlights_count += 1
					_ball_owner_idx = defender_idx
					_ball_last_team = 1 - team
					_ball_last_toucher_idx = defender_idx
					_ball_vel = Vector3.ZERO
					_emit_carrier_if_changed(true)
					((_agents[defender_idx] as Dictionary)["actor"] as Player3DActor).trigger_slide_tackle()
					_spawn_turf_burst((_agents[defender_idx] as Dictionary)["pos"] as Vector3)
					sfx_requested.emit("kick")
					sfx_requested.emit("crowd_roar")
					var def_sk: Dictionary = _find_matching_awakened_skill(def_p, pat_id, true)
					if not def_sk.is_empty():
						_trigger_hikari(defender_idx, "★ 絕招發動・%s！" % String(def_sk["name"]), String(pat["shot_txt"]) % def_name)
					else:
						commentary_posted.emit(String(pat["tag"]), String(pat["shot_txt"]) % def_name)
					_enter_highlight_aftermath(1.45)
			return

		else:
			# goal_line_clearance：對手挑過失位門將，後衛狂奔回白界線前飛身飛剷解圍！
			var goal_pt: Vector3 = Vector3(dir * 14.95, 0.0, 0.0)
			if def_phase == 0:
				_move_agent_toward(creator_idx, s_target, 6.8, dt)
				_move_agent_toward(gk_idx, Vector3(dir * 13.0, 0.0, float(_hl_cur["flank"]) * 1.9), 5.0, dt)
				_move_agent_toward(defender_idx, goal_pt, 8.2, dt)
				_ball_owner_idx = creator_idx
				_attach_ball_to_owner()
				_hl_stage_timer -= dt
				if _hl_stage_timer <= 0.0:
					var sp: Vector3 = (_agents[creator_idx] as Dictionary)["pos"] as Vector3
					_ball_owner_idx = -1
					_ball_vel = Vector3((goal_pt.x - sp.x) / 0.78, 3.2, (goal_pt.z - sp.z) / 0.78)
					((_agents[creator_idx] as Dictionary)["actor"] as Player3DActor).trigger_kick()
					((_agents[gk_idx] as Dictionary)["actor"] as Player3DActor).trigger_dive(float(_hl_cur["flank"]))
					sfx_requested.emit("kick")
					_hl_cur["def_phase"] = 1
					_hl_stage_timer = 0.78
			else:
				_move_agent_toward(defender_idx, goal_pt, 10.2, dt)
				_ball_pos += _ball_vel * dt
				if _ball_pos.y > BALL_R or _ball_vel.y > 0.0:
					_ball_vel.y -= 10.5 * dt
					_ball_pos.y = maxf(BALL_R, _ball_pos.y)
				_hl_stage_timer -= dt
				if _hl_stage_timer <= 0.0 or absf(_ball_pos.x) >= 14.6:
					_hl_def_highlights_count += 1
					_ball_owner_idx = -1
					_ball_last_team = 1 - team
					_ball_last_toucher_idx = defender_idx
					_ball_vel = Vector3(-dir * 16.5, 6.2, float(_hl_cur["flank"]) * 5.0)
					_kick_spark_timer = 0.45
					((_agents[defender_idx] as Dictionary)["actor"] as Player3DActor).trigger_slide_tackle()
					_spawn_turf_burst((_agents[defender_idx] as Dictionary)["pos"] as Vector3)
					sfx_requested.emit("kick")
					sfx_requested.emit("crowd_roar")
					var def_sk: Dictionary = _find_matching_awakened_skill(def_p, pat_id, true)
					if not def_sk.is_empty():
						_trigger_hikari(defender_idx, "★ 絕招發動・%s！" % String(def_sk["name"]), String(pat["shot_txt"]) % def_name)
					else:
						commentary_posted.emit(String(pat["tag"]), String(pat["shot_txt"]) % def_name)
					_enter_highlight_aftermath(1.50)
			return

	# 階段 1：致命一傳 / 邊路傳中 / 連過兩人 / 死球助跑 -> 準備起腳射門！
	if _hl_stage == 1:
		var manual1: Array[int] = [creator_idx, shooter_idx, defender_idx]
		_update_all_highlight_agents(dt, manual1)

		if not _hl_pass_flying:
			_hl_stage_timer -= dt
			if pat_id == "dribble_chip":
				_move_agent_toward(shooter_idx, s_target, 7.6, dt)
				_ball_owner_idx = shooter_idx
				_attach_ball_to_owner()
			elif pat_id != "free_kick_curve" and pat_id != "penalty_kick":
				_move_agent_toward(shooter_idx, s_target, 6.6, dt)
				_attach_ball_to_owner()
			_move_agent_toward(defender_idx, ((_agents[shooter_idx] as Dictionary)["pos"] as Vector3) + Vector3(dir * 0.7, 0.0, 0.45), 5.8, dt)

			if _hl_stage_timer <= 0.0:
				# 活球關鍵防守攔截機會：防守球員憑實力／覺醒絕招可中途瓦解進攻！
				if pat_id != "free_kick_curve" and pat_id != "penalty_kick":
					var def_p: Dictionary = (_agents[defender_idx] as Dictionary)["player"] as Dictionary
					var def_skill: Dictionary = _find_matching_awakened_skill(def_p, pat_id, true)
					var def_stat: float = _player_stat(def_p, 1, 55.0)
					var stop_prob: float = clampf(0.08 + (def_stat - 55.0) * 0.0025 + (0.06 if (team == 1 and _mentality == "defend") else 0.0), 0.05, 0.22)
					if not def_skill.is_empty():
						stop_prob += 0.14
					if _rng.randf() < stop_prob:
						_hl_def_highlights_count += 1
						_ball_owner_idx = defender_idx
						_ball_last_team = 1 - team
						_ball_last_toucher_idx = defender_idx
						_emit_carrier_if_changed(true)
						((_agents[defender_idx] as Dictionary)["actor"] as Player3DActor).trigger_kick()
						sfx_requested.emit("kick")
						if not def_skill.is_empty():
							_trigger_hikari(defender_idx, "★ 絕招發動・%s！" % String(def_skill["name"]), "%s 鐵壁封堵搶斷皮球，瓦解對手絕殺！" % String(def_p.get("name", "中堅")))
						else:
							commentary_posted.emit("精彩防守", "關鍵攔截！%s 及時伸腳搶斷化解危機！" % String(def_p.get("name", "後衛")))
						_enter_highlight_aftermath(1.30)
						return

				if pat_id == "free_kick_curve" or pat_id == "penalty_kick":
					_fire_highlight_shot(shooter_idx, pat, false)
				elif pat_id == "rebound_tap_in":
					_hl_rebound_pending = true
					_fire_highlight_shot(creator_idx, pat, true)
				elif pat_id == "dribble_chip":
					var sp: Dictionary = (_agents[shooter_idx] as Dictionary)["player"] as Dictionary
					var drb_sk: Dictionary = _find_matching_awakened_skill(sp, pat_id, false)
					if not drb_sk.is_empty() and String(drb_sk["id"]) == "sonic_dribble" and _rng.randf() < 0.65:
						_hl_cur["hikari_used"] = true
						_hl_cur["skill_name"] = String(drb_sk["name"])
						_trigger_hikari(shooter_idx, "★ 絕招發動・%s！" % String(drb_sk["name"]), "%s 閃電變向連續扭過兩名守衛！" % String(sp.get("name", "王牌")))
					_fire_highlight_shot(shooter_idx, pat, false)
				else:
					_launch_highlight_pass(creator_idx, shooter_idx, s_target, pat_id)
					_hl_pass_flying = true
					_hl_pass_timer = 0.85
		else:
			_hl_pass_timer -= dt
			_move_agent_toward(shooter_idx, s_target, 7.6, dt)
			_move_agent_toward(defender_idx, s_target + Vector3(dir * 0.8, 0.0, 0.65), 6.0, dt)
			_ball_pos += _ball_vel * dt
			if _ball_pos.y > BALL_R or _ball_vel.y > 0.0:
				_ball_vel.y -= 12.5 * dt
				if _ball_pos.y < BALL_R:
					_ball_pos.y = BALL_R
					_ball_vel.y = 0.0
			_ball_vel.z += _hl_ball_curve_z * dt

			var sp_pos: Vector3 = (_agents[shooter_idx] as Dictionary)["pos"] as Vector3
			var d_ball: float = Vector2(sp_pos.x - _ball_pos.x, sp_pos.z - _ball_pos.z).length()
			if _hl_pass_timer <= 0.0 or (d_ball < 1.15 and _hl_pass_timer < 0.68):
				_hl_pass_flying = false
				_ball_assist_idx = creator_idx if creator_idx != shooter_idx else -1
				_ball_owner_idx = shooter_idx
				_emit_carrier_if_changed(true)
				_fire_highlight_shot(shooter_idx, pat, false)
		return

	# 階段 3：門前補射第二腳 (Rebound Tap-in Follow-up!)
	if _hl_stage == 3:
		var poach_idx: int = int(_hl_cur["shooter_idx"])
		_update_all_highlight_agents(dt, [poach_idx, defender_idx])
		_hl_stage_timer -= dt
		_move_agent_toward(poach_idx, _ball_pos, 9.2, dt)
		_move_agent_toward(defender_idx, _ball_pos + Vector3(dir * 0.5, 0.0, 0.3), 7.4, dt)
		_ball_pos += _ball_vel * dt
		_ball_pos.y = maxf(BALL_R, _ball_pos.y)
		_ball_vel *= maxf(0.0, 1.0 - dt * 2.5)
		if _hl_stage_timer <= 0.0:
			_ball_assist_idx = creator_idx
			_ball_owner_idx = poach_idx
			_emit_carrier_if_changed(true)
			_fire_highlight_shot(poach_idx, pat, false)
		return

	# 階段 2：射門皮球飛行（支援香蕉弧線、後衛封堵、中柱中楣、門將神撲、反彈補射、入網）
	if _hl_stage == 2:
		_hl_stage_timer -= dt
		_update_all_highlight_agents(dt, [])
		_update_highlight_ball_flight(dt)
		if _hl_stage_timer <= 0.0 and _hl_mode == "highlight":
			commentary_posted.emit("實況", "險象環生！皮球擦網邊而出！")
			_enter_highlight_aftermath(0.95)


func _launch_highlight_pass(from_idx: int, to_idx: int, target_pos: Vector3, pat_id: String) -> void:
	var from_a: Dictionary = _agents[from_idx] as Dictionary
	var from_p: Dictionary = from_a["player"] as Dictionary
	var fpos: Vector3 = from_a["pos"] as Vector3

	var pass_sk: Dictionary = _find_matching_awakened_skill(from_p, pat_id, false)
	if not pass_sk.is_empty() and (String(pass_sk["id"]) == "phantom_pass" or String(pass_sk["id"]) == "sonic_dribble"):
		if _rng.randf() < 0.62:
			_hl_cur["hikari_used"] = true
			_hl_cur["skill_name"] = String(pass_sk["name"])
			var to_name: String = String(((_agents[to_idx] as Dictionary)["player"] as Dictionary).get("name", "隊友"))
			_trigger_hikari(from_idx, "★ 絕招發動・%s！" % String(pass_sk["name"]), "%s 妙傳撕裂防線直搵 %s！" % [String(from_p.get("name", "中場")), to_name])

	var diff: Vector3 = target_pos - fpos
	diff.y = 0.0
	var flight_t: float = 0.78
	var loft_y: float = 0.55
	_hl_ball_curve_z = 0.0
	if pat_id == "wing_cross_header" or pat_id == "corner_header" or pat_id == "bicycle_volley":
		loft_y = 5.4
		_hl_ball_curve_z = -float(_hl_cur["flank"]) * 2.4
	elif pat_id == "counter_attack":
		loft_y = 5.8
		flight_t = 0.84
	elif pat_id == "one_two_tiki_taka":
		loft_y = 0.35
		flight_t = 0.62
		if _match_weather == "rain":
			# 雨戰短傳草皮濕滑，準繩度略降
			diff.z += _rng.randf_range(-0.95, 0.95)
			flight_t = 0.70

	_ball_owner_idx = -1
	_ball_is_shot = false
	_ball_assist_idx = from_idx
	_ball_last_toucher_idx = from_idx
	_ball_vel = Vector3(diff.x / flight_t, loft_y, diff.z / flight_t)
	_kick_spark_timer = 0.45 if bool(_hl_cur["hikari_used"]) else 0.18
	(from_a["actor"] as Player3DActor).trigger_kick()
	sfx_requested.emit("kick")


func _fire_highlight_shot(shooter_idx: int, pat: Dictionary, is_rebound_setup: bool) -> void:
	var a: Dictionary = _agents[shooter_idx] as Dictionary
	var team: int = int(a["team"])
	var pos: Vector3 = a["pos"] as Vector3
	var p_dict: Dictionary = a["player"] as Dictionary
	var pat_id: String = String(pat["id"])

	var atk: float = _player_stat(p_dict, 0, 56.0)
	var tec: float = _player_stat(p_dict, 3, 56.0)
	var is_hikari: bool = bool(_hl_cur.get("hikari_used", false))

	# 射門絕招判定：必須球員本身已覺醒對應絕招！
	if not is_rebound_setup and not is_hikari:
		var shot_sk: Dictionary = _find_matching_awakened_skill(p_dict, pat_id, false)
		if not shot_sk.is_empty() and _rng.randf() < 0.70:
			is_hikari = true
			_hl_cur["hikari_used"] = true
			_hl_cur["skill_name"] = String(shot_sk["name"])
			_crowd_roar_timer = maxf(_crowd_roar_timer, 1.8)
			_trigger_hikari(
				shooter_idx,
				"★ 絕招發動・%s！" % String(shot_sk["name"]),
				"%s 爆發覺醒必殺技【%s】轟向龍門！！" % [String(p_dict.get("name", "王牌")), String(shot_sk["name"])]
			)

	var target_x: float = GOAL_X + 0.55 if team == 0 else -GOAL_X - 0.55
	var flank: float = float(_hl_cur.get("flank", 1.0))
	var target_z: float = 0.0
	if is_rebound_setup:
		target_z = flank * 0.45
	else:
		var spread: float = 1.50 if is_hikari else (2.05 - (tec / 100.0) * 0.45)
		target_z = _rng.randf_range(-spread, spread)

	var shot_dist: float = absf(target_x - pos.x)
	_ball_shot_is_long = (shot_dist >= 8.2) or (pat_id == "long_range_screamer") or (pat_id == "free_kick_curve")
	var shot_spd: float = float(pat.get("shot_spd", 19.5)) + (atk / 100.0) * 3.6 + (3.0 if is_hikari else 0.0)
	if _match_weather == "rain" and _ball_shot_is_long:
		shot_spd += 2.2
	var loft: float = float(pat.get("loft", 2.4))
	var curve_z: float = float(pat.get("curve_z", 0.0)) * (-flank)
	if is_rebound_setup:
		curve_z = 0.0

	var travel_t: float = maxf(0.28, absf(target_x - pos.x) / maxf(10.0, shot_spd))
	var aim_z: float = target_z - 0.5 * curve_z * travel_t * travel_t
	var to_goal: Vector3 = Vector3(target_x - pos.x, 0.0, aim_z - pos.z).normalized()

	_ball_owner_idx = -1
	_ball_is_shot = true
	_ball_shot_team = team
	_ball_shot_hikari = is_hikari
	var shooter_sta: float = float(a.get("stamina", 85.0))
	var sta_pen: float = -7.5 if shooter_sta < 35.0 else (2.0 if shooter_sta > 80.0 else 0.0)
	var late_drama: float = _rng.randf_range(-5.5, 6.5) + (3.5 if _minute >= 80.0 else 0.0)
	var rain_shot_mod: float = 0.0
	if _match_weather == "rain":
		if _ball_shot_is_long:
			# 雨戰遠射落地加速彈跳，極難接穩！
			rain_shot_mod = 7.5
		elif pat_id == "one_two_tiki_taka":
			# 雨戰短傳配合略受積水影響
			rain_shot_mod = -4.2
	_ball_shot_power = atk * 0.62 + tec * 0.38 + float(pat.get("bonus", 2.0)) + sta_pen + late_drama + rain_shot_mod + (16.0 if is_hikari else 0.0)
	if team == 0:
		_ball_shot_power += (_my_avg_chem - 45.0) * 0.12 + _match_home_boost + _coach_match_atk_bonus + _halftime_atk_bonus
	else:
		_ball_shot_power -= _halftime_def_bonus
	_ball_last_team = team
	_ball_last_toucher_idx = shooter_idx
	_ball_vel = Vector3(to_goal.x * shot_spd, loft, to_goal.z * shot_spd)
	_hl_ball_curve_z = curve_z
	_hl_shot_block_checked = false
	_kick_spark_timer = 0.90 if is_hikari else 0.45

	_hl_stage = 2
	_hl_stage_timer = 1.95

	var pat_id_s: String = String(_hl_cur.get("pat_id", ""))
	var shooter_act: Player3DActor = a["actor"] as Player3DActor
	if pat_id_s == "wing_cross_header" or pat_id_s == "corner_header":
		_ball_pos.y = maxf(_ball_pos.y, 1.12)
		shooter_act.trigger_header()
	elif pat_id_s == "volley_strike" or pat_id_s == "bicycle_volley":
		_ball_pos.y = maxf(_ball_pos.y, 0.78)
		shooter_act.trigger_volley()
	elif pat_id_s == "long_range_screamer" or pat_id_s == "free_kick_curve" or pat_id_s == "penalty_kick":
		shooter_act.trigger_power_shot()
	else:
		shooter_act.trigger_kick()
	sfx_requested.emit("kick")
	var gk_idx: int = int(_hl_cur["gk_idx"])
	var gk_a: Dictionary = _agents[gk_idx] as Dictionary
	var dive_d: float = clampf(target_z - (gk_a["pos"] as Vector3).z, -1.0, 1.0)
	if absf(dive_d) < 0.25:
		dive_d = 1.0 if target_z >= 0.0 else -1.0
	(gk_a["actor"] as Player3DActor).trigger_dive(dive_d)

	if not is_rebound_setup and not is_hikari:
		commentary_posted.emit(String(pat["tag"]), String(pat["shot_txt"]) % String(p_dict.get("name", "前鋒")))
	elif is_rebound_setup:
		commentary_posted.emit("射門", "%s 禁區前沿大力施射！！" % String(p_dict.get("name", "前鋒")))


func _update_highlight_ball_flight(dt: float) -> void:
	_ball_pos += _ball_vel * dt
	_ball_vel.z += _hl_ball_curve_z * dt
	if _ball_pos.y > BALL_R or _ball_vel.y > 0.0:
		_ball_vel.y -= 13.5 * dt
		if _ball_pos.y <= BALL_R:
			_ball_pos.y = BALL_R
			_ball_vel.y = absf(_ball_vel.y) * 0.35
			if _ball_vel.y < 0.6:
				_ball_vel.y = 0.0

	var pat_id: String = String(_hl_cur.get("pat_id", ""))
	# 門前補射第一腳：門將撲出不遠，皮球反彈到門前殺手腳下！
	if _hl_rebound_pending and absf(_ball_pos.x) >= GOAL_X - 1.55:
		_hl_rebound_pending = false
		var team: int = int(_hl_cur["team"])
		var dir: float = 1.0 if team == 0 else -1.0
		var poach_idx: int = int(_hl_cur["shooter_idx"])
		var p_pos: Vector3 = (_agents[poach_idx] as Dictionary)["pos"] as Vector3
		var reb_dir: Vector3 = (p_pos - _ball_pos)
		reb_dir.y = 0.0
		if reb_dir.length() < 0.2:
			reb_dir = Vector3(-dir, 0.0, 0.4)
		reb_dir = reb_dir.normalized()
		_ball_is_shot = false
		_ball_vel = Vector3(reb_dir.x * 6.5, 1.4, reb_dir.z * 6.5)
		_hl_ball_curve_z = 0.0
		_hl_stage = 3
		_hl_stage_timer = 0.45
		sfx_requested.emit("kick")
		commentary_posted.emit("門前補射", "門將單手撲出不遠！%s 門前極速殺到準備補射！！" % String(((_agents[poach_idx] as Dictionary)["player"] as Dictionary).get("name", "前鋒")))
		return

	# 禁區邊後衛封堵射門 / 人牆擋出罰球（令防守球員真係有存在感！）
	if not _hl_shot_block_checked and not _hl_rebound_pending and pat_id != "penalty_kick" and absf(_ball_pos.x) >= 10.2 and absf(_ball_pos.x) <= 12.8:
		_hl_shot_block_checked = true
		var def_idx: int = int(_hl_cur.get("defender_idx", 1))
		var def_a: Dictionary = _agents[def_idx] as Dictionary
		var def_p: Dictionary = def_a["player"] as Dictionary
		var block_prob: float = 0.24 if pat_id == "free_kick_curve" else 0.10
		if int(def_a["team"]) == 0 and _mentality == "defend":
			block_prob += 0.06
		if _ball_shot_hikari:
			block_prob *= 0.35
		if _rng.randf() < block_prob:
			_hl_def_highlights_count += 1
			_ball_is_shot = false
			var dir_b: float = 1.0 if int(_hl_cur["team"]) == 0 else -1.0
			_ball_vel = Vector3(-dir_b * 7.5, 3.6, _rng.randf_range(-5.0, 5.0))
			_hl_ball_curve_z = 0.0
			(def_a["actor"] as Player3DActor).trigger_kick()
			sfx_requested.emit("kick")
			if pat_id == "free_kick_curve":
				commentary_posted.emit("人牆封堵", "嘭！罰球射中人牆 %s 彈出底線！化險為夷！" % String(def_p.get("name", "後衛")))
			else:
				commentary_posted.emit("封堵射門", "漂亮飛身封堵！%s 用身體將必入射門硬生生擋出！" % String(def_p.get("name", "中堅")))
			_enter_highlight_aftermath(1.25)
			return

	if absf(_ball_pos.x) >= GOAL_X:
		var conceding_team: int = 1 if _ball_pos.x > 0.0 else 0
		var in_mouth: bool = absf(_ball_pos.z) <= GOAL_HALF_W + 0.18 and _ball_pos.y <= GOAL_H + 0.55
		if in_mouth and _ball_is_shot:
			# 9% 戲劇性中柱／中楣彈出！
			if pat_id != "penalty_kick" and not _ball_shot_hikari and _rng.randf() < 0.09:
				_hl_woodwork_count += 1
				_ball_is_shot = false
				var dir_w: float = 1.0 if int(_hl_cur["team"]) == 0 else -1.0
				_ball_vel = Vector3(-dir_w * 7.2, 2.8, _rng.randf_range(-4.5, 4.5))
				_hl_ball_curve_z = 0.0
				sfx_requested.emit("kick")
				var sh_n: String = String(((_agents[_ball_last_toucher_idx] as Dictionary)["player"] as Dictionary).get("name", "前鋒"))
				commentary_posted.emit("中柱彈出", "噹！！中柱彈出！！%s 呢腳射門欠少少運氣，全場球迷一片驚呼！" % sh_n)
				_enter_highlight_aftermath(1.30)
				return
			_resolve_goal_mouth(conceding_team, false)
		else:
			_ball_is_shot = false
			_ball_vel = Vector3.ZERO
			commentary_posted.emit("實況", "射門稍稍擦柱斜出！門將鬆一口氣準備開出龍門球。")
			_enter_highlight_aftermath(1.05)


func _step_highlight_ambient_motion(dt: float) -> void:
	if _ball_owner_idx < 0 and (_ball_pos.y > BALL_R + 0.005 or _ball_vel.length() > 0.05):
		_ball_pos += _ball_vel * dt
		# Always apply gravity whenever ball is above grass — NEVER freezes floating OR sinks underground!
		if _ball_pos.y > BALL_R or _ball_vel.y > 0.0:
			_ball_vel.y -= 15.2 * dt
		if _ball_pos.y <= BALL_R:
			_ball_pos.y = BALL_R
			if _ball_vel.y < -1.2:
				_ball_vel.y = absf(_ball_vel.y) * 0.34
			elif _ball_vel.y < 0.0:
				_ball_vel.y = 0.0

		# Real Goal-Cage Interior Physics: slams into white diamond net, ripples outward, falls to turf & rolls!
		if _ball_in_goal_side != 0:
			var g_sign: float = float(_ball_in_goal_side)
			var back_limit: float = GOAL_X + GOAL_DEPTH - BALL_R - 0.04
			var front_limit: float = GOAL_X + 0.12
			var roof_limit: float = GOAL_H - BALL_R - 0.04
			var side_limit: float = GOAL_HALF_W - BALL_R - 0.04

			# Back net impact!
			if g_sign > 0.0 and _ball_pos.x >= back_limit:
				_ball_pos.x = back_limit
				if _ball_vel.x > 0.4:
					_net_hit_right = Vector2(clampf(_ball_pos.y, BALL_R, GOAL_H - 0.16), clampf(_ball_pos.z, -GOAL_HALF_W + 0.16, GOAL_HALF_W - 0.16))
					_net_ripple_right = maxf(_net_ripple_right, 1.0)
					_ball_vel.x = -_ball_vel.x * 0.20
					_ball_vel.z *= 0.45
					_ball_vel.y = minf(_ball_vel.y * 0.25, -0.8)
				else:
					_ball_vel.x = 0.0
			elif g_sign < 0.0 and _ball_pos.x <= -back_limit:
				_ball_pos.x = -back_limit
				if _ball_vel.x < -0.4:
					_net_hit_left = Vector2(clampf(_ball_pos.y, BALL_R, GOAL_H - 0.16), clampf(_ball_pos.z, -GOAL_HALF_W + 0.16, GOAL_HALF_W - 0.16))
					_net_ripple_left = maxf(_net_ripple_left, 1.0)
					_ball_vel.x = -_ball_vel.x * 0.20
					_ball_vel.z *= 0.45
					_ball_vel.y = minf(_ball_vel.y * 0.25, -0.8)
				else:
					_ball_vel.x = 0.0

			# Keep scored ball resting inside the goal cage (never rolls back onto pitch)
			if g_sign > 0.0 and _ball_pos.x < front_limit:
				_ball_pos.x = front_limit
				if _ball_vel.x < 0.0:
					_ball_vel.x = 0.0
			elif g_sign < 0.0 and _ball_pos.x > -front_limit:
				_ball_pos.x = -front_limit
				if _ball_vel.x > 0.0:
					_ball_vel.x = 0.0

			# Side-netting cushion & roof-net cushion
			if absf(_ball_pos.z) > side_limit:
				_ball_pos.z = signf(_ball_pos.z) * side_limit
				_ball_vel.z = -_ball_vel.z * 0.28
				if g_sign > 0.0:
					_net_ripple_right = maxf(_net_ripple_right, 0.72)
				else:
					_net_ripple_left = maxf(_net_ripple_left, 0.72)
			if _ball_pos.y > roof_limit:
				_ball_pos.y = roof_limit
				_ball_vel.y = -absf(_ball_vel.y) * 0.25 - 0.6

			# Stronger grass friction once ball drops onto turf inside goal
			var drag: float = 2.8 if _ball_pos.y <= BALL_R + 0.03 else 0.75
			_ball_vel.x *= maxf(0.0, 1.0 - dt * drag)
			_ball_vel.z *= maxf(0.0, 1.0 - dt * drag)
		else:
			var g_drag: float = 2.2 if _ball_pos.y <= BALL_R + 0.03 else 0.9
			_ball_vel.x *= maxf(0.0, 1.0 - dt * g_drag)
			_ball_vel.z *= maxf(0.0, 1.0 - dt * g_drag)
	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		var vel: Vector3 = a["vel"] as Vector3
		a["vel"] = vel.lerp(Vector3.ZERO, clampf(dt * 3.8, 0.0, 1.0))
		a["pos"] = (a["pos"] as Vector3) + (a["vel"] as Vector3) * dt


func _move_agent_toward(agent_idx: int, target: Vector3, spd: float, dt: float) -> void:
	if agent_idx < 0 or agent_idx >= _agents.size():
		return
	var a: Dictionary = _agents[agent_idx] as Dictionary
	var pos: Vector3 = a["pos"] as Vector3
	var prev_vel: Vector3 = a["vel"] as Vector3
	var diff: Vector3 = target - pos
	diff.y = 0.0
	var dist: float = diff.length()
	var desired_vel: Vector3 = Vector3.ZERO
	if dist > 0.10:
		# Smooth ease-down approaching target + athletic acceleration inertia (zero robotic instant snaps!)
		var ease_spd: float = minf(spd, dist * 5.2)
		desired_vel = (diff / dist) * minf(ease_spd, dist / maxf(dt, 0.016))
	var accel_rate: float = 11.5 if desired_vel.length_squared() > prev_vel.length_squared() else 9.0
	var vel: Vector3 = prev_vel.lerp(desired_vel, clampf(dt * accel_rate, 0.0, 1.0))
	if dist <= 0.10 and vel.length() < 0.22:
		vel = Vector3.ZERO
	pos += vel * dt
	pos.x = clampf(pos.x, -GOAL_X + 0.5, GOAL_X - 0.5)
	pos.z = clampf(pos.z, -PLAY_Z_LIMIT, PLAY_Z_LIMIT)
	a["pos"] = pos
	a["vel"] = vel


func _attach_ball_to_owner() -> void:
	if _ball_owner_idx < 0 or _ball_owner_idx >= _agents.size():
		return
	var oa: Dictionary = _agents[_ball_owner_idx] as Dictionary
	var opos: Vector3 = oa["pos"] as Vector3
	var ovel: Vector3 = oa["vel"] as Vector3
	var ospd: float = Vector2(ovel.x, ovel.z).length()
	var fwd: Vector3 = Vector3(1.0 if int(oa["team"]) == 0 else -1.0, 0.0, 0.0)
	if ospd > 0.4:
		fwd = Vector3(ovel.x, 0.0, ovel.z).normalized()
	var right_v: Vector3 = Vector3(-fwd.z, 0.0, fwd.x)
	var actor: Player3DActor = oa.get("actor") as Player3DActor
	var ph: float = actor.get_dribble_phase() if actor != null else _world_time * 8.0
	# Rhythmic foot-dribble touch scaled cleanly to MATCH_ACTOR_SCALE (0.30m..0.48m ahead of boots!)
	var touch_dist: float = 0.30 + (0.18 * absf(sin(ph * 0.5)) * clampf(ospd / 6.0, 0.0, 1.0))
	var lat_sway: float = sin(ph * 0.5) * 0.07 * clampf(ospd / 5.5, 0.0, 1.0)
	var hop_y: float = BALL_R + (0.028 * maxf(0.0, sin(ph)) * clampf(ospd / 6.5, 0.0, 1.0))
	_ball_pos = Vector3(
		opos.x + fwd.x * touch_dist + right_v.x * lat_sway,
		hop_y,
		opos.z + fwd.z * touch_dist + right_v.z * lat_sway
	)
	if ospd > 0.3:
		_ball_vel = ovel * 1.05


func _enter_highlight_aftermath(duration: float) -> void:
	_hl_mode = "aftermath"
	_hl_aftermath_timer = duration
	_ball_is_shot = false
	_hl_ball_curve_z = 0.0


func _resolve_highlight_instant(hl: Dictionary) -> void:
	# 防守精彩鏡頭唔會入波，直接計入防守化解次數
	if bool(hl.get("is_def_hl", false)):
		_hl_def_highlights_count += 1
		return
	var team: int = int(hl["team"])
	var pat: Dictionary = hl["pat"] as Dictionary
	var pat_id: String = String(hl["pat_id"])
	var creator_idx: int = int(hl["creator_idx"])
	var shooter_idx: int = int(hl["shooter_idx"])
	var gk_idx: int = int(hl["gk_idx"])

	var sp: Dictionary = (_agents[shooter_idx] as Dictionary)["player"] as Dictionary
	var gk_p: Dictionary = (_agents[gk_idx] as Dictionary)["player"] as Dictionary
	var shot_sk: Dictionary = _find_matching_awakened_skill(sp, pat_id, false)
	var is_hikari: bool = (not shot_sk.is_empty() and _rng.randf() < 0.65)
	if is_hikari:
		_hl_hikari_count += 1

	# 模擬真實賽事封堵／中柱／斜出
	if pat_id != "penalty_kick" and not is_hikari and _rng.randf() < 0.20:
		_hl_saves_count += 1
		return

	var atk: float = _player_stat(sp, 0, 56.0)
	var tec: float = _player_stat(sp, 3, 56.0)
	var shot_pwr: float = atk * 0.62 + tec * 0.38 + float(pat.get("bonus", 2.0)) + (16.0 if is_hikari else 0.0)
	if team == 0:
		shot_pwr += (_my_avg_chem - 45.0) * 0.12
	var gk_def: float = _player_stat(gk_p, 1, 56.0) * 0.7 + _player_stat(gk_p, 5, 55.0) * 0.3
	if int((_agents[gk_idx] as Dictionary)["team"]) == 0 and _mentality == "defend":
		gk_def += 6.0
	var gk_sk: Dictionary = _find_matching_awakened_skill(gk_p, "", true)
	if not gk_sk.is_empty():
		gk_def += 8.0

	var save_roll: float = gk_def + _rng.randf_range(-10.0, 17.0)
	var shot_roll: float = shot_pwr + _rng.randf_range(-10.0, 16.0)
	if shot_roll > save_roll:
		_ball_last_toucher_idx = shooter_idx
		_ball_assist_idx = creator_idx if creator_idx != shooter_idx else -1
		_ball_shot_hikari = is_hikari
		_hl_cur = hl
		_record_goal_for_team(team, true)
	else:
		_hl_saves_count += 1


func _try_gk_save(gk_idx: int, fast_skip: bool) -> bool:
	var gk_a: Dictionary = _agents[gk_idx] as Dictionary
	var gk_p: Dictionary = gk_a["player"] as Dictionary
	var gk_def: float = _player_stat(gk_p, 1, 56.0) * 0.7 + _player_stat(gk_p, 5, 55.0) * 0.3
	# 平衡真實足球入球率：約 48% 中龍射門會被門將精彩撲出或單手托出底線，令場均總入球貼近真實聯賽 (~2.4 球)！
	var save_roll: float = gk_def + _rng.randf_range(-10.0, 17.0)
	var shot_roll: float = _ball_shot_power + _rng.randf_range(-10.0, 16.0)
	if int(gk_a["team"]) == 0 and _mentality == "defend":
		save_roll += 6.0
	if _ball_shot_hikari:
		shot_roll += 10.0
	if _match_weather == "rain" and _ball_shot_is_long:
		# 暴雨濕地遠射滑手：門將撲救難度大增！
		save_roll -= 6.5

	var gk_sk: Dictionary = _find_matching_awakened_skill(gk_p, "", true)
	if not gk_sk.is_empty():
		save_roll += 8.0

	if save_roll >= shot_roll:
		_hl_saves_count += 1
		_ball_is_shot = false
		var parry_out: bool = (_rng.randf() < (0.72 if _match_weather == "rain" else 0.55))
		if parry_out:
			var dir_s: float = -1.0 if int(gk_a["team"]) == 1 else 1.0
			_ball_owner_idx = -1
			_ball_vel = Vector3(dir_s * 6.8, 4.2, (1.0 if _ball_pos.z >= 0.0 else -1.0) * 5.6)
		else:
			_ball_owner_idx = gk_idx
			_ball_vel = Vector3.ZERO
		_ball_last_team = int(gk_a["team"])
		_ball_last_toucher_idx = gk_idx
		_ball_assist_idx = -1
		_emit_carrier_if_changed()
		if not fast_skip:
			_crowd_roar_timer = maxf(_crowd_roar_timer, 1.5)
			(gk_a["actor"] as Player3DActor).trigger_dive(1.0 if _ball_pos.z >= 0.0 else -1.0)
			sfx_requested.emit("crowd_roar")
			if not gk_sk.is_empty() and _rng.randf() < 0.72:
				_trigger_hikari(gk_idx, "★ 絕招發動・%s！" % String(gk_sk["name"]), "%s 飛身單手將必入死角球托出底線！" % String(gk_p.get("name", "門將")))
				_enter_highlight_aftermath(1.45)
			elif parry_out:
				commentary_posted.emit("神勇撲救", "神級撲救！！門將 %s 飛身單手將皮球托出橫楣底線！" % String(gk_p.get("name", "門將")))
				_enter_highlight_aftermath(1.25)
			else:
				commentary_posted.emit("穩健沒收", "漂亮撲救！門將 %s 判斷準確將勁射穩穩抱入懷中！" % String(gk_p.get("name", "門將")))
				_enter_highlight_aftermath(1.15)
		return true
	return false


func _resolve_goal_mouth(conceding_team: int, fast_skip: bool) -> void:
	var gk_idx: int = 0 if conceding_team == 0 else 11
	if _try_gk_save(gk_idx, fast_skip):
		return
	if not fast_skip and _match_weather == "rain" and _ball_shot_is_long:
		commentary_posted.emit("暴雨滑手", "暴雨濕地皮球落地加速！門將撲到指尖都照樣脫手入網！！")
	_record_goal_for_team(1 - conceding_team, fast_skip)


func _record_goal_for_team(scoring_team: int, fast_skip: bool) -> void:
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
			var team_start: int = 0 if scoring_team == 0 else 11
			var mates_celeb: int = 0
			for ti: int in range(team_start + 1, mini(team_start + 11, _agents.size())):
				if ti == _ball_last_toucher_idx:
					continue
				var ta: Dictionary = _agents[ti] as Dictionary
				if bool(ta.get("sent_off", false)):
					continue
				if (ta["pos"] as Vector3).distance_to(sc_pos) < 11.5:
					(ta["actor"] as Player3DActor).trigger_celebrate()
					mates_celeb += 1
					if mates_celeb >= 3:
						break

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
	if _stadium_jumbotron_label != null:
		_stadium_jumbotron_label.text = "%s  %d - %d  %s" % [_club_name, _my_goals, _opp_goals, _opp_name]

	if not fast_skip:
		_crowd_roar_timer = 3.2
		sfx_requested.emit("goal")
		sfx_requested.emit("crowd_roar")
		_goal_zoom_timer = 1.65
		_goal_focus_pos = celeb_pos
		# Drive the scored football cleanly into the goal cage so it hits the back net, bulges & drops to the turf!
		_ball_owner_idx = -1
		var g_dir: float = 1.0 if scoring_team == 0 else -1.0
		_ball_in_goal_side = 1 if scoring_team == 0 else -1
		_ball_pos.x = g_dir * (GOAL_X + 0.28)
		_ball_pos.y = clampf(_ball_pos.y, BALL_R + 0.08, GOAL_H - 0.22)
		_ball_pos.z = clampf(_ball_pos.z, -GOAL_HALF_W + 0.22, GOAL_HALF_W - 0.22)
		_ball_vel.x = g_dir * maxf(absf(_ball_vel.x), 12.5)
		_ball_vel.y = clampf(_ball_vel.y, -2.0, 1.8)
		_ball_vel.z = clampf(_ball_vel.z, -3.2, 3.2)
		var hit_v: Vector2 = Vector2(clampf(_ball_pos.y, BALL_R + 0.06, GOAL_H - 0.16), clampf(_ball_pos.z, -GOAL_HALF_W + 0.16, GOAL_HALF_W - 0.16))
		if scoring_team == 0:
			_net_hit_right = hit_v
			_net_ripple_right = 1.0
		else:
			_net_hit_left = hit_v
			_net_ripple_left = 1.0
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
		var pat: Dictionary = _hl_cur.get("pat", {}) as Dictionary
		var goal_flavor: String = (String(pat.get("goal_txt", "%s 破網得分！！")) % scorer_name) if not pat.is_empty() else ("%s 破網得分！！" % scorer_name)
		commentary_posted.emit("進球", "GOAL！！%d' %s — %s（%d - %d）" % [min_int, team_label, goal_flavor, _my_goals, _opp_goals])
		_enter_highlight_aftermath(1.85)


func _trigger_hikari(agent_idx: int, title: String, subtitle: String) -> void:
	_hl_hikari_count += 1
	_hikari_cd = _rng.randf_range(4.5, 7.5)
	_hikari_timer = 1.65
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
	commentary_posted.emit("絕招", "%s — %s" % [title, subtitle])


func _finish_match() -> void:
	if _finished:
		return
	_finished = true
	_running = false
	_hl_mode = "fast_forward"
	_ball_sparks.emitting = false
	if _world_env != null:
		_world_env.tonemap_exposure = 1.04

	clock_changed.emit(90, "完場")
	highlight_state_changed.emit(false, "全場完場", "%s %d - %d %s" % [_club_name, _my_goals, _opp_goals, _opp_name])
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
		"patterns_used": _hl_used_patterns.duplicate(),
		"hikari_count": _hl_hikari_count,
		"my_yellows": _my_yellows,
		"my_reds": _my_reds,
		"opp_yellows": _opp_yellows,
		"opp_reds": _opp_reds,
		"card_events": _card_events.duplicate(),
	}
	match_finished.emit(summary)


func _build_agent_hud_dict(idx: int) -> Dictionary:
	if idx < 0 or idx >= _agents.size():
		return {}
	var a: Dictionary = _agents[idx] as Dictionary
	if bool(a.get("sent_off", false)):
		return {}
	var p: Dictionary = a.get("player", {}) as Dictionary
	var slot: int = int(a.get("slot", 0))
	return {
		"name": String(p.get("name", "隊員")),
		"pos": String(p.get("pos", a.get("role", "MF"))),
		"num": int(p.get("num", slot + 1)),
		"is_mine": int(a.get("team", 0)) == 0,
		"stamina": clampf(float(a.get("stamina", 100.0)), 0.0, 100.0),
		"yellows": int(a.get("yellow_cards", 0)),
		"red": bool(a.get("sent_off", false)),
		"player": p,
	}


func _emit_match_hud_snapshot() -> void:
	var c_idx: int = _ball_owner_idx if (_ball_owner_idx >= 0 and _ball_owner_idx < _agents.size()) else _ball_last_toucher_idx
	var c_info: Dictionary = _build_agent_hud_dict(c_idx)
	var m_info: Dictionary = _build_agent_hud_dict(_active_marker_idx)
	match_hud_updated.emit(c_info, m_info, get_card_summary())


func _sync_match_visuals(dt: float) -> void:
	# 1. 精準鎖定「控球球員 (Carrier)」＋ 唯一最貼身「對位防守球員 (Active Marker)」！
	var carrier_idx: int = _ball_owner_idx if (_ball_owner_idx >= 0 and _ball_owner_idx < _agents.size()) else _ball_last_toucher_idx
	if carrier_idx >= 0 and carrier_idx < _agents.size() and bool((_agents[carrier_idx] as Dictionary).get("sent_off", false)):
		carrier_idx = -1
	var carrier_team: int = int((_agents[carrier_idx] as Dictionary).get("team", _ball_last_team)) if carrier_idx >= 0 else _ball_last_team
	var def_team: int = 1 - carrier_team
	var ref_pos: Vector3 = (_agents[carrier_idx] as Dictionary)["pos"] as Vector3 if carrier_idx >= 0 else _ball_pos

	var best_marker: int = -1
	var best_dist: float = 12.5
	var def_base: int = 0 if def_team == 0 else 11
	for s: int in range(1, 11):
		var oi: int = def_base + s
		if oi >= _agents.size():
			continue
		var oa: Dictionary = _agents[oi] as Dictionary
		if bool(oa.get("sent_off", false)):
			continue
		var op: Vector3 = oa["pos"] as Vector3
		var d: float = Vector2(op.x - ref_pos.x, op.z - ref_pos.z).length()
		if d < best_dist:
			best_dist = d
			best_marker = oi
	_active_marker_idx = best_marker

	# 平滑過濾電視轉播運鏡前置量（令長傳、轉邊、突破跟拍自然有慣性！）
	var tgt_lead_x: float = clampf(_ball_vel.x * 0.28, -3.2, 3.2)
	var tgt_lead_z: float = clampf(_ball_vel.z * 0.22, -1.8, 1.8)
	_cam_lead_x = lerpf(_cam_lead_x, tgt_lead_x, clampf(dt * 3.0, 0.0, 1.0))
	_cam_lead_z = lerpf(_cam_lead_z, tgt_lead_z, clampf(dt * 3.0, 0.0, 1.0))

	for i in range(_agents.size()):
		var a: Dictionary = _agents[i] as Dictionary
		var actor: Player3DActor = a["actor"] as Player3DActor
		var sent_off: bool = bool(a.get("sent_off", false))
		if sent_off:
			actor.set_match_hud("", false, 0.0, int(a.get("yellow_cards", 0)), true)
			continue

		var pos: Vector3 = a["pos"] as Vector3
		var vel: Vector3 = a["vel"] as Vector3
		var target_p: Vector3 = Vector3(pos.x, 0.0, pos.z)
		if actor.position.distance_squared_to(target_p) > 16.0:
			actor.position = target_p
		else:
			actor.position = actor.position.lerp(target_p, clampf(dt * 18.0, 0.0, 1.0))

		var speed: float = vel.length()
		if speed > 0.35:
			var desired_yaw: float = atan2(vel.x, vel.z)
			actor.rotation.y = lerp_angle(actor.rotation.y, desired_yaw, clampf(dt * 10.5, 0.0, 1.0))
		else:
			var to_ball: Vector3 = _ball_pos - pos
			if to_ball.length() > 0.2:
				var ball_yaw: float = atan2(to_ball.x, to_ball.z)
				actor.rotation.y = lerp_angle(actor.rotation.y, ball_yaw, clampf(dt * 6.5, 0.0, 1.0))

		var is_drib: bool = (i == _ball_owner_idx) and (speed > 0.5)
		var is_gk_slot: bool = (int(a.get("slot", 0)) == 0)
		actor.animate_move(dt, clampf(speed / 6.2, 0.0, 1.38), is_drib, is_gk_slot)

		# ★ 只喺「拎波球員」同「對位防守球員」頭頂顯示名牌＋體力條＋紅黃牌，全場乾淨闊落！
		var show_tag: bool = (i == carrier_idx) or (i == _active_marker_idx)
		var p_dict: Dictionary = a["player"] as Dictionary
		var p_name: String = String(p_dict.get("name", ""))
		if p_name.length() > 4:
			p_name = p_name.substr(0, 4)
		var sta_ratio: float = clampf(float(a.get("stamina", 100.0)) / 100.0, 0.0, 1.0)
		var yellows: int = int(a.get("yellow_cards", 0))
		actor.set_match_hud(p_name, show_tag, sta_ratio, yellows, false)

	_hud_emit_cd -= dt
	if _hud_emit_cd <= 0.0:
		_hud_emit_cd = 0.20
		_emit_match_hud_snapshot()

	_ball_node.position = _ball_pos
	var b_speed: float = Vector2(_ball_vel.x, _ball_vel.z).length()
	if b_speed > 0.15:
		_ball_mesh.rotate_z(-_ball_vel.x * dt * 2.2)
		_ball_mesh.rotate_x(_ball_vel.z * dt * 2.2)

	_ball_shadow.position = Vector3(_ball_pos.x, 0.025, _ball_pos.z)
	var sh_scale: float = clampf(1.12 - (_ball_pos.y - BALL_R) * 0.18, 0.45, 1.15)
	_ball_shadow.scale = Vector3(sh_scale, 1.0, sh_scale)

	if _kick_spark_timer > 0.0:
		_kick_spark_timer = maxf(0.0, _kick_spark_timer - dt)
		_ball_sparks.emitting = _kick_spark_timer > 0.0
	else:
		_ball_sparks.emitting = false

	if _ball_owner_idx >= 0 and _ball_owner_idx < _agents.size() and not bool((_agents[_ball_owner_idx] as Dictionary).get("sent_off", false)):
		var cpos: Vector3 = (_agents[_ball_owner_idx] as Dictionary)["pos"] as Vector3
		_carrier_ring.position = Vector3(cpos.x, 0.04, cpos.z)
		_carrier_ring.visible = true
	else:
		_carrier_ring.visible = false

	if _hikari_timer > 0.0:
		_hikari_timer = maxf(0.0, _hikari_timer - dt)
		_hikari_orbit_phase += dt * 1.65
		if _world_env != null:
			var target_exp: float = 0.56 if _hikari_timer > 0.45 else 1.04
			_world_env.tonemap_exposure = lerpf(_world_env.tonemap_exposure, target_exp, clampf(dt * 5.0, 0.0, 1.0))
	elif _world_env != null and absf(_world_env.tonemap_exposure - 1.04) > 0.01:
		_world_env.tonemap_exposure = lerpf(_world_env.tonemap_exposure, 1.04, clampf(dt * 4.5, 0.0, 1.0))

	if _goal_zoom_timer > 0.0:
		_goal_zoom_timer = maxf(0.0, _goal_zoom_timer - dt)


# ==============================================================================
# DYNAMIC CINEMATIC 3D CAMERA CONTROLLER (7 SCENIC VIEWPOINTS)
# ==============================================================================
func _compute_camera_target() -> Array:
	var desired_pos: Vector3
	var desired_look: Vector3
	var lerp_spd: float = 3.8

	var desired_fov: float = 46.0
	if _camera_mode == "office":
		lerp_spd = 3.2
		var sw_x: float = sin(_world_time * 0.32) * 0.14
		var sw_y: float = sin(_world_time * 0.44) * 0.04
		desired_pos = OFFICE_CENTER + Vector3(sw_x, 1.38 + sw_y, 4.4)
		desired_look = OFFICE_CENTER + Vector3(0.0, 1.38, -3.4)
	elif _camera_mode == "prematch":
		lerp_spd = 4.2
		var sway_p: float = sin(_world_time * 0.45) * 0.9
		desired_pos = Vector3(sway_p, 2.8, 9.8)
		desired_look = Vector3(0.0, 3.4, -5.0)
	elif _camera_mode == "match":
		lerp_spd = 4.2
		if _hikari_timer > 0.25:
			# 必殺絕技：流暢中近景環繞特寫（保持球場空間感唔迫狹！）
			lerp_spd = 6.0
			desired_fov = 38.0
			var ox: float = sin(_hikari_orbit_phase) * 2.4
			var oz: float = cos(_hikari_orbit_phase) * 1.2
			desired_pos = Vector3(
				clampf(_hikari_focus_pos.x + 1.8 + ox, -14.8, 14.8),
				3.20,
				clampf(_hikari_focus_pos.z + 7.6 + oz, 4.2, 16.8)
			)
			desired_look = Vector3(_hikari_focus_pos.x, 0.68, _hikari_focus_pos.z)
		elif _goal_zoom_timer > 0.0:
			# 入波慶祝：場邊推軌慶祝鏡頭（同時睇清慶祝動作＋球網內滾動足球！）
			lerp_spd = 4.8
			desired_fov = 40.0
			var sweep_x: float = sin((1.95 - _goal_zoom_timer) * 1.8) * 2.6
			desired_pos = Vector3(
				clampf(_goal_focus_pos.x * 0.86 + sweep_x, -14.0, 14.0),
				3.80,
				clampf(_goal_focus_pos.z + 9.2, 5.5, 17.5)
			)
			desired_look = Vector3(_goal_focus_pos.x, 0.72, _goal_focus_pos.z)
		elif _hl_mode == "fast_forward":
			# ★ 經典 2002 廣角電視轉播高台鏡頭：拉遠拉高睇清大面積草地、陣型拉開與走位空間，完全唔會密麻麻！
			lerp_spd = 3.5
			desired_fov = 46.0
			var cam_x: float = clampf(_ball_pos.x * 0.60 + _cam_lead_x * 0.40, -9.6, 9.6)
			var cam_z: float = clampf(_ball_pos.z * 0.34 + 18.2, 14.5, 21.2)
			desired_pos = Vector3(cam_x, 8.60, cam_z)
			desired_look = Vector3(
				clampf(_ball_pos.x * 0.78 + _cam_lead_x * 0.60, -13.4, 13.4),
				0.55,
				clampf(_ball_pos.z * 0.48 + _cam_lead_z * 0.32, -5.8, 5.8)
			)
		else:
			# ★ 攻防高潮廣角轉播運鏡：遠景拉闊視野睇晒傳球路線，殺入禁區自然柔和推近，清晰睇見破網與撲救！
			lerp_spd = 4.2
			var near_box: float = clampf((absf(_ball_pos.x) - 6.5) / 9.5, 0.0, 1.0)
			desired_fov = lerpf(45.0, 41.0, near_box)
			var cam_x: float = clampf(_ball_pos.x * 0.70 + _cam_lead_x * 0.35 - signf(_ball_pos.x) * (0.6 + near_box * 0.6), -11.4, 11.4)
			var cam_y: float = lerpf(7.80, 5.60, near_box)
			var cam_z: float = clampf(_ball_pos.z * 0.42 + lerpf(16.6, 12.8, near_box), 9.2, 19.8)
			desired_pos = Vector3(cam_x, cam_y, cam_z)
			desired_look = Vector3(
				clampf(_ball_pos.x * 0.88 + _cam_lead_x * 0.55 + signf(_ball_pos.x) * 0.6, -15.2, 15.2),
				0.62,
				clampf(_ball_pos.z * 0.60 + _cam_lead_z * 0.32, -6.8, 6.8)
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

	return [desired_pos, desired_look, lerp_spd, desired_fov]


func _update_camera(dt: float) -> void:
	if _cam == null:
		return
	var target_data: Array = _compute_camera_target()
	var desired_pos: Vector3 = target_data[0] as Vector3
	var desired_look: Vector3 = target_data[1] as Vector3
	var lerp_spd: float = float(target_data[2])
	var desired_fov: float = float(target_data[3]) if target_data.size() >= 4 else 46.0

	var t_pos: float = clampf(dt * lerp_spd, 0.0, 1.0)
	var t_look: float = clampf(dt * (lerp_spd + 2.0), 0.0, 1.0)
	_cam.position = _cam.position.lerp(desired_pos, t_pos)
	_cam.fov = lerpf(_cam.fov, desired_fov, clampf(dt * 4.5, 0.0, 1.0))
	_cam_look_target = _cam_look_target.lerp(desired_look, t_look)
	_safe_camera_look_at()
