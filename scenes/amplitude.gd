extends Button

var holding = false
var initvalue = {}

func _process(delta: float) -> void :
    if !visible:
        holding = false
        return

func _input(event: InputEvent) -> void :
    if !visible:
        return
    if event is InputEventMouseButton:
        if !event.pressed and holding:
            holding = false
            print("oo")

func _on_button_down() -> void :
    holding = true
    initvalue = get_parent().get_parent().values
