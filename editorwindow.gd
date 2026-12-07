extends TabContainer

@onready var multipurposewindow = get_parent().get_parent()
@onready var proptab = $"Property Editor"
func _ready() -> void :
    EditorGlobals.editorwindow = self
    var basekey = proptab.get_node("key")
    basekey.visible = false

func switch_tab(index):
    current_tab = index

var tables = []
var currentobject = null

var objectlists = []
func edit_multiples(object):
    pass

func edit_object(object, valuetype):
    if object == null: return

    switch_tab(proptab.get_index())
    var values = object.values

    for field in tables:
        field.queue_free()
    tables = []

    currentobject = object

    var basekey = proptab.get_node("key")
    basekey.visible = false
    for value in valuetype:
        var newfield = basekey.duplicate()
        proptab.add_child(newfield)
        newfield.visible = true

        newfield.get_node("value").connect("text_changed", set_value.bind(value["field"], value["type"]))
        newfield.get_node("value").connect("text_submitted", textsubmit.bind(value["field"], value["type"], newfield.get_node("value")))
        newfield.get_node("value").connect("focus_exited", textsubmit.bind("", value["field"], value["type"], newfield.get_node("value")))

        newfield.get_node("fieldname").text = value["display"]
        var curvalue = ""
        if values.has(value["field"]):
            curvalue = str(values[value["field"]])
        newfield.get_node("value").text = curvalue
        tables.append(newfield)

var exp = Expression.new()

func textsubmit(value, indexed, type, obj):
    if type == "text":
        return
    var error = exp.parse(value)
    if value == "":
        error = exp.parse(obj.text)

    if error != OK:
        print(exp.get_error_text())
        return
    var result = exp.execute()
    if not exp.has_execute_failed():
        obj.text = str(result)
        set_value(str(result), indexed, type)

func set_value(value, indexed, type):
    if currentobject == null: return
    var conv_value = null

    if type == "float" and value.is_valid_float():
        conv_value = float(value)
    if type == "int" and value.is_valid_int():
        conv_value = int(value)
    if type == "text":
        conv_value = str(value)
    if conv_value == null: return
    currentobject.values[indexed] = conv_value
    currentobject.get_parent().get_parent().reload_note(currentobject, true)
    if str(currentobject.get_parent().get_parent().name) == "velocity":
        EditorGlobals.preview.reload_layer(currentobject.values.layer)
    EditorGlobals.preview.lasttime = -1

func _process(_delta: float) -> void :
    if (currentobject == null) and tables.size() != 0:
        for field in tables:
            field.queue_free()
        tables = []

func _input(event: InputEvent) -> void :
    if Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE):
        multipurposewindow.global_position = get_global_mouse_position()
