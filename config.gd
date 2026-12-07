extends VBoxContainer


func _ready() -> void :
    await get_tree().create_timer(0.1).timeout
    if EditorGlobals.editordata.has("config"):
        for conf in EditorGlobals.editordata["config"].keys():
            if has_node(conf):
                var valll: SpinBox = get_node(conf).get_node("value")
                valll.set_value_no_signal(EditorGlobals.editordata["config"][conf])
                changevalue(valll.value, str(valll.get_parent().name))
    $musicvol / value.connect("value_changed", changevalue.bind("musicvol"))
    $hitsoundvol / value.connect("value_changed", changevalue.bind("hitsoundvol"))
    if has_node("legacy_occlusion"):
        $legacy_occlusion.selected = 1 if EditorGlobals.legacy_occlusion else 0
        $legacy_occlusion.connect("item_selected", changevalue.bind("legacy_occlusion"))
    $playerspeed / value.connect("value_changed", changevalue.bind("playerspeed"))
    $prevquality / value.connect("value_changed", changevalue.bind("prevquality"))
    if has_node("autosave"):
        $autosave / value.connect("item_selected", changevalue.bind("autosave_interval"))
        $autosave / value.selected = _autosave_index(EditorGlobals.autosave_interval)
    if has_node("allowscrolling"):
        $allowscrolling / value.selected = 1 if EditorGlobals.allow_scrolling_while_playing else 0
        $allowscrolling / value.connect("item_selected", changevalue.bind("allow_scrolling_while_playing"))
    if has_node("reloadmacro"):
        $reloadmacro / value.selected = 0 if EditorGlobals.macro_reload_on_save == false else 1
        $reloadmacro / value.connect("item_selected", changevalue.bind("macro_reload_on_save"))
    if has_node("quantization"):
        $quantization / value.selected = 0 if EditorGlobals.note_quant == false else 1
        $quantization / value.connect("item_selected", changevalue.bind("note_quant"))

func release_focus_all():
    for child in get_children():
        if child is OptionButton:
            child.release_focus()
        elif child.get_child_count() > 0:
            for sub in child.get_children():
                if sub is OptionButton or sub is SpinBox:
                    sub.release_focus()

func changevalue(value, type):
    release_focus_all()
    if type == "musicvol":
        EditorGlobals.audioplayer.volume_db = linear_to_db(value)
    if type == "hitsoundvol":
        var bus_idx = AudioServer.get_bus_index("hitsound")
        if bus_idx >= 0:
            AudioServer.set_bus_volume_db(bus_idx, linear_to_db(value))

    if type == "playerspeed":
        EditorGlobals.playerspeed = value
        EditorGlobals.reload_preview()
    if type == "editorsize":
        get_tree().root.content_scale_factor = value
    if type == "prevquality":
        EditorGlobals.preview.get_parent().get_parent().scaling_3d_scale = EditorGlobals.editordata.config["prevquality"]

    if type == "legacy_occlusion":
        EditorGlobals.legacy_occlusion = value == 1
        EditorGlobals.reload_preview()
    if type == "autosave_interval":
        var options = [120.0, 300.0, 600.0, -1.0]
        EditorGlobals.autosave_interval = options[value] if value < options.size() else 120.0
    if type == "macro_reload_on_save" and value == 1:
        EditorGlobals.macro_reload_on_save = true
    if type == "macro_reload_on_save" and value == 0:
        EditorGlobals.macro_reload_on_save = false
    if type == "allow_scrolling_while_playing":
        EditorGlobals.allow_scrolling_while_playing = value == 1
    if type == "note_quant":
        EditorGlobals.note_quant = value == 1
        EditorGlobals.reload_preview()
    if !EditorGlobals.editordata.has("config"):
        EditorGlobals.editordata["config"] = {}

    EditorGlobals.editordata["config"][type] = value


func _autosave_index(interval: float) -> int:
    var options = [120.0, 300.0, 600.0, -1.0]
    return options.find(interval) if options.has(interval) else 0

func _process(delta: float) -> void :
    pass
