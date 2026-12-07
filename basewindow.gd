extends VBoxContainer

func _ready():
    lastsize = $contents.size.y
    custom_minimum_size = size
    await get_tree().create_timer(0.1).timeout
    if EditorGlobals.editordata.has(str(name)):
        for key in EditorGlobals.editordata[str(name)].keys():
            if key == "global_position":
                if EditorGlobals.editordata[str(name)][key] == Vector2(0, 0):
                    continue
            set_indexed(key, EditorGlobals.editordata[str(name)][key])

var initialsize: Vector2
var tw
var lastsize: float = 0
var min = false
func _on_minmax_pressed():
    min = !min
    $contents.visible = true
    if min:
        $contents.visible = false

var is_dragging = false
func _on_windowtitle_gui_input(_event: InputEvent) -> void :
    if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        if !is_dragging:
            get_parent().move_child(self, get_parent().get_child_count())
            mouseoffset = get_global_mouse_position() - global_position
        is_dragging = true

var mouseoffset: Vector2
func _input(event: InputEvent) -> void :
    if event is InputEventMouseButton:
        if not event.pressed:
            if event.button_index == 1:
                is_dragging = false
                resizey = false
                resizex = false
                resizeminusx = false
                cornersizeright = false
                cornersizeleft = false

func _exit_tree() -> void :
    EditorGlobals.editordata[str(name)] = {
        "global_position": global_position, 
        "size": size
    }
    EditorGlobals.save_editor_data()

var initsize = 0
var resizex = false
var resizey = false
var resizeminusx = false

func _on_bottomresize_button_down() -> void :
    initsize = size
    mouseoffset = get_global_mouse_position()
    resizey = true

func _on_rightresize_button_down() -> void :
    initsize = size
    mouseoffset = get_global_mouse_position()
    resizex = true

func _process(_delta):
    if is_dragging:
        global_position = get_global_mouse_position() - mouseoffset
    if resizey:
        var deltay = (get_global_mouse_position() - mouseoffset + initsize).y
        size.y = deltay
    if resizex:
        var deltax = (get_global_mouse_position() - mouseoffset + initsize).x
        size.x = deltax
    if resizeminusx:
        global_position.x = get_global_mouse_position().x
        if global_position.x > lastxpos:
            global_position.x = lastxpos
        var deltax = ((mouseoffset - get_global_mouse_position()) + initsize).x
        size.x = deltax
    if cornersizeright:
        var delta = ((get_global_mouse_position() - mouseoffset) + initsize)
        size = delta
    if size < initialsize:
        size = initialsize

func _on_leftresize_button_down() -> void :
    initsize = size
    lastxpos = global_position.x
    mouseoffset = get_global_mouse_position()
    resizeminusx = true

var cornersizeright = false
func _on_cornerresizeright_button_down() -> void :
    initsize = size
    mouseoffset = get_global_mouse_position()
    cornersizeright = true

var lastxpos = 0
var cornersizeleft = false
func _on_cornerresizeleft_button_down() -> void :
    initsize = size
    lastxpos = global_position.x
    mouseoffset = get_global_mouse_position()
    resizeminusx = true
    resizey = true
