class_name GameState
extends RefCounted
## SEGA 創造球會特大號 2002 加強版 — 核心球會經營與聯賽模擬引擎

const SAVE_PATH: String = "user://sakatsuku2002_save.json"
const MAX_SQUAD_SIZE: int = 24
const MIN_SQUAD_SIZE: int = 13
const MAX_STUDY_ABROAD: int = 2

# 陣型座標 (0..100, GK 固定於下方 x=50, y=89; FW 位於上方 y=19..23)
const FORMATIONS: Dictionary = {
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

# 7 大球會設施 (金額單位: 萬円，嚴禁任何 Emoji)
const FACILITIES_DEF: Array = [
	{
		"key": "stadium",
		"name": "主場球場",
		"desc": "擴大入場人數上限，大幅提高主場門票收入",
		"costs": [0, 12000, 32000, 68000],
		"levels": ["市民陸上競技場(1萬人)", "專用水泥球場(2.2萬人)", "頂棚競技場(3.8萬人)", "九龍巨蛋球場(6萬人)"],
		"cap": [10000, 22000, 38000, 60000],
	},
	{
		"key": "turf",
		"name": "球場草皮",
		"desc": "降低球員比賽與訓練受傷率，提升技術訓練成效",
		"costs": [0, 5000, 16000],
		"levels": ["普通天然草", "高密度混合草皮", "恆溫頂級天然草皮"],
	},
	{
		"key": "clubhouse",
		"name": "球會大樓",
		"desc": "加速疲勞恢復、凝聚全隊連攜並吸引更多本地球迷",
		"costs": [0, 8000, 22000, 48000],
		"levels": ["簡易組合屋", "標準球會會館", "豪華戰術訓練中心", "世界級足球總部"],
	},
	{
		"key": "gym",
		"name": "體能重訓室",
		"desc": "顯著提升日常練習與特訓的能力成長幅度",
		"costs": [0, 6000, 18000],
		"levels": ["基礎重量訓練室", "專業運動體能館", "頂尖運動科學中心"],
	},
	{
		"key": "medical",
		"name": "醫療康復室",
		"desc": "加快傷兵痊癒速度，並減少每場比賽累積疲勞",
		"costs": [0, 5500, 15000],
		"levels": ["基本醫務室", "專業運動復健中心", "頂級醫療研究團隊"],
	},
	{
		"key": "youth",
		"name": "青訓學院",
		"desc": "加快 23 歲以下年輕球員成長，並提升球探挖掘素質",
		"costs": [0, 7000, 20000],
		"levels": ["地區少年班", "球會青訓學校", "世界級青訓體系"],
	},
	{
		"key": "shop",
		"name": "官方精品店",
		"desc": "每月依照球迷人數穩定帶來球衣與周邊商品收益",
		"costs": [0, 4500, 14000],
		"levels": ["球場臨時攤位", "官方球迷商店", "大型球會旗艦館"],
	},
]

# 海外留學地點 (為期 6 個月 = 12 個半月)
const STUDY_DESTS: Array = [
	{
		"id": "saopaulo",
		"name": "聖保羅(巴西)",
		"cost": 6000,
		"duration": 12,
		"bonus": [8, 2, 4, 10, 6, 4],
		"desc": "森巴足球王國，專精攻擊意識與華麗盤帶技術",
	},
	{
		"id": "milan",
		"name": "米蘭(意大利)",
		"cost": 6500,
		"duration": 12,
		"bonus": [2, 10, 5, 4, 3, 10],
		"desc": "鋼鐵防線聖地，大幅鍛鍊防守站位與戰術大局觀",
	},
	{
		"id": "amsterdam",
		"name": "阿姆斯特丹(荷蘭)",
		"cost": 6200,
		"duration": 12,
		"bonus": [6, 5, 6, 8, 5, 8],
		"desc": "全能足球殿堂，全方位強化傳控技術與團隊戰術",
	},
	{
		"id": "madrid",
		"name": "馬德里(西班牙)",
		"cost": 7000,
		"duration": 12,
		"bonus": [9, 3, 6, 8, 7, 5],
		"desc": "豪門巨星搖籃，磨練致命終結力與高速突破爆發力",
	},
]

# 季前/季中集訓營 (僅於 1 月及 7 月開放)
const CAMPS_DEF: Array = [
	{
		"id": "okinawa",
		"name": "沖繩冬訓營",
		"cost": 3500,
		"stats_bonus": [2, 2, 3, 2, 2, 2],
		"chem_bonus": 8,
		"fatigue": 12,
		"desc": "溫暖氣候調整狀態，均衡提升能力並增進全隊連攜",
	},
	{
		"id": "prague",
		"name": "布拉格戰術營",
		"cost": 5500,
		"stats_bonus": [3, 4, 2, 4, 2, 6],
		"chem_bonus": 12,
		"fatigue": 18,
		"desc": "歐洲名帥指導，大幅強化戰術理解與防守組織",
	},
	{
		"id": "dakar",
		"name": "達卡魔鬼體能營",
		"cost": 7500,
		"stats_bonus": [5, 4, 7, 3, 6, 3],
		"chem_bonus": 6,
		"fatigue": 28,
		"desc": "傳說級魔鬼特訓！全隊體能、速度與攻擊極限突破",
	},
]

# 球探等級 (1..3)
const SCOUTS_DEF: Array = [
	{
		"level": 1,
		"name": "本地球探・佐藤",
		"hire_cost": 0,
		"refresh_cost": 600,
		"annual_fee": 1000,
		"desc": "熟悉日本國內聯賽與高校潛力新星",
	},
	{
		"level": 2,
		"name": "全國名探・小林",
		"hire_cost": 8000,
		"refresh_cost": 1500,
		"annual_fee": 2500,
		"desc": "掌握全日本球界人脈，能發掘 J1 主力與傳奇土炮",
	},
	{
		"level": 3,
		"name": "世界名探・阿爾貝托",
		"hire_cost": 22000,
		"refresh_cost": 3200,
		"annual_fee": 5000,
		"desc": "足跡遍佈歐美南美，專尋世界巨星與創造球會超人",
	},
]

# 球會贊助商
const SPONSORS_DEF: Array = [
	{
		"id": "sega",
		"name": "SEGA 互動娛樂",
		"min_div": "J2",
		"annual": 14000,
		"win_bonus": 350,
		"desc": "全力支持新興球會的遊戲巨頭，合約條件友善",
	},
	{
		"id": "kowloon_bank",
		"name": "九龍商業銀行",
		"min_div": "J2",
		"annual": 18000,
		"win_bonus": 500,
		"desc": "實力雄厚的本地金融集團，提供豐厚年度贊助費",
	},
	{
		"id": "east_asia_air",
		"name": "東亞航空",
		"min_div": "J1",
		"annual": 34000,
		"win_bonus": 900,
		"desc": "J1 聯賽專屬航空贊助商，高額年費與勝場獎金",
	},
	{
		"id": "new_century",
		"name": "新世紀重工",
		"min_div": "J1",
		"annual": 46000,
		"win_bonus": 1300,
		"desc": "頂級跨國財團，僅贊助站穩 J1 聯賽的豪門球會",
	},
]

# J2 聯賽對手 (11 隊 + 玩家 = 12 隊，v8.1 加強電腦球隊實力)
const J2_CLUBS: Array = [
	{"id": "j2_sapporo", "name": "札幌紅鷹", "power": 65},
	{"id": "j2_sendai", "name": "仙台黃金", "power": 64},
	{"id": "j2_niigata", "name": "新潟天鵝", "power": 68},
	{"id": "j2_omiya", "name": "大宮松鼠", "power": 63},
	{"id": "j2_kawasaki", "name": "川崎藍鋒", "power": 70},
	{"id": "j2_shonan", "name": "湘南綠波", "power": 62},
	{"id": "j2_kofu", "name": "甲府疾風", "power": 60},
	{"id": "j2_fukuoka", "name": "福岡黃蜂", "power": 66},
	{"id": "j2_tosu", "name": "鳥栖沙岩", "power": 58},
	{"id": "j2_oita", "name": "大分三神", "power": 69},
	{"id": "j2_yokohama_fc", "name": "橫濱海鷗", "power": 61},
]

# J1 聯賽對手 (15 隊 + 玩家 = 16 隊，v8.1 豪門勁旅強化)
const J1_CLUBS: Array = [
	{"id": "j1_kashima", "name": "鹿島常勝", "power": 86},
	{"id": "j1_iwata", "name": "磐田天藍", "power": 88},
	{"id": "j1_marinos", "name": "橫濱水手", "power": 85},
	{"id": "j1_urawa", "name": "浦和紅鑽", "power": 83},
	{"id": "j1_shimizu", "name": "清水心跳", "power": 82},
	{"id": "j1_nagoya", "name": "名古屋鯨魚", "power": 80},
	{"id": "j1_gamba", "name": "大阪飛腳", "power": 82},
	{"id": "j1_cerezo", "name": "大阪櫻花", "power": 78},
	{"id": "j1_kashiwa", "name": "柏雷素爾", "power": 79},
	{"id": "j1_tokyo", "name": "東京藍紅", "power": 80},
	{"id": "j1_hiroshima", "name": "廣島紫箭", "power": 77},
	{"id": "j1_kobe", "name": "神戶勝利", "power": 76},
	{"id": "j1_ichihara", "name": "市原傑夫", "power": 78},
	{"id": "j1_verdy", "name": "東京綠茵", "power": 77},
	{"id": "j1_kyoto", "name": "京都紫桑", "power": 74},
]

# 28 名創造球會 2002 經典傳奇與球星池 (橫跨 Tier 1..3)
const LEGEND_POOL: Array = [
	# --- Tier 1: 本地球探可發掘之日本實力派與新星 (8 名) ---
	{"name": "柳澤敦", "pos": "FW", "nat": "日本", "age": 23, "growth": "普通", "personality": "冷靜", "style": "靈巧射手", "stats": [69, 36, 66, 68, 70, 64], "cap": [84, 48, 78, 82, 82, 78], "salary": 1800, "transfer_fee": 3600, "tier": 1},
	{"name": "楢崎正剛", "pos": "GK", "nat": "日本", "age": 24, "growth": "晚成", "personality": "冷靜", "style": "穩健門神", "stats": [26, 72, 68, 48, 60, 70], "cap": [35, 88, 80, 60, 72, 85], "salary": 1900, "transfer_fee": 3800, "tier": 1},
	{"name": "松田直樹", "pos": "DF", "nat": "日本", "age": 23, "growth": "普通", "personality": "熱血", "style": "鐵血中堅", "stats": [48, 72, 74, 56, 68, 66], "cap": [62, 86, 86, 68, 80, 82], "salary": 1800, "transfer_fee": 3500, "tier": 1},
	{"name": "稻本潤一", "pos": "MF", "nat": "日本", "age": 21, "growth": "早熟", "personality": "努力", "style": "活力後腰", "stats": [60, 66, 76, 64, 68, 66], "cap": [74, 82, 90, 78, 80, 80], "salary": 1700, "transfer_fee": 3400, "tier": 1},
	{"name": "高原直泰", "pos": "FW", "nat": "日本", "age": 21, "growth": "普通", "personality": "熱血", "style": "門前轟炸機", "stats": [71, 34, 68, 62, 72, 60], "cap": [86, 46, 80, 76, 84, 74], "salary": 1750, "transfer_fee": 3500, "tier": 1},
	{"name": "宮本恒靖", "pos": "DF", "nat": "日本", "age": 23, "growth": "晚成", "personality": "冷靜", "style": "面具隊長", "stats": [40, 70, 68, 60, 62, 74], "cap": [52, 85, 80, 72, 74, 88], "salary": 1650, "transfer_fee": 3200, "tier": 1},
	{"name": "遠藤保仁", "pos": "MF", "nat": "日本", "age": 20, "growth": "超晚成", "personality": "冷靜", "style": "節拍器中場", "stats": [58, 56, 70, 72, 58, 74], "cap": [74, 72, 84, 90, 70, 92], "salary": 1600, "transfer_fee": 3300, "tier": 1},
	{"name": "福西崇史", "pos": "MF", "nat": "日本", "age": 24, "growth": "普通", "personality": "努力", "style": "空中霸王後腰", "stats": [62, 68, 74, 62, 64, 68], "cap": [76, 82, 86, 74, 76, 82], "salary": 1700, "transfer_fee": 3400, "tier": 1},

	# --- Tier 2: 全國名探可發掘之日本國腳與傳奇名將 (8 名) ---
	{"name": "東條英虎", "pos": "FW", "nat": "日本", "age": 19, "growth": "普通", "personality": "熱血", "style": "猛虎射手", "stats": [79, 38, 74, 72, 78, 66], "cap": [95, 50, 88, 86, 92, 82], "salary": 3400, "transfer_fee": 7800, "tier": 2},
	{"name": "井原正巳", "pos": "DF", "nat": "日本", "age": 25, "growth": "晚成", "personality": "冷靜", "style": "亞洲之壁", "stats": [42, 82, 76, 62, 66, 82], "cap": [54, 94, 86, 74, 76, 94], "salary": 3600, "transfer_fee": 8200, "tier": 2},
	{"name": "中山雅史", "pos": "FW", "nat": "日本", "age": 26, "growth": "晚成", "personality": "熱血", "style": "炎之射手", "stats": [81, 40, 84, 64, 76, 70], "cap": [93, 52, 95, 76, 86, 84], "salary": 3500, "transfer_fee": 7600, "tier": 2},
	{"name": "小野伸二", "pos": "MF", "nat": "日本", "age": 20, "growth": "早熟", "personality": "天才", "style": "天才黃金腳", "stats": [72, 58, 72, 84, 74, 80], "cap": [86, 72, 84, 96, 84, 92], "salary": 3800, "transfer_fee": 8800, "tier": 2},
	{"name": "中村俊輔", "pos": "MF", "nat": "日本", "age": 22, "growth": "晚成", "personality": "孤高", "style": "黃金左腳魔術師", "stats": [74, 48, 70, 86, 70, 80], "cap": [88, 60, 82, 97, 80, 92], "salary": 3900, "transfer_fee": 9000, "tier": 2},
	{"name": "名波浩", "pos": "MF", "nat": "日本", "age": 24, "growth": "普通", "personality": "冷靜", "style": "左腳指揮官", "stats": [68, 56, 72, 82, 66, 82], "cap": [82, 70, 84, 93, 76, 94], "salary": 3300, "transfer_fee": 7400, "tier": 2},
	{"name": "川口能活", "pos": "GK", "nat": "日本", "age": 24, "growth": "普通", "personality": "熱血", "style": "炎之門神", "stats": [28, 79, 74, 52, 72, 76], "cap": [36, 92, 86, 62, 84, 88], "salary": 3200, "transfer_fee": 7200, "tier": 2},
	{"name": "中田英壽", "pos": "MF", "nat": "日本", "age": 22, "growth": "普通", "personality": "孤高", "style": "日本足球皇帝", "stats": [76, 64, 80, 82, 78, 84], "cap": [90, 78, 92, 94, 88, 95], "salary": 4500, "transfer_fee": 10500, "tier": 2},

	# --- Tier 3: 世界名探專屬之創造球會神人與世界球星 (12 名) ---
	{"name": "河本鬼茂", "pos": "FW", "nat": "日本", "age": 18, "growth": "普通", "personality": "熱血", "style": "傳說最強射手", "stats": [89, 44, 84, 84, 86, 82], "cap": [99, 60, 95, 96, 96, 94], "salary": 7200, "transfer_fee": 18500, "tier": 3},
	{"name": "御廚親典", "pos": "DF", "nat": "日本", "age": 20, "growth": "晚成", "personality": "冷靜", "style": "神級鐵壁中堅", "stats": [50, 90, 84, 70, 76, 88], "cap": [64, 99, 94, 82, 86, 98], "salary": 6800, "transfer_fee": 16800, "tier": 3},
	{"name": "透明男", "pos": "MF", "nat": "日本", "age": 21, "growth": "超晚成", "personality": "孤高", "style": "幽靈幻影中場", "stats": [78, 76, 86, 88, 88, 88], "cap": [92, 90, 96, 98, 98, 98], "salary": 6600, "transfer_fee": 16500, "tier": 3},
	{"name": "阿爾幹丘瓦", "pos": "MF", "nat": "阿根廷", "age": 21, "growth": "晚成", "personality": "天才", "style": "創世魔術師", "stats": [84, 62, 82, 92, 84, 90], "cap": [96, 76, 92, 99, 94, 98], "salary": 7500, "transfer_fee": 19000, "tier": 3},
	{"name": "圖托", "pos": "FW", "nat": "意大利", "age": 23, "growth": "普通", "personality": "自信", "style": "羅馬王子", "stats": [86, 48, 80, 90, 82, 86], "cap": [96, 60, 90, 98, 90, 96], "salary": 7200, "transfer_fee": 18000, "tier": 3},
	{"name": "羅納度", "pos": "FW", "nat": "巴西", "age": 23, "growth": "早熟", "personality": "天才", "style": "外星人現象", "stats": [92, 38, 80, 92, 94, 80], "cap": [99, 50, 90, 99, 99, 90], "salary": 8500, "transfer_fee": 22000, "tier": 3},
	{"name": "卡洛斯", "pos": "DF", "nat": "巴西", "age": 24, "growth": "普通", "personality": "熱血", "style": "惡魔左腳重砲", "stats": [78, 82, 90, 80, 94, 78], "cap": [90, 92, 98, 90, 99, 88], "salary": 7400, "transfer_fee": 18500, "tier": 3},
	{"name": "施丹", "pos": "MF", "nat": "法國", "age": 25, "growth": "晚成", "personality": "天才", "style": "藝術中場大師", "stats": [82, 62, 82, 94, 78, 92], "cap": [94, 74, 92, 99, 88, 99], "salary": 8200, "transfer_fee": 21000, "tier": 3},
	{"name": "簡尼", "pos": "GK", "nat": "德國", "age": 26, "growth": "晚成", "personality": "熱血", "style": "獅王守護神", "stats": [30, 92, 84, 58, 76, 90], "cap": [38, 99, 94, 68, 86, 98], "salary": 7400, "transfer_fee": 18000, "tier": 3},
	{"name": "馬甸尼", "pos": "DF", "nat": "意大利", "age": 26, "growth": "超晚成", "personality": "冷靜", "style": "紅黑傳奇後衛", "stats": [56, 92, 86, 76, 82, 92], "cap": [68, 99, 95, 86, 90, 99], "salary": 7800, "transfer_fee": 19500, "tier": 3},
	{"name": "巴迪斯圖達", "pos": "FW", "nat": "阿根廷", "age": 25, "growth": "普通", "personality": "熱血", "style": "戰神重砲手", "stats": [90, 42, 84, 78, 84, 78], "cap": [99, 54, 94, 88, 92, 88], "salary": 7600, "transfer_fee": 19000, "tier": 3},
	{"name": "柏金", "pos": "FW", "nat": "荷蘭", "age": 25, "growth": "晚成", "personality": "冷靜", "style": "冰王子前鋒", "stats": [85, 44, 76, 92, 80, 88], "cap": [96, 56, 86, 99, 88, 96], "salary": 7200, "transfer_fee": 17800, "tier": 3},
]

# 6 大成立據點地區 (不同經濟等級、資金、球迷規模、建費、贊助與青訓發展方向！)
const REGIONS_DEF: Array = [
	{
		"id": "kowloon",
		"name": "九龍・旺角",
		"style_tag": "香港商業不夜城",
		"econ_rank": "S",
		"start_funds": 40000,
		"start_fans": 6000,
		"sponsor_mult": 1.20,
		"ticket_mult": 1.25,
		"fan_mult": 1.20,
		"build_mult": 1.10,
		"growth_bonus": 0.03,
		"desc": "商業經濟S級！門票+25%、贊助+20%，適合商業速攻稱霸！",
	},
	{
		"id": "tokyo",
		"name": "東京・澀谷",
		"style_tag": "大都市財團商業型",
		"econ_rank": "S",
		"start_funds": 43000,
		"start_fans": 6200,
		"sponsor_mult": 1.32,
		"ticket_mult": 1.18,
		"fan_mult": 1.05,
		"build_mult": 1.15,
		"growth_bonus": 0.00,
		"desc": "首都頂級財團雲集！開局資金最高＋贊助+32%，但土地建費+15%。",
	},
	{
		"id": "yokohama",
		"name": "橫濱・港灣",
		"style_tag": "海港全面均衡型",
		"econ_rank": "A",
		"start_funds": 38000,
		"start_fans": 5400,
		"sponsor_mult": 1.15,
		"ticket_mult": 1.15,
		"fan_mult": 1.15,
		"build_mult": 1.00,
		"growth_bonus": 0.04,
		"desc": "國際海港大城！贊助、門票、球迷與育成全面均衡無短板。",
	},
	{
		"id": "osaka",
		"name": "大阪・難波",
		"style_tag": "狂熱球迷主場型",
		"econ_rank": "A",
		"start_funds": 36000,
		"start_fans": 6800,
		"sponsor_mult": 1.05,
		"ticket_mult": 1.10,
		"fan_mult": 1.45,
		"build_mult": 1.00,
		"growth_bonus": 0.02,
		"desc": "關西狂熱主場！起步球迷最多＋球迷增長+45%，爆滿看台收入勁！",
	},
	{
		"id": "shizuoka",
		"name": "靜岡・清水",
		"style_tag": "足球王國青訓型",
		"econ_rank": "B",
		"start_funds": 33000,
		"start_fans": 5000,
		"sponsor_mult": 0.95,
		"ticket_mult": 1.00,
		"fan_mult": 1.10,
		"build_mult": 0.90,
		"growth_bonus": 0.14,
		"desc": "日本足球王國！球員訓練與實戰成長率+14%＋建費-10%，育成聖地！",
	},
	{
		"id": "sapporo",
		"name": "札幌・北國",
		"style_tag": "地方工業逆襲型",
		"econ_rank": "C",
		"start_funds": 30000,
		"start_fans": 4200,
		"sponsor_mult": 0.90,
		"ticket_mult": 0.95,
		"fan_mult": 1.15,
		"build_mult": 0.75,
		"growth_bonus": 0.08,
		"desc": "北國草根挑戰！球場施設建費大減25%＋耐力育成+8%，低成本起大巨蛋！",
	},
]

# 8 大六角深度訓練方針 (對應六角軸: 0進攻 1防守 2體能 3技術 4速度 5戰術)
const TRAINING_MENUS_DEF: Array = [
	{"id": "balanced", "tag": "BALANCED", "name": "均衡綜合", "weights": [20, 20, 16, 18, 12, 14], "boost_axes": [0, 1, 3], "fatigue": 5, "chem": 1, "boost_txt": "全六角平均提升", "col": "#1a56b8"},
	{"id": "attack", "tag": "SHOOT", "name": "射門突破", "weights": [48, 4, 8, 22, 14, 4], "boost_axes": [0, 3, 4], "fatigue": 6, "chem": 0, "boost_txt": "進攻+++ 技術+ 速度+", "col": "#b42824"},
	{"id": "defense", "tag": "DEFENSE", "name": "鐵壁聯防", "weights": [4, 48, 14, 6, 4, 24], "boost_axes": [1, 5, 2], "fatigue": 6, "chem": 1, "boost_txt": "防守+++ 戰術++ 體能+", "col": "#186c8c"},
	{"id": "physical", "tag": "STAMINA", "name": "魔鬼體能", "weights": [6, 12, 48, 4, 26, 4], "boost_axes": [2, 4, 1], "fatigue": 9, "chem": 0, "boost_txt": "體能+++ 速度++ 防守+", "col": "#a85c10"},
	{"id": "technical", "tag": "SKILL", "name": "森巴控球", "weights": [16, 4, 6, 50, 10, 14], "boost_axes": [3, 0, 5], "fatigue": 5, "chem": 1, "boost_txt": "技術+++ 進攻+ 戰術+", "col": "#6c2aa8"},
	{"id": "speed", "tag": "SPRINT", "name": "極速反擊", "weights": [22, 4, 20, 8, 44, 2], "boost_axes": [4, 0, 2], "fatigue": 8, "chem": 0, "boost_txt": "速度+++ 進攻++ 體能+", "col": "#c84014"},
	{"id": "tactics", "tag": "TACTICS", "name": "戰術連攜", "weights": [8, 16, 4, 20, 4, 48], "boost_axes": [5, 3, 1], "fatigue": 4, "chem": 3, "boost_txt": "戰術+++ 連攜大升！", "col": "#0e7468"},
	{"id": "rest", "tag": "RECOVERY", "name": "完全休養", "weights": [0, 0, 0, 0, 0, 0], "boost_axes": [], "fatigue": -18, "chem": 0, "boost_txt": "消除疲勞・狀態▲▲", "col": "#1c7a3e"},
]

const TRAINING_INTENSITIES_DEF: Dictionary = {
	"light": {"name": "輕量調整", "growth_mult": 0.72, "fatigue_delta": -3, "cond_delta": 3, "desc": "低疲勞保狀態，適合密集賽程"},
	"normal": {"name": "標準強度", "growth_mult": 1.00, "fatigue_delta": 0, "cond_delta": 0, "desc": "成長與體力平衡嘅標準課表"},
	"hard": {"name": "魔鬼地獄", "growth_mult": 1.55, "fatigue_delta": 6, "cond_delta": -2, "desc": "成長大幅+55%並有機會+2突破，但疲勞高！"},
}

const MAX_WEEKLY_AP: int = 2
const CLUB_OPS_DEF: Array = [
	{"id": "extra_drill", "name": "球場專項加操", "tag": "DRILL", "cost": 0, "desc": "親自督導加操！即時提升 3~5 名球員六角能力並觸發個別特訓突破", "col": "#24649c"},
	{"id": "team_meeting", "name": "更衣室戰術會", "tag": "MEETING", "cost": 0, "desc": "召開內部戰術與士氣會議！全正選連攜 +3、全隊狀態明顯上升", "col": "#4f3a88"},
	{"id": "fan_youth_day", "name": "球迷青訓開放日", "tag": "CLUB", "cost": 0, "desc": "舉辦本地見面會與青訓指導！球迷增長、周邊分紅、U23新星即時成長", "col": "#1d745c"},
	{"id": "medical_spa", "name": "醫療理療恢復", "tag": "RECOVERY", "cost": 0, "desc": "安排運動科學水療復健！全隊疲勞大幅下降、狀態回復並加速傷兵康復", "col": "#9a5a26"},
]

# 8 大能力值覺醒絕招 (必須達到指定六角數值門檻先會覺醒，覺醒後先可於3D比賽發動光プレイ！)
const SPECIAL_SKILLS_DEF: Array = [
	{
		"id": "tiger_shot",
		"name": "猛虎重砲射門",
		"pos_filter": ["FW", "MF"],
		"req": {0: 76, 2: 70},
		"any_two_min": 0,
		"is_defensive": false,
		"attack_types": ["long_range_screamer", "through_ball", "counter_attack", "rebound_tap_in"],
		"req_text": "進攻≥76・體能≥70",
		"desc": "雷霆萬鈞的猛虎抽射，射門威力與穿網率大幅飆升",
	},
	{
		"id": "banana_fk",
		"name": "黃金香蕉罰球",
		"pos_filter": [],
		"req": {3: 78, 5: 72},
		"any_two_min": 0,
		"is_defensive": false,
		"attack_types": ["free_kick_curve", "corner_header", "penalty_kick"],
		"req_text": "技術≥78・戰術≥72",
		"desc": "極致外旋香蕉球路，繞過人牆直掛龍門死角",
	},
	{
		"id": "sonic_dribble",
		"name": "音速邊路強突",
		"pos_filter": ["FW", "MF", "DF"],
		"req": {4: 78, 3: 72},
		"any_two_min": 0,
		"is_defensive": false,
		"attack_types": ["dribble_chip", "wing_cross_header", "cutback_finish", "counter_attack"],
		"req_text": "速度≥78・技術≥72",
		"desc": "閃電般變向突破防線，強行撕開邊路與禁區缺口",
	},
	{
		"id": "phantom_pass",
		"name": "幻影直塞殺機",
		"pos_filter": ["MF", "FW", "DF"],
		"req": {5: 78, 3: 76},
		"any_two_min": 0,
		"is_defensive": false,
		"attack_types": ["through_ball", "one_two_tiki_taka", "cutback_finish"],
		"req_text": "戰術≥78・技術≥76",
		"desc": "洞穿整條後防線的鬼魅直塞，製造致命單刀機會",
	},
	{
		"id": "sky_bicycle",
		"name": "空中霸王倒掛",
		"pos_filter": ["FW", "MF"],
		"req": {0: 80, 2: 76},
		"any_two_min": 0,
		"is_defensive": false,
		"attack_types": ["bicycle_volley", "wing_cross_header", "corner_header"],
		"req_text": "進攻≥80・體能≥76",
		"desc": "驚天滯空倒掛金鉤與霸王頭槌，令門將望塵莫及",
	},
	{
		"id": "iron_wall",
		"name": "神級鐵壁攔截",
		"pos_filter": ["DF", "MF"],
		"req": {1: 78, 5: 72},
		"any_two_min": 0,
		"is_defensive": true,
		"attack_types": [],
		"req_text": "防守≥78・戰術≥72",
		"desc": "預判對手傳射路線的鐵壁封堵，瓦解對方絕殺攻勢",
	},
	{
		"id": "miracle_save",
		"name": "炎之奇蹟撲救",
		"pos_filter": ["GK"],
		"req": {1: 78, 4: 70},
		"any_two_min": 0,
		"is_defensive": true,
		"attack_types": [],
		"req_text": "防守≥78・速度≥70",
		"desc": "超越人類極限的飛身神撲，單手托出必入死角球",
	},
	{
		"id": "king_awakening",
		"name": "球王降臨・光極",
		"pos_filter": [],
		"req": {},
		"any_two_min": 86,
		"is_defensive": false,
		"attack_types": ["through_ball", "long_range_screamer", "dribble_chip", "bicycle_volley", "free_kick_curve", "one_two_tiki_taka"],
		"req_text": "任意兩項≥86",
		"desc": "世界頂級球王專屬奧義，任何進攻模式皆可爆發超必殺光技",
	},
]

# 球會核心狀態欄位
var club_name: String = "九龍FC"
var hometown: String = "九龍・旺角"
var region_id: String = "kowloon"
var player_flag_style: String = "stripes"
var kit_color: Color = Color("#1d4e89")
var division: String = "J2"
var year: int = 1
var month: int = 1
var week: int = 1
var half: int = 0
var weekly_ap: int = MAX_WEEKLY_AP
var funds: int = 40000
var fans: int = 6000
var ticket_price: int = 2200
var formation: String = "4-4-2"
var mentality: String = "balanced"
var press: String = "medium"
var training_menu: String = "balanced"
var training_intensity: String = "normal"
var training_focus_player_id: int = -1
var training_focus_axis: int = 0
var camp_done_month: int = 0
var scout_level: int = 1
var sponsor: Dictionary = {}
var facilities: Dictionary = {
	"stadium": 0,
	"turf": 0,
	"clubhouse": 0,
	"gym": 0,
	"medical": 0,
	"youth": 0,
	"shop": 0,
}
var squad: Array[Dictionary] = []
var scout_list: Array[Dictionary] = []
var league_table: Array[Dictionary] = []
var fixtures: Array[Dictionary] = []
var trophies: Array[String] = []
var ledger: Array[Dictionary] = []
var secretary_msg: String = ""

var _next_player_id: int = 100
var _next_fixture_id: int = 1

# 月度秘書匯報統計與突發事件冷卻
var month_w: int = 0
var month_d: int = 0
var month_l: int = 0
var month_gf: int = 0
var month_ga: int = 0
var month_income: int = 0
var month_expense: int = 0
var month_fan_delta: int = 0
var _incident_cd: int = 1

# v7.0 深度經營系統：青訓營、開年贊助與續約、同區宿敵打吡、亞冠盃資格與名宿光環
var youth_pool: Array[Dictionary] = []
var pending_sponsor_pick: bool = false
var pending_renewals: Array[Dictionary] = []
var rival_club_id: String = ""
var rival_club_name: String = ""
var acl_qualified: bool = false
var legend_coach_bonus: float = 0.0

# v8.0 教練團、海外球探遠征、師徒傳承、轉會窗挖角、球會歷史紀錄與名人堂
const COACH_STAFF_POOL: Dictionary = {
	"head_coach": [
		{"id": "hc_local", "name": "高木正一", "title": "穩健務實監督", "nat": "日本", "salary": 1200, "sign_fee": 0, "atk_bonus": 1.5, "youth_bonus": 0.04, "chem_bonus": 1, "desc": "球會原任主帥，擅長穩定陣容與基礎防守。"},
		{"id": "hc_youth", "name": "森田健二", "title": "青訓育成專家", "nat": "日本", "salary": 2400, "sign_fee": 1800, "atk_bonus": 2.2, "youth_bonus": 0.16, "chem_bonus": 2, "desc": "大幅加速 22 歲以下年輕球員與青訓成長，並強化隊內默契。"},
		{"id": "hc_press", "name": "賀來鐵雄", "title": "鐵血高壓名帥", "nat": "日本", "salary": 3400, "sign_fee": 3000, "atk_bonus": 4.2, "youth_bonus": 0.06, "chem_bonus": 2, "desc": "臨場進攻火力大增（+4.2），擅長逆轉與硬仗逼搶。"},
		{"id": "hc_euro", "name": "雲達賀夫", "title": "全能戰術教父", "nat": "荷蘭", "salary": 5200, "sign_fee": 5500, "atk_bonus": 6.0, "youth_bonus": 0.14, "chem_bonus": 3, "desc": "世界級歐陸名帥！全面提升比賽火力、青訓上限與黃金連攜。"},
	],
	"fitness_coach": [
		{"id": "fc_basic", "name": "小林健太", "title": "基礎體能教練", "nat": "日本", "salary": 800, "sign_fee": 0, "sta_mult": 0.96, "inj_reduce": 0.008, "fat_rec": 2, "desc": "維持日常體能恢復與基本熱身防護。"},
		{"id": "fc_rehab", "name": "陳志強", "title": "運動康復專家", "nat": "香港", "salary": 1800, "sign_fee": 1400, "sta_mult": 0.92, "inj_reduce": 0.025, "fat_rec": 6, "desc": "大幅降低訓練與比賽拉傷機率，每週額外恢復大量疲勞！"},
		{"id": "fc_iron", "name": "馬爾科", "title": "鐵人魔鬼體能師", "nat": "意大利", "salary": 3000, "sign_fee": 2800, "sta_mult": 0.84, "inj_reduce": 0.020, "fat_rec": 8, "desc": "意甲級體能團隊！場上體力消耗減慢 16%，下半場依然生猛！"},
	],
	"chief_scout": [
		{"id": "cs_local", "name": "渡邊隼", "title": "國內聯賽球探長", "nat": "日本", "salary": 900, "sign_fee": 0, "exp_reduce": 0, "prodigy_bonus": 0.05, "desc": "熟悉本土及周邊聯賽，海外遠征按標準週期完成。"},
		{"id": "cs_south", "name": "羅拔圖", "title": "南美森巴人脈王", "nat": "巴西", "salary": 2200, "sign_fee": 2000, "exp_reduce": 1, "prodigy_bonus": 0.22, "desc": "遠征縮短 1 週！大幅提高帶回南美及世界「未發掘奇才」機率！"},
		{"id": "cs_world", "name": "史密夫", "title": "世界頂級球探總監", "nat": "英格蘭", "salary": 3800, "sign_fee": 4200, "exp_reduce": 1, "prodigy_bonus": 0.38, "desc": "遍布歐亞南美人脈網！遠征更快，必帶高潛力隱藏外援或奇才！"},
	],
}

const SCOUT_EXPEDITION_REGIONS: Array = [
	{"id": "asia", "name": "亞洲遠征（韓・澳・港・伊朗）", "short": "亞洲", "cost": 1600, "weeks": 3, "tier": 2, "desc": "性價比最高！發掘高速度、高體能亞洲國腳級奇才。"},
	{"id": "south_america", "name": "南美遠征（巴西・阿根廷・烏拉圭）", "short": "南美", "cost": 2800, "weeks": 4, "tier": 3, "desc": "森巴魔術師搖籃！極易發掘技術與進攻爆表嘅未發掘奇才。"},
	{"id": "europe", "name": "歐洲遠征（英・意・西・荷・德）", "short": "歐洲", "cost": 3600, "weeks": 5, "tier": 3, "desc": "頂級全能球星雲集！有機率發現歐冠級隱藏超級外援！"},
]

var coaching_staff: Dictionary = {}
var scout_expedition: Dictionary = {}
var mentorships: Array[Dictionary] = []
var season_history: Array[Dictionary] = []
var hall_of_fame: Array[Dictionary] = []
var retired_numbers: Array[int] = []
var club_records: Dictionary = {}
var _poach_cd: int = 2


func get_region_def(p_rid: String = "") -> Dictionary:
	var target: String = p_rid if p_rid != "" else region_id
	for r: Variant in REGIONS_DEF:
		var rd: Dictionary = r as Dictionary
		if String(rd["id"]) == target:
			return rd
	return REGIONS_DEF[0] as Dictionary


func get_training_menu_def(p_menu: String = "") -> Dictionary:
	var target: String = p_menu if p_menu != "" else training_menu
	for m: Variant in TRAINING_MENUS_DEF:
		var md: Dictionary = m as Dictionary
		if String(md["id"]) == target:
			return md
	return TRAINING_MENUS_DEF[0] as Dictionary


func init_new_game(
	p_club_name: String,
	p_hometown: String,
	p_kit_hex: String,
	p_edit_name: String,
	p_edit_pos: String,
	p_edit_growth: String,
	p_region_id: String = "kowloon",
	p_flag_style: String = "stripes"
) -> void:
	region_id = p_region_id if p_region_id != "" else "kowloon"
	var reg: Dictionary = get_region_def(region_id)
	player_flag_style = p_flag_style if p_flag_style != "" else "stripes"

	var clean_name: String = p_club_name.strip_edges()
	club_name = clean_name if clean_name != "" else "九龍FC"
	var clean_town: String = p_hometown.strip_edges()
	hometown = clean_town if clean_town != "" else String(reg["name"])
	if Color.html_is_valid(p_kit_hex):
		kit_color = Color.html(p_kit_hex)
	else:
		kit_color = Color("#1d4e89")

	division = "J2"
	year = 1
	month = 1
	week = 1
	half = 0
	weekly_ap = MAX_WEEKLY_AP
	funds = int(reg["start_funds"])
	fans = int(reg["start_fans"])
	ticket_price = 2200
	formation = "4-4-2"
	mentality = "balanced"
	press = "medium"
	training_menu = "balanced"
	training_intensity = "normal"
	training_focus_player_id = -1
	training_focus_axis = 0
	camp_done_month = 0
	scout_level = 1
	sponsor = (SPONSORS_DEF[0] as Dictionary).duplicate(true)
	facilities = {
		"stadium": 0,
		"turf": 0,
		"clubhouse": 0,
		"gym": 0,
		"medical": 0,
		"youth": 0,
		"shop": 0,
	}
	squad.clear()
	scout_list.clear()
	league_table.clear()
	fixtures.clear()
	trophies.clear()
	ledger.clear()
	_next_player_id = 100
	_next_fixture_id = 1

	_build_starter_squad()

	var clean_edit: String = p_edit_name.strip_edges()
	var edit_id: int = -1
	if clean_edit != "":
		var valid_pos: String = p_edit_pos if p_edit_pos in ["GK", "DF", "MF", "FW"] else "FW"
		var valid_growth: String = p_edit_growth if p_edit_growth in ["早熟", "普通", "晚成", "超晚成"] else "普通"
		var edit_player: Dictionary = _make_edit_player(clean_edit, valid_pos, valid_growth)
		edit_id = int(edit_player["id"])
		squad.append(edit_player)
		training_focus_player_id = edit_id
		training_focus_axis = 0 if valid_pos == "FW" else (1 if (valid_pos == "DF" or valid_pos == "GK") else 3)

	_init_all_chemistry()
	auto_pick_best_xi()

	# 確保自創 Edits 球員 (エディット選手) 直接進入正選 11 人陣容
	if edit_id != -1:
		var edit_idx: int = _find_squad_index(edit_id)
		if edit_idx >= 11:
			var edit_pos_str: String = String(squad[edit_idx]["pos"])
			var target_slot: int = _find_slot_for_role(edit_pos_str)
			if target_slot >= 0 and target_slot < 11:
				swap_squad(edit_idx, target_slot)

	_build_season_schedule()
	refresh_scout_list(false)
	refresh_youth_pool()
	_record_ledger("球會創立資本金 (%s・經濟%s)" % [String(reg["name"]), String(reg["econ_rank"])], funds)
	month_w = 0
	month_d = 0
	month_l = 0
	month_gf = 0
	month_ga = 0
	month_income = 0
	month_expense = 0
	month_fan_delta = 0
	_incident_cd = 1
	pending_sponsor_pick = true
	pending_renewals.clear()
	acl_qualified = false
	legend_coach_bonus = 0.0
	secretary_msg = "歡迎喺【%s (%s)】成立 %s！開季第一件事請先揀選年度主贊助商，再展開 1 月冬訓！" % [
		String(reg["name"]), String(reg["style_tag"]), club_name
	]


func _build_starter_squad() -> void:
	# 15 名開局主力與後備班底 (2 GK, 5 DF, 5 MF, 3 FW)
	var starters: Array = [
		{"name": "佐佐木健", "pos": "GK", "nat": "日本", "age": 24, "growth": "普通", "personality": "冷靜", "style": "穩健守門員", "stats": [24, 56, 56, 40, 50, 54], "cap": [34, 72, 70, 52, 62, 70], "salary": 700},
		{"name": "高橋誠", "pos": "DF", "nat": "日本", "age": 25, "growth": "普通", "personality": "努力", "style": "邊路防守者", "stats": [40, 56, 60, 48, 56, 54], "cap": [54, 70, 74, 60, 68, 68], "salary": 680},
		{"name": "山本拓也", "pos": "DF", "nat": "日本", "age": 26, "growth": "晚成", "personality": "冷靜", "style": "攔截型中堅", "stats": [36, 58, 58, 44, 50, 58], "cap": [48, 74, 72, 56, 62, 74], "salary": 750},
		{"name": "鈴木大輔", "pos": "DF", "nat": "日本", "age": 23, "growth": "普通", "personality": "熱血", "style": "硬漢中堅", "stats": [38, 57, 62, 42, 52, 54], "cap": [50, 74, 76, 54, 64, 68], "salary": 700},
		{"name": "伊藤翔", "pos": "DF", "nat": "日本", "age": 22, "growth": "早熟", "personality": "努力", "style": "進攻邊衛", "stats": [46, 54, 62, 52, 60, 50], "cap": [60, 68, 76, 66, 72, 64], "salary": 650},
		{"name": "渡邊亮", "pos": "MF", "nat": "日本", "age": 24, "growth": "普通", "personality": "努力", "style": "邊路快翼", "stats": [54, 44, 62, 56, 62, 52], "cap": [68, 58, 76, 72, 76, 66], "salary": 720},
		{"name": "中村健太", "pos": "MF", "nat": "日本", "age": 25, "growth": "普通", "personality": "冷靜", "style": "中場調度者", "stats": [52, 50, 60, 58, 52, 60], "cap": [66, 64, 74, 74, 64, 76], "salary": 780},
		{"name": "小林翼", "pos": "MF", "nat": "日本", "age": 21, "growth": "晚成", "personality": "熱血", "style": "全能中場", "stats": [54, 52, 64, 56, 58, 56], "cap": [70, 68, 80, 74, 72, 74], "salary": 680},
		{"name": "加藤剛", "pos": "MF", "nat": "日本", "age": 26, "growth": "普通", "personality": "冷靜", "style": "掃蕩型後腰", "stats": [44, 58, 64, 50, 52, 58], "cap": [56, 72, 76, 64, 64, 72], "salary": 720},
		{"name": "吉田直人", "pos": "FW", "nat": "日本", "age": 24, "growth": "普通", "personality": "熱血", "style": "禁區搶點手", "stats": [60, 32, 58, 54, 58, 52], "cap": [76, 44, 72, 68, 72, 66], "salary": 800},
		{"name": "陳志豪", "pos": "FW", "nat": "香港", "age": 22, "growth": "普通", "personality": "自信", "style": "快馬前鋒", "stats": [58, 30, 60, 56, 64, 50], "cap": [76, 42, 74, 72, 78, 66], "salary": 740},
		{"name": "山田哲也", "pos": "GK", "nat": "日本", "age": 20, "growth": "晚成", "personality": "努力", "style": "潛力門將", "stats": [20, 48, 52, 36, 48, 46], "cap": [30, 70, 68, 48, 62, 68], "salary": 480},
		{"name": "田中海斗", "pos": "DF", "nat": "日本", "age": 20, "growth": "晚成", "personality": "努力", "style": "年輕後衛", "stats": [34, 50, 56, 44, 54, 48], "cap": [48, 72, 74, 58, 68, 68], "salary": 500},
		{"name": "齋藤陸", "pos": "MF", "nat": "日本", "age": 19, "growth": "超晚成", "personality": "天才", "style": "靈氣新星", "stats": [48, 42, 54, 56, 56, 52], "cap": [72, 60, 74, 80, 74, 76], "salary": 520},
		{"name": "清水蓮", "pos": "FW", "nat": "日本", "age": 21, "growth": "早熟", "personality": "熱血", "style": "衝鋒替補", "stats": [54, 28, 56, 50, 60, 46], "cap": [70, 40, 70, 64, 74, 60], "salary": 540},
	]
	for item: Variant in starters:
		var d: Dictionary = item as Dictionary
		squad.append(_create_player_dict(
			String(d["name"]),
			String(d["pos"]),
			String(d["nat"]),
			int(d["age"]),
			String(d["growth"]),
			String(d["personality"]),
			String(d["style"]),
			d["stats"] as Array,
			d["cap"] as Array,
			int(d["salary"]),
			2,
			false
		))


func _make_edit_player(p_name: String, p_pos: String, p_growth: String) -> Dictionary:
	var base_stats: Array = [66, 42, 68, 66, 70, 64]
	var base_cap: Array = [94, 62, 90, 92, 92, 88]
	var style_str: String = "球會象徵射手"
	if p_pos == "GK":
		base_stats = [28, 68, 66, 50, 62, 68]
		base_cap = [42, 95, 88, 66, 82, 94]
		style_str = "球會傳奇門神"
	elif p_pos == "DF":
		base_stats = [46, 68, 70, 56, 64, 66]
		base_cap = [66, 95, 92, 76, 84, 92]
		style_str = "球會鐵血中堅"
	elif p_pos == "MF":
		base_stats = [62, 58, 70, 70, 66, 68]
		base_cap = [86, 80, 92, 95, 86, 94]
		style_str = "球會核心指揮官"

	return _create_player_dict(
		p_name, p_pos, "香港", 18, p_growth, "熱血", style_str,
		base_stats, base_cap, 900, 3, true
	)


func _create_player_dict(
	p_name: String,
	p_pos: String,
	p_nat: String,
	p_age: int,
	p_growth: String,
	p_personality: String,
	p_style: String,
	p_stats: Array,
	p_cap: Array,
	p_salary: int,
	p_years: int,
	p_is_edit: bool,
	p_transfer_fee: int = 0,
	p_tier: int = 1
) -> Dictionary:
	var pid: int = _next_player_id
	_next_player_id += 1
	var stats_copy: Array = []
	var cap_copy: Array = []
	for i: int in range(6):
		stats_copy.append(clampi(int(p_stats[i]), 1, 99))
		cap_copy.append(clampi(int(p_cap[i]), int(p_stats[i]), 99))
	var p_dict: Dictionary = {
		"id": pid,
		"name": p_name,
		"pos": p_pos,
		"nat": p_nat,
		"age": p_age,
		"growth": p_growth,
		"personality": p_personality,
		"style": p_style,
		"stats": stats_copy,
		"cap": cap_copy,
		"cond": randi_range(62, 84),
		"fatigue": randi_range(4, 14),
		"salary": p_salary,
		"contract_years": p_years,
		"goals": 0,
		"assists": 0,
		"apps": 0,
		"study_left": 0,
		"study_dest": "",
		"study_bonus": [0, 0, 0, 0, 0, 0],
		"injured_left": 0,
		"is_edit": p_is_edit,
		"chem": {},
		"transfer_fee": p_transfer_fee,
		"tier": p_tier,
		"skills": [],
	}
	p_dict["skills"] = _compute_eligible_skill_ids(p_dict)
	return p_dict


func _init_all_chemistry() -> void:
	for i: int in range(squad.size()):
		var pi: Dictionary = squad[i]
		var chem_i: Dictionary = pi["chem"] as Dictionary
		for j: int in range(squad.size()):
			if i == j:
				continue
			var pj: Dictionary = squad[j]
			var key_j: String = str(int(pj["id"]))
			if not chem_i.has(key_j):
				var base_val: int = _calc_base_chem(pi, pj)
				chem_i[key_j] = base_val
				var chem_j: Dictionary = pj["chem"] as Dictionary
				chem_j[str(int(pi["id"]))] = base_val


func _calc_base_chem(a: Dictionary, b: Dictionary) -> int:
	var base: int = 44
	var pa: String = String(a.get("personality", "普通"))
	var pb: String = String(b.get("personality", "普通"))
	if pa == pb:
		base += 8
	elif (pa == "熱血" and pb == "努力") or (pa == "努力" and pb == "熱血"):
		base += 10
	elif (pa == "冷靜" and pb == "天才") or (pa == "天才" and pb == "冷靜"):
		base += 8
	elif pa == "孤高" or pb == "孤高":
		base -= 8
	if String(a.get("nat", "")) == String(b.get("nat", "")):
		base += 4
	return clampi(base + randi_range(-4, 6), 20, 75)


static func format_yen(man_yen: int) -> String:
	var sign_str: String = "-" if man_yen < 0 else ""
	var abs_val: int = absi(man_yen)
	if abs_val >= 10000:
		var oku: int = abs_val / 10000
		var rem: int = abs_val % 10000
		if rem == 0:
			return "%s%d億円" % [sign_str, oku]
		return "%s%d億%d萬円" % [sign_str, oku, rem]
	return "%s%d萬円" % [sign_str, abs_val]


static func calc_overall(p: Dictionary) -> int:
	var st: Array = p.get("stats", [50, 50, 50, 50, 50, 50]) as Array
	if st.size() < 6:
		return 50
	var atk: float = float(st[0])
	var def_v: float = float(st[1])
	var sta: float = float(st[2])
	var tec: float = float(st[3])
	var spd: float = float(st[4])
	var tac: float = float(st[5])
	var pos: String = String(p.get("pos", "MF"))
	var score: float = 0.0
	if pos == "GK":
		score = def_v * 0.42 + tac * 0.24 + sta * 0.14 + spd * 0.10 + tec * 0.06 + atk * 0.04
	elif pos == "DF":
		score = def_v * 0.36 + tac * 0.22 + sta * 0.16 + spd * 0.12 + tec * 0.08 + atk * 0.06
	elif pos == "FW":
		score = atk * 0.38 + spd * 0.20 + tec * 0.18 + sta * 0.10 + tac * 0.08 + def_v * 0.06
	else:
		score = tec * 0.26 + tac * 0.24 + sta * 0.18 + atk * 0.12 + def_v * 0.10 + spd * 0.10
	return clampi(int(round(score)), 1, 99)


static func get_sega_comment(ovr: int) -> Dictionary:
	if ovr >= 88:
		return {"text": "屈指可數的世界頂尖超人！足以名留足球史冊", "color": Color("#ff55bb")}
	elif ovr >= 80:
		return {"text": "世界級巨星！在歐洲豪門亦是絕對核心", "color": Color("#ffaa22")}
	elif ovr >= 72:
		return {"text": "日本球界屈指可數的頂級名將，國家隊主力", "color": Color("#ffdd33")}
	elif ovr >= 64:
		return {"text": "在 J1 聯賽也能獨當一面的優秀先發球員", "color": Color("#55ee77")}
	elif ovr >= 56:
		return {"text": "穩健實用的聯賽主力戰力，值得悉心栽培", "color": Color("#55ccff")}
	elif ovr >= 48:
		return {"text": "在 J2 聯賽尚堪一用，仍有不小成長空間", "color": Color("#ccd4e0")}
	return {"text": "目前實力仍待磨練，需要透過實戰累積經驗", "color": Color("#8899aa")}


static func get_cond_tag(cond: int) -> String:
	if cond >= 85:
		return "絕好調"
	elif cond >= 65:
		return "好調"
	elif cond >= 40:
		return "普通"
	return "不調"


static func _player_meets_skill_req(p: Dictionary, sdef: Dictionary) -> bool:
	var pos_filter: Array = sdef.get("pos_filter", []) as Array
	var pos: String = String(p.get("pos", "MF"))
	if not pos_filter.is_empty() and not pos_filter.has(pos):
		return false
	var st: Array = p.get("stats", [50, 50, 50, 50, 50, 50]) as Array
	if st.size() < 6:
		return false
	var any_two: int = int(sdef.get("any_two_min", 0))
	if any_two > 0:
		var hi_cnt: int = 0
		for k: int in range(6):
			if int(st[k]) >= any_two:
				hi_cnt += 1
		if hi_cnt < 2:
			return false
	var req: Dictionary = sdef.get("req", {}) as Dictionary
	for k_var: Variant in req.keys():
		var idx: int = int(k_var)
		var min_v: int = int(req[k_var])
		if idx >= 0 and idx < st.size() and int(st[idx]) < min_v:
			return false
	return true


static func _compute_eligible_skill_ids(p: Dictionary) -> Array:
	var out: Array = []
	for item: Variant in SPECIAL_SKILLS_DEF:
		var sdef: Dictionary = item as Dictionary
		if _player_meets_skill_req(p, sdef):
			out.append(String(sdef["id"]))
	return out


static func get_skill_def(skill_id: String) -> Dictionary:
	for item: Variant in SPECIAL_SKILLS_DEF:
		var sdef: Dictionary = item as Dictionary
		if String(sdef["id"]) == skill_id:
			return sdef
	return {}


static func get_player_awakened_skills(p: Dictionary) -> Array[Dictionary]:
	var ids: Array = p.get("skills", []) as Array
	if ids.is_empty():
		ids = _compute_eligible_skill_ids(p)
	var out: Array[Dictionary] = []
	for sid_v: Variant in ids:
		var sdef: Dictionary = get_skill_def(String(sid_v))
		if not sdef.is_empty():
			out.append(sdef)
	return out


static func get_next_unlockable_skill(p: Dictionary) -> Dictionary:
	var pos: String = String(p.get("pos", "MF"))
	var st: Array = p.get("stats", [50, 50, 50, 50, 50, 50]) as Array
	var cur_ids: Array = p.get("skills", []) as Array
	var best: Dictionary = {}
	var best_gap: int = 9999
	for item: Variant in SPECIAL_SKILLS_DEF:
		var sdef: Dictionary = item as Dictionary
		var sid: String = String(sdef["id"])
		if cur_ids.has(sid):
			continue
		var pos_filter: Array = sdef.get("pos_filter", []) as Array
		if not pos_filter.is_empty() and not pos_filter.has(pos):
			continue
		var gap: int = 0
		var any_two: int = int(sdef.get("any_two_min", 0))
		if any_two > 0:
			var sorted_st: Array[int] = []
			for k: int in range(mini(6, st.size())):
				sorted_st.append(int(st[k]))
			sorted_st.sort()
			sorted_st.reverse()
			if sorted_st.size() >= 2:
				gap += maxi(0, any_two - sorted_st[0]) + maxi(0, any_two - sorted_st[1])
		var req: Dictionary = sdef.get("req", {}) as Dictionary
		for k_var: Variant in req.keys():
			var idx: int = int(k_var)
			var min_v: int = int(req[k_var])
			if idx >= 0 and idx < st.size():
				gap += maxi(0, min_v - int(st[idx]))
		if gap < best_gap:
			best_gap = gap
			best = sdef.duplicate(true)
			best["gap"] = gap
	return best


func check_skill_awakenings(p: Dictionary) -> Array[String]:
	var newly_awakened: Array[String] = []
	var cur_ids: Array = p.get("skills", []) as Array
	for item: Variant in SPECIAL_SKILLS_DEF:
		var sdef: Dictionary = item as Dictionary
		var sid: String = String(sdef["id"])
		if cur_ids.has(sid):
			continue
		if _player_meets_skill_req(p, sdef):
			cur_ids.append(sid)
			newly_awakened.append("★ 絕招覺醒！%s 領悟【%s】！" % [String(p.get("name", "球員")), String(sdef["name"])])
	p["skills"] = cur_ids
	return newly_awakened


func get_total_facility_levels() -> int:
	var total: int = 0
	for k: Variant in facilities.keys():
		total += int(facilities[k])
	return total


func get_club_prestige_stage() -> int:
	# Stage 1: 草根初創期 (第1年 J2 — 僅可挖掘本地新星與 J2/Tier1 實用戰力)
	# Stage 2: 全國勁旅期 (第2年起 或 已升班 J1 — 解鎖全國名星 Tier 2)
	# Stage 3: 亞洲豪門期 (身處 J1 且 第3年起/曾奪冠/設施總等級≥6 — 解鎖世界級巨星 Tier 3!)
	if division == "J1" and (year >= 3 or not trophies.is_empty() or get_total_facility_levels() >= 6):
		return 3
	if year >= 2 or division == "J1":
		return 2
	return 1


func get_prestige_stage_info() -> Dictionary:
	var stg: int = get_club_prestige_stage()
	if stg == 3:
		return {
			"stage": 3,
			"name": "亞洲豪門期",
			"desc": "已獲世界足壇認可！可聘請世界名探並簽約世界級傳奇巨星 (Tier 3)",
			"col": "#ffd24d",
		}
	elif stg == 2:
		return {
			"stage": 2,
			"name": "全國勁旅期",
			"desc": "可網羅日本國腳級名將 (Tier 2)；升班 J1 並達第 3 年或奪冠即可引進世界巨星！",
			"col": "#58d8ff",
		}
	return {
		"stage": 1,
		"name": "草根初創期",
		"desc": "球會仍在起步階段，球探以本地潛力新星與實戰派為主；進入第 2 年或升班 J1 將逐步解鎖大牌球星！",
		"col": "#9ce8a8",
	}


func get_scout_unlock_status(target_level: int) -> Dictionary:
	if target_level <= 1:
		return {"unlocked": true, "reason": ""}
	if target_level == 2:
		# 第2年、升班 J1、或球會基建達 2 級即可聘請全國名探
		if year >= 2 or division == "J1" or get_total_facility_levels() >= 2:
			return {"unlocked": true, "reason": ""}
		return {"unlocked": false, "reason": "需達第 2 年、升班 J1 或升級任意 2 項球會設施後解鎖"}
	if target_level == 3:
		# 世界名探僅於後期豪門期解鎖
		if get_club_prestige_stage() >= 3:
			return {"unlocked": true, "reason": ""}
		return {"unlocked": false, "reason": "需升班 J1 並達第 3 年（或奪冠／設施總等級≥6）方能延攬世界名探"}
	return {"unlocked": false, "reason": "無效球探等級"}


func get_player_sign_eligibility(p: Dictionary) -> Dictionary:
	var tier: int = int(p.get("tier", 1))
	var stg: int = get_club_prestige_stage()
	if tier >= 3 and stg < 3:
		return {
			"eligible": false,
			"reason": "世界級巨星只願加盟豪門！請升班 J1 並達第 3 年（或奪冠／設施總等級≥6）後再洽談。",
		}
	if tier == 2 and stg < 2:
		return {
			"eligible": false,
			"reason": "球會聲望仍未足以吸引全國級名將！請先打好根基，進入第 2 年或升班 J1 後再招攬。",
		}
	return {"eligible": true, "reason": ""}


func get_stadium_capacity() -> int:
	var lv: int = clampi(int(facilities.get("stadium", 0)), 0, 3)
	var def: Dictionary = FACILITIES_DEF[0] as Dictionary
	var caps: Array = def["cap"] as Array
	return int(caps[lv])


func get_date_text() -> String:
	return "第 %d 年 %d 月 第%d週" % [year, month, week]


func run_club_operation(op_id: String) -> Dictionary:
	if weekly_ap <= 0:
		return {"ok": false, "msg": "本週球會指令次數已用完！請按「▶ 前進一週」進入下週。"}
	weekly_ap -= 1
	var gym_lv: int = int(facilities.get("gym", 0))
	var med_lv: int = int(facilities.get("medical", 0))
	var club_lv: int = int(facilities.get("clubhouse", 0))
	var youth_lv: int = int(facilities.get("youth", 0))
	var reg: Dictionary = get_region_def()
	var ax_names: Array[String] = ["進攻", "防守", "體能", "技術", "速度", "戰術"]

	if op_id == "extra_drill":
		var boosted_names: Array[String] = []
		var awaken_notes: Array[String] = []
		var axes: Array[int] = get_training_boost_axes()
		if axes.is_empty():
			axes = [0, 1, 2, 3, 4, 5]
		var target_cnt: int = mini(squad.size(), 4 + gym_lv)
		var shuffled: Array[Dictionary] = squad.duplicate()
		shuffled.shuffle()
		var picks: Array[Dictionary] = []
		# 確保個別特訓球員優先受惠！
		if training_focus_player_id > 0:
			var fp: Dictionary = get_player_by_id(training_focus_player_id)
			if not fp.is_empty() and int(fp.get("study_left", 0)) == 0 and int(fp.get("injured_left", 0)) == 0:
				picks.append(fp)
		for cand: Dictionary in shuffled:
			if picks.size() >= target_cnt:
				break
			if int(cand.get("study_left", 0)) > 0 or int(cand.get("injured_left", 0)) > 0:
				continue
			if not picks.has(cand):
				picks.append(cand)
		for p: Dictionary in picks:
			var is_f: bool = (int(p["id"]) == training_focus_player_id)
			var ax: int = training_focus_axis if is_f else axes[randi() % axes.size()]
			var st: Array = p["stats"] as Array
			var cp: Array = p["cap"] as Array
			var add_v: int = 2 if (is_f and randf() < 0.45) else 1
			if int(st[ax]) < int(cp[ax]):
				st[ax] = mini(int(cp[ax]), int(st[ax]) + add_v)
				boosted_names.append("%s(%s+%d)" % [String(p["name"]), ax_names[ax], add_v])
				for an: String in check_skill_awakenings(p):
					awaken_notes.append(an)
			p["fatigue"] = clampi(int(p["fatigue"]) + 4, 0, 100)
		var m1: String = "★ 球場專項加操完成！突破：%s" % (", ".join(boosted_names) if not boosted_names.is_empty() else "全隊狀態維持良好")
		if not awaken_notes.is_empty():
			m1 += " / " + " / ".join(awaken_notes)
		secretary_msg = m1
		return {"ok": true, "msg": m1}

	elif op_id == "team_meeting":
		var lim: int = mini(11, squad.size())
		var chem_add: int = 3 + club_lv
		for i: int in range(lim):
			var pi: Dictionary = squad[i]
			pi["cond"] = clampi(int(pi["cond"]) + randi_range(5, 9), 0, 100)
			var ci: Dictionary = pi["chem"] as Dictionary
			for j: int in range(i + 1, lim):
				var pj: Dictionary = squad[j]
				var cj: Dictionary = pj["chem"] as Dictionary
				var ki: String = str(int(pi["id"]))
				var kj: String = str(int(pj["id"]))
				var nv: int = clampi(int(ci.get(kj, 44)) + chem_add, 0, 100)
				ci[kj] = nv
				cj[ki] = nv
		var m2: String = "★ 更衣室戰術會議圓滿！先發全體連攜 +%d、全隊狀態明顯提升！(平均連攜 %.1f)" % [chem_add, get_avg_starter_chem()]
		secretary_msg = m2
		return {"ok": true, "msg": m2}

	elif op_id == "fan_youth_day":
		var fan_gain: int = int(round(float(randi_range(140, 260) + club_lv * 60) * float(reg.get("fan_mult", 1.0))))
		fans += fan_gain
		var bonus_rev: int = int(round(float(fans) * 0.055 * float(reg.get("ticket_mult", 1.0))))
		funds += bonus_rev
		_record_ledger("球迷青訓開放日活動收益", bonus_rev)
		var y_cnt: int = 0
		var y_awaken: Array[String] = []
		for p: Dictionary in squad:
			if int(p["age"]) <= 23 and int(p.get("study_left", 0)) == 0:
				var st: Array = p["stats"] as Array
				var cp: Array = p["cap"] as Array
				var ax: int = randi() % 6
				if int(st[ax]) < int(cp[ax]):
					st[ax] = mini(int(cp[ax]), int(st[ax]) + (1 + (1 if youth_lv >= 2 and randf() < 0.35 else 0)))
					y_cnt += 1
					for an: String in check_skill_awakenings(p):
						y_awaken.append(an)
		var m3: String = "★ 球迷青訓開放日大成功！支持者 +%d人、收益 +%s、%d 名U23新星能力成長！" % [fan_gain, format_yen(bonus_rev), y_cnt]
		if not y_awaken.is_empty():
			m3 += " / " + " / ".join(y_awaken)
		secretary_msg = m3
		return {"ok": true, "msg": m3}

	else:
		# medical_spa
		var drop: int = 14 + med_lv * 5
		var healed: int = 0
		for p: Dictionary in squad:
			p["fatigue"] = maxi(0, int(p["fatigue"]) - drop)
			p["cond"] = clampi(int(p["cond"]) + randi_range(4, 8), 0, 100)
			if int(p.get("injured_left", 0)) > 0:
				p["injured_left"] = maxi(0, int(p["injured_left"]) - 1)
				if int(p["injured_left"]) == 0:
					healed += 1
		var m4: String = "★ 醫療物理恢復完成！全隊疲勞 -%d、狀態回復▲%s" % [drop, ("（%d名傷兵提早康復！）" % healed) if healed > 0 else ""]
		secretary_msg = m4
		return {"ok": true, "msg": m4}


func get_player_by_id(pid: int) -> Dictionary:
	for p: Dictionary in squad:
		if int(p["id"]) == pid:
			return p
	return {}


func get_team_power() -> int:
	var count: int = mini(11, squad.size())
	if count == 0:
		return 30
	var slots: Array = _get_formation_slots()
	var total: float = 0.0
	for i: int in range(count):
		var p: Dictionary = squad[i]
		var ovr: float = float(calc_overall(p))
		var role: String = String((slots[i] as Dictionary)["role"])
		if String(p["pos"]) != role:
			ovr *= 0.80
		if int(p["study_left"]) > 0 or int(p["injured_left"]) > 0:
			ovr *= 0.55
		var cond_mod: float = (float(int(p["cond"])) - 60.0) * 0.08
		var fat_pen: float = float(int(p["fatigue"])) * 0.09
		total += maxf(15.0, ovr + cond_mod - fat_pen)
	var avg_pwr: float = total / float(count)
	var chem_bonus: float = (get_avg_starter_chem() - 50.0) * 0.14
	var facility_bonus: float = float(int(facilities.get("clubhouse", 0))) * 0.6
	return clampi(int(round(avg_pwr + chem_bonus + facility_bonus)), 1, 99)


func get_team_hex_stats() -> Array[int]:
	# 計算先發 11 人嘅球會總實力六角形：[0進攻, 1防守, 2體能, 3技術, 4速度, 5戰術]
	var count: int = mini(11, squad.size())
	if count == 0:
		return [45, 45, 45, 45, 45, 45]
	var sums: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	var w_sums: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	for i: int in range(count):
		var p: Dictionary = squad[i]
		var st: Array = p.get("stats", [50, 50, 50, 50, 50, 50]) as Array
		var pos: String = String(p.get("pos", "MF"))
		var cond_k: float = 0.92 + float(int(p.get("cond", 70))) * 0.0016 - float(int(p.get("fatigue", 10))) * 0.0012
		# 按位置加權計算隊伍六角形 (前鋒重進攻、後衛門將重防守、中場重技術戰術)
		var pw: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
		if pos == "FW":
			pw = [2.2, 0.3, 1.0, 1.3, 1.4, 0.9]
		elif pos == "MF":
			pw = [1.2, 1.0, 1.2, 1.8, 1.1, 1.6]
		elif pos == "DF":
			pw = [0.4, 2.0, 1.1, 0.8, 1.0, 1.2]
		elif pos == "GK":
			pw = [0.1, 2.4, 0.8, 0.4, 0.6, 1.4]
		for k: int in range(6):
			var v: float = float(st[k]) if k < st.size() else 50.0
			sums[k] += v * cond_k * pw[k]
			w_sums[k] += pw[k]
	var out: Array[int] = []
	var chem_add: float = (get_avg_starter_chem() - 50.0) * 0.14
	for k: int in range(6):
		var base_v: float = sums[k] / maxf(0.1, w_sums[k])
		if k == 5:
			base_v += chem_add
		if mentality == "attack" and (k == 0 or k == 4):
			base_v += 3.0
		elif mentality == "attack" and k == 1:
			base_v -= 2.5
		elif mentality == "defend" and (k == 1 or k == 5):
			base_v += 3.0
		elif mentality == "defend" and k == 0:
			base_v -= 2.5
		out.append(clampi(int(round(base_v)), 15, 99))
	return out


func get_club_hex_stats(club_id: String, fallback_power: int = 55) -> Array[int]:
	if club_id == "player":
		return get_team_hex_stats()
	var pwr: int = fallback_power
	for c: Variant in J2_CLUBS + J1_CLUBS:
		var cd: Dictionary = c as Dictionary
		if String(cd["id"]) == club_id:
			pwr = int(cd["power"])
			break
	# 依球會 ID 給出穩定且各具風格嘅 6 角特色分佈
	var h: int = absi(club_id.hash())
	var offsets: Array[int] = [
		(h % 13) - 6,
		((h / 7) % 13) - 6,
		((h / 17) % 11) - 5,
		((h / 31) % 13) - 6,
		((h / 47) % 13) - 6,
		((h / 61) % 11) - 5,
	]
	var out: Array[int] = []
	for k: int in range(6):
		out.append(clampi(pwr + offsets[k], 25, 96))
	return out


func get_training_boost_axes(p_menu: String = "") -> Array[int]:
	var md: Dictionary = get_training_menu_def(p_menu)
	var out: Array[int] = []
	for v: Variant in md.get("boost_axes", []) as Array:
		out.append(int(v))
	return out


func get_training_preview_hex(p_menu: String = "") -> Array[int]:
	var cur: Array[int] = get_team_hex_stats()
	var md: Dictionary = get_training_menu_def(p_menu)
	var weights: Array = md.get("weights", [0, 0, 0, 0, 0, 0]) as Array
	var inten: Dictionary = TRAINING_INTENSITIES_DEF.get(training_intensity, TRAINING_INTENSITIES_DEF["normal"]) as Dictionary
	var imult: float = float(inten.get("growth_mult", 1.0))
	var out: Array[int] = []
	for k: int in range(6):
		var wv: float = float(weights[k]) if k < weights.size() else 0.0
		var delta: int = int(round((wv / 48.0) * 9.0 * imult))
		out.append(clampi(cur[k] + delta, 15, 99))
	return out


func set_individual_focus(player_id: int, axis_idx: int) -> Dictionary:
	var p: Dictionary = get_player_by_id(player_id)
	if p.is_empty():
		return {"ok": false, "msg": "找不到指定球員。"}
	training_focus_player_id = player_id
	training_focus_axis = clampi(axis_idx, 0, 5)
	var axis_names: Array[String] = ["進攻", "防守", "體能", "技術", "速度", "戰術"]
	var msg: String = "已指定【%s】進行一對一「%s」特別強化特訓！" % [String(p["name"]), axis_names[training_focus_axis]]
	secretary_msg = msg
	return {"ok": true, "msg": msg}


func get_facility_cost(fkey: String, next_lv: int) -> int:
	for f: Variant in FACILITIES_DEF:
		var fd: Dictionary = f as Dictionary
		if String(fd["key"]) == fkey:
			var costs: Array = fd["costs"] as Array
			if next_lv >= 0 and next_lv < costs.size():
				var reg: Dictionary = get_region_def()
				var mult: float = float(reg.get("build_mult", 1.0))
				return int(round(float(int(costs[next_lv])) * mult / 100.0)) * 100
	return 0


func get_avg_starter_chem() -> float:
	var count: int = mini(11, squad.size())
	if count <= 1:
		return 50.0
	var sum_val: float = 0.0
	var pairs: int = 0
	for i: int in range(count):
		var pi: Dictionary = squad[i]
		var chem_i: Dictionary = pi.get("chem", {}) as Dictionary
		for j: int in range(i + 1, count):
			var pj: Dictionary = squad[j]
			var key_j: String = str(int(pj["id"]))
			sum_val += float(int(chem_i.get(key_j, 42)))
			pairs += 1
	if pairs == 0:
		return 50.0
	return sum_val / float(pairs)


func get_sorted_table() -> Array[Dictionary]:
	var copy: Array[Dictionary] = []
	for row: Dictionary in league_table:
		copy.append(row)
	copy.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa: int = int(a["pts"])
		var pb: int = int(b["pts"])
		if pa != pb:
			return pa > pb
		var gda: int = int(a["gf"]) - int(a["ga"])
		var gdb: int = int(b["gf"]) - int(b["ga"])
		if gda != gdb:
			return gda > gdb
		var gfa: int = int(a["gf"])
		var gfb: int = int(b["gf"])
		if gfa != gfb:
			return gfa > gfb
		return String(a["name"]) < String(b["name"])
	)
	return copy


func get_player_rank() -> int:
	var sorted_tbl: Array[Dictionary] = get_sorted_table()
	for i: int in range(sorted_tbl.size()):
		if bool(sorted_tbl[i].get("is_player", false)):
			return i + 1
	return sorted_tbl.size()


func get_current_fixture() -> Dictionary:
	for f: Dictionary in fixtures:
		var fw: int = int(f.get("week", 2 if int(f.get("half", 0)) == 0 else 4))
		if not bool(f["played"]) and int(f["month"]) == month and fw == week:
			return f
	return {}


func get_next_fixture() -> Dictionary:
	var cur_tick: int = month * 4 + week
	var best: Dictionary = {}
	var best_tick: int = 9999
	for f: Dictionary in fixtures:
		if bool(f["played"]):
			continue
		var fw: int = int(f.get("week", 2 if int(f.get("half", 0)) == 0 else 4))
		var f_tick: int = int(f["month"]) * 4 + fw
		if f_tick >= cur_tick and f_tick < best_tick:
			best_tick = f_tick
			best = f
	return best


func swap_squad(idx_a: int, idx_b: int) -> void:
	if idx_a < 0 or idx_b < 0 or idx_a >= squad.size() or idx_b >= squad.size() or idx_a == idx_b:
		return
	var tmp: Dictionary = squad[idx_a]
	squad[idx_a] = squad[idx_b]
	squad[idx_b] = tmp


func auto_pick_best_xi() -> void:
	if squad.is_empty():
		return
	var slots: Array = _get_formation_slots()
	var remaining: Array[Dictionary] = []
	for p: Dictionary in squad:
		remaining.append(p)

	var picked: Array[Dictionary] = []
	for i: int in range(mini(11, slots.size())):
		if remaining.is_empty():
			break
		var role: String = String((slots[i] as Dictionary)["role"])
		var best_idx: int = 0
		var best_score: float = -99999.0
		for j: int in range(remaining.size()):
			var cand: Dictionary = remaining[j]
			var s: float = _score_player_for_role(cand, role)
			if s > best_score:
				best_score = s
				best_idx = j
		picked.append(remaining[best_idx])
		remaining.remove_at(best_idx)

	# 後備席依綜合能力排序 (健康可用者優先)
	remaining.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var avail_a: int = 0 if (int(a["study_left"]) > 0 or int(a["injured_left"]) > 0) else 1
		var avail_b: int = 0 if (int(b["study_left"]) > 0 or int(b["injured_left"]) > 0) else 1
		if avail_a != avail_b:
			return avail_a > avail_b
		return calc_overall(a) > calc_overall(b)
	)

	squad.clear()
	for p: Dictionary in picked:
		squad.append(p)
	for p: Dictionary in remaining:
		squad.append(p)


func _score_player_for_role(p: Dictionary, role: String) -> float:
	var ovr: float = float(calc_overall(p))
	var pos: String = String(p["pos"])
	var score: float = ovr
	if pos == role:
		score += 32.0
	elif role == "GK" or pos == "GK":
		score -= 40.0
	else:
		score -= 10.0
	score += (float(int(p["cond"])) - 50.0) * 0.12
	score -= float(int(p["fatigue"])) * 0.22
	if int(p["study_left"]) > 0:
		score -= 200.0
	if int(p["injured_left"]) > 0:
		score -= 180.0
	return score


func get_active_study_count() -> int:
	var cnt: int = 0
	for sp: Dictionary in squad:
		if int(sp.get("study_left", 0)) > 0:
			cnt += 1
	return cnt


func send_study_abroad(player_id: int, dest_id: String) -> Dictionary:
	var idx: int = _find_squad_index(player_id)
	if idx == -1:
		return {"ok": false, "msg": "找不到指定球員。"}
	var p: Dictionary = squad[idx]
	if int(p["study_left"]) > 0:
		return {"ok": false, "msg": "%s 正在海外留學中。" % String(p["name"])}
	if int(p["injured_left"]) > 0:
		return {"ok": false, "msg": "%s 目前受傷中，無法出發留學。" % String(p["name"])}
	if get_active_study_count() >= MAX_STUDY_ABROAD:
		return {"ok": false, "msg": "海外留學名額已滿（上限 %d 人）！請待現有球員歸隊後再派遣。" % MAX_STUDY_ABROAD}

	# 確保留學後至少仍有 11 名健康可用球員
	var avail_count: int = 0
	for sp: Dictionary in squad:
		if int(sp["study_left"]) == 0 and int(sp["injured_left"]) == 0:
			avail_count += 1
	if avail_count <= 11:
		return {"ok": false, "msg": "可用球員不足 12 人，暫時無法派出海外留學！"}

	var dest: Dictionary = {}
	for d: Variant in STUDY_DESTS:
		var dd: Dictionary = d as Dictionary
		if String(dd["id"]) == dest_id:
			dest = dd
			break
	if dest.is_empty():
		return {"ok": false, "msg": "無效的留學地點。"}

	var cost: int = int(dest["cost"])
	if funds < cost:
		return {"ok": false, "msg": "球會資金不足！需要 %s。" % format_yen(cost)}

	funds -= cost
	var dest_name: String = String(dest["name"])
	var dur: int = int(dest["duration"])
	var bonus_arr: Array = (dest["bonus"] as Array).duplicate()
	p["study_left"] = dur
	p["study_dest"] = dest_name
	p["study_bonus"] = bonus_arr
	_record_ledger("海外留學：%s (%s)" % [String(p["name"]), dest_name], -cost)

	# 若該球員原在正選 11 人，自動與後備席最佳可用人選互換
	if idx < 11:
		var best_bench: int = -1
		var best_sc: float = -99999.0
		var role: String = String((_get_formation_slots()[idx] as Dictionary)["role"])
		for b: int in range(11, squad.size()):
			var bp: Dictionary = squad[b]
			if int(bp["study_left"]) > 0 or int(bp["injured_left"]) > 0:
				continue
			var sc: float = _score_player_for_role(bp, role)
			if sc > best_sc:
				best_sc = sc
				best_bench = b
		if best_bench != -1:
			swap_squad(idx, best_bench)

	var msg: String = "%s 已啟程前往 %s 進行 6 個月海外修業！歸隊後將大幅蛻變。" % [String(p["name"]), dest_name]
	secretary_msg = msg
	return {"ok": true, "msg": msg}


func run_camp(camp_id: String) -> Dictionary:
	if month != 1 and month != 7:
		return {"ok": false, "msg": "集訓營僅於 1 月及 7 月開放舉辦！"}
	if camp_done_month == month:
		return {"ok": false, "msg": "本月已完成集訓營，請靜待下次集訓期。"}

	var camp: Dictionary = {}
	for c: Variant in CAMPS_DEF:
		var cd: Dictionary = c as Dictionary
		if String(cd["id"]) == camp_id:
			camp = cd
			break
	if camp.is_empty():
		return {"ok": false, "msg": "無效的集訓營選項。"}

	var cost: int = int(camp["cost"])
	if funds < cost:
		return {"ok": false, "msg": "資金不足！舉辦 %s 需要 %s。" % [String(camp["name"]), format_yen(cost)]}

	funds -= cost
	camp_done_month = month
	_record_ledger("球會集訓營：%s" % String(camp["name"]), -cost)

	var bonuses: Array = camp["stats_bonus"] as Array
	var chem_add: int = int(camp["chem_bonus"])
	var fat_add: int = maxi(4, int(camp["fatigue"]) - int(facilities.get("medical", 0)) * 3)
	var gym_lv: int = int(facilities.get("gym", 0))
	var active_ids: Array[int] = []

	var camp_awaken: Array[String] = []
	for p: Dictionary in squad:
		if int(p["study_left"]) > 0 or int(p["injured_left"]) > 0:
			continue
		active_ids.append(int(p["id"]))
		var st: Array = p["stats"] as Array
		var cp: Array = p["cap"] as Array
		for k: int in range(6):
			var gain: int = int(bonuses[k]) + (1 if (gym_lv >= 2 and randf() < 0.35) else 0)
			st[k] = mini(int(cp[k]), int(st[k]) + gain)
		for an: String in check_skill_awakenings(p):
			camp_awaken.append(an)
		p["fatigue"] = clampi(int(p["fatigue"]) + fat_add, 0, 100)
		p["cond"] = clampi(int(p["cond"]) + 6, 0, 100)

	# 增進參訓隊友彼此連攜
	for i: int in range(active_ids.size()):
		var pi: Dictionary = get_player_by_id(active_ids[i])
		var ci: Dictionary = pi["chem"] as Dictionary
		for j: int in range(i + 1, active_ids.size()):
			var pj: Dictionary = get_player_by_id(active_ids[j])
			var cj: Dictionary = pj["chem"] as Dictionary
			var ki: String = str(active_ids[i])
			var kj: String = str(active_ids[j])
			var cur_val: int = int(ci.get(kj, 44))
			var nxt_val: int = clampi(cur_val + chem_add, 0, 100)
			ci[kj] = nxt_val
			cj[ki] = nxt_val

	var msg: String = "全隊圓滿結束「%s」！球員能力與連攜大幅提升！" % String(camp["name"])
	if not camp_awaken.is_empty():
		msg += " / " + " / ".join(camp_awaken)
	secretary_msg = msg
	return {"ok": true, "msg": msg}


func hire_scout(target_level: int) -> Dictionary:
	if target_level < 1 or target_level > SCOUTS_DEF.size():
		return {"ok": false, "msg": "無效的球探等級。"}
	if target_level <= scout_level:
		return {"ok": false, "msg": "目前球探等級已達標或更高。"}

	var unlock_st: Dictionary = get_scout_unlock_status(target_level)
	if not bool(unlock_st.get("unlocked", false)):
		return {"ok": false, "msg": "尚未解鎖：%s" % String(unlock_st.get("reason", "球會聲望不足"))}

	var def: Dictionary = SCOUTS_DEF[target_level - 1] as Dictionary
	var cost: int = int(def["hire_cost"])
	if funds < cost:
		return {"ok": false, "msg": "資金不足！聘請 %s 需要 %s。" % [String(def["name"]), format_yen(cost)]}

	funds -= cost
	scout_level = target_level
	_record_ledger("聘請球探：%s" % String(def["name"]), -cost)
	refresh_scout_list(false)
	var msg: String = "成功延攬「%s」加盟！已立即更新球探名單。" % String(def["name"])
	secretary_msg = msg
	return {"ok": true, "msg": msg}


func refresh_scout_list(paid: bool = false) -> Dictionary:
	var sdef: Dictionary = SCOUTS_DEF[clampi(scout_level - 1, 0, SCOUTS_DEF.size() - 1)] as Dictionary
	if paid:
		var cost: int = int(sdef["refresh_cost"])
		if funds < cost:
			return {"ok": false, "msg": "資金不足！重新搜羅名單需要 %s。" % format_yen(cost)}
		funds -= cost
		_record_ledger("球探調查費：%s" % String(sdef["name"]), -cost)

	# 排除已在隊中的同名球員
	var owned_names: Dictionary = {}
	for sp: Dictionary in squad:
		owned_names[String(sp["name"])] = true

	var t1: Array[Dictionary] = []
	var t2: Array[Dictionary] = []
	var t3: Array[Dictionary] = []
	for item: Variant in LEGEND_POOL:
		var ld: Dictionary = item as Dictionary
		if owned_names.has(String(ld["name"])):
			continue
		var tier: int = int(ld["tier"])
		if tier == 1:
			t1.append(ld)
		elif tier == 2:
			t2.append(ld)
		else:
			t3.append(ld)

	t1.shuffle()
	t2.shuffle()
	t3.shuffle()

	scout_list.clear()
	var youth_lv: int = int(facilities.get("youth", 0))
	var prestige: int = get_club_prestige_stage()
	var slots_target: int = 6

	# 依【球會聲望階段】與【球探等級】嚴格控制可發現的球員級別！
	# 前期草根期 (Stage 1) 只會出現本地潛力新星＋Tier 1 實用戰力；中後期才逐步解鎖全國名星與世界級巨星！
	for i: int in range(slots_target):
		var chosen: Dictionary = {}
		var roll: float = randf()
		if prestige == 1:
			# 草根初創期：絕不出現 Tier 2 / Tier 3 巨星，主打本地青訓與 Tier 1
			var t1_rate: float = 0.45 if scout_level == 1 else 0.72
			if roll < t1_rate and not t1.is_empty():
				chosen = t1.pop_back()
		elif prestige == 2:
			# 全國勁旅期：開放 Tier 2 國腳名將，世界級 Tier 3 仍須待豪門期！
			if scout_level == 1:
				if roll < 0.25 + float(youth_lv) * 0.05 and not t2.is_empty():
					chosen = t2.pop_back()
				elif not t1.is_empty():
					chosen = t1.pop_back()
			else:
				if roll < 0.65 + float(youth_lv) * 0.06 and not t2.is_empty():
					chosen = t2.pop_back()
				elif not t1.is_empty():
					chosen = t1.pop_back()
				elif not t2.is_empty():
					chosen = t2.pop_back()
		else:
			# 亞洲豪門期 (Stage 3)：全面開放 Tier 3 世界級傳奇巨星！
			if scout_level == 1:
				if roll < 0.45 and not t2.is_empty():
					chosen = t2.pop_back()
				elif not t1.is_empty():
					chosen = t1.pop_back()
			elif scout_level == 2:
				if roll < 0.30 + float(youth_lv) * 0.06 and not t3.is_empty():
					chosen = t3.pop_back()
				elif roll < 0.85 and not t2.is_empty():
					chosen = t2.pop_back()
				elif not t1.is_empty():
					chosen = t1.pop_back()
			else:
				if roll < 0.74 and not t3.is_empty():
					chosen = t3.pop_back()
				elif not t2.is_empty():
					chosen = t2.pop_back()
				elif not t3.is_empty():
					chosen = t3.pop_back()
				elif not t1.is_empty():
					chosen = t1.pop_back()

		if not chosen.is_empty():
			var p: Dictionary = _create_player_dict(
				String(chosen["name"]),
				String(chosen["pos"]),
				String(chosen["nat"]),
				int(chosen["age"]),
				String(chosen["growth"]),
				String(chosen["personality"]),
				String(chosen["style"]),
				chosen["stats"] as Array,
				chosen["cap"] as Array,
				int(chosen["salary"]),
				2,
				false,
				int(chosen["transfer_fee"]),
				int(chosen["tier"])
			)
			scout_list.append(p)
		else:
			scout_list.append(_generate_procedural_prospect(mini(scout_level, prestige), youth_lv))

	var msg: String = "%s 帶回了最新 %d 名推薦球員名單！" % [String(sdef["name"]), scout_list.size()]
	if paid:
		secretary_msg = msg
	return {"ok": true, "msg": msg}


func _generate_procedural_prospect(s_lv: int, y_lv: int) -> Dictionary:
	var surnames: Array[String] = ["森本", "藤田", "大塚", "原口", "長谷川", "石井", "岡崎", "三浦", "武藤", "柴崎", "阿部", "內田"]
	var given_names: Array[String] = ["悠人", "颯太", "陽向", "湊", "大翔", "蓮", "陸斗", "健司", "拓海", "直樹"]
	var positions: Array[String] = ["GK", "DF", "MF", "FW"]
	var growths: Array[String] = ["早熟", "普通", "晚成", "超晚成"]
	var pers: Array[String] = ["熱血", "冷靜", "努力", "天才", "自信"]

	var eff_lv: int = clampi(s_lv, 1, 3)
	var p_name: String = "%s%s" % [surnames[randi() % surnames.size()], given_names[randi() % given_names.size()]]
	var p_pos: String = positions[randi() % positions.size()]
	var p_growth: String = growths[randi() % growths.size()]
	var p_pers: String = pers[randi() % pers.size()]
	var base: int = 46 + eff_lv * 6 + y_lv * 2 + randi_range(-3, 4)
	var stat_cap_hi: int = 64 if eff_lv == 1 else (75 if eff_lv == 2 else 82)
	var st: Array = []
	var cp: Array = []
	for k: int in range(6):
		var v: int = clampi(base + randi_range(-6, 7), 28, stat_cap_hi)
		if p_pos == "GK" and k == 0:
			v = clampi(v - 22, 18, 42)
		st.append(v)
		cp.append(clampi(v + randi_range(12, 24), v, 92 if eff_lv >= 2 else 82))
	var sal: int = clampi(500 + eff_lv * 600 + randi_range(0, 400), 500, 3800)
	var fee: int = sal * 2
	return _create_player_dict(
		p_name, p_pos, "日本", randi_range(18, 22), p_growth, p_pers, "青訓潛力新星",
		st, cp, sal, 2, false, fee, eff_lv
	)


func negotiate_offer(
	player: Dictionary,
	is_renewal: bool,
	offer_salary: int,
	years: int,
	round_num: int
) -> Dictionary:
	var clean_years: int = clampi(years, 1, 5)
	var clean_salary: int = maxi(100, offer_salary)
	var transfer_fee: int = 0 if is_renewal else int(player.get("transfer_fee", 0))
	var total_cost: int = transfer_fee + clean_salary * clean_years

	if not is_renewal:
		var elig: Dictionary = get_player_sign_eligibility(player)
		if not bool(elig.get("eligible", true)):
			return {
				"status": "prestige_locked",
				"ok": false,
				"accepted": false,
				"total_cost": total_cost,
				"counter_salary": int(player.get("salary", 1000)),
				"msg": String(elig.get("reason", "球會聲望未達該球員要求，請先升班並累積實績！")),
			}

	if not is_renewal and squad.size() >= MAX_SQUAD_SIZE:
		return {
			"status": "failed",
			"ok": false,
			"accepted": false,
			"total_cost": total_cost,
			"counter_salary": int(player.get("salary", 1000)),
			"msg": "一線隊已達上限 (%d 人)，請先釋出球員再進行引援！" % MAX_SQUAD_SIZE,
		}

	if funds < total_cost:
		return {
			"status": "insufficient",
			"ok": false,
			"accepted": false,
			"total_cost": total_cost,
			"counter_salary": int(player.get("salary", 1000)),
			"msg": "資金不足！一次付清轉會費及 %d 年年薪共需 %s。" % [clean_years, format_yen(total_cost)],
		}

	var base_sal: float = float(maxi(400, int(player.get("salary", 1000))))
	var ovr: int = calc_overall(player)
	if is_renewal:
		# 續約依表現與能力微調期待年薪
		var perf_bonus: float = float(int(player.get("goals", 0))) * 0.015 + float(int(player.get("assists", 0))) * 0.01
		base_sal *= (1.02 + minf(0.25, perf_bonus))
	else:
		# J2 球會挖角高能力巨星會要求更高溢價
		if division == "J2" and ovr >= 76:
			base_sal *= 1.15
		elif division == "J1" and ovr >= 82:
			base_sal *= 1.06

	# 長約給予少許折扣，短約略有溢價
	if clean_years >= 3:
		base_sal *= 0.95
	elif clean_years == 1:
		base_sal *= 1.05

	var ask_salary: int = maxi(300, int(round(base_sal / 50.0)) * 50)
	var pers: String = String(player.get("personality", "普通"))
	var accept_ratio: float = 0.96
	if pers == "努力" or pers == "熱血":
		accept_ratio = 0.92
	elif pers == "孤高" or pers == "自信":
		accept_ratio = 1.00
	if round_num >= 3:
		accept_ratio -= 0.02

	var threshold: int = int(round(float(ask_salary) * accept_ratio))

	if clean_salary >= threshold:
		funds -= total_cost
		var pname: String = String(player.get("name", "球員"))
		if is_renewal:
			var idx: int = _find_squad_index(int(player.get("id", -1)))
			if idx != -1:
				var sq_p: Dictionary = squad[idx]
				sq_p["salary"] = clean_salary
				sq_p["contract_years"] = clean_years
				sq_p["cond"] = clampi(int(sq_p["cond"]) + 8, 0, 100)
			_record_ledger("球員續約：%s (%d年)" % [pname, clean_years], -total_cost)
			var ok_msg: String = "%s 滿意合約條件，正式完成 %d 年續約！(總支出 %s)" % [pname, clean_years, format_yen(total_cost)]
			secretary_msg = ok_msg
			return {
				"status": "signed",
				"ok": true,
				"accepted": true,
				"total_cost": total_cost,
				"counter_salary": clean_salary,
				"msg": ok_msg,
			}
		else:
			var signed: Dictionary = player.duplicate(true)
			signed["id"] = _next_player_id
			_next_player_id += 1
			signed["salary"] = clean_salary
			signed["contract_years"] = clean_years
			signed["transfer_fee"] = 0
			signed["chem"] = {}
			squad.append(signed)
			_init_all_chemistry()
			# 從球探名單移除該球員
			var orig_id: int = int(player.get("id", -1))
			for s_i: int in range(scout_list.size() - 1, -1, -1):
				if int(scout_list[s_i].get("id", -2)) == orig_id or String(scout_list[s_i].get("name", "")) == pname:
					scout_list.remove_at(s_i)
					break
			_record_ledger("轉會簽約：%s (%d年)" % [pname, clean_years], -total_cost)
			var sign_msg: String = "交涉大成功！%s 正式加盟 %s！(合計花費 %s)" % [pname, club_name, format_yen(total_cost)]
			secretary_msg = sign_msg
			return {
				"status": "signed",
				"ok": true,
				"accepted": true,
				"total_cost": total_cost,
				"counter_salary": clean_salary,
				"msg": sign_msg,
			}

	# 報價過低或已達第 3 回合仍未滿足 -> 交涉破局
	if clean_salary < int(float(ask_salary) * 0.65) or round_num >= 3:
		var fail_msg: String = "%s 對報價感到失望，談判宣告破局！" % String(player.get("name", "球員"))
		if round_num >= 3:
			fail_msg = "經過三回合拉鋸仍未達成共識，%s 決定中止談判。" % String(player.get("name", "球員"))
		return {
			"status": "failed",
			"ok": false,
			"accepted": false,
			"total_cost": total_cost,
			"counter_salary": ask_salary,
			"msg": fail_msg,
		}

	# 第 1~2 回合還價
	var soften: float = 0.98 if round_num == 1 else 0.94
	var counter_sal: int = maxi(clean_salary + 50, int(round(float(ask_salary) * soften / 50.0)) * 50)
	var counter_msg: String = "%s 表示：「這個條件還差一點，若年薪能提高到 %s，我願意點頭！」" % [
		String(player.get("name", "球員")),
		format_yen(counter_sal),
	]
	return {
		"status": "counter",
		"ok": false,
		"accepted": false,
		"total_cost": total_cost,
		"counter_salary": counter_sal,
		"msg": counter_msg,
	}


func release_player(player_id: int) -> bool:
	if squad.size() <= MIN_SQUAD_SIZE:
		return false
	var idx: int = _find_squad_index(player_id)
	if idx == -1:
		return false
	var pname: String = String(squad[idx]["name"])
	squad.remove_at(idx)
	var key_str: String = str(player_id)
	for sp: Dictionary in squad:
		var ch: Dictionary = sp.get("chem", {}) as Dictionary
		if ch.has(key_str):
			ch.erase(key_str)
	secretary_msg = "已與 %s 達成解約協議，祝福他未來一切順利。" % pname
	return true


func upgrade_facility(fkey: String) -> Dictionary:
	if not facilities.has(fkey):
		return {"ok": false, "msg": "無效的設施項目。", "new_level": 0}
	var def: Dictionary = {}
	for f: Variant in FACILITIES_DEF:
		var fd: Dictionary = f as Dictionary
		if String(fd["key"]) == fkey:
			def = fd
			break
	if def.is_empty():
		return {"ok": false, "msg": "找不到設施定義。", "new_level": 0}

	var cur_lv: int = int(facilities[fkey])
	var costs: Array = def["costs"] as Array
	var levels: Array = def["levels"] as Array
	if cur_lv >= costs.size() - 1:
		return {"ok": false, "msg": "%s 已升級至最高等級！" % String(def["name"]), "new_level": cur_lv}

	var next_lv: int = cur_lv + 1
	var cost: int = get_facility_cost(fkey, next_lv)
	if funds < cost:
		return {
			"ok": false,
			"msg": "資金不足！升級 %s 需要 %s。" % [String(def["name"]), format_yen(cost)],
			"new_level": cur_lv,
		}

	funds -= cost
	facilities[fkey] = next_lv
	var lv_name: String = String(levels[next_lv])
	_record_ledger("設施興建：%s (%s)" % [String(def["name"]), lv_name], -cost)

	if fkey == "stadium" or fkey == "clubhouse" or fkey == "shop":
		fans += 650 * next_lv

	var msg: String = "%s 已完成擴建，升級為「%s」！" % [String(def["name"]), lv_name]
	secretary_msg = msg
	return {"ok": true, "msg": msg, "new_level": next_lv}


func switch_sponsor(sp_id: String) -> Dictionary:
	var target: Dictionary = {}
	for s: Variant in SPONSORS_DEF:
		var sd: Dictionary = s as Dictionary
		if String(sd["id"]) == sp_id:
			target = sd
			break
	if target.is_empty():
		return {"ok": false, "msg": "無效的贊助商。"}
	if String(sponsor.get("id", "")) == sp_id:
		return {"ok": false, "msg": "目前已經與 %s 簽約中。" % String(target["name"])}
	if String(target["min_div"]) == "J1" and division != "J1":
		return {"ok": false, "msg": "%s 僅贊助 J1 聯賽球會，請先成功升班！" % String(target["name"])}

	sponsor = target.duplicate(true)
	var msg: String = "已與「%s」締結新贊助合約！年費 %s，勝場獎金 %s。" % [
		String(sponsor["name"]),
		format_yen(int(sponsor["annual"])),
		format_yen(int(sponsor["win_bonus"])),
	]
	secretary_msg = msg
	return {"ok": true, "msg": msg}


func apply_match_result(
	fix: Dictionary,
	my_goals: int,
	opp_goals: int,
	attendance: int,
	goal_scorers: Array,
	assisters: Array,
	starters_used: Array
) -> Dictionary:
	var target_fix: Dictionary = fix
	var fix_id: int = int(fix.get("id", -1))
	for f: Dictionary in fixtures:
		var fw: int = int(f.get("week", 2 if int(f.get("half", 0)) == 0 else 4))
		var fix_w: int = int(fix.get("week", 2 if int(fix.get("half", 0)) == 0 else 4))
		if (fix_id != -1 and int(f["id"]) == fix_id) or (
			int(f["month"]) == int(fix.get("month", -1)) and fw == fix_w
		):
			target_fix = f
			break

	target_fix["played"] = true
	target_fix["my_goals"] = my_goals
	target_fix["opp_goals"] = opp_goals
	fix["played"] = true
	fix["my_goals"] = my_goals
	fix["opp_goals"] = opp_goals

	var is_cup: bool = bool(target_fix.get("is_cup", false))
	var is_acl: bool = bool(target_fix.get("is_acl", false))
	var is_derby: bool = bool(target_fix.get("is_derby", false))
	var is_home: bool = bool(target_fix.get("is_home", true))
	var result_str: String = "draw"
	if my_goals > opp_goals:
		result_str = "win"
		month_w += 1
	elif my_goals < opp_goals:
		result_str = "loss"
		month_l += 1
	else:
		month_d += 1
	month_gf += my_goals
	month_ga += opp_goals

	# 門票收益與獎金結算 (萬円 — 受地區經濟、宿敵打吡爆場與亞冠盃加成！)
	var reg: Dictionary = get_region_def()
	var reg_ticket_m: float = float(reg.get("ticket_mult", 1.0))
	var reg_sponsor_m: float = float(reg.get("sponsor_mult", 1.0))
	var reg_fan_m: float = float(reg.get("fan_mult", 1.0))
	var reg_growth_b: float = float(reg.get("growth_bonus", 0.0)) + legend_coach_bonus

	var eff_att: int = mini(get_stadium_capacity(), int(round(float(attendance) * (1.40 if (is_derby or is_acl) else 1.0))))
	# 更新球會歷史紀錄 (入場人數、最大勝仗、連勝紀錄)
	if club_records.is_empty():
		_ensure_club_records()
	if eff_att > int(club_records.get("record_attendance", 0)):
		club_records["record_attendance"] = eff_att
	if result_str == "win":
		var ws: int = int(club_records.get("win_streak_cur", 0)) + 1
		club_records["win_streak_cur"] = ws
		if ws > int(club_records.get("win_streak_best", 0)):
			club_records["win_streak_best"] = ws
		var margin: int = my_goals - opp_goals
		if margin > int(club_records.get("biggest_win_margin", 0)):
			club_records["biggest_win_margin"] = margin
			club_records["biggest_win_text"] = "第%d年 %d-%d 勝 %s" % [year, my_goals, opp_goals, String(target_fix.get("opp_name", "對手"))]
	else:
		club_records["win_streak_cur"] = 0
	var gate_rev: int = 0
	if is_home or is_cup:
		var share: float = 0.65 if is_cup else 1.0
		gate_rev = int(round(float(eff_att) * float(ticket_price) * share * reg_ticket_m / 10000.0))
	var win_bonus: int = int(round(float(int(sponsor.get("win_bonus", 350))) * reg_sponsor_m * (2.0 if is_derby else 1.0))) if result_str == "win" else 0
	var cup_prize: int = 0
	var trophy_won: String = ""

	if is_cup:
		if is_acl:
			if result_str == "win":
				cup_prize = 30000
				trophy_won = "第%d年 亞洲冠軍聯賽(ACL)總冠軍" % year
				if not trophies.has(trophy_won):
					trophies.append(trophy_won)
			elif result_str == "draw":
				cup_prize = 9000
		else:
			if result_str == "win":
				cup_prize = 12000
				trophy_won = "第%d年 J聯賽盃冠軍" % year
				if not trophies.has(trophy_won):
					trophies.append(trophy_won)
			elif result_str == "draw":
				cup_prize = 4000

	var total_income: int = gate_rev + win_bonus + cup_prize
	if total_income > 0:
		funds += total_income
	if gate_rev > 0:
		_record_ledger("%s門票收入 (%d人)" % ["打吡主場" if is_derby else "主場", eff_att], gate_rev)
	if win_bonus > 0:
		_record_ledger("%s勝場獎金" % ("宿敵打吡雙倍" if is_derby else "贊助商"), win_bonus)
	if cup_prize > 0:
		_record_ledger("亞洲冠軍聯賽獎金" if is_acl else "J聯賽盃獎金", cup_prize)

	# 球迷增減 (打吡大戰／亞冠盃人氣爆升！)
	var club_lv: int = int(facilities.get("clubhouse", 0))
	var fan_delta: int = 0
	if result_str == "win":
		var extra_f: int = (650 if is_acl else (350 if is_cup else 0)) + (420 if is_derby else 0)
		fan_delta = int(round(float(180 + club_lv * 70 + extra_f) * reg_fan_m))
	elif result_str == "draw":
		fan_delta = int(round(float(45 + club_lv * 15 + (80 if is_derby else 0)) * reg_fan_m))
	else:
		fan_delta = -maxi(0, (120 if is_derby else 85) - club_lv * 20)
	fans = maxi(1000, fans + fan_delta)
	month_fan_delta += fan_delta

	# 解析出場名單、入球者與助攻者 ID
	var used_ids: Array[int] = _extract_player_ids(starters_used)
	if used_ids.is_empty():
		for i: int in range(mini(11, squad.size())):
			var sp: Dictionary = squad[i]
			if int(sp.get("study_left", 0)) == 0 and int(sp.get("loan_left", 0)) == 0 and int(sp.get("injured_left", 0)) == 0:
				used_ids.append(int(sp["id"]))
	var scorer_ids: Array[int] = _extract_player_ids(goal_scorers)
	var assist_ids: Array[int] = _extract_player_ids(assisters)

	for sid: int in scorer_ids:
		var sp: Dictionary = get_player_by_id(sid)
		if not sp.is_empty():
			sp["goals"] = int(sp["goals"]) + 1
			sp["career_goals"] = int(sp.get("career_goals", 0)) + 1
	for aid: int in assist_ids:
		var ap: Dictionary = get_player_by_id(aid)
		if not ap.is_empty():
			ap["assists"] = int(ap["assists"]) + 1
			ap["career_assists"] = int(ap.get("career_assists", 0)) + 1

	# 試合成長、輪換疲勞累積、傷病判定
	var growth_notes: Array[String] = []
	var injury_notes: Array[String] = []
	var turf_lv: int = int(facilities.get("turf", 0))
	var med_lv: int = int(facilities.get("medical", 0))
	var youth_lv: int = int(facilities.get("youth", 0))

	for uid: int in used_ids:
		var p: Dictionary = get_player_by_id(uid)
		if p.is_empty():
			continue
		p["apps"] = int(p["apps"]) + 1
		p["career_apps"] = int(p.get("career_apps", 0)) + 1

		# 真實輪換疲勞壓力 (J1 密集賽程 / 打吡 / 盃賽耗力更大，鼓勵合理輪換！)
		var base_fat_hi: int = 21 if (division == "J1" or is_derby or is_cup) else 18
		var fat_gain: int = randi_range(14, base_fat_hi) - med_lv * 2 - turf_lv
		if press == "high":
			fat_gain += 5
		elif press == "low":
			fat_gain -= 2
		p["fatigue"] = clampi(int(p["fatigue"]) + maxi(6, fat_gain), 0, 100)

		# 狀態變化
		if result_str == "win":
			p["cond"] = clampi(int(p["cond"]) + randi_range(3, 7), 0, 100)
		elif result_str == "loss":
			p["cond"] = clampi(int(p["cond"]) - randi_range(2, 6), 0, 100)

		# 試合成長 (依成長型、年齡、青訓等級、地區育成、名宿光環與勝負加成)
		var g_rate: float = _calc_growth_chance(p, youth_lv) + reg_growth_b
		if result_str == "win":
			g_rate += 0.12
		if randf() < g_rate:
			var st: Array = p["stats"] as Array
			var cp: Array = p["cap"] as Array
			var stat_idx: int = _pick_weighted_stat_for_pos(String(p["pos"]))
			if int(st[stat_idx]) < int(cp[stat_idx]):
				var inc: int = 2 if (bool(p.get("is_edit", false)) and randf() < 0.35) else 1
				st[stat_idx] = mini(int(cp[stat_idx]), int(st[stat_idx]) + inc)
				growth_notes.append("%s 透過實戰獲得成長！" % String(p["name"]))
				for an: String in check_skill_awakenings(p):
					growth_notes.append(an)

		# 高疲勞受傷判定
		if int(p["fatigue"]) >= 78 and int(p["injured_left"]) == 0:
			var inj_chance: float = maxf(0.02, 0.14 - float(turf_lv) * 0.03 - float(med_lv) * 0.03)
			if randf() < inj_chance:
				p["injured_left"] = randi_range(2, 4)
				injury_notes.append("%s 賽後拉傷肌肉，預計休養 %d 個半月。" % [String(p["name"]), int(p["injured_left"])])

	# 正選連攜線成長 (+2~+4，進球助攻組合額外 +2)
	var chem_step: int = 3 if result_str == "win" else 2
	for i: int in range(used_ids.size()):
		var pi: Dictionary = get_player_by_id(used_ids[i])
		if pi.is_empty():
			continue
		var ci: Dictionary = pi["chem"] as Dictionary
		for j: int in range(i + 1, used_ids.size()):
			var pj: Dictionary = get_player_by_id(used_ids[j])
			if pj.is_empty():
				continue
			var cj: Dictionary = pj["chem"] as Dictionary
			var ki: String = str(used_ids[i])
			var kj: String = str(used_ids[j])
			var nxt: int = clampi(int(ci.get(kj, 44)) + chem_step, 0, 100)
			ci[kj] = nxt
			cj[ki] = nxt

	for k: int in range(mini(scorer_ids.size(), assist_ids.size())):
		var s_id: int = scorer_ids[k]
		var a_id: int = assist_ids[k]
		if s_id != a_id:
			var ps: Dictionary = get_player_by_id(s_id)
			var pa: Dictionary = get_player_by_id(a_id)
			if not ps.is_empty() and not pa.is_empty():
				var cs: Dictionary = ps["chem"] as Dictionary
				var ca: Dictionary = pa["chem"] as Dictionary
				var nv: int = clampi(int(cs.get(str(a_id), 45)) + 3, 0, 100)
				cs[str(a_id)] = nv
				ca[str(s_id)] = nv

	# 若為聯賽賽事，更新積分榜並模擬該輪其餘 AI 對賽
	if not is_cup:
		var opp_id: String = String(target_fix.get("opp_id", ""))
		_update_table_row("player", my_goals, opp_goals)
		_update_table_row(opp_id, opp_goals, my_goals)
		_simulate_ai_round(opp_id)

	if trophy_won != "":
		secretary_msg = "★ 恭喜奪得 %s！球會上下歡聲雷動，獎金 %s 已入帳！" % [trophy_won, format_yen(cup_prize)]
	elif result_str == "win":
		secretary_msg = "精彩勝仗！擊敗 %s，球迷熱情持續升溫！" % String(target_fix.get("opp_name", "對手"))
	elif result_str == "draw":
		secretary_msg = "與 %s 握手言和，穩健收穫積分。" % String(target_fix.get("opp_name", "對手"))
	else:
		secretary_msg = "惜敗給 %s，請調整陣型與訓練菜單，下場捲土重來！" % String(target_fix.get("opp_name", "對手"))

	var verdict_txt: String = "★ 勝利！！" if result_str == "win" else ("握手言和" if result_str == "draw" else "遺憾落敗")
	return {
		"result": result_str,
		"verdict": verdict_txt,
		"total_inc": gate_rev + win_bonus + cup_prize,
		"gate_rev": gate_rev,
		"win_bonus": win_bonus,
		"cup_prize": cup_prize,
		"trophy_won": trophy_won,
		"fan_delta": fan_delta,
		"growth_notes": growth_notes,
		"injury_notes": injury_notes,
	}


func advance_half_month() -> Dictionary:
	var toasts: Array[String] = []

	# 若玩家跳過開年續約直接推進超過 1 月第 1 週，自動照價續約避免合約卡死
	if month == 1 and week >= 2 and not pending_renewals.is_empty():
		finish_pending_renewals_auto()
		toasts.append("已自動完成餘下到期球員續約手續。")

	# 若當期有未進行的賽事，自動快速模擬以免賽程停滯
	var cur_fix: Dictionary = get_current_fixture()
	if not cur_fix.is_empty():
		var my_p: int = get_team_power()
		var op_p: int = int(cur_fix.get("opp_power", 55))
		var sim_res: Array = _quick_score_sim(my_p, op_p, bool(cur_fix.get("is_home", true)))
		var att: int = mini(get_stadium_capacity(), int(float(fans) * randf_range(0.85, 1.35)))
		apply_match_result(cur_fix, int(sim_res[0]), int(sim_res[1]), att, [], [], [])
		toasts.append("自動完賽：%s %d-%d %s" % [club_name, int(sim_res[0]), int(sim_res[1]), String(cur_fix["opp_name"])])

	# 半月訓練、疲勞恢復、傷病康復與海外留學倒數
	var gym_lv: int = int(facilities.get("gym", 0))
	var turf_lv: int = int(facilities.get("turf", 0))
	var club_lv: int = int(facilities.get("clubhouse", 0))
	var med_lv: int = int(facilities.get("medical", 0))
	var youth_lv: int = int(facilities.get("youth", 0))

	for p: Dictionary in squad:
		# 海外留學倒數
		if int(p["study_left"]) > 0:
			p["study_left"] = int(p["study_left"]) - 1
			if int(p["study_left"]) <= 0:
				var st: Array = p["stats"] as Array
				var cp: Array = p["cap"] as Array
				var sb: Array = p.get("study_bonus", [0, 0, 0, 0, 0, 0]) as Array
				for k: int in range(6):
					var add_v: int = int(sb[k])
					cp[k] = mini(99, int(cp[k]) + int(add_v / 2))
					st[k] = mini(int(cp[k]), int(st[k]) + add_v)
				var dest_done: String = String(p["study_dest"])
				p["study_dest"] = ""
				p["study_bonus"] = [0, 0, 0, 0, 0, 0]
				p["cond"] = clampi(int(p["cond"]) + 15, 0, 100)
				p["fatigue"] = 10
				toasts.append("★ %s 結束 %s 留學凱旋歸隊！能力大幅覺醒！" % [String(p["name"]), dest_done])
				for an: String in check_skill_awakenings(p):
					toasts.append(an)
			continue

		# 外借練級倒數 (歸隊時大漲實戰能力！)
		if int(p.get("loan_left", 0)) > 0:
			p["loan_left"] = int(p.get("loan_left", 0)) - 1
			if int(p["loan_left"]) <= 0:
				var st_l: Array = p["stats"] as Array
				var cp_l: Array = p["cap"] as Array
				var p_ax: int = _pick_weighted_stat_for_pos(String(p["pos"]))
				for k: int in range(6):
					var inc_l: int = randi_range(3, 5) if (k == p_ax or k == 3) else randi_range(1, 3)
					st_l[k] = mini(int(cp_l[k]), int(st_l[k]) + inc_l)
				var lc_name: String = String(p.get("loan_club", "友會"))
				p["loan_club"] = ""
				p["cond"] = clampi(int(p["cond"]) + 12, 0, 100)
				p["fatigue"] = 12
				toasts.append("★ %s 完成外借【%s】歸隊！正選實戰磨練後能力全面飆升！" % [String(p["name"]), lc_name])
				for an: String in check_skill_awakenings(p):
					toasts.append(an)
			continue

		# 傷兵康復
		if int(p["injured_left"]) > 0:
			var rec_step: int = 2 if (med_lv >= 2 and randf() < 0.40) else 1
			p["injured_left"] = maxi(0, int(p["injured_left"]) - rec_step)
			p["fatigue"] = maxi(0, int(p["fatigue"]) - 18)
			if int(p["injured_left"]) == 0:
				toasts.append("%s 傷癒復出，已重返球隊訓練！" % String(p["name"]))
			continue

		# 深度六角日常訓練＋強度＋個別強化特訓處理（計入教練團與師徒傳承加成！）
		var fc_def: Dictionary = get_staff_member("fitness_coach")
		var hc_def: Dictionary = get_staff_member("head_coach")
		var rec_fat: int = 10 + med_lv * 4 + club_lv * 3 + int(fc_def.get("fat_rec", 2))
		var reg_t: Dictionary = get_region_def()
		var reg_gb: float = float(reg_t.get("growth_bonus", 0.0)) + legend_coach_bonus
		if int(p.get("age", 25)) <= 22:
			reg_gb += float(hc_def.get("youth_bonus", 0.04))
		var mdef: Dictionary = get_training_menu_def(training_menu)
		var idef: Dictionary = TRAINING_INTENSITIES_DEF.get(training_intensity, TRAINING_INTENSITIES_DEF["normal"]) as Dictionary
		var imult: float = float(idef.get("growth_mult", 1.0))
		var ifat_d: int = int(idef.get("fatigue_delta", 0))
		var icond_d: int = int(idef.get("cond_delta", 0))

		if training_menu == "rest":
			p["fatigue"] = maxi(0, int(p["fatigue"]) - (rec_fat + 18))
			p["cond"] = clampi(int(p["cond"]) + randi_range(5, 11), 0, 100)
		else:
			var train_load: int = int(mdef.get("fatigue", 5)) + ifat_d
			var is_focus_p: bool = (int(p["id"]) == training_focus_player_id)
			if is_focus_p:
				train_load += 3
			p["fatigue"] = clampi(int(p["fatigue"]) - rec_fat + maxi(1, train_load), 0, 100)
			if icond_d != 0:
				p["cond"] = clampi(int(p["cond"]) + icond_d, 20, 100)

			var base_g: float = (_calc_growth_chance(p, youth_lv) + float(gym_lv) * 0.06 + float(turf_lv) * 0.03 + reg_gb) * imult
			if is_focus_p:
				base_g += 0.35
			if randf() < base_g:
				var stat_i: int = training_focus_axis if (is_focus_p and randf() < 0.72) else _pick_stat_for_training(training_menu, String(p["pos"]))
				var st_arr: Array = p["stats"] as Array
				var cp_arr: Array = p["cap"] as Array
				if int(st_arr[stat_i]) < int(cp_arr[stat_i]):
					var gain: int = 2 if ((training_intensity == "hard" or is_focus_p) and randf() < 0.28) else 1
					st_arr[stat_i] = mini(int(cp_arr[stat_i]), int(st_arr[stat_i]) + gain)
					if is_focus_p:
						var ax_names: Array[String] = ["進攻", "防守", "體能", "技術", "速度", "戰術"]
						toasts.append("★ 個別特訓突破：%s %s +%d！" % [String(p["name"]), ax_names[stat_i], gain])
					for an: String in check_skill_awakenings(p):
						toasts.append(an)

			# 高強度或過勞訓練有隨機拉傷風險 (醫療室＋體能教練可降低機率)
			if int(p["fatigue"]) >= 72 and int(p["injured_left"]) == 0:
				var fc_inj: float = float(fc_def.get("inj_reduce", 0.008))
				var train_inj_prob: float = clampf((0.065 if training_intensity == "hard" else 0.028) - float(med_lv) * 0.014 - fc_inj, 0.004, 0.09)
				if randf() < train_inj_prob:
					var inj_w: int = randi_range(1, 2)
					p["injured_left"] = inj_w
					p["cond"] = maxi(25, int(p["cond"]) - 14)
					toasts.append("【訓練傷患】%s 操練時肌肉拉傷，需休養 %d 週！" % [String(p["name"]), inj_w])

		# 狀態自然波動
		var cond_val: int = int(p["cond"])
		var drift: int = randi_range(-8, 9)
		if cond_val < 55:
			drift += 3
		elif cond_val > 85:
			drift -= 3
		p["cond"] = clampi(cond_val + drift, 20, 100)

	# 戰術連攜／控球／聯防訓練＋主教練默契加成！
	var hc_chem: int = int(get_staff_member("head_coach").get("chem_bonus", 1))
	var menu_chem_gain: int = int(get_training_menu_def(training_menu).get("chem", 0)) + (1 if hc_chem >= 2 and randf() < 0.55 else 0)
	if menu_chem_gain > 0 and squad.size() >= 2:
		var lim: int = mini(11, squad.size())
		for i: int in range(lim):
			var pi: Dictionary = squad[i]
			var ci: Dictionary = pi["chem"] as Dictionary
			for j: int in range(i + 1, lim):
				var pj: Dictionary = squad[j]
				var cj: Dictionary = pj["chem"] as Dictionary
				var ki: String = str(int(pi["id"]))
				var kj: String = str(int(pj["id"]))
				var nv: int = clampi(int(ci.get(kj, 44)) + menu_chem_gain, 0, 100)
				ci[kj] = nv
				cj[ki] = nv

	# v8.0 更衣室師徒傳承 (老將帶年輕青訓加速成長＋互增默契！)
	for mt_note: String in _tick_mentorships():
		toasts.append(mt_note)

	# v8.0 海外球探遠征倒數與報告回傳！
	var expedition_report: Dictionary = _tick_scout_expedition()
	if not expedition_report.is_empty():
		toasts.append("★ 海外球探遠征凱旋！發現 %d 名海外奇才！" % (expedition_report.get("players", []) as Array).size())

	# 推進日期 (每個月 4 週，雙循環主客場聯賽＋月底秘書總結報告！)
	var year_ended: bool = false
	var year_summary: Dictionary = {}
	var monthly_report: Dictionary = {}
	var incident: Dictionary = {}
	var poach_offer: Dictionary = {}

	weekly_ap = MAX_WEEKLY_AP
	if week < 4:
		week += 1
		half = 0 if week <= 2 else 1
	else:
		var closed_month: int = month
		var closed_year: int = year
		# 每月精品店周邊收益 (亦受地區經濟加成)
		var shop_lv: int = int(facilities.get("shop", 0))
		var reg_m: Dictionary = get_region_def()
		var merch_rev: int = int(round(float(fans) * (0.04 + float(shop_lv) * 0.055) * float(reg_m.get("ticket_mult", 1.0))))
		if merch_rev > 0:
			funds += merch_rev
			_record_ledger("官方周邊月度收益", merch_rev)

		monthly_report = _build_monthly_report(closed_year, closed_month)
		month_w = 0
		month_d = 0
		month_l = 0
		month_gf = 0
		month_ga = 0
		month_income = 0
		month_expense = 0
		month_fan_delta = 0

		week = 1
		half = 0
		month += 1

		if month > 12:
			year_ended = true
			year_summary = _process_year_end()
			toasts.append("第 %d 年賽季圓滿落幕！新球季揭開序幕！" % (year - 1))

	# v8.0 轉會窗 AI 豪門高價挖角 (1月冬窗 / 7月夏窗，或偶發海外豪門正式報價！)
	_poach_cd = maxi(0, _poach_cd - 1)
	var in_window: bool = (month == 1 or month == 7)
	if not year_ended and _poach_cd <= 0 and squad.size() > MIN_SQUAD_SIZE and expedition_report.is_empty():
		var poach_p: float = 0.48 if in_window else 0.08
		if randf() < poach_p:
			poach_offer = roll_transfer_window_poach()
			if not poach_offer.is_empty():
				_poach_cd = randi_range(4, 7)

	# 隨機特別事件 (球會突發事件／傷患危機／贊助邀約／名宿探班等)
	_incident_cd = maxi(0, _incident_cd - 1)
	if not year_ended and poach_offer.is_empty() and expedition_report.is_empty() and _incident_cd <= 0 and randf() < 0.34:
		incident = roll_random_incident()
		_incident_cd = randi_range(2, 4)

	_update_calendar_secretary_msg(year_ended)
	var toast_str: String = " / ".join(toasts)
	return {
		"year_ended": year_ended,
		"year_summary": year_summary,
		"monthly_report": monthly_report,
		"incident": incident,
		"expedition_report": expedition_report,
		"poach_offer": poach_offer,
		"toast": toast_str,
	}


func _build_monthly_report(rep_year: int, rep_month: int) -> Dictionary:
	var matches: int = month_w + month_d + month_l
	var net_val: int = month_income - month_expense
	var cur_rank: int = get_player_rank()
	var grade: String = "B"
	var comment: String = ""
	if matches == 0:
		grade = "A" if net_val >= 0 else "B"
		comment = "今個月無正式賽事，球會專心冬訓同營運調整，財政%s，下個月正式迎戰強敵！" % ("穩健" if net_val >= 0 else "略見支出")
	else:
		var win_rate: float = float(month_w) / float(maxi(1, matches))
		if win_rate >= 0.70 and net_val >= 0:
			grade = "S"
			comment = "老闆太勁啦！今個月戰績同財政雙豐收，全城球迷都為 %s 瘋狂，繼續保持氣勢衝冠！" % club_name
		elif win_rate >= 0.50:
			grade = "A"
			comment = "今個月表現唔錯，積分榜穩居第 %d 位，球員狀態正逐步上揚！" % cur_rank
		elif month_l >= month_w + 2:
			grade = "C"
			comment = "今個月戰績有啲吃力，建議返練習場微調陣型同加強針對性特訓，下月反彈！"
		else:
			grade = "B"
			comment = "今個月戰績平穩，目前排聯賽第 %d 位，不妨留意球探名單補強關鍵位置。" % cur_rank
	return {
		"year": rep_year,
		"month": rep_month,
		"w": month_w,
		"d": month_d,
		"l": month_l,
		"gf": month_gf,
		"ga": month_ga,
		"matches": matches,
		"income": month_income,
		"expense": month_expense,
		"net": net_val,
		"funds": funds,
		"fans": fans,
		"fan_delta": month_fan_delta,
		"rank": cur_rank,
		"team_count": league_table.size(),
		"division": division,
		"grade": grade,
		"comment": comment,
	}


func roll_random_incident() -> Dictionary:
	var star_p: Dictionary = squad[0] if not squad.is_empty() else {}
	var star_ovr: int = -1
	var young_p: Dictionary = star_p
	for sp: Dictionary in squad:
		if int(sp.get("study_left", 0)) > 0:
			continue
		var ov: int = calc_overall(sp)
		if ov > star_ovr:
			star_ovr = ov
			star_p = sp
		if int(sp.get("age", 25)) <= 23 and int(sp.get("injured_left", 0)) == 0:
			young_p = sp
	var star_name: String = String(star_p.get("name", "球隊核心"))
	var star_id: int = int(star_p.get("id", -1))
	var young_name: String = String(young_p.get("name", star_name))
	var young_id: int = int(young_p.get("id", star_id))

	var pool: Array[Dictionary] = [
		{
			"id": "flu_outbreak",
			"tag": "【突發傷患危機】",
			"accent": "#e04850",
			"title": "更衣室爆發季節性流感！",
			"desc": "秘書緊急匯報：練習場有幾名球員開始發燒咳嗽，若果唔即刻隔離消毒，主力好大機會缺陣未來兩週賽事！",
			"choice_a": "聘醫療隊全面隔離消毒 (-¥1,200萬｜零傷患＋狀態回復)",
			"choice_b": "節省開支自然休養 (免費｜隨機1-2名主力缺陣2週)",
			"target_id": star_id,
		},
		{
			"id": "sponsor_tv_ad",
			"tag": "【商業贊助邀約】",
			"accent": "#f2be42",
			"title": "電視台誠邀拍攝黃金時段廣告！",
			"desc": "本地人氣飲料品牌睇中我哋王牌【%s】，出價 ¥2,800萬 邀請拍熱血足球廣告，但拍攝會令主力消耗少少體力。" % star_name,
			"choice_a": "答應拍攝 (+¥2,800萬｜球迷 +500｜主力疲勞 +12)",
			"choice_b": "婉拒專心備戰 (全隊狀態 +7｜正選連攜 +2)",
			"target_id": star_id,
		},
		{
			"id": "rainstorm_pitch",
			"tag": "【場地突發事故】",
			"accent": "#4aa8ff",
			"title": "特大暴雨令訓練場草皮積水！",
			"desc": "連續幾日黑雨令主場及訓練場草皮嚴重積水，工程師警告照常操練容易令球員扭傷腳踝。",
			"choice_a": "緊急搶修排水系統 (-¥1,500萬｜草皮保養完善＋防傷)",
			"choice_b": "克服環境照常雨戰操練 (免費｜全隊體能微升但有輕傷風險)",
			"target_id": young_id,
		},
		{
			"id": "youth_prodigy",
			"tag": "【街頭球探奇遇】",
			"accent": "#34d685",
			"title": "神秘天才少年現身練習場試腳！",
			"desc": "球探喺街場發掘到一名 18 歲超有靈氣嘅街頭波王，佢主動提出免費參加試訓，老闆點決定？",
			"choice_a": "立即簽入青訓一隊 (免費簽入18歲高潛新星／陣滿則獎金)",
			"choice_b": "推薦畀地區足總換取培訓津貼 (+¥1,000萬｜球迷 +300)",
			"target_id": -1,
		},
		{
			"id": "locker_tension",
			"tag": "【更衣室突發事件】",
			"accent": "#e87842",
			"title": "正選同後備球員因上陣時間鬧意見！",
			"desc": "更衣室氣氛有啲繃緊，幾名後備球員不滿出場機會太少，同主力產生口角，必須由老闆親自拍板處理。",
			"choice_a": "請全隊食慶功燒肉聚餐 (-¥800萬｜全隊連攜 +4｜狀態 +9)",
			"choice_b": "鐵腕罰款嚴明軍紀 (+¥500萬｜連攜 -2｜紀律維持)",
			"target_id": star_id,
		},
		{
			"id": "foreign_legend_visit",
			"tag": "【名宿驚喜探班】",
			"accent": "#ffd14a",
			"title": "世界級傳奇名宿突訪球會！",
			"desc": "一位曾經捧起世界盃嘅傳奇球星剛好到訪本地，主動提出願意指導【%s】同年輕球員射門同盤扭心得！" % club_name,
			"choice_a": "重金安排閉門名宿特訓 (-¥1,800萬｜3名球員能力 +2 兼有機會覺醒)",
			"choice_b": "舉辦公開簽名見面會 (+¥1,200萬｜球迷 +900)",
			"target_id": star_id,
		},
		{
			"id": "mega_offer",
			"tag": "【海外豪門關注】",
			"accent": "#a67cff",
			"title": "歐洲球會睇中我哋王牌【%s】！" % star_name,
			"desc": "歐洲球探連日現場觀察【%s】，並透過經理人提出高額商業肖像及交流合作費，球會內外議論紛紛。" % star_name,
			"choice_a": "高調宣布非賣品留隊 (王牌狀態 +15｜球迷 +600)",
			"choice_b": "接受海外商業肖像合作 (+¥3,500萬｜王牌疲勞 +10)",
			"target_id": star_id,
		},
		{
			"id": "derby_fever",
			"tag": "【全城足球熱潮】",
			"accent": "#32c8ff",
			"title": "街坊商會發起全城應援巡遊！",
			"desc": "【%s】當地商會同球迷會想合辦大型嘉年華為球隊打氣，電視台同報紙都會大幅報道！" % hometown,
			"choice_a": "球會贊助派發紀念頸巾 (-¥1,000萬｜球迷 +1,300｜全隊狀態 +8)",
			"choice_b": "順勢推出限量版主場波衫 (+¥2,400萬｜球迷 +350)",
			"target_id": -1,
		},
		{
			"id": "training_breakthrough",
			"tag": "【特訓靈感爆發】",
			"accent": "#46e08a",
			"title": "【%s】深夜主動留低加操！" % young_name,
			"desc": "秘書巡視練習場時發現【%s】喺射燈下瘋狂練波，好似搵到突破樽頸嘅訣竅，但連續加操亦會增加疲勞。" % young_name,
			"choice_a": "安排教練陪同強化特訓 (該球員兩項能力 +2｜疲勞 +10)",
			"choice_b": "勸返去休息保護身體 (疲勞歸零｜狀態直上 100%)",
			"target_id": young_id,
		},
		{
			"id": "referee_seminar",
			"tag": "【足總高強度友賽】",
			"accent": "#6ec2ff",
			"title": "外隊突邀進行閉門熱身友賽！",
			"desc": "一支海外勁旅途經本地，誠邀我哋踢一場高強度閉門熱身賽，實戰經驗極之寶貴，但亦有可能擦傷碰撞。",
			"choice_a": "接受挑戰以賽代練 (全隊戰術/速度成長＋連攜 +3｜微風險輕傷)",
			"choice_b": "改為錄影戰術分析課 (全隊疲勞 -14｜狀態 +6)",
			"target_id": star_id,
		},
	]
	return pool[randi() % pool.size()]


func resolve_incident(inc: Dictionary, choice_idx: int) -> Dictionary:
	var inc_id: String = String(inc.get("id", ""))
	var tid: int = int(inc.get("target_id", -1))
	var target_p: Dictionary = {}
	for sp: Dictionary in squad:
		if int(sp.get("id", -1)) == tid:
			target_p = sp
			break
	if target_p.is_empty() and not squad.is_empty():
		target_p = squad[0]

	var summary: String = ""
	var headline: String = String(inc.get("title", "球會事件"))
	var is_positive: bool = true

	match inc_id:
		"flu_outbreak":
			if choice_idx == 0:
				var cost: int = mini(funds, 1200)
				funds -= cost
				_record_ledger("特別事件：醫療隊隔離消毒", -cost)
				for sp: Dictionary in squad:
					sp["fatigue"] = maxi(0, int(sp["fatigue"]) - 8)
					sp["cond"] = clampi(int(sp["cond"]) + 5, 20, 100)
				summary = "醫療隊迅速控制疫情，全隊零人感染，狀態反而回升！"
			else:
				var affected: Array[String] = []
				var candidates: Array[Dictionary] = []
				for sp: Dictionary in squad:
					if int(sp["injured_left"]) == 0 and int(sp["study_left"]) == 0:
						candidates.append(sp)
				candidates.shuffle()
				var cnt: int = mini(randi_range(1, 2), candidates.size())
				for i: int in range(cnt):
					candidates[i]["injured_left"] = 2
					candidates[i]["cond"] = maxi(25, int(candidates[i]["cond"]) - 18)
					affected.append(String(candidates[i]["name"]))
				is_positive = false
				summary = "流感喺更衣室蔓延！%s 需要隔離休養 2 週。" % ("、".join(affected) if not affected.is_empty() else "後備球員")

		"sponsor_tv_ad":
			if choice_idx == 0:
				funds += 2800
				fans += 500
				month_fan_delta += 500
				_record_ledger("特別事件：電視廣告代言費", 2800)
				if not target_p.is_empty():
					target_p["fatigue"] = mini(100, int(target_p["fatigue"]) + 12)
				summary = "廣告播出後全城熱議！進帳 ¥2,800萬，新增 500 名球迷！"
			else:
				for sp: Dictionary in squad:
					sp["cond"] = clampi(int(sp["cond"]) + 7, 20, 100)
				_boost_starter_chemistry(2)
				summary = "球員感受你以足球為先嘅態度，全隊狀態 +7、正選連攜提升！"

		"rainstorm_pitch":
			if choice_idx == 0:
				var cost2: int = mini(funds, 1500)
				funds -= cost2
				_record_ledger("特別事件：緊急搶修排水草皮", -cost2)
				for sp: Dictionary in squad:
					sp["cond"] = clampi(int(sp["cond"]) + 4, 20, 100)
				summary = "草皮排水系統迅速復原，球員喺頂級草地安心備戰！"
			else:
				for sp: Dictionary in squad:
					var st: Array = sp["stats"] as Array
					var cp: Array = sp["cap"] as Array
					if int(st[2]) < int(cp[2]) and randf() < 0.35:
						st[2] = mini(int(cp[2]), int(st[2]) + 1)
				if not target_p.is_empty() and randf() < 0.45 and int(target_p["injured_left"]) == 0:
					target_p["injured_left"] = 1
					is_positive = false
					summary = "大雨下操練鍛鍊出頑強體能，但 %s 唔小心滑倒拉傷，需休養 1 週！" % String(target_p["name"])
				else:
					summary = "全隊冒雨苦練展現鐵血意志，多名球員體能獲得成長，幸運避過傷患！"

		"youth_prodigy":
			if choice_idx == 0:
				if squad.size() < MAX_SQUAD_SIZE:
					var pos_choices: Array[String] = ["FW", "MF", "DF"]
					var rpos: String = pos_choices[randi() % pos_choices.size()]
					var first_names: Array[String] = ["林", "陳", "張", "黃", "李", "中村", "佐伯", "森田"]
					var last_names: Array[String] = ["天翔", "逸風", "駿朗", "星海", "翔太", "耀陽", "健一", "浩然"]
					var pname: String = first_names[randi() % first_names.size()] + last_names[randi() % last_names.size()]
					var base_st: Array = [62, 34, 60, 64, 68, 56] if rpos == "FW" else ([56, 52, 60, 66, 62, 60] if rpos == "MF" else [40, 64, 62, 50, 60, 58])
					var base_cp: Array = [90, 54, 84, 88, 92, 82] if rpos == "FW" else ([82, 76, 86, 92, 86, 88] if rpos == "MF" else [62, 90, 88, 74, 84, 86])
					var newbie: Dictionary = _create_player_dict(
						pname, rpos, "香港", 18, "早熟", "天才", "街場奇才",
						base_st, base_cp, 520, 3, false, 0, 2
					)
					squad.append(newbie)
					_init_player_chemistry_for_new(newbie)
					summary = "★ 執到寶！18 歲街場奇才【%s (%s)】正式免費加盟一隊，潛力直逼頂級球星！" % [pname, rpos]
				else:
					funds += 1500
					_record_ledger("特別事件：青訓奇才推薦獎金", 1500)
					summary = "一隊名單已滿，但你成功推薦該天才少年，獲發 ¥1,500萬 培育獎金！"
			else:
				funds += 1000
				fans += 300
				month_fan_delta += 300
				_record_ledger("特別事件：地區青訓津貼", 1000)
				summary = "球會獲地區足總嘉許，進帳 ¥1,000萬 津貼兼新增 300 名球迷！"

		"locker_tension":
			if choice_idx == 0:
				var cost3: int = mini(funds, 800)
				funds -= cost3
				_record_ledger("特別事件：全隊燒肉聚餐", -cost3)
				_boost_starter_chemistry(4)
				for sp: Dictionary in squad:
					sp["cond"] = clampi(int(sp["cond"]) + 9, 20, 100)
				summary = "一餐燒肉冰釋前嫌！全隊笑聲不斷，連攜 +4、狀態大幅飆升！"
			else:
				funds += 500
				_record_ledger("特別事件：隊內紀律罰款", 500)
				_boost_starter_chemistry(-2)
				is_positive = false
				summary = "你嚴厲整頓更衣室紀律，收繳 ¥500萬 罰款，但短期內球員連攜微跌。"

		"foreign_legend_visit":
			if choice_idx == 0:
				var cost4: int = mini(funds, 1800)
				funds -= cost4
				_record_ledger("特別事件：世界級名宿閉門特訓", -cost4)
				var pick_pool: Array[Dictionary] = squad.duplicate()
				pick_pool.shuffle()
				var boosted: Array[String] = []
				var awakens: Array[String] = []
				for i: int in range(mini(3, pick_pool.size())):
					var pp: Dictionary = pick_pool[i]
					var st: Array = pp["stats"] as Array
					var cp: Array = pp["cap"] as Array
					var ax: int = _pick_weighted_stat_for_pos(String(pp["pos"]))
					st[ax] = mini(int(cp[ax]), int(st[ax]) + 2)
					st[3] = mini(int(cp[3]), int(st[3]) + 1)
					boosted.append(String(pp["name"]))
					for an: String in check_skill_awakenings(pp):
						awakens.append(an)
				summary = "名宿親授秘技！%s 能力即時飛躍！%s" % ["、".join(boosted), (" " + " ".join(awakens)) if not awakens.is_empty() else ""]
			else:
				funds += 1200
				fans += 900
				month_fan_delta += 900
				_record_ledger("特別事件：名宿見面會周邊收益", 1200)
				summary = "見面會逼爆主場廣場！進帳 ¥1,200萬，狂吸 900 名新球迷！"

		"mega_offer":
			if choice_idx == 0:
				fans += 600
				month_fan_delta += 600
				if not target_p.is_empty():
					target_p["cond"] = clampi(int(target_p["cond"]) + 15, 20, 100)
				summary = "球會強硬宣告【%s】係非賣品！王牌深受感動狀態飆升，球迷 +600！" % String(target_p.get("name", "王牌"))
			else:
				funds += 3500
				_record_ledger("特別事件：海外球會肖像合作費", 3500)
				if not target_p.is_empty():
					target_p["fatigue"] = mini(100, int(target_p["fatigue"]) + 10)
				summary = "順利簽訂海外商業肖像合作協議，球會大賺 ¥3,500萬 營運資金！"

		"derby_fever":
			if choice_idx == 0:
				var cost5: int = mini(funds, 1000)
				funds -= cost5
				_record_ledger("特別事件：全城球迷應援嘉年華", -cost5)
				fans += 1300
				month_fan_delta += 1300
				for sp: Dictionary in squad:
					sp["cond"] = clampi(int(sp["cond"]) + 8, 20, 100)
				summary = "全城變成球會應援海！狂增 1,300 名鐵桿球迷，全隊士氣爆燈！"
			else:
				funds += 2400
				fans += 350
				month_fan_delta += 350
				_record_ledger("特別事件：限量主場波衫熱賣", 2400)
				summary = "限量版波衫開賣即秒殺！進帳 ¥2,400萬，新增 350 名球迷！"

		"training_breakthrough":
			if choice_idx == 0 and not target_p.is_empty():
				var st_b: Array = target_p["stats"] as Array
				var cp_b: Array = target_p["cap"] as Array
				var a1: int = _pick_weighted_stat_for_pos(String(target_p["pos"]))
				var a2: int = (a1 + 3) % 6
				st_b[a1] = mini(int(cp_b[a1]), int(st_b[a1]) + 2)
				st_b[a2] = mini(int(cp_b[a2]), int(st_b[a2]) + 2)
				target_p["fatigue"] = mini(100, int(target_p["fatigue"]) + 10)
				var aw_list: Array[String] = check_skill_awakenings(target_p)
				summary = "【%s】成功突破樽頸，兩項核心能力 +2！%s" % [String(target_p["name"]), (" " + " ".join(aw_list)) if not aw_list.is_empty() else ""]
			elif not target_p.is_empty():
				target_p["fatigue"] = 0
				target_p["cond"] = 100
				summary = "【%s】聽從老闆建議充分休息，疲勞歸零、狀態直達巔峰 100%！" % String(target_p["name"])

		"referee_seminar":
			if choice_idx == 0:
				_boost_starter_chemistry(3)
				for i: int in range(mini(11, squad.size())):
					var pp: Dictionary = squad[i]
					var st: Array = pp["stats"] as Array
					var cp: Array = pp["cap"] as Array
					if randf() < 0.45 and int(st[5]) < int(cp[5]):
						st[5] = mini(int(cp[5]), int(st[5]) + 1)
					if randf() < 0.35 and int(st[4]) < int(cp[4]):
						st[4] = mini(int(cp[4]), int(st[4]) + 1)
				if not target_p.is_empty() and randf() < 0.28 and int(target_p["injured_left"]) == 0:
					target_p["injured_left"] = 1
					is_positive = false
					summary = "熱身賽打出超高水準，全隊連攜 +3 及戰術成長，可惜 %s 碰撞輕傷休養 1 週。" % String(target_p["name"])
				else:
					summary = "高強度熱身賽大獲成功！全隊連攜 +3，多名主力戰術與速度同步提升！"
			else:
				for sp: Dictionary in squad:
					sp["fatigue"] = maxi(0, int(sp["fatigue"]) - 14)
					sp["cond"] = clampi(int(sp["cond"]) + 6, 20, 100)
				summary = "戰術講座輕鬆充實，全隊疲勞大幅下降 -14，狀態明顯回勇！"

	if summary == "":
		summary = "事件已妥善處理，球會運作如常。"
	secretary_msg = summary
	return {
		"title": headline,
		"summary": summary,
		"positive": is_positive,
	}


func _boost_starter_chemistry(delta: int) -> void:
	if squad.size() < 2:
		return
	var lim: int = mini(11, squad.size())
	for i: int in range(lim):
		var pi: Dictionary = squad[i]
		var ci: Dictionary = pi["chem"] as Dictionary
		for j: int in range(i + 1, lim):
			var pj: Dictionary = squad[j]
			var cj: Dictionary = pj["chem"] as Dictionary
			var ki: String = str(int(pi["id"]))
			var kj: String = str(int(pj["id"]))
			var nv: int = clampi(int(ci.get(kj, 44)) + delta, 0, 100)
			ci[kj] = nv
			cj[ki] = nv


func _init_player_chemistry_for_new(new_p: Dictionary) -> void:
	var nid: String = str(int(new_p["id"]))
	var nchem: Dictionary = new_p.get("chem", {}) as Dictionary
	for op: Dictionary in squad:
		var oid: String = str(int(op["id"]))
		if oid == nid:
			continue
		var base_c: int = randi_range(38, 56)
		nchem[oid] = base_c
		var ochem: Dictionary = op.get("chem", {}) as Dictionary
		ochem[nid] = base_c
	new_p["chem"] = nchem


func _process_year_end() -> Dictionary:
	var finished_year: int = year
	var old_div: String = division
	var final_rank: int = get_player_rank()
	var promoted: bool = false
	var relegated: bool = false
	var champion: bool = false
	var prize: int = 0

	if old_div == "J2":
		if final_rank == 1:
			champion = true
			promoted = true
			division = "J1"
			prize = 15000
			var tr: String = "第%d年 J2聯賽冠軍" % finished_year
			if not trophies.has(tr):
				trophies.append(tr)
		elif final_rank == 2:
			promoted = true
			division = "J1"
			prize = 8000
		elif final_rank <= 5:
			prize = 4000
		else:
			prize = 2000
	else:
		if final_rank == 1:
			champion = true
			prize = 40000
			acl_qualified = true
			var tr1: String = "第%d年 J1聯賽冠軍" % finished_year
			if not trophies.has(tr1):
				trophies.append(tr1)
		elif final_rank == 2:
			prize = 22000
		elif final_rank == 3:
			prize = 15000
		elif final_rank >= 15:
			relegated = true
			division = "J2"
			acl_qualified = false
			prize = 3000
			if String(sponsor.get("min_div", "J2")) == "J1":
				sponsor = (SPONSORS_DEF[0] as Dictionary).duplicate(true)
		else:
			prize = 7000

	var reg_ye: Dictionary = get_region_def()
	var sponsor_income: int = int(round(float(int(sponsor.get("annual", 14000))) * float(reg_ye.get("sponsor_mult", 1.0))))
	var scout_fee: int = int((SCOUTS_DEF[clampi(scout_level - 1, 0, 2)] as Dictionary)["annual_fee"])
	var staff_sal: int = get_staff_total_annual_salary()
	var club_ops: int = 1500
	funds += prize + sponsor_income - scout_fee - staff_sal - club_ops

	if prize > 0:
		_record_ledger("第%d年聯賽排名獎金 (第%d名)" % [finished_year, final_rank], prize)
	_record_ledger("年度贊助商結算：%s" % String(sponsor.get("name", "")), sponsor_income)
	_record_ledger("年度教練團與球探營運費", -(scout_fee + staff_sal + club_ops))

	# 找出隊內金靴與助攻王並寫入多年度球會歷史紀錄！
	var top_name: String = "無"
	var top_goals: int = -1
	var ast_name: String = "無"
	var top_ast: int = -1
	for sp: Dictionary in squad:
		var g: int = int(sp["goals"])
		if g > top_goals:
			top_goals = g
			top_name = "%s (%d球)" % [String(sp["name"]), g]
		var a_cnt: int = int(sp.get("assists", 0))
		if a_cnt > top_ast:
			top_ast = a_cnt
			ast_name = "%s (%d助)" % [String(sp["name"]), a_cnt]

	var my_row: Dictionary = {}
	for tr_row: Dictionary in league_table:
		if String(tr_row.get("id", "")) == "player" or bool(tr_row.get("is_player", false)):
			my_row = tr_row
			break
	var yr_trophies: Array[String] = []
	var yr_prefix: String = "第%d年" % finished_year
	for t_str: String in trophies:
		if t_str.begins_with(yr_prefix):
			yr_trophies.append(t_str.replace(yr_prefix + " ", ""))
	season_history.append({
		"year": finished_year,
		"division": old_div,
		"rank": final_rank,
		"w": int(my_row.get("w", 0)),
		"d": int(my_row.get("d", 0)),
		"l": int(my_row.get("l", 0)),
		"gf": int(my_row.get("gf", 0)),
		"ga": int(my_row.get("ga", 0)),
		"pts": int(my_row.get("pts", 0)),
		"top_scorer": top_name,
		"top_assister": ast_name,
		"trophies": "、".join(yr_trophies) if not yr_trophies.is_empty() else "—",
	})

	# 球員增長一歲、超晚成上限突破、老將掛靴退役（入選球會名人堂！）、收集開年到期續約名單！
	var renewal_cost: int = 0
	var retired: Array[String] = []
	var breakthrough_notes: Array[String] = []
	pending_renewals.clear()

	for i: int in range(squad.size() - 1, -1, -1):
		var p: Dictionary = squad[i]
		var s_goals: int = int(p.get("goals", 0))
		var s_apps: int = int(p.get("apps", 0))
		p["age"] = int(p["age"]) + 1
		p["goals"] = 0
		p["assists"] = 0
		p["apps"] = 0

		# 超晚成「大器晚成・潛力突破」(25..28歲突然突破上限！)
		if String(p.get("growth", "普通")) == "超晚成" and int(p["age"]) >= 25 and int(p["age"]) <= 28 and randf() < 0.38:
			var cp_u: Array = p["cap"] as Array
			var a1: int = _pick_weighted_stat_for_pos(String(p["pos"]))
			var a2: int = (a1 + 3) % 6
			cp_u[a1] = mini(99, int(cp_u[a1]) + randi_range(3, 4))
			cp_u[a2] = mini(99, int(cp_u[a2]) + randi_range(2, 4))
			breakthrough_notes.append("★ 超晚成覺醒：%s 潛力上限突破！" % String(p["name"]))

		# 高齡衰退
		var decline_age: int = 36 if String(p["growth"]) == "超晚成" else 33
		if int(p["age"]) >= decline_age:
			var st: Array = p["stats"] as Array
			for k: int in range(6):
				if randf() < 0.45:
					st[k] = maxi(20, int(st[k]) - randi_range(1, 2))

		# 36 歲以上有機率光榮掛靴退役 (保持陣容不少於 MIN_SQUAD_SIZE) 並入選球會名人堂！
		if int(p["age"]) >= 36 and squad.size() > MIN_SQUAD_SIZE and not bool(p.get("is_edit", false)):
			if randf() < (0.55 if int(p["age"]) >= 38 else 0.28):
				retired.append(String(p["name"]))
				_induct_hall_of_fame(p, finished_year, i + 1)
				legend_coach_bonus = minf(0.15, legend_coach_bonus + 0.03)
				fans += 450
				var rem_id: String = str(int(p["id"]))
				squad.remove_at(i)
				for op: Dictionary in squad:
					var och: Dictionary = op.get("chem", {}) as Dictionary
					if och.has(rem_id):
						och.erase(rem_id)
				continue

		p["contract_years"] = int(p["contract_years"]) - 1
		if int(p["contract_years"]) <= 0:
			p["contract_years"] = 0
			var ask_sal: int = calc_renewal_ask(p, s_goals, s_apps)
			pending_renewals.append({
				"id": int(p["id"]),
				"name": String(p["name"]),
				"pos": String(p["pos"]),
				"age": int(p["age"]),
				"ovr": calc_overall(p),
				"old_salary": int(p["salary"]),
				"ask_salary": ask_sal,
				"goals": s_goals,
				"apps": s_apps,
			})

	# 若首年尾冇人啱啱到期，挑選 3 名合約僅餘 1 年嘅主力提早進入開年續約談判，保證每年都有真實續約體驗！
	if pending_renewals.is_empty():
		var cands: Array[Dictionary] = []
		for sp_c: Dictionary in squad:
			if int(sp_c.get("contract_years", 2)) <= 1:
				cands.append(sp_c)
		cands.shuffle()
		for k_i: int in range(mini(3, cands.size())):
			var cp_r: Dictionary = cands[k_i]
			cp_r["contract_years"] = 0
			pending_renewals.append({
				"id": int(cp_r["id"]),
				"name": String(cp_r["name"]),
				"pos": String(cp_r["pos"]),
				"age": int(cp_r["age"]),
				"ovr": calc_overall(cp_r),
				"old_salary": int(cp_r["salary"]),
				"ask_salary": calc_renewal_ask(cp_r, 0, 10),
				"goals": 0,
				"apps": 10,
			})

	year += 1
	month = 1
	week = 1
	half = 0
	weekly_ap = MAX_WEEKLY_AP
	camp_done_month = 0
	pending_sponsor_pick = true
	_build_season_schedule()
	refresh_scout_list(false)
	refresh_youth_pool()

	return {
		"year": finished_year,
		"division": old_div,
		"new_division": division,
		"rank": final_rank,
		"promoted": promoted,
		"relegated": relegated,
		"champion": champion,
		"acl_qualified": acl_qualified,
		"prize": prize,
		"sponsor_income": sponsor_income,
		"renewal_cost": renewal_cost,
		"pending_renewals_count": pending_renewals.size(),
		"retired": retired,
		"notes": breakthrough_notes,
		"top_scorer": top_name,
	}


func _build_season_schedule() -> void:
	league_table.clear()
	fixtures.clear()

	league_table.append({
		"id": "player",
		"name": club_name,
		"is_player": true,
		"power": get_team_power(),
		"played": 0,
		"w": 0,
		"d": 0,
		"l": 0,
		"gf": 0,
		"ga": 0,
		"pts": 0,
	})

	var rivals_src: Array = J1_CLUBS if division == "J1" else J2_CLUBS
	var rivals: Array[Dictionary] = []
	for item: Variant in rivals_src:
		var r: Dictionary = item as Dictionary
		var row: Dictionary = {
			"id": String(r["id"]),
			"name": String(r["name"]),
			"is_player": false,
			"power": int(r["power"]) + randi_range(-2, 2),
			"played": 0,
			"w": 0,
			"d": 0,
			"l": 0,
			"gf": 0,
			"ga": 0,
			"pts": 0,
		}
		league_table.append(row)
		rivals.append(row)

	# 選定同組別宿敵打吡對手 (Rival Derby：入場爆棚＋雙倍勝場獎金！)
	if not rivals.is_empty():
		var rv_pick: Dictionary = rivals[absi(region_id.hash() + year) % rivals.size()]
		rival_club_id = String(rv_pick["id"])
		rival_club_name = String(rv_pick["name"])

	# 真實雙循環主客場制：同級每支球隊均對賽主場及作客各一次！
	# J2 (11 支對手 -> 22 輪雙循環)；J1 (15 支對手 -> 30 輪雙循環)，9月W4 預留 J聯賽盃、11月W2 預留亞冠盃！
	var league_slots: Array = []
	if division == "J1":
		league_slots = [
			[2, 2], [2, 3], [2, 4], [3, 1], [3, 3], [3, 4],
			[4, 1], [4, 3], [4, 4], [5, 1], [5, 3], [5, 4],
			[6, 1], [6, 3], [6, 4], [7, 2], [7, 4], [8, 1],
			[8, 3], [8, 4], [9, 1], [9, 2], [9, 3], [10, 1],
			[10, 3], [10, 4], [11, 1], [11, 3], [11, 4], [12, 2],
		]
	else:
		league_slots = [
			[2, 2], [2, 4], [3, 2], [3, 4], [4, 2], [4, 4],
			[5, 2], [5, 4], [6, 1], [6, 3], [7, 2], [7, 4],
			[8, 2], [8, 4], [9, 1], [9, 3], [10, 2], [10, 4],
			[11, 1], [11, 3], [12, 1], [12, 3],
		]

	var shuffled: Array[Dictionary] = rivals.duplicate()
	shuffled.shuffle()
	var comp_label: String = "J1聯賽" if division == "J1" else "J2聯賽"
	var n_rivals: int = shuffled.size()
	var total_rounds: int = mini(league_slots.size(), n_rivals * 2)

	for i: int in range(total_rounds):
		var slot: Array = league_slots[i] as Array
		var m_s: int = int(slot[0])
		var w_s: int = int(slot[1])
		var is_second_leg: bool = (i >= n_rivals)
		var r_idx: int = i % n_rivals
		var opp: Dictionary = shuffled[r_idx]
		var first_leg_home: bool = (r_idx % 2 == 0)
		var is_home_match: bool = (not first_leg_home) if is_second_leg else first_leg_home
		var oid: String = String(opp["id"])
		var is_derby: bool = (oid == rival_club_id)
		fixtures.append({
			"id": _next_fixture_id,
			"month": m_s,
			"week": w_s,
			"half": 0 if w_s <= 2 else 1,
			"round_no": i + 1,
			"leg": 2 if is_second_leg else 1,
			"opp_id": oid,
			"opp_name": String(opp["name"]),
			"opp_power": int(opp["power"]) + (2 if is_derby else 0),
			"is_home": is_home_match,
			"comp": ("%s【宿敵打吡】" % comp_label) if is_derby else comp_label,
			"is_cup": false,
			"is_acl": false,
			"is_derby": is_derby,
			"played": false,
			"my_goals": 0,
			"opp_goals": 0,
		})
		_next_fixture_id += 1

	# 9 月第4週：J聯賽盃決賽 (迎戰 J1 強豪)
	var cup_boss: Dictionary = J1_CLUBS[randi() % 5] as Dictionary
	fixtures.append({
		"id": _next_fixture_id,
		"month": 9,
		"week": 4,
		"half": 1,
		"round_no": 0,
		"leg": 1,
		"opp_id": String(cup_boss["id"]),
		"opp_name": String(cup_boss["name"]),
		"opp_power": int(cup_boss["power"]) - (4 if division == "J2" else 0),
		"is_home": true,
		"comp": "J聯賽盃",
		"is_cup": true,
		"is_acl": false,
		"is_derby": false,
		"played": false,
		"my_goals": 0,
		"opp_goals": 0,
	})
	_next_fixture_id += 1

	# 若已奪得 J1 聯賽冠軍：11 月第2週解鎖【亞洲冠軍聯賽 (ACL) 決戰】！
	if acl_qualified:
		var acl_bosses: Array = [
			{"id": "acl_hilal", "name": "利雅得新月", "power": 84},
			{"id": "acl_jeonbuk", "name": "全北現代", "power": 80},
			{"id": "acl_ulsan", "name": "蔚山HD", "power": 81},
			{"id": "acl_shanghai", "name": "上海海港", "power": 79},
		]
		var ab: Dictionary = acl_bosses[randi() % acl_bosses.size()] as Dictionary
		fixtures.append({
			"id": _next_fixture_id,
			"month": 11,
			"week": 2,
			"half": 0,
			"round_no": 0,
			"leg": 1,
			"opp_id": String(ab["id"]),
			"opp_name": String(ab["name"]),
			"opp_power": int(ab["power"]),
			"is_home": true,
			"comp": "亞洲冠軍聯賽(ACL)",
			"is_cup": true,
			"is_acl": true,
			"is_derby": false,
			"played": false,
			"my_goals": 0,
			"opp_goals": 0,
		})
		_next_fixture_id += 1

	fixtures.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ta: int = int(a["month"]) * 4 + int(a.get("week", 2))
		var tb: int = int(b["month"]) * 4 + int(b.get("week", 2))
		return ta < tb
	)


# ==============================================================================
# v7.0 青訓營選拔、主動賣人、外借練級、開年贊助商簽約與到期續約談判系統
# ==============================================================================
func refresh_youth_pool() -> void:
	youth_pool.clear()
	var y_lv: int = int(facilities.get("youth", 0))
	var cnt: int = 3 + mini(2, y_lv)
	var fam: Array[String] = ["陳", "林", "黃", "張", "李", "梁", "何", "高橋", "佐藤", "田中", "鈴木", "小林"]
	var giv: Array[String] = ["俊熙", "梓軒", "天朗", "浩賢", "柏豪", "翔太", "大樹", "悠斗", "蓮", "翼", "陽翔", "凱文"]
	var pos_arr: Array[String] = ["FW", "MF", "DF", "GK"]
	var grow_arr: Array[String] = ["早熟", "普通", "晚成", "超晚成"]
	var styles_map: Dictionary = {
		"FW": "禁區靈狐", "MF": "青訓組織核", "DF": "鐵血青年中堅", "GK": "反應型門神",
	}
	for i: int in range(cnt):
		var p_pos: String = pos_arr[i % pos_arr.size()]
		var pname: String = fam[randi() % fam.size()] + giv[randi() % giv.size()]
		var age_v: int = randi_range(16, 18)
		var g_str: String = grow_arr[randi() % grow_arr.size()]
		if y_lv >= 2 and randf() < 0.35:
			g_str = "超晚成" if randf() < 0.55 else "早熟"
		var base_b: int = 44 + y_lv * 5 + randi_range(0, 6)
		var cap_b: int = 74 + y_lv * 6 + randi_range(0, 10)
		var st: Array = [base_b, base_b - 6, base_b + 2, base_b, base_b + 3, base_b - 2]
		var cp: Array = [cap_b, cap_b - 6, cap_b, cap_b + 2, cap_b + 3, cap_b]
		if p_pos == "FW":
			st[0] += 8; st[1] -= 14; cp[0] = mini(97, cp[0] + 9)
		elif p_pos == "DF":
			st[1] += 8; st[0] -= 12; cp[1] = mini(96, cp[1] + 9)
		elif p_pos == "GK":
			st[1] += 10; st[0] -= 22; cp[1] = mini(96, cp[1] + 10)
		else:
			st[3] += 7; st[5] += 5; cp[3] = mini(97, cp[3] + 8)
		var yp: Dictionary = _create_player_dict(
			pname, p_pos, "香港" if randf() < 0.5 else "日本", age_v, g_str,
			"努力" if randf() < 0.6 else "天才", String(styles_map[p_pos]),
			st, cp, 380 + y_lv * 80, 3, false, 0, 1 + mini(2, y_lv)
		)
		youth_pool.append(yp)


func promote_youth_player(youth_id: int) -> Dictionary:
	if squad.size() >= MAX_SQUAD_SIZE:
		return {"ok": false, "msg": "一隊名單已滿 (%d人)，請先賣出或放行球員！" % MAX_SQUAD_SIZE}
	for i: int in range(youth_pool.size()):
		var yp: Dictionary = youth_pool[i]
		if int(yp["id"]) == youth_id:
			squad.append(yp)
			youth_pool.remove_at(i)
			_init_player_chemistry_for_new(yp)
			var msg: String = "★ 青訓提拔成功！%d歲新星【%s (%s・%s)】正式升上一隊！" % [
				int(yp["age"]), String(yp["name"]), String(yp["pos"]), String(yp["growth"])
			]
			secretary_msg = msg
			return {"ok": true, "msg": msg, "player": yp}
	return {"ok": false, "msg": "找不到該名青訓幼苗。"}


func calc_market_value(p: Dictionary) -> int:
	var ovr: int = calc_overall(p)
	var age_v: int = int(p.get("age", 24))
	var age_mult: float = 1.25 if age_v <= 23 else (1.0 if age_v <= 29 else 0.62)
	return maxi(600, int(round(float(ovr * ovr) * 1.15 * age_mult)))


func sell_player(player_id: int, override_fee: int = -1, buyer_club: String = "") -> Dictionary:
	if squad.size() <= MIN_SQUAD_SIZE:
		return {"ok": false, "msg": "陣容不可少於 %d 人，無法再出售球員！" % MIN_SQUAD_SIZE}
	var idx: int = _find_squad_index(player_id)
	if idx == -1:
		return {"ok": false, "msg": "找不到該名球員。"}
	var p: Dictionary = squad[idx]
	if bool(p.get("is_edit", false)):
		return {"ok": false, "msg": "自創球會象徵王牌為非賣品，無法出售！"}
	var fee: int = override_fee if override_fee > 0 else calc_market_value(p)
	var pname: String = String(p["name"])
	var rem_id: String = str(int(p["id"]))
	squad.remove_at(idx)
	for op: Dictionary in squad:
		var och: Dictionary = op.get("chem", {}) as Dictionary
		if och.has(rem_id):
			och.erase(rem_id)
	_prune_mentorships_for(player_id)
	funds += fee
	_ensure_club_records()
	if fee > int(club_records.get("highest_sale_fee", 0)):
		club_records["highest_sale_fee"] = fee
		club_records["highest_sale_name"] = "%s (第%d年%s)" % [pname, year, (" → " + buyer_club) if not buyer_club.is_empty() else ""]
	var desc_s: String = "豪門轉會出售：%s → %s" % [pname, buyer_club] if not buyer_club.is_empty() else "球員轉會出售：%s" % pname
	_record_ledger(desc_s, fee)
	var msg: String = "已將【%s】%s出售，進帳轉會費 +%s！" % [pname, ("高價售予 %s " % buyer_club) if not buyer_club.is_empty() else "掛牌", format_yen(fee)]
	secretary_msg = msg
	return {"ok": true, "msg": msg, "fee": fee}


func loan_out_player(player_id: int) -> Dictionary:
	var idx: int = _find_squad_index(player_id)
	if idx == -1:
		return {"ok": false, "msg": "找不到該名球員。"}
	var p: Dictionary = squad[idx]
	if int(p.get("age", 25)) > 24:
		return {"ok": false, "msg": "只有 24 歲或以下年輕球員先適合外借練級！"}
	if int(p.get("study_left", 0)) > 0 or int(p.get("loan_left", 0)) > 0 or int(p.get("injured_left", 0)) > 0:
		return {"ok": false, "msg": "該球員目前不在可外借狀態。"}
	# Ensure at least 11 available players remain
	var avail: int = 0
	for sp: Dictionary in squad:
		if int(sp.get("study_left", 0)) == 0 and int(sp.get("loan_left", 0)) == 0 and int(sp.get("injured_left", 0)) == 0:
			avail += 1
	if avail <= 11:
		return {"ok": false, "msg": "一隊可用人數只剩 11 人，暫時唔可以外借！"}
	var partner_clubs: Array[String] = ["橫濱FC", "札幌岡薩多", "大分三神", "長崎成功丸", "阿姆斯特丹青訓合作隊"]
	var target_club: String = partner_clubs[randi() % partner_clubs.size()]
	p["loan_left"] = 12
	p["loan_club"] = target_club
	var loan_fee: int = 800
	funds += loan_fee
	_record_ledger("外借球員租借費：%s → %s" % [String(p["name"]), target_club], loan_fee)
	# Move out of starting 11 if needed
	if idx < 11:
		for bi: int in range(11, squad.size()):
			var bp: Dictionary = squad[bi]
			if int(bp.get("study_left", 0)) == 0 and int(bp.get("loan_left", 0)) == 0 and int(bp.get("injured_left", 0)) == 0:
				swap_squad(idx, bi)
				break
	var msg: String = "已將【%s】外借至 %s 練級 3 個月（12週），收穫租借費 +%s！" % [String(p["name"]), target_club, format_yen(loan_fee)]
	secretary_msg = msg
	return {"ok": true, "msg": msg}


func get_available_new_year_sponsors() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: Variant in SPONSORS_DEF:
		var sd: Dictionary = (s as Dictionary).duplicate(true)
		if String(sd.get("min_div", "J2")) == "J1" and division != "J1":
			continue
		out.append(sd)
	# ACL 亞洲冠軍聯賽專屬頂級跨國贊助商
	if acl_qualified:
		out.append({
			"id": "asia_airways",
			"name": "泛亞航空 (ACL 頂級贊助)",
			"min_div": "J1",
			"annual": 68000,
			"win_bonus": 1800,
			"desc": "亞冠參賽球會限定！超巨額年度贊助＋高額勝場獎金！",
		})
	return out


func choose_new_year_sponsor(sp_id: String) -> Dictionary:
	var pool: Array[Dictionary] = get_available_new_year_sponsors()
	var picked: Dictionary = {}
	for sd: Dictionary in pool:
		if String(sd["id"]) == sp_id:
			picked = sd
			break
	if picked.is_empty():
		return {"ok": false, "msg": "無法選擇此贊助商。"}
	sponsor = picked.duplicate(true)
	pending_sponsor_pick = false
	var reg_s: Dictionary = get_region_def()
	var advance_pay: int = int(round(float(int(sponsor.get("annual", 14000))) * 0.30 * float(reg_s.get("sponsor_mult", 1.0))))
	funds += advance_pay
	_record_ledger("開年贊助商簽約首期款：%s" % String(sponsor["name"]), advance_pay)
	var msg: String = "★ 已正式與「%s」簽訂第 %d 年主贊助合約！首期簽約金 +%s 已入帳！" % [
		String(sponsor["name"]), year, format_yen(advance_pay)
	]
	secretary_msg = msg
	return {"ok": true, "msg": msg, "advance": advance_pay}


func calc_renewal_ask(p: Dictionary, season_goals: int = 0, season_apps: int = 0) -> int:
	var old_s: int = int(p.get("salary", 700))
	var ovr: int = calc_overall(p)
	var mult: float = 1.0 + clampf(float(ovr - 58) * 0.012 + float(season_goals) * 0.025 + float(season_apps) * 0.004, -0.10, 0.45)
	if int(p.get("age", 25)) >= 32:
		mult -= 0.12
	return maxi(400, int(round(float(old_s) * clampf(mult, 0.85, 1.50) / 50.0)) * 50)


func negotiate_renewal(player_id: int, mode: String) -> Dictionary:
	var item_idx: int = -1
	var req: Dictionary = {}
	for i: int in range(pending_renewals.size()):
		if int((pending_renewals[i] as Dictionary)["id"]) == player_id:
			item_idx = i
			req = pending_renewals[i] as Dictionary
			break
	var p: Dictionary = get_player_by_id(player_id)
	if p.is_empty():
		if item_idx != -1:
			pending_renewals.remove_at(item_idx)
		return {"ok": false, "msg": "找不到該名球員。"}

	var ask_sal: int = int(req.get("ask_salary", calc_renewal_ask(p)))
	var pname: String = String(p["name"])

	if mode == "release":
		if squad.size() <= MIN_SQUAD_SIZE:
			return {"ok": false, "msg": "陣容不可少於 %d 人，必須至少留隊續約！" % MIN_SQUAD_SIZE}
		if bool(p.get("is_edit", false)):
			return {"ok": false, "msg": "自創王牌唔可以自由解約！"}
		var s_idx: int = _find_squad_index(player_id)
		if s_idx != -1:
			squad.remove_at(s_idx)
		if item_idx != -1:
			pending_renewals.remove_at(item_idx)
		return {"ok": true, "done": true, "msg": "已與【%s】和平約滿離隊，騰出薪金與陣容空間。" % pname}

	var pay_sal: int = ask_sal
	if mode == "bargain":
		pay_sal = maxi(350, int(round(float(ask_sal) * 0.85 / 50.0)) * 50)
		if randf() > 0.65:
			# Failed bargain -> raises ask by 8%
			if item_idx != -1:
				pending_renewals[item_idx]["ask_salary"] = int(round(float(ask_sal) * 1.08 / 50.0)) * 50
			return {"ok": false, "done": false, "msg": "%s 唔接受壓價！經理人堅持要求新報價 %s！" % [pname, format_yen(int(pending_renewals[item_idx]["ask_salary"]))]}

	p["salary"] = pay_sal
	p["contract_years"] = 2
	p["cond"] = clampi(int(p["cond"]) + 8, 20, 100)
	funds -= pay_sal
	_record_ledger("開年續約年薪：%s (2年)" % pname, -pay_sal)
	if item_idx != -1:
		pending_renewals.remove_at(item_idx)
	return {"ok": true, "done": true, "msg": "★ 【%s】以年薪 %s 續約 2 年成功！士氣大振！" % [pname, format_yen(pay_sal)]}


func finish_pending_renewals_auto() -> void:
	while not pending_renewals.is_empty():
		var req: Dictionary = pending_renewals[0] as Dictionary
		negotiate_renewal(int(req["id"]), "accept")


func _update_table_row(team_id: String, gf_add: int, ga_add: int) -> void:
	for row: Dictionary in league_table:
		if String(row["id"]) == team_id:
			row["played"] = int(row["played"]) + 1
			row["gf"] = int(row["gf"]) + gf_add
			row["ga"] = int(row["ga"]) + ga_add
			if gf_add > ga_add:
				row["w"] = int(row["w"]) + 1
				row["pts"] = int(row["pts"]) + 3
			elif gf_add == ga_add:
				row["d"] = int(row["d"]) + 1
				row["pts"] = int(row["pts"]) + 1
			else:
				row["l"] = int(row["l"]) + 1
			return


func _simulate_ai_round(exclude_opp_id: String) -> void:
	var pool: Array[Dictionary] = []
	for row: Dictionary in league_table:
		var tid: String = String(row["id"])
		if tid == "player" or tid == exclude_opp_id:
			continue
		pool.append(row)
	pool.shuffle()
	var idx: int = 0
	while idx + 1 < pool.size():
		var home_t: Dictionary = pool[idx]
		var away_t: Dictionary = pool[idx + 1]
		var sc: Array = _quick_score_sim(int(home_t["power"]), int(away_t["power"]), true)
		_update_table_row(String(home_t["id"]), int(sc[0]), int(sc[1]))
		_update_table_row(String(away_t["id"]), int(sc[1]), int(sc[0]))
		idx += 2


func _quick_score_sim(pwr_a: int, pwr_b: int, a_is_home: bool) -> Array:
	var form_swing: float = randf_range(-4.2, 4.2)
	if randf() < 0.14:
		form_swing += randf_range(-5.5, 5.5)
	var diff: float = float(pwr_a - pwr_b) + (2.6 if a_is_home else -2.6) + form_swing
	var exp_a: float = clampf(1.24 + diff * 0.052, 0.20, 4.10)
	var exp_b: float = clampf(1.24 - diff * 0.052, 0.20, 4.10)
	var ga: int = 0
	var gb: int = 0
	for _i: int in range(6):
		if randf() < exp_a * 0.20:
			ga += 1
		if randf() < exp_b * 0.20:
			gb += 1
	return [ga, gb]


static func stat_to_grade(val: int) -> String:
	if val >= 88:
		return "S"
	if val >= 74:
		return "A"
	if val >= 60:
		return "B"
	if val >= 46:
		return "C"
	if val >= 32:
		return "D"
	return "E"


static func grade_color(g: String) -> Color:
	match g:
		"S":
			return Color(0.92, 0.52, 0.02, 1.0)
		"A":
			return Color(0.84, 0.14, 0.18, 1.0)
		"B":
			return Color(0.10, 0.42, 0.86, 1.0)
		"C":
			return Color(0.12, 0.58, 0.28, 1.0)
		"D":
			return Color(0.42, 0.48, 0.58, 1.0)
		_:
			return Color(0.56, 0.56, 0.62, 1.0)


static func calc_atk_rating(p: Dictionary) -> int:
	var st: Array = p.get("stats", [50, 50, 50, 50, 50, 50]) as Array
	if st.size() < 6:
		return 50
	var atk_v: float = float(st[0]) * 0.50 + float(st[3]) * 0.28 + float(st[4]) * 0.22
	return clampi(int(roundf(atk_v)), 10, 99)


static func calc_def_rating(p: Dictionary) -> int:
	var st: Array = p.get("stats", [50, 50, 50, 50, 50, 50]) as Array
	if st.size() < 6:
		return 50
	var def_v: float = float(st[1]) * 0.52 + float(st[5]) * 0.28 + float(st[2]) * 0.20
	return clampi(int(roundf(def_v)), 10, 99)


static func calc_overall_grade(p: Dictionary) -> String:
	return stat_to_grade(calc_overall(p))


static func calc_team_power_grade(pwr: int) -> String:
	return stat_to_grade(pwr)


func _extract_player_ids(arr: Array) -> Array[int]:
	var out: Array[int] = []
	for item: Variant in arr:
		if item is int:
			out.append(int(item))
		elif item is float:
			out.append(int(item))
		elif item is Dictionary:
			var d: Dictionary = item as Dictionary
			if d.has("id"):
				out.append(int(d["id"]))
	return out


func _calc_growth_chance(p: Dictionary, youth_lv: int) -> float:
	var age: int = int(p["age"])
	var gtype: String = String(p.get("growth", "普通"))
	var chance: float = 0.22
	if gtype == "早熟":
		chance = 0.36 if age <= 23 else (0.14 if age <= 27 else 0.05)
	elif gtype == "晚成":
		chance = 0.20 if age <= 22 else (0.34 if age <= 30 else 0.12)
	elif gtype == "超晚成":
		chance = 0.16 if age <= 23 else (0.36 if age <= 33 else 0.16)
	else:
		chance = 0.30 if age <= 26 else (0.15 if age <= 30 else 0.06)
	if age <= 23:
		chance += float(youth_lv) * 0.05
	if bool(p.get("is_edit", false)):
		chance += 0.08
	return clampf(chance, 0.03, 0.72)


func _pick_weighted_stat_for_pos(pos: String) -> int:
	var r: float = randf()
	if pos == "GK":
		return 1 if r < 0.45 else (5 if r < 0.75 else 2)
	elif pos == "DF":
		return 1 if r < 0.40 else (5 if r < 0.65 else (2 if r < 0.85 else 4))
	elif pos == "FW":
		return 0 if r < 0.42 else (4 if r < 0.65 else (3 if r < 0.85 else 5))
	return 3 if r < 0.30 else (5 if r < 0.58 else (2 if r < 0.78 else (0 if r < 0.90 else 1)))


func _pick_stat_for_training(menu: String, pos: String) -> int:
	if menu == "balanced":
		return _pick_weighted_stat_for_pos(pos)
	var md: Dictionary = get_training_menu_def(menu)
	var w_arr: Array = md.get("weights", [20, 20, 16, 18, 12, 14]) as Array
	var total: int = 0
	for wv: Variant in w_arr:
		total += maxi(0, int(wv))
	if total <= 0:
		return _pick_weighted_stat_for_pos(pos)
	var roll: int = randi_range(1, total)
	var acc: int = 0
	for i: int in range(mini(6, w_arr.size())):
		acc += maxi(0, int(w_arr[i]))
		if roll <= acc:
			return i
	return _pick_weighted_stat_for_pos(pos)


func _update_calendar_secretary_msg(year_ended: bool) -> void:
	if year_ended:
		secretary_msg = "第 %d 年全新賽季展開！1 月可立即安排冬訓營，衝擊 %s 聯賽冠軍吧！" % [year, division]
		return
	var cur_fix: Dictionary = get_current_fixture()
	if not cur_fix.is_empty():
		if bool(cur_fix.get("is_cup", false)):
			secretary_msg = "★ 本期迎來「J聯賽盃決賽」！對手是 %s，全力捧起冠軍獎盃吧！" % String(cur_fix["opp_name"])
		else:
			var side: String = "主場" if bool(cur_fix["is_home"]) else "作客"
			secretary_msg = "本期聯賽將%s對陣「%s」(戰力 %d)，請確認正選陣容與戰術設定！" % [
				side,
				String(cur_fix["opp_name"]),
				int(cur_fix["opp_power"]),
			]
	elif (month == 1 or month == 7) and camp_done_month != month:
		secretary_msg = "現在正值 %d 月集訓期，記得安排「集訓營」大幅強化球員能力與全隊連攜！" % month
	elif month == 12:
		secretary_msg = "球季即將進入年終結算，請檢查財務狀況與即將到期的球員合約。"
	else:
		secretary_msg = "目前球隊士氣良好，可趁休賽空檔強化設施或派潛力新星海外留學。"


func _get_formation_slots() -> Array:
	if FORMATIONS.has(formation):
		return FORMATIONS[formation] as Array
	return FORMATIONS["4-4-2"] as Array


func _find_squad_index(player_id: int) -> int:
	for i: int in range(squad.size()):
		if int(squad[i]["id"]) == player_id:
			return i
	return -1


func _find_slot_for_role(role: String) -> int:
	var slots: Array = _get_formation_slots()
	var lowest_idx: int = -1
	var lowest_ovr: int = 999
	for i: int in range(mini(11, slots.size())):
		var srole: String = String((slots[i] as Dictionary)["role"])
		if srole == role and i < squad.size():
			var ov: int = calc_overall(squad[i])
			if ov < lowest_ovr:
				lowest_ovr = ov
				lowest_idx = i
	if lowest_idx != -1:
		return lowest_idx
	return 10 if squad.size() > 10 else 0


func _record_ledger(desc: String, amount: int) -> void:
	if amount > 0:
		month_income += amount
	elif amount < 0:
		month_expense += (-amount)
	ledger.push_front({
		"year": year,
		"month": month,
		"half": half,
		"desc": desc,
		"amount": amount,
		"balance": funds,
	})
	if ledger.size() > 60:
		ledger.resize(60)


# ==============================================================================
# v8.0 教練團、海外球探遠征、師徒傳承、轉會窗挖角、歷史紀錄與名人堂
# ==============================================================================
func _ensure_club_records() -> void:
	if not club_records.has("highest_sale_fee"):
		club_records["highest_sale_fee"] = 0
	if not club_records.has("highest_sale_name"):
		club_records["highest_sale_name"] = "暫無紀錄"
	if not club_records.has("biggest_win_margin"):
		club_records["biggest_win_margin"] = 0
	if not club_records.has("biggest_win_text"):
		club_records["biggest_win_text"] = "暫無紀錄"
	if not club_records.has("record_attendance"):
		club_records["record_attendance"] = 0
	if not club_records.has("win_streak_cur"):
		club_records["win_streak_cur"] = 0
	if not club_records.has("win_streak_best"):
		club_records["win_streak_best"] = 0


func _init_v8_defaults() -> void:
	coaching_staff = {
		"head_coach": "hc_local",
		"fitness_coach": "fc_basic",
		"chief_scout": "cs_local",
	}
	scout_expedition = {}
	mentorships.clear()
	season_history.clear()
	hall_of_fame.clear()
	retired_numbers.clear()
	club_records = {}
	_ensure_club_records()
	_poach_cd = 2
	auto_assign_mentorships()


func get_staff_member(role: String) -> Dictionary:
	var pool: Array = COACH_STAFF_POOL.get(role, []) as Array
	var cur_id: String = String(coaching_staff.get(role, ""))
	for item: Variant in pool:
		var d: Dictionary = item as Dictionary
		if String(d["id"]) == cur_id:
			return d
	return (pool[0] as Dictionary) if not pool.is_empty() else {}


func get_staff_total_annual_salary() -> int:
	var total: int = 0
	for role: String in ["head_coach", "fitness_coach", "chief_scout"]:
		total += int(get_staff_member(role).get("salary", 0))
	return total


func get_staff_match_atk_bonus() -> float:
	return float(get_staff_member("head_coach").get("atk_bonus", 1.5))


func get_staff_stamina_drain_mult() -> float:
	return float(get_staff_member("fitness_coach").get("sta_mult", 0.96))


func hire_staff(role: String, staff_id: String) -> Dictionary:
	var pool: Array = COACH_STAFF_POOL.get(role, []) as Array
	var target: Dictionary = {}
	for item: Variant in pool:
		var d: Dictionary = item as Dictionary
		if String(d["id"]) == staff_id:
			target = d
			break
	if target.is_empty():
		return {"ok": false, "msg": "找不到該名教練候選人。"}
	if String(coaching_staff.get(role, "")) == staff_id:
		return {"ok": false, "msg": "該名教練已經在球會任職中！"}
	var sign_fee: int = int(target.get("sign_fee", 0))
	if funds < sign_fee:
		return {"ok": false, "msg": "球會資金不足（需要簽約金 %s）！" % format_yen(sign_fee)}
	if sign_fee > 0:
		funds -= sign_fee
		_record_ledger("聘請教練團：%s (%s)" % [String(target["name"]), String(target["title"])], -sign_fee)
	coaching_staff[role] = staff_id
	var msg: String = "★ 正式聘請【%s・%s】加盟教練團！效果已即時生效！" % [String(target["name"]), String(target["title"])]
	secretary_msg = msg
	return {"ok": true, "msg": msg}


func start_scout_expedition(region_key: String) -> Dictionary:
	if not scout_expedition.is_empty() and int(scout_expedition.get("weeks_left", 0)) > 0:
		return {"ok": false, "msg": "球探長正於【%s】遠征考察中（尚餘 %d 週）！" % [String(scout_expedition.get("region_name", "海外")), int(scout_expedition.get("weeks_left", 1))]}
	var rdef: Dictionary = {}
	for r: Variant in SCOUT_EXPEDITION_REGIONS:
		var rd: Dictionary = r as Dictionary
		if String(rd["id"]) == region_key:
			rdef = rd
			break
	if rdef.is_empty():
		return {"ok": false, "msg": "無效嘅海外遠征地區。"}
	var cost: int = int(rdef["cost"])
	if funds < cost:
		return {"ok": false, "msg": "球會資金不足（海外遠征經費需 %s）！" % format_yen(cost)}
	var cs: Dictionary = get_staff_member("chief_scout")
	var dur: int = maxi(2, int(rdef["weeks"]) - int(cs.get("exp_reduce", 0)))
	funds -= cost
	_record_ledger("球探海外遠征：%s" % String(rdef["short"]), -cost)
	scout_expedition = {
		"region_id": region_key,
		"region_name": String(rdef["name"]),
		"short": String(rdef["short"]),
		"weeks_left": dur,
		"total_weeks": dur,
		"tier": int(rdef["tier"]),
	}
	var msg: String = "★ 已派遣球探長 %s 飛赴【%s】蹲點考察（%d 週後帶回隱藏奇才報告）！" % [String(cs.get("name", "球探長")), String(rdef["short"]), dur]
	secretary_msg = msg
	return {"ok": true, "msg": msg}


func _tick_scout_expedition() -> Dictionary:
	if scout_expedition.is_empty() or int(scout_expedition.get("weeks_left", 0)) <= 0:
		return {}
	scout_expedition["weeks_left"] = int(scout_expedition["weeks_left"]) - 1
	if int(scout_expedition["weeks_left"]) > 0:
		return {}
	var r_id: String = String(scout_expedition.get("region_id", "asia"))
	var r_short: String = String(scout_expedition.get("short", "海外"))
	var cs: Dictionary = get_staff_member("chief_scout")
	var prodigy_p: float = 0.45 + float(cs.get("prodigy_bonus", 0.05))
	var found_players: Array[Dictionary] = []

	var name_pools: Dictionary = {
		"asia": [
			{"name": "孫明赫", "nat": "韓國", "pos": "FW"},
			{"name": "朴智勳", "nat": "韓國", "pos": "MF"},
			{"name": "陳浩然", "nat": "香港", "pos": "MF"},
			{"name": "麥卡利斯特", "nat": "澳洲", "pos": "DF"},
			{"name": "阿茲蒙尼", "nat": "伊朗", "pos": "FW"},
			{"name": "金賢宇", "nat": "韓國", "pos": "GK"},
		],
		"south_america": [
			{"name": "盧卡斯・施華", "nat": "巴西", "pos": "FW"},
			{"name": "迪亞高・馬天尼斯", "nat": "阿根廷", "pos": "MF"},
			{"name": "加比爾・巴保沙", "nat": "巴西", "pos": "FW"},
			{"name": "法比奧・桑托斯", "nat": "巴西", "pos": "DF"},
			{"name": "費德里科・蘇亞雷斯", "nat": "烏拉圭", "pos": "MF"},
			{"name": "艾利臣・美路", "nat": "巴西", "pos": "GK"},
		],
		"europe": [
			{"name": "馬高・雲巴士頓", "nat": "荷蘭", "pos": "FW"},
			{"name": "安德烈・派路", "nat": "意大利", "pos": "MF"},
			{"name": "大衛・施華", "nat": "西班牙", "pos": "MF"},
			{"name": "法比奧・簡拿華路", "nat": "意大利", "pos": "DF"},
			{"name": "湯馬士・梅拿", "nat": "德國", "pos": "FW"},
			{"name": "彼得・施治", "nat": "捷克", "pos": "GK"},
		],
	}
	var pool: Array = (name_pools.get(r_id, name_pools["asia"]) as Array).duplicate(true)
	pool.shuffle()
	var count_gen: int = 3 if randf() < prodigy_p else 2
	for k: int in range(mini(count_gen, pool.size())):
		var pick: Dictionary = pool[k] as Dictionary
		var is_prodigy: bool = (k == 0) or (randf() < prodigy_p * 0.55)
		var base_ovr: int = 68 if r_id == "europe" else (65 if r_id == "south_america" else 62)
		if is_prodigy:
			base_ovr += randi_range(4, 8)
		var p_pos: String = String(pick["pos"])
		var p_age: int = randi_range(18, 21) if is_prodigy else randi_range(22, 26)
		var p_growth: String = "超晚成" if (is_prodigy and randf() < 0.5) else ("早熟" if p_age <= 19 else "普通")
		var p_stats: Array = []
		var p_cap: Array = []
		var p_ax_main: int = _pick_weighted_stat_for_pos(p_pos)
		for ax_i: int in range(6):
			var sv: int = clampi(base_ovr + (randi_range(3, 8) if ax_i == p_ax_main else randi_range(-4, 5)), 40, 95)
			var cv: int = mini(99, sv + randi_range(14, 22))
			p_stats.append(sv)
			p_cap.append(cv)
		var p_tier: int = 3 if (r_id != "asia" or is_prodigy) else 2
		var p_style: String = "未發掘奇才・%s特產" % r_short if is_prodigy else "%s隱藏外援" % r_short
		var p_sal: int = maxi(900, int(round(float(base_ovr * 24) / 50.0)) * 50)
		var p_new: Dictionary = _create_player_dict(
			String(pick["name"]), p_pos, String(pick["nat"]),
			p_age, p_growth, "熱血" if is_prodigy else "冷靜", p_style,
			p_stats, p_cap, p_sal, 2, false, 0, p_tier
		)
		p_new["transfer_fee"] = maxi(1800, int(round(float(calc_market_value(p_new)) * (0.88 if is_prodigy else 1.0))))
		p_new["is_expedition_find"] = true
		p_new["expedition_tag"] = "★ 未發掘奇才" if is_prodigy else "海外隱藏外援"
		found_players.append(p_new)
		scout_list.push_front(p_new)

	if scout_list.size() > 14:
		scout_list.resize(14)

	var report: Dictionary = {
		"region_short": r_short,
		"scout_name": String(cs.get("name", "球探長")),
		"players": found_players,
	}
	scout_expedition = {}
	return report


func auto_assign_mentorships() -> void:
	mentorships.clear()
	var veterans: Array[Dictionary] = []
	var youths: Array[Dictionary] = []
	for p: Dictionary in squad:
		var a: int = int(p.get("age", 24))
		if a >= 26 and calc_overall(p) >= 50:
			veterans.append(p)
		elif a <= 23:
			youths.append(p)
	veterans.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return calc_overall(x) > calc_overall(y))
	youths.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x.get("age", 22)) < int(y.get("age", 22)))
	var used_m: Dictionary = {}
	for y_p: Dictionary in youths:
		if mentorships.size() >= 3:
			break
		var best_v: Dictionary = {}
		for v_p: Dictionary in veterans:
			if used_m.has(int(v_p["id"])):
				continue
			if String(v_p["pos"]) == String(y_p["pos"]):
				best_v = v_p
				break
		if best_v.is_empty():
			for v_p2: Dictionary in veterans:
				if not used_m.has(int(v_p2["id"])):
					best_v = v_p2
					break
		if not best_v.is_empty():
			used_m[int(best_v["id"])] = true
			mentorships.append({
				"mentor_id": int(best_v["id"]),
				"mentee_id": int(y_p["id"]),
				"weeks": 0,
			})


func set_mentorship_pair(mentor_id: int, mentee_id: int) -> Dictionary:
	if mentor_id == mentee_id:
		return {"ok": false, "msg": "師父同徒弟唔可以係同一個人！"}
	var mp: Dictionary = get_player_by_id(mentor_id)
	var yp: Dictionary = get_player_by_id(mentee_id)
	if mp.is_empty() or yp.is_empty():
		return {"ok": false, "msg": "找不到球員資料。"}
	if int(mp.get("age", 24)) < 26:
		return {"ok": false, "msg": "師父必須年滿 26 歲以上嘅資深球員！"}
	if int(yp.get("age", 24)) > 23:
		return {"ok": false, "msg": "徒弟必須為 23 歲或以下嘅年輕球員！"}
	for i: int in range(mentorships.size() - 1, -1, -1):
		var pr: Dictionary = mentorships[i]
		if int(pr["mentor_id"]) == mentor_id or int(pr["mentee_id"]) == mentee_id:
			mentorships.remove_at(i)
	if mentorships.size() >= 3:
		mentorships.remove_at(0)
	mentorships.append({"mentor_id": mentor_id, "mentee_id": mentee_id, "weeks": 0})
	return {"ok": true, "msg": "★ 師徒結對成立：【%s】開始一對一指導【%s】！" % [String(mp["name"]), String(yp["name"])]}


func _prune_mentorships_for(pid: int) -> void:
	for i: int in range(mentorships.size() - 1, -1, -1):
		var pr: Dictionary = mentorships[i]
		if int(pr.get("mentor_id", -1)) == pid or int(pr.get("mentee_id", -1)) == pid:
			mentorships.remove_at(i)


func _tick_mentorships() -> Array[String]:
	var notes: Array[String] = []
	for i: int in range(mentorships.size() - 1, -1, -1):
		var pr: Dictionary = mentorships[i]
		var mp: Dictionary = get_player_by_id(int(pr.get("mentor_id", -1)))
		var yp: Dictionary = get_player_by_id(int(pr.get("mentee_id", -1)))
		if mp.is_empty() or yp.is_empty():
			mentorships.remove_at(i)
			continue
		if int(yp.get("study_left", 0)) > 0 or int(yp.get("loan_left", 0)) > 0:
			continue
		pr["weeks"] = int(pr.get("weeks", 0)) + 1
		# Boost mutual chemistry every week!
		var mid_s: String = str(int(mp["id"]))
		var yid_s: String = str(int(yp["id"]))
		var m_ch: Dictionary = mp.get("chem", {}) as Dictionary
		var y_ch: Dictionary = yp.get("chem", {}) as Dictionary
		var nv: int = clampi(int(m_ch.get(yid_s, 50)) + 3, 0, 100)
		m_ch[yid_s] = nv
		y_ch[mid_s] = nv
		# 36% weekly mentor breakthrough growth!
		if randf() < 0.36:
			var st_y: Array = yp["stats"] as Array
			var cp_y: Array = yp["cap"] as Array
			var ax: int = _pick_weighted_stat_for_pos(String(yp["pos"]))
			if int(st_y[ax]) < int(cp_y[ax]):
				st_y[ax] = mini(int(cp_y[ax]), int(st_y[ax]) + 1)
				var ax_n: Array[String] = ["進攻", "防守", "體能", "技術", "速度", "戰術"]
				notes.append("★ 師徒傳承：%s 指點 %s，%s +1（默契%d）！" % [String(mp["name"]), String(yp["name"]), ax_n[ax], nv])
	return notes


func roll_transfer_window_poach() -> Dictionary:
	if squad.size() <= MIN_SQUAD_SIZE:
		return {}
	var cands: Array[Dictionary] = []
	for p: Dictionary in squad:
		if bool(p.get("is_edit", false)):
			continue
		if int(p.get("study_left", 0)) > 0 or int(p.get("loan_left", 0)) > 0:
			continue
		if calc_overall(p) >= 58:
			cands.append(p)
	if cands.is_empty():
		return {}
	cands.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return calc_overall(x) > calc_overall(y))
	var top_pick: Dictionary = cands[randi() % mini(4, cands.size())]
	var mv: int = calc_market_value(top_pick)
	var offer: int = int(round(float(mv) * randf_range(1.28, 1.58) / 100.0)) * 100
	var giants: Array[String] = ["鹿島鹿角", "橫濱水手", "浦和紅鑽", "神戶勝利船", "全北現代", "阿積士", "AC米蘭", "皇家馬德里"]
	var buyer: String = giants[randi() % giants.size()]
	return {
		"player_id": int(top_pick["id"]),
		"player_name": String(top_pick["name"]),
		"pos": String(top_pick["pos"]),
		"age": int(top_pick["age"]),
		"ovr": calc_overall(top_pick),
		"market_value": mv,
		"offer_fee": offer,
		"buyer_club": buyer,
		"window_label": "冬季轉會窗" if month == 1 else ("夏季轉會窗" if month == 7 else "海外豪門突擊報價"),
	}


func resolve_poach_offer(offer: Dictionary, accept: bool) -> Dictionary:
	var pid: int = int(offer.get("player_id", -1))
	var p: Dictionary = get_player_by_id(pid)
	if p.is_empty():
		return {"ok": false, "msg": "該名球員已不在陣中。"}
	var buyer: String = String(offer.get("buyer_club", "豪門球會"))
	var fee: int = int(offer.get("offer_fee", calc_market_value(p)))
	if accept:
		return sell_player(pid, fee, buyer)
	# Reject: player feels valued & loyal!
	p["cond"] = clampi(int(p.get("cond", 70)) + 12, 20, 100)
	var msg: String = "你果斷拒絕咗 %s 嘅 %s 高價挖角！【%s】深受感動，狀態大幅提升並決心留隊爭冠！" % [buyer, format_yen(fee), String(p["name"])]
	secretary_msg = msg
	return {"ok": true, "msg": msg}


func _induct_hall_of_fame(p: Dictionary, induct_year: int, fallback_num: int = 10) -> void:
	var p_num: int = int(p.get("num", fallback_num))
	hall_of_fame.append({
		"name": String(p.get("name", "名宿")),
		"pos": String(p.get("pos", "MF")),
		"nat": String(p.get("nat", "日本")),
		"peak_ovr": calc_overall(p),
		"career_apps": int(p.get("career_apps", int(p.get("apps", 0)))),
		"career_goals": int(p.get("career_goals", int(p.get("goals", 0)))),
		"career_assists": int(p.get("career_assists", int(p.get("assists", 0)))),
		"jersey_num": p_num,
		"year_inducted": induct_year,
		"retired_jersey": false,
	})


func toggle_retire_hof_jersey(hof_idx: int) -> Dictionary:
	if hof_idx < 0 or hof_idx >= hall_of_fame.size():
		return {"ok": false, "msg": "無效的名人堂項目。"}
	var h: Dictionary = hall_of_fame[hof_idx]
	var jnum: int = int(h.get("jersey_num", 10))
	var cur: bool = bool(h.get("retired_jersey", false))
	if not cur:
		h["retired_jersey"] = true
		if not retired_numbers.has(jnum):
			retired_numbers.append(jnum)
		fans += 350
		return {"ok": true, "msg": "★ 正式永久退役【%s】嘅 %d 號球衣！全城球迷致敬，人氣 +350！" % [String(h["name"]), jnum]}
	h["retired_jersey"] = false
	retired_numbers.erase(jnum)
	return {"ok": true, "msg": "已重新開放 %d 號球衣給新一代核心繼承。" % jnum}


func save_to_disk() -> bool:
	var payload: Dictionary = {
		"version": 4,
		"club_name": club_name,
		"hometown": hometown,
		"region_id": region_id,
		"player_flag_style": player_flag_style,
		"kit_color": "#" + kit_color.to_html(false),
		"division": division,
		"year": year,
		"month": month,
		"week": week,
		"half": half,
		"weekly_ap": weekly_ap,
		"funds": funds,
		"fans": fans,
		"ticket_price": ticket_price,
		"formation": formation,
		"mentality": mentality,
		"press": press,
		"training_menu": training_menu,
		"training_intensity": training_intensity,
		"training_focus_player_id": training_focus_player_id,
		"training_focus_axis": training_focus_axis,
		"camp_done_month": camp_done_month,
		"scout_level": scout_level,
		"sponsor": sponsor,
		"facilities": facilities,
		"squad": squad,
		"scout_list": scout_list,
		"youth_pool": youth_pool,
		"pending_sponsor_pick": pending_sponsor_pick,
		"pending_renewals": pending_renewals,
		"rival_club_id": rival_club_id,
		"rival_club_name": rival_club_name,
		"acl_qualified": acl_qualified,
		"legend_coach_bonus": legend_coach_bonus,
		"coaching_staff": coaching_staff,
		"scout_expedition": scout_expedition,
		"mentorships": mentorships,
		"season_history": season_history,
		"hall_of_fame": hall_of_fame,
		"retired_numbers": retired_numbers,
		"club_records": club_records,
		"league_table": league_table,
		"fixtures": fixtures,
		"trophies": trophies,
		"ledger": ledger,
		"secretary_msg": secretary_msg,
		"_next_player_id": _next_player_id,
		"_next_fixture_id": _next_fixture_id,
	}
	var json_str: String = JSON.stringify(payload)
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(json_str)
	f.close()
	return true


func load_from_disk() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var raw: String = f.get_as_text()
	f.close()

	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed as Dictionary

	club_name = String(data.get("club_name", "九龍FC"))
	hometown = String(data.get("hometown", "九龍・旺角"))
	region_id = String(data.get("region_id", "kowloon"))
	player_flag_style = String(data.get("player_flag_style", "stripes"))
	var hex_str: String = String(data.get("kit_color", "#1d4e89"))
	kit_color = Color.html(hex_str) if Color.html_is_valid(hex_str) else Color("#1d4e89")
	division = String(data.get("division", "J2"))
	year = int(data.get("year", 1))
	month = int(data.get("month", 1))
	half = int(data.get("half", 0))
	week = clampi(int(data.get("week", 1 if half == 0 else 3)), 1, 4)
	weekly_ap = clampi(int(data.get("weekly_ap", MAX_WEEKLY_AP)), 0, MAX_WEEKLY_AP)
	funds = int(data.get("funds", 40000))
	fans = int(data.get("fans", 6000))
	ticket_price = int(data.get("ticket_price", 2200))
	formation = String(data.get("formation", "4-4-2"))
	mentality = String(data.get("mentality", "balanced"))
	press = String(data.get("press", "medium"))
	training_menu = String(data.get("training_menu", "balanced"))
	training_intensity = String(data.get("training_intensity", "normal"))
	training_focus_player_id = int(data.get("training_focus_player_id", -1))
	training_focus_axis = clampi(int(data.get("training_focus_axis", 0)), 0, 5)
	camp_done_month = int(data.get("camp_done_month", 0))
	scout_level = clampi(int(data.get("scout_level", 1)), 1, 3)
	secretary_msg = String(data.get("secretary_msg", ""))
	_next_player_id = int(data.get("_next_player_id", 500))
	_next_fixture_id = int(data.get("_next_fixture_id", 100))
	pending_sponsor_pick = bool(data.get("pending_sponsor_pick", false))
	rival_club_id = String(data.get("rival_club_id", ""))
	rival_club_name = String(data.get("rival_club_name", ""))
	acl_qualified = bool(data.get("acl_qualified", false))
	legend_coach_bonus = float(data.get("legend_coach_bonus", 0.0))

	# v8.0 fields with safe defaults for older saves
	var cs_raw: Variant = data.get("coaching_staff", {})
	coaching_staff = {
		"head_coach": String((cs_raw as Dictionary).get("head_coach", "hc_local")) if cs_raw is Dictionary else "hc_local",
		"fitness_coach": String((cs_raw as Dictionary).get("fitness_coach", "fc_basic")) if cs_raw is Dictionary else "fc_basic",
		"chief_scout": String((cs_raw as Dictionary).get("chief_scout", "cs_local")) if cs_raw is Dictionary else "cs_local",
	}
	var exp_raw: Variant = data.get("scout_expedition", {})
	scout_expedition = (exp_raw as Dictionary).duplicate(true) if exp_raw is Dictionary else {}
	mentorships.clear()
	var mt_raw: Variant = data.get("mentorships", [])
	if mt_raw is Array:
		for item: Variant in (mt_raw as Array):
			if item is Dictionary:
				mentorships.append((item as Dictionary).duplicate(true))
	season_history.clear()
	var sh_raw: Variant = data.get("season_history", [])
	if sh_raw is Array:
		for item: Variant in (sh_raw as Array):
			if item is Dictionary:
				season_history.append((item as Dictionary).duplicate(true))
	hall_of_fame.clear()
	var hof_raw: Variant = data.get("hall_of_fame", [])
	if hof_raw is Array:
		for item: Variant in (hof_raw as Array):
			if item is Dictionary:
				hall_of_fame.append((item as Dictionary).duplicate(true))
	retired_numbers.clear()
	var rn_raw: Variant = data.get("retired_numbers", [])
	if rn_raw is Array:
		for item: Variant in (rn_raw as Array):
			retired_numbers.append(int(item))
	var cr_raw: Variant = data.get("club_records", {})
	club_records = (cr_raw as Dictionary).duplicate(true) if cr_raw is Dictionary else {}
	_ensure_club_records()

	var sp_raw: Variant = data.get("sponsor", {})
	if sp_raw is Dictionary and not (sp_raw as Dictionary).is_empty():
		var spd: Dictionary = sp_raw as Dictionary
		sponsor = {
			"id": String(spd.get("id", "sega")),
			"name": String(spd.get("name", "SEGA 互動娛樂")),
			"min_div": String(spd.get("min_div", "J2")),
			"annual": int(spd.get("annual", 14000)),
			"win_bonus": int(spd.get("win_bonus", 350)),
			"desc": String(spd.get("desc", "")),
		}
	else:
		sponsor = (SPONSORS_DEF[0] as Dictionary).duplicate(true)

	var fac_raw: Variant = data.get("facilities", {})
	if fac_raw is Dictionary:
		var fd: Dictionary = fac_raw as Dictionary
		for key: String in ["stadium", "turf", "clubhouse", "gym", "medical", "youth", "shop"]:
			facilities[key] = int(fd.get(key, 0))

	squad = _sanitize_players_array(data.get("squad", []))
	scout_list = _sanitize_players_array(data.get("scout_list", []))
	youth_pool = _sanitize_players_array(data.get("youth_pool", []))
	if youth_pool.is_empty():
		refresh_youth_pool()
	if mentorships.is_empty():
		auto_assign_mentorships()

	pending_renewals.clear()
	var pr_raw: Variant = data.get("pending_renewals", [])
	if pr_raw is Array:
		for item: Variant in (pr_raw as Array):
			if item is Dictionary:
				var rd: Dictionary = item as Dictionary
				pending_renewals.append({
					"id": int(rd.get("id", 0)),
					"name": String(rd.get("name", "球員")),
					"pos": String(rd.get("pos", "MF")),
					"age": int(rd.get("age", 24)),
					"ovr": int(rd.get("ovr", 55)),
					"old_salary": int(rd.get("old_salary", 700)),
					"ask_salary": int(rd.get("ask_salary", 800)),
				})

	league_table.clear()
	var lt_raw: Variant = data.get("league_table", [])
	if lt_raw is Array:
		for item: Variant in (lt_raw as Array):
			if item is Dictionary:
				var r: Dictionary = item as Dictionary
				league_table.append({
					"id": String(r.get("id", "")),
					"name": String(r.get("name", "")),
					"is_player": bool(r.get("is_player", false)),
					"power": int(r.get("power", 55)),
					"played": int(r.get("played", 0)),
					"w": int(r.get("w", 0)),
					"d": int(r.get("d", 0)),
					"l": int(r.get("l", 0)),
					"gf": int(r.get("gf", 0)),
					"ga": int(r.get("ga", 0)),
					"pts": int(r.get("pts", 0)),
				})

	fixtures.clear()
	var fx_raw: Variant = data.get("fixtures", [])
	if fx_raw is Array:
		for item: Variant in (fx_raw as Array):
			if item is Dictionary:
				var fx: Dictionary = item as Dictionary
				var fx_h: int = int(fx.get("half", 0))
				fixtures.append({
					"id": int(fx.get("id", 0)),
					"month": int(fx.get("month", 1)),
					"week": clampi(int(fx.get("week", 2 if fx_h == 0 else 4)), 1, 4),
					"half": fx_h,
					"opp_id": String(fx.get("opp_id", "")),
					"opp_name": String(fx.get("opp_name", "")),
					"opp_power": int(fx.get("opp_power", 55)),
					"is_home": bool(fx.get("is_home", true)),
					"comp": String(fx.get("comp", "J2聯賽")),
					"is_cup": bool(fx.get("is_cup", false)),
					"is_acl": bool(fx.get("is_acl", false)),
					"is_derby": bool(fx.get("is_derby", false)),
					"played": bool(fx.get("played", false)),
					"my_goals": int(fx.get("my_goals", 0)),
					"opp_goals": int(fx.get("opp_goals", 0)),
				})

	trophies.clear()
	var tr_raw: Variant = data.get("trophies", [])
	if tr_raw is Array:
		for item: Variant in (tr_raw as Array):
			trophies.append(String(item))

	ledger.clear()
	var lg_raw: Variant = data.get("ledger", [])
	if lg_raw is Array:
		for item: Variant in (lg_raw as Array):
			if item is Dictionary:
				var ld: Dictionary = item as Dictionary
				ledger.append({
					"year": int(ld.get("year", 1)),
					"month": int(ld.get("month", 1)),
					"half": int(ld.get("half", 0)),
					"desc": String(ld.get("desc", "")),
					"amount": int(ld.get("amount", 0)),
					"balance": int(ld.get("balance", 0)),
				})

	return true


func _sanitize_players_array(raw_val: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not (raw_val is Array):
		return out
	for item: Variant in (raw_val as Array):
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var st_arr: Array = []
		var cp_arr: Array = []
		var sb_arr: Array = []
		var raw_st: Array = d.get("stats", [50, 50, 50, 50, 50, 50]) as Array
		var raw_cp: Array = d.get("cap", [70, 70, 70, 70, 70, 70]) as Array
		var raw_sb: Array = d.get("study_bonus", [0, 0, 0, 0, 0, 0]) as Array
		for i: int in range(6):
			st_arr.append(int(raw_st[i]) if i < raw_st.size() else 50)
			cp_arr.append(int(raw_cp[i]) if i < raw_cp.size() else 70)
			sb_arr.append(int(raw_sb[i]) if i < raw_sb.size() else 0)
		var chem_clean: Dictionary = {}
		var raw_chem: Variant = d.get("chem", {})
		if raw_chem is Dictionary:
			for k: Variant in (raw_chem as Dictionary).keys():
				chem_clean[str(k)] = int((raw_chem as Dictionary)[k])
		var p_clean: Dictionary = {
			"id": int(d.get("id", _next_player_id)),
			"name": String(d.get("name", "球員")),
			"pos": String(d.get("pos", "MF")),
			"nat": String(d.get("nat", "日本")),
			"age": int(d.get("age", 22)),
			"growth": String(d.get("growth", "普通")),
			"personality": String(d.get("personality", "普通")),
			"style": String(d.get("style", "均衡球員")),
			"stats": st_arr,
			"cap": cp_arr,
			"cond": int(d.get("cond", 70)),
			"fatigue": int(d.get("fatigue", 10)),
			"salary": int(d.get("salary", 700)),
			"contract_years": int(d.get("contract_years", 1)),
			"goals": int(d.get("goals", 0)),
			"assists": int(d.get("assists", 0)),
			"apps": int(d.get("apps", 0)),
			"career_goals": int(d.get("career_goals", int(d.get("goals", 0)))),
			"career_assists": int(d.get("career_assists", int(d.get("assists", 0)))),
			"career_apps": int(d.get("career_apps", int(d.get("apps", 0)))),
			"study_left": int(d.get("study_left", 0)),
			"study_dest": String(d.get("study_dest", "")),
			"study_bonus": sb_arr,
			"loan_left": int(d.get("loan_left", 0)),
			"loan_club": String(d.get("loan_club", "")),
			"injured_left": int(d.get("injured_left", 0)),
			"is_edit": bool(d.get("is_edit", false)),
			"chem": chem_clean,
			"transfer_fee": int(d.get("transfer_fee", 0)),
			"tier": int(d.get("tier", 1)),
			"is_expedition_find": bool(d.get("is_expedition_find", false)),
			"expedition_tag": String(d.get("expedition_tag", "")),
			"skills": [],
		}
		var raw_sk: Variant = d.get("skills", [])
		var sk_clean: Array = []
		if raw_sk is Array:
			for sv: Variant in (raw_sk as Array):
				var sid: String = String(sv)
				if not sid.is_empty() and not sk_clean.has(sid):
					sk_clean.append(sid)
		for elig_id: Variant in _compute_eligible_skill_ids(p_clean):
			if not sk_clean.has(String(elig_id)):
				sk_clean.append(String(elig_id))
		p_clean["skills"] = sk_clean
		out.append(p_clean)
	return out


static func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


static func delete_save_file() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
