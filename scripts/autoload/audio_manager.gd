extends Node

const BUS_MUSIC: String = "Master"
const BUS_SFX: String = "Master"

var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var music_registry: Dictionary[StringName, AudioStream] = {}
var sfx_registry: Dictionary[StringName, AudioStream] = {}

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = BUS_MUSIC
	add_child(music_player)
	for _i in 3:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = BUS_SFX
		add_child(player)
		sfx_players.append(player)

func register_music(id: StringName, stream: AudioStream) -> void:
	music_registry[id] = stream

func register_sfx(id: StringName, stream: AudioStream) -> void:
	sfx_registry[id] = stream

func play_music(id: StringName) -> void:
	if not music_registry.has(id):
		return
	if music_player.stream == music_registry[id] and music_player.playing:
		return
	music_player.stream = music_registry[id]
	music_player.play()

func stop_music() -> void:
	music_player.stop()

func play_sfx(id: StringName) -> void:
	if not sfx_registry.has(id):
		return
	for player in sfx_players:
		if not player.playing:
			player.stream = sfx_registry[id]
			player.play()
			return
	sfx_players[0].stop()
	sfx_players[0].stream = sfx_registry[id]
	sfx_players[0].play()
