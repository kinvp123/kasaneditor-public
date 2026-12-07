extends VBoxContainer

func _ready() -> void :
    for child in get_children():
        if str(child.name) == "Label":
            continue
        child.get_node("OptionButton").connect("item_selected", option.bind(str(child.name)))

func option(value: int, opname: String):
    if opname == "opaq":
        EditorGlobals.opaq = value == 1
    if opname == "showtri":
        EditorGlobals.showtri = value == 1
    if opname == "keeplayer":
        EditorGlobals.keeplayer = value == 1
    if opname == "collmask":
        EditorGlobals.collmask = value == 1
    if opname == "quantization":
        EditorGlobals.note_quant = value == 1
        EditorGlobals.reload_preview()
