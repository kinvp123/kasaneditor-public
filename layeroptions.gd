extends VBoxContainer

var curlayer = 0
func _ready() -> void :
    EditorGlobals.layeroption = self
    $indspeed / OptionButton.connect("item_selected", itemselected)
    $childs / OptionButton.connect("text_changed", putchilds)

func changelayer(layer: int):
    $Label2.text = "Current Layer : " + str(layer)
    curlayer = layer

    if EditorGlobals.keepspeed.has(str(layer)):
        var ind = 0
        if EditorGlobals.keepspeed[str(layer)] == true: ind = 1
        $indspeed / OptionButton.selected = ind
    else:
        $indspeed / OptionButton.selected = 0
    if EditorGlobals.parents.has(str(layer)):
        $childs / OptionButton.text = str(EditorGlobals.parents[str(layer)])
    else:
        $childs / OptionButton.text = ""

func itemselected(index: int):
    keepspeed(curlayer, index == 1)

func keepspeed(layer: int = 0, yes: bool = false):
    EditorGlobals.keepspeed[str(layer)] = yes

func putchilds(newtext: String):
    print("ahh")
    var tonumber = newtext.is_valid_int()
    if newtext == "":
        EditorGlobals.parents.erase([str(EditorGlobals.layer)])
    if tonumber:
        tonumber = int(newtext)
    else: return
    EditorGlobals.parents[str(EditorGlobals.layer)] = str(tonumber)
