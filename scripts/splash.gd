extends Control
## A start-up clip, like the logo screens other games show. Plays
## assets/splash.ogv once per launch, before the title screen. Any key skips it.
## If the file is missing nothing happens.
##
## Godot only plays Ogg Theora video (.ogv), not .mp4. Convert with ffmpeg:
##   ffmpeg -i clip.mp4 -vf scale=1280:720 -c:v libtheora -q:v 8 -c:a libvorbis -q:a 6 splash.ogv
##
## Use: await splash.play_clip("res://assets/splash.ogv")

signal done

const MIN_SECONDS := 2.0        # the clip's length: the last frame is held until then, so its sound is not cut
const FALLBACK_SECONDS := 6.0   # leaves the screen even if the video never reports it has finished

var player: VideoStreamPlayer
var active := false
var grace := 0.0
var started_ms := 0


func play_clip(path: String) -> void:
	var stream: VideoStream = load(path)
	if stream == null:
		await get_tree().process_frame   # so the caller is already waiting
		done.emit()
		return
	player = VideoStreamPlayer.new()
	player.stream = stream
	player.expand = true
	player.size = size
	player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(player)
	player.finished.connect(_on_video_finished)
	visible = true
	active = true
	grace = 0.3
	started_ms = Time.get_ticks_msec()
	player.play()
	await get_tree().create_timer(FALLBACK_SECONDS).timeout
	_finish()


func _on_video_finished() -> void:
	var left := MIN_SECONDS - (Time.get_ticks_msec() - started_ms) / 1000.0
	if left > 0.0:
		await get_tree().create_timer(left).timeout
	_finish()


func _finish() -> void:
	if not active:
		return
	active = false
	if player:
		player.stop()
		player.queue_free()
		player = null
	visible = false
	done.emit()


func _process(delta: float) -> void:
	if active:
		grace = maxf(0.0, grace - delta)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK, true)   # black behind the video


func _input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if grace <= 0.0:
			_finish()
