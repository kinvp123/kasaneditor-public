extends VBoxContainer

var macrosv = {

}
var macroevents = {

}

func add_sv(layer: int = 0, stime: float = 0, svalue: float = 0):
    var curlayer = layer + 500
    if layer < 0:
        curlayer = -500 + layer
    if !macrosv.has(curlayer):
        macrosv[curlayer] = [{"value": 1, "stime": 0}, {"value": 1, "stime": 999999}]
    var ev1 = {
            "value": svalue, 
            "stime": stime, 
            "layer": curlayer
        }
    macrosv[curlayer].append(ev1)
    macrosv[curlayer].sort_custom( func(a, b): return a.stime < b.stime)

func bake_sv():
    var m = 0
    for n in macrosv.keys():
        var newsv: Array = macrosv[n].duplicate()
        var lastsv = newsv.pop_front()
        lastsv.sum = 0
        var sumtime = 0
        var finalsv = [lastsv]
        for sv in newsv:
            sv.sum = (sv.stime - lastsv.stime) * lastsv["value"] + lastsv.sum
            lastsv = sv
            finalsv.append(sv)
        macrosv[n] = finalsv

func add_events(layer: int = 0, type: String = "xpos", stime: float = 0, svalue: float = 0, etime: float = 0, evalue: float = 0, easing: String = ""):
    var curlayer = layer + 500
    if layer < 0:
        curlayer = -500 + layer
    if !macroevents.has(curlayer):
        macroevents[curlayer] = {}
    if !macroevents[curlayer].has(str(type)):
        macroevents[curlayer][str(type)] = [{"stime": 0, "value": 0, "easing": "0"}, {"stime": 99999999, "value": 0, "easing": "0"}]
    var ev1 = {"stime": stime, "value": svalue, "easing": easing}
    var ev2 = {"stime": etime - 1e-08, "value": evalue, "easing": "0"}
    macroevents[curlayer][str(type)].append(ev1)
    macroevents[curlayer][str(type)].append(ev2)
    macroevents[curlayer][str(type)].sort_custom( func(a, b): return a.stime < b.stime)

func add_note(layer: int = 0, stime: float = 0, etime: float = -1, ypos: float = 0, type: int = 0):
    var curlayer = layer + 500
    if layer < 0:
        curlayer = -500 + layer

    EditorGlobals.preview.create_note(
        {
            "stime": stime, 
            "etime": etime, 
            "ypos": ypos, 
            "type": type, 
            "layer": curlayer
        }, 
        true
    )

func log(message: String = ""):
    EditorGlobals.log_text.text = EditorGlobals.log_text.text + "\n" + str(Time.get_time_string_from_system()) + " - " + message

var lua = LuaState.new()

func _ready() -> void :
    lua.open_libraries()
    assert (lua.globals is LuaTable)
    lua.globals["note"] = add_note
    lua.globals["speed"] = add_sv
    lua.globals["event"] = add_events
    lua.globals["print"] = log
    $HBoxContainer / runmacro.connect("pressed", run)
    $HBoxContainer / reset.connect("pressed", reset)

func reload():
    EditorGlobals.reload_preview()

func reset():
    for n in macrosv.keys():
            EditorGlobals.speedchanges.erase(n)
            EditorGlobals.n_speed.erase(n)
    for n in macroevents.keys():
            EditorGlobals.tweens.erase(n)
    EditorGlobals.preview.delmacro()
    macroevents = {}
    macrosv = {}

func layer(layer: int = 0):
    pass

func run():
    reset()
    var macro_text = $MacroEditor.text
    var result = lua.do_string(macro_text)
    if result is LuaError:
        EditorGlobals.log_text.text = EditorGlobals.log_text.text + "\n" + "[color=red]" + str(Time.get_time_string_from_system()) + " - " + "Error in Lua code: " + result.message + "[/color]"
    else:
        EditorGlobals.log_text.text = EditorGlobals.log_text.text + "\n" + str(Time.get_time_string_from_system()) + " - " + "Finished running"
        for n in macroevents.keys():
            EditorGlobals.tweens[n] = macroevents[n]
        bake_sv()
        for n in macrosv.keys():
            EditorGlobals.speedchanges[n] = macrosv[n]
        EditorGlobals.disable = []
        EditorGlobals.preview.reload_notes()

func _on_macro_editor_reload_macro() -> void:
    run()
