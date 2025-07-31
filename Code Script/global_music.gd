extends AudioStreamPlayer

func _ready() -> void:
	bus = "Master"

func play_music(music:AudioStream, volume:float=0.0) -> void:
	if stream == music:
		return

	stream = music
	volume_db = volume
	play()

func play_sfx(sound:AudioStream, volume:float=0.0) -> void:
	var fx: AudioStreamPlayer = AudioStreamPlayer.new()
	add_child(fx)

	fx.bus = "SFX"
	fx.stream = sound
	fx.volume_db = volume
	fx.autoplay = true

	await fx.finished
	fx.queue_free()
