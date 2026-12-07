extends Control

var _on_save: Callable
var _on_nosave: Callable

func _ready() -> void:
    visible = false
    get_node("VBoxContainer/save").pressed.connect(on_save)
    get_node("VBoxContainer/nosave").pressed.connect(on_nosave)
    get_node("VBoxContainer/cancel").pressed.connect(on_cancel)

func show_prompt(p_text: String, on_save: Callable, on_nosave: Callable):
    _on_save = on_save
    _on_nosave = on_nosave
    get_parent().visible = true
    visible = true
    set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    get_parent().set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    get_parent().mouse_filter = Control.MOUSE_FILTER_STOP

func hide_prompt():
    visible = false
    get_parent().visible = false
    get_parent().mouse_filter = Control.MOUSE_FILTER_IGNORE

func on_save():
    hide_prompt()
    if _on_save.is_valid(): _on_save.call()

func on_nosave():
    hide_prompt()
    if _on_nosave.is_valid(): _on_nosave.call()

func on_cancel():
    hide_prompt()
