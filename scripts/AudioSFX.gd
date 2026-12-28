class_name AudioSFX
extends Node
## SEGA 創造球會特大號 2002 — 音效管理器 (4 通道 AudioStreamPlayer 物件池)

const SFX_KEYS: Array[String] = ["click", "coin", "whistle", "goal", "hikari", "fail"]
const POOL_SIZE: int = 4

var enabled: bool = true

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_idx: int = 0
var _initialized: bool = false


func _ready() -> void:
	_ensure_initialized()


func _ensure_initialized() -> void:
	if _initialized:
		return
	_initialized = true
	for key: String in SFX_KEYS:
		var path: String = "res://assets/audio/%s.wav" % key
		if ResourceLoader.exists(path):
			var res: Resource = ResourceLoader.load(path)
			if res is AudioStream:
				_streams[key] = res
	for i: int in range(POOL_SIZE):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "SFXPlayer_%d" % i
		add_child(player)
		_players.append(player)


func play(sfx_name: String, vol_db: float = 0.0) -> void:
	if not enabled:
		return
	_ensure_initialized()
	if not _streams.has(sfx_name):
		return
	var stream_obj: Variant = _streams[sfx_name]
	if not (stream_obj is AudioStream):
		return
	if _players.is_empty():
		return

	var chosen: AudioStreamPlayer = null
	for p: AudioStreamPlayer in _players:
		if not p.playing:
			chosen = p
			break
	if chosen == null:
		chosen = _players[_next_idx % _players.size()]
		_next_idx = (_next_idx + 1) % _players.size()

	chosen.stream = stream_obj as AudioStream
	chosen.volume_db = vol_db
	chosen.play()
