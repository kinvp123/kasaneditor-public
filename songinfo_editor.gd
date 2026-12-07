extends VBoxContainer



func _ready() -> void :
    $songid / songid.connect("text_changed", setsongid)
    $basebpm / basebpm.connect("value_changed", set_basebpm)
    $offset / LineEdit.connect("value_changed", set_offset_ms)

func setsongid(newtext):
    EditorGlobals.songid = newtext

func set_basebpm(val):
    EditorGlobals.basebpm = val
    EditorGlobals.beat_per_second = 60.0 / val
    EditorGlobals.rawplayerspeed = (150.0 / val)

func set_offset_ms(val):
    EditorGlobals.offset = val
