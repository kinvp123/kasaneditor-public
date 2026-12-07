@tool
class_name H6Format
extends Resource


@export var font_size: float = 0.857: set = _set_font_size

@export var is_bold: = false: set = _set_is_bold

@export var is_italic: = false: set = _set_is_italic

@export var is_underlined: = false: set = _set_is_underlined

@export var override_font_color: bool = false: set = _set_override_font_color

@export var font_color: Color = Color.WHITE: set = _set_font_color

func _init() -> void :
    resource_local_to_scene = true

func _set_font_size(new_font_size: float) -> void :
    font_size = new_font_size
    emit_changed()

func _set_override_font_color(enabled: bool) -> void :
    override_font_color = enabled
    emit_changed()

func _set_font_color(new_font_color: Color) -> void :
    font_color = new_font_color
    emit_changed()

func _set_is_bold(new_is_bold: bool) -> void :
    is_bold = new_is_bold
    emit_changed()

func _set_is_italic(new_is_italic: bool) -> void :
    is_italic = new_is_italic
    emit_changed()

func _set_is_underlined(new_is_underlined: bool) -> void :
    is_underlined = new_is_underlined
    emit_changed()
