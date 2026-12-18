extends Node

const THEME := preload("res://audio/two_for_tea.wav")
const REEL := preload("res://audio/last_crossing.wav")
var reel: AudioStreamPlayer
const NIGHT := preload("res://audio/last_light.wav")
const FIRE := preload("res://audio/hearth.wav")
const WATER := preload("res://audio/shore.wav")
const RAIN := preload("res://audio/rain.wav")
const FX := {
	"bell": preload("res://audio/bell.wav"),
	"chop": preload("res://audio/chop.wav"),
	"bricks": preload("res://audio/bricks.wav"),
	"splash": preload("res://audio/splash.wav"),
	"till": preload("res://audio/till.wav")
}
const STEPS := 5
var music := 3
var effects := 4
var theme: AudioStreamPlayer
var night: AudioStreamPlayer
var hearth: AudioStreamPlayer
var waves: AudioStreamPlayer
var rain: AudioStreamPlayer
var sounds: AudioStreamPlayer
var settings_path := "user://loughside_audio.cfg"
var shore_gain := 0.0
var sample_wait := 0.0


func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(settings_path) == OK:
		music = clampi(config.get_value("volume","music", music), 0, STEPS)
		effects = clampi(config.get_value("volume","effects",effects), 0, STEPS)
	theme = _loop(THEME)
	night = _loop(NIGHT)
	reel = _loop(REEL)
	reel.stop()
	hearth = _loop(FIRE)
	waves = _loop(WATER)
	rain = _loop(RAIN)
	sounds = AudioStreamPlayer.new()
	add_child(sounds)
	sounds.stream = AudioStreamPolyphonic.new()
	sounds.play()


func _loop(sound: AudioStreamWAV) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	add_child(player)
	sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
	sound.loop_begin = 0
	sound.loop_end = roundi(sound.get_length() * sound.mix_rate)
	player.stream = sound
	player.volume_db = -80
	player.play()
	return player


func adjust(music_row: bool, direction: int) -> bool:
	if music_row:
		music = wrapi(music + direction, 0, STEPS + 1)
	else:
		effects = wrapi(effects + direction, 0, STEPS + 1)
		if effects == 0:
			sounds.stop()
			sounds.play()
		else:
			play("till", 0.4)
	var config := ConfigFile.new()
	config.set_value("volume","music", music)
	config.set_value("volume","effects", effects)
	return config.save(settings_path) == OK


func play(key: String, strength := 1.0, pitch := 1.0) -> void:
	if effects == 0 or not sounds.playing:
		return
	var mix := sounds.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if mix:
		mix.play_stream(FX[key], 0.0, linear_to_db(strength * effects / STEPS * 0.46), pitch)


func _fade(layer: AudioStreamPlayer, target: float, delta: float) -> void:
	var current := db_to_linear(layer.volume_db)
	var next := lerpf(current, target, 1.0 - exp(-delta*2.8))
	layer.volume_db = linear_to_db(maxf(next, 0.0001))


func update(delta: float, shore: float, storm: bool, inside: bool, quiet: bool, dark: float, by_fire: bool, showers: bool, session := false, tape_beat := -1) -> void:
	var music_gain := 0.48 * music / STEPS
	var fx_gain := float(effects) / STEPS
	if tape_beat>=0:
		music_gain*=0.18
		shore=1.0 if tape_beat==0 else 0.0
		inside=false
		showers=tape_beat==1
		by_fire=tape_beat>=2
	elif quiet:
		music_gain *= 0.55
		fx_gain *= 0.62
	if storm:
		music_gain *= 0.16
	if session and not reel.playing:
		reel.play()
	_fade(reel, music_gain if session else 0.0, delta)
	if session:
		music_gain=0.0
	elif reel.playing and reel.volume_db < -70:
		reel.stop()
	_fade(theme, music_gain * (1.0 - dark), delta)
	_fade(night, music_gain * dark, delta)
	_fade(hearth, fx_gain * (0.3 if by_fire else 0.0), delta)
	_fade(waves, shore * fx_gain * (0.045 if inside else 0.32), delta)
	var drizzle := 0.04 if inside else 0.12
	_fade(rain, fx_gain * (0.36 if storm else (drizzle if showers else 0.0)), delta)


func hold(paused: bool) -> void:
	for player: AudioStreamPlayer in [theme, reel, night, waves, rain, hearth, sounds]:
		if is_instance_valid(player):
			player.stream_paused=paused


func stop_all() -> void:
	for player: AudioStreamPlayer in [theme, reel, night, waves, rain, hearth, sounds]:
		if is_instance_valid(player):
			player.stop()
