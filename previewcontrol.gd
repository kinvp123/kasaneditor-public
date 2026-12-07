extends HBoxContainer

func _ready() -> void :
    $reload.connect("pressed", reloadprev)
    $aspectratio

@onready var aspectratiocontainer: AspectRatioContainer = get_parent().get_parent().get_node("AspectRatioContainer")

func reloadprev():
    EditorGlobals.reload_preview()

func aspectratio_selected(index: int) -> void :
    if index == 0:
        aspectratiocontainer.ratio = 16 / 9.0
    if index == 1:
        aspectratiocontainer.ratio = 19.5 / 9.0
    if index == 2:
        aspectratiocontainer.ratio = 4.0 / 3.0
