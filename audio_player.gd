extends Node

signal exist

var player: AudioStreamPlayer
var _pending_stream: String = ""
var _load_id: int = 0
var _last_seek_pos: float = 0.0
@export var bus: String = "master"

@export var stream: String:
    set(value):
        stream = value
        if player == null:
            _pending_stream = value
            return
        load_stream(value)

func load_stream(value: String):
    if value == null or value == "": return
    var aud = FileAccess.get_file_as_bytes(value)
    if aud.is_empty(): return
    var ext = value.get_extension().to_lower()
    var s
    if ext == "mp3":
        s = AudioStreamMP3.new()
        s.data = aud
    elif ext == "ogg":
        s = AudioStreamOggVorbis.load_from_buffer(aud)
    elif ext == "wav":
        s = AudioStreamWAV.new()
        s.data = aud
    else:
        return
    _load_id += 1
    var my_id = _load_id
    player.stream = s
    player.play(0)
    await get_tree().process_frame
    if my_id != _load_id: return
    player.stream_paused = true

@export var playing: bool = false:
    set(val):
        playing = val
        if player == null: return
        if playing:
            play(0)
        else:
            player.stop()

@export var volume_db: float = 0.0:
    set(val):
        volume_db = val
        if player == null: return
        player.volume_db = val

@export var volume_linear: float = 1:
    set(val):
        volume_linear = val
        if player == null: return
        player.volume_db = linear_to_db(val)

func seek(pos = 0):
    if player == null: return
    _last_seek_pos = clampf(pos, 0.0, audiolength)
    player.stream_paused = true
    player.play(_last_seek_pos)
    await get_tree().process_frame
    player.stream_paused = stream_paused

func play(pos = 0):
    if player == null or player.stream_paused == true: return
    player.play(pos)

func stop():
    if player == null: return
    player.stop()

var playback_position: float = 0:
    get():
        if player == null: return playback_position
        var t = player.get_playback_position() - 0.02
    # So the reason this is -0.02 instead of global offset is that global offset is WEIRD
    # It keeps dynamically changing which makes the timeline stutter...
        if !stream_paused:
            t += AudioServer.get_time_since_last_mix()
        t = clampf(t, 0.0, audiolength)
        playback_position = t
        return t

var raw_position: float:
    get():
        if player == null: return 0.0
        if stream_paused: return _last_seek_pos
        return player.get_playback_position()

var audiolength: float = 0:
    get():
        if player == null or player.stream == null: return audiolength
        audiolength = player.stream.get_length()
        return audiolength

var stream_paused: bool = false:
    set(val):
        stream_paused = val
        if player == null: return
        player.stream_paused = val
        player.volume_db = -80.0 if val else linear_to_db(volume)

var volume = 1:
    set(val):
        volume = val
        if player == null: return
        player.volume_db = linear_to_db(val)

var pitch_scale: float = 1:
    set(val):
        pitch_scale = val
        if player == null: return
        player.pitch_scale = val

func _ready() -> void:
    player = AudioStreamPlayer.new()
    player.bus = bus
    add_child(player)
    if _pending_stream != "":
        load_stream(_pending_stream)
        _pending_stream = ""
    emit_signal("exist")

func _exit_tree() -> void:
    if player != null:
        player.stop()
