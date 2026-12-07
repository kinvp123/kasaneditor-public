extends Control

var file_node
var _path: String
var _fname: String

func _ready() -> void:
    visible = false

func show_prompt(latest: String, path: String):
    _path = path
    _fname = latest
    get_node("VBoxContainer/time").text = "Last Backup: " + latest
    file_node = EditorGlobals.file_node
    var popups = get_parent()
    popups.visible = true
    popups.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    popups.mouse_filter = Control.MOUSE_FILTER_STOP
    visible = true
    set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    get_node("VBoxContainer/chartload").pressed.connect(on_chartload, CONNECT_ONE_SHOT)
    get_node("VBoxContainer/backupload").pressed.connect(on_backupload, CONNECT_ONE_SHOT)
    get_node("VBoxContainer/cancel").pressed.connect(on_cancel, CONNECT_ONE_SHOT)

func on_chartload():
    get_parent().visible = false
    visible = false
    file_node.open_chart(file_node._pending_path, file_node._pending_ogg, file_node._pending_mp3)
    file_node.load_from_chart(_path)

func on_backupload():
    get_parent().visible = false
    visible = false
    file_node.open_chart(file_node._pending_path, file_node._pending_ogg, file_node._pending_mp3)
    file_node.load_from_backup(_path, _fname)

func on_cancel():
    get_parent().visible = false
    visible = false
