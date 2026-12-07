extends MarginContainer

func _ready() -> void :
    $VBoxContainer / gridcontrol / layer.connect("value_changed", set_value.bind("layer"))
    $VBoxContainer / gridcontrol / xsnap.connect("value_changed", set_value.bind("xsnap"))
    $VBoxContainer / gridcontrol / ysnap.connect("value_changed", set_value.bind("ysnap"))
    $VBoxContainer / gridcontrol / speed.connect("value_changed", set_value.bind("pixel_per_second"))
    $VBoxContainer / audiocontrol / visualscroll / realscroll.connect("drag_ended", drag_music)
    $VBoxContainer / audiocontrol / visualscroll / realscroll.connect("drag_started", func(): is_dragging = true)

func seconds2mmss(total_seconds: float) -> String:

    var seconds: float = fmod(total_seconds, 60.0)
    var minutes: int = int(total_seconds / 60.0) % 60
    var hhmmss_string: String = "%02d:%05.2f" % [minutes, seconds]
    return hhmmss_string

func set_value(value, property):
    EditorGlobals.set_indexed(property, value)
    if property == "pixel_per_second":
        EditorGlobals.set_scrollspeed(value)
        await get_tree().create_timer(0.025).timeout
    if property == "layer":
        EditorGlobals.set_layer(value)
        EditorGlobals.layeroption.changelayer(value)
        await get_tree().create_timer(0.025).timeout

var is_dragging = false
func drag_music(_yippee):
    is_dragging = false
    if !EditorGlobals.audioplayer.stream_paused and !EditorGlobals.allow_scrolling_while_playing: return
    var songpos = ($VBoxContainer / audiocontrol / visualscroll / realscroll.value / 100.0) * EditorGlobals.audioplayer.audiolength
    EditorGlobals.audioplayer.seek(songpos)
func _process(_delta: float) -> void :
    get_parent().get_node("seekblock").visible = !EditorGlobals.audioplayer.stream_paused and !EditorGlobals.allow_scrolling_while_playing
    if !is_dragging:
        var value = (EditorGlobals.audioplayer.raw_position / EditorGlobals.audioplayer.audiolength) * 100
        $VBoxContainer / audiocontrol / visualscroll.value = value
    $VBoxContainer / audiocontrol / Label.text = seconds2mmss(EditorGlobals.raw_time) + " / " + str("%07.2f" % [EditorGlobals.beat_time])

var lastlayer = 0
func _unhandled_input(event: InputEvent) -> void :
    if event is InputEventKey:
        if event.ctrl_pressed:
            return
        if event.pressed and event.keycode == KEY_A:
            $VBoxContainer / gridcontrol / xsnap.value -= 1
        if event.pressed and event.keycode == KEY_D:
            $VBoxContainer / gridcontrol / xsnap.value += 1
        if event.pressed and event.keycode == KEY_S:
            $VBoxContainer / gridcontrol / ysnap.value -= 1
        if event.pressed and event.keycode == KEY_W:
            $VBoxContainer / gridcontrol / ysnap.value += 1
        if event.pressed and event.keycode == KEY_Q:
            $VBoxContainer / gridcontrol / layer.value -= 1
        if event.pressed and event.keycode == KEY_E:
            $VBoxContainer / gridcontrol / layer.value += 1
        if event.pressed and event.keycode == KEY_T:
            if $VBoxContainer / gridcontrol / layer.value == -99999:
                $VBoxContainer / gridcontrol / layer.value = lastlayer
            else:
                lastlayer = $VBoxContainer / gridcontrol / layer.value
                $VBoxContainer / gridcontrol / layer.value = -99999
        if event.pressed and event.keycode == KEY_BRACKETLEFT:
            if EditorGlobals.audioplayer.pitch_scale - 0.25 <= 0.25:
                return
            EditorGlobals.audioplayer.pitch_scale -= 0.25
        if event.pressed and event.keycode == KEY_BRACKETRIGHT:
            EditorGlobals.audioplayer.pitch_scale += 0.25
        if event.pressed and event.keycode == KEY_BACKSLASH:
            EditorGlobals.audioplayer.pitch_scale = 1
        if event.pressed and event.keycode == KEY_F4:
            OS.alert("This chart is ass. Session terminated.","RushEditor")
    if event.is_action_pressed("scrollupctrl"):
            $VBoxContainer / gridcontrol / speed.value += 0.1
    if event.is_action_pressed("scrolldownctrl"):
            $VBoxContainer / gridcontrol / speed.value -= 0.1
