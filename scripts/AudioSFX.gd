class_name AudioSFX
extends Node

## SEGA 創造球會特大號 2002 加強版 — v4.0 家用機音效與背景音樂系統
## 支援：經典復古社長室 BGM 循環、球場觀眾現場環境音循環、光プレイ心跳聲、入波全場歡呼、踢波音效及選單音效。

var enabled: bool = true
var bgm_enabled: bool = true
var sfx_enabled: bool = true
var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer
var _amb_player: AudioStreamPlayer
var _current_bgm_mode: String = "none"

const SFX_FILES: Dictionary = {
	"click": "res://assets/audio/click.wav",
	"coin": "res://assets/audio/coin.wav",
	"whistle": "res://assets/audio/whistle.wav",
	"goal": "res://assets/audio/goal.wav",
	"hikari": "res://assets/audio/hikari.wav",
	"fail": "res://assets/audio/fail.wav",
	"heartbeat": "res://assets/audio/heartbeat.wav",
	"crowd_roar": "res://assets/audio/crowd_roar.wav",
	"kick": "res://assets/audio/kick.wav",
}

const LOOP_FILES: Dictionary = {
	"office_bgm": "res://assets/audio/office_bgm.wav",
	"crowd_ambient": "res://assets/audio/crowd_ambient.wav",
}


func _ready() -> void:
	for k: String in SFX_FILES.keys():
		var path: String = String(SFX_FILES[k])
		if ResourceLoader.exists(path):
			_streams[k] = load(path) as AudioStream
	for lk: String in LOOP_FILES.keys():
		var lpath: String = String(LOOP_FILES[lk])
		if ResourceLoader.exists(lpath):
			var st: AudioStream = load(lpath) as AudioStream
			if st is AudioStreamWAV:
				var wav: AudioStreamWAV = (st as AudioStreamWAV).duplicate() as AudioStreamWAV
				wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
				wav.loop_begin = 0
				wav.loop_end = int(wav.get_length() * float(wav.mix_rate))
				_streams[lk] = wav
			else:
				_streams[lk] = st

	for _i: int in range(6):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.volume_db = -3.0
		add_child(p)
		_players.append(p)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -11.0
	add_child(_bgm_player)

	_amb_player = AudioStreamPlayer.new()
	_amb_player.volume_db = -9.0
	add_child(_amb_player)


func set_enabled(p_enabled: bool) -> void:
	enabled = p_enabled
	bgm_enabled = p_enabled
	sfx_enabled = p_enabled
	if not enabled:
		if _bgm_player != null:
			_bgm_player.stop()
		if _amb_player != null:
			_amb_player.stop()
	else:
		var prev_mode: String = _current_bgm_mode
		_current_bgm_mode = "none"
		set_music_mode(prev_mode)


func set_bgm_enabled(p_bgm: bool) -> void:
	bgm_enabled = p_bgm
	enabled = bgm_enabled or sfx_enabled
	if not bgm_enabled:
		if _bgm_player != null:
			_bgm_player.stop()
		if _amb_player != null:
			_amb_player.stop()
	else:
		var prev_mode: String = _current_bgm_mode
		_current_bgm_mode = "none"
		set_music_mode(prev_mode)


func set_sfx_enabled(p_sfx: bool) -> void:
	sfx_enabled = p_sfx
	enabled = bgm_enabled or sfx_enabled


func set_music_mode(mode: String) -> void:
	if _current_bgm_mode == mode:
		return
	_current_bgm_mode = mode
	if not bgm_enabled:
		return
	if mode == "office":
		if _amb_player != null and _amb_player.playing:
			_amb_player.stop()
		if _bgm_player != null and _streams.has("office_bgm"):
			_bgm_player.stream = _streams["office_bgm"] as AudioStream
			_bgm_player.play()
	elif mode == "match":
		if _bgm_player != null and _bgm_player.playing:
			_bgm_player.stop()
		if _amb_player != null and _streams.has("crowd_ambient"):
			_amb_player.stream = _streams["crowd_ambient"] as AudioStream
			_amb_player.play()
	else:
		if _bgm_player != null:
			_bgm_player.stop()
		if _amb_player != null:
			_amb_player.stop()


func play(sfx_name: String) -> void:
	if not sfx_enabled:
		return
	if not _streams.has(sfx_name):
		return
	var stream: AudioStream = _streams[sfx_name] as AudioStream
	if stream == null:
		return
	for p: AudioStreamPlayer in _players:
		if not p.playing:
			p.stream = stream
			p.volume_db = -1.5 if (sfx_name == "goal" or sfx_name == "crowd_roar" or sfx_name == "heartbeat") else (-7.5 if sfx_name == "kick" else -3.5)
			p.play()
			return
	if _players.size() > 0:
		_players[0].stream = stream
		_players[0].play()
