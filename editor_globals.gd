extends Node

var editorwindow: TabContainer
var preview
var audioplayer


var chartpath = ""
var groups = {
}


var editor: Control
var pixel_per_second: int = 400
var xsnap: int = 1
var ysnap: int = 5
var layer: int = 0

var file_node

var parents = {}
var offset: float = 0
var basebpm: float = 128
var bpmchanges: Array = []
var currentbpm: float = 128
var beat_per_second: float = 60.0 / basebpm
var ms_time: float = 0
var raw_time: float = 0
var beat_time: float = 0
var songid = 1


var selection: Array = []
var copy_data: Dictionary = {}
var action_history: Array = []
var undo_history: Array = []
var log_text: RichTextLabel


var speedchanges: Dictionary = {}
var currentspeed: Dictionary = {}
var n_speed: Dictionary = {}
var rawplayerspeed = 1
var playerspeed: float = 1 * rawplayerspeed
var audioplaying: bool = false
var speedchanged = true
var scrolling = false

var tweens: Dictionary = {}
var tweenvalues: Dictionary = {}
var lasttween: Dictionary = {}
var tweenchanged: Dictionary = {}


var trackpos: float = 0
var gimmicklane = []
var gimmickobj: MeshInstance3D
var camocclude = [-40, 40]

signal reload
signal reload_prev


var showtri = false
var keeplayer = false
var collmask = false
var note_quant = false
var opaq = false
var layeroption

var keepspeed = {}
var legacy_occlusion: bool = false
var autosave_interval: float = 120.0
var allow_scrolling_while_playing: bool = false
var macro_reload_on_save: bool = false

var title: String = "Song Name"
var artist: String = "Artist Name"
var charter: String = "Charter Name"
var diff: String = "Exposition 0"

signal meta_loaded

func _ready() -> void :
    if FileAccess.file_exists("user://user.json"):
        var faccess = FileAccess.open("user://user.json", FileAccess.READ)
        editordata = faccess.get_var()
        if editordata == null:
            DirAccess.remove_absolute("user://user.json")
            editordata = {
                        "config": {
                            "musicvol": 1, 
                            "hitsoundvol": 1, 
                            "playerspeed": 1.4, 
                            "prevquality": 1,
                            "legacy_occlusion": false,
                            "autosave_interval": 120.0,
                            "allow_scrolling_while_playing": false
                        }
                    }
        if editordata.has("config") and editordata.config.has("legacy_occlusion"):
            legacy_occlusion = editordata.config["legacy_occlusion"]
        if editordata.has("config") and editordata.config.has("autosave_interval"):
            autosave_interval = editordata.config["autosave_interval"]
        if editordata.has("config") and editordata.config.has("allow_scrolling_while_playing"):
            allow_scrolling_while_playing = editordata.config["allow_scrolling_while_playing"]

var lasttime = 0
func _process(delta: float) -> void :

    trackpos = (beat_time * pixel_per_second)


    currentspeed = {}
    for currentlayer in speedchanges.keys():
        currentspeed[currentlayer] = integrate_beat_time_fast(beat_time, currentlayer)
    gimmickobj.visible = false
    for gimmick in gimmicklane:
        if gimmick["etime"] < beat_time: continue
        if gimmick["stime"] < beat_time and gimmick["etime"] > beat_time:
            gimmickobj.visible = true
            gimmickobj.get_node("title").text = gimmick["value"]
            gimmickobj.get_node("desc").text = gimmick["desc"]
            var gt = gimmick["gimmicktype"]
            if gt == "visual":
                gimmickobj.get_node("title").modulate = Color(1.0, 0.485, 0.347, 1.0)
            elif gt == "audio":
                gimmickobj.get_node("title").modulate = Color(0.0, 0.792, 0.99, 1.0)
            elif gt == "both":
                gimmickobj.get_node("title").modulate = Color.MEDIUM_PURPLE
            else:
                gimmickobj.get_node("title").modulate = Color.WHITE
    for l in tweens.keys():
        var tracks: Dictionary = tweens[l]
        tweenchanged[l] = false
        for track in tracks.keys():
            var current_track: Array = tracks[track].duplicate()
            var i_kf = current_track.pop_front()
            var value: float = 0
            for f_kf in current_track:
                if beat_time > i_kf.stime and beat_time < f_kf.stime:
                    var prog_delta: float = (beat_time - i_kf.stime)
                    var kf_delta: float = f_kf.stime - i_kf.stime
                    var value_delta: float = f_kf.value - i_kf.value
                    var prog: float = prog_delta / kf_delta
                    value = progress_to_easing(prog, i_kf.easing) * value_delta + i_kf.value
                    break
                i_kf = f_kf
            if !tweenvalues.has(l):
                tweenvalues[l] = {}
            if !lasttween.has(l):
                lasttween[l] = tweenvalues[l]
            tweenvalues[l][track] = value
            if lasttween[l].has(track):
                if value == lasttween[l][track]:
                    tweenchanged[l] = true
        lasttween[l] = tweenvalues[l]

func getvalue(l, prop, faketime):
    if !tweens.has(l):
        return null
    var tracks: Dictionary = tweens[l]
    if !tracks.has(prop):
        return null
    var current_track: Array = tracks[prop].duplicate()
    var i_kf = current_track.pop_front()
    var value: float = 0
    for f_kf in current_track:
        if faketime > i_kf.stime and faketime < f_kf.stime:
            var prog_delta: float = (faketime - i_kf.stime)
            var kf_delta: float = f_kf.stime - i_kf.stime
            var value_delta: float = f_kf.value - i_kf.value
            var prog: float = prog_delta / kf_delta
            value = progress_to_easing(prog, i_kf.easing) * value_delta + i_kf.value
            break
        i_kf = f_kf
    if !tweenvalues.has(l):
        tweenvalues[l] = {}
    return value

func integrate_ms_time(stime):
    var bpmchangestemp = bpmchanges.duplicate()
    if bpmchangestemp == []:
        bpmchangestemp = [{"stime": 0, "value": basebpm}, {"stime": 9999, "value": basebpm}]
    var integrated_ms_time: float = 0
    var lastbpm = bpmchangestemp.pop_front()
    for n in bpmchangestemp:
        if stime > n["stime"] and stime > lastbpm["stime"]:
            integrated_ms_time += (n["stime"] - lastbpm["stime"]) * (lastbpm["value"] / basebpm)
        if stime < n["stime"] and stime >= lastbpm["stime"]:
            integrated_ms_time += (stime - lastbpm["stime"]) * (lastbpm["value"] / basebpm)
            currentbpm = 1.0 / (lastbpm["value"] / basebpm)
        lastbpm = n
    return integrated_ms_time

var speedchanges_optimizer = {}
func integrate_beat_time(stime, currentlayer):
    var speedtrack = [{"value": 1, "stime": 0.0}, {"value": 1, "stime": 99999.0}]
    if !speedchanges.has(currentlayer):
        return stime
    else:
        speedtrack = speedchanges[currentlayer]
    var integrated_beat_time: float = 0
    var last_speed = speedtrack.front()
    for n in speedtrack:
        if stime > n["stime"] and stime > last_speed["stime"] and speedchanged:
            integrated_beat_time += (n["stime"] - last_speed["stime"]) * last_speed["value"]
        if stime <= n["stime"] and stime >= last_speed["stime"]:
            integrated_beat_time += (stime - last_speed["stime"]) * last_speed["value"]
            break
        last_speed = n
    return integrated_beat_time

func integrate_beat_time_fast(stime, currentlayer):
    var speedtrack = [{"value": 1, "stime": 0.0, "sum": 0.0}, {"value": 1, "stime": 99999.0, "sum": 0.0}]
    if !speedchanges.has(currentlayer):
        speedtrack = [{"value": 1, "stime": 0.0, "sum": 0.0}, {"value": 1, "stime": 99999.0, "sum": 0.0}]
        return stime
    else:
        speedtrack = speedchanges[currentlayer].duplicate(true)

    if !n_speed.has(currentlayer):
        n_speed[currentlayer] = 0
    var ispeed = {"value": 1, "stime": 0.0, "sum": 0.0}
    n_speed[currentlayer] = speedtrack.find_custom( func(a): return a.stime >= stime) - 1
    ispeed = speedtrack[n_speed[currentlayer]]












    var integrated_beat_time: float = 0
    integrated_beat_time = (stime - ispeed["stime"]) * ispeed["value"] + ispeed["sum"]
    return integrated_beat_time

func reload_preview():
    emit_signal("reload_prev")

func deselect():
    for note in selection:
        if note == null: continue
        note.modulate.g = 1
        note.modulate.b = 1
    EditorGlobals.selection = []
var lowest_stime = 0
func copy(logged = true):
    var objcount = 0
    var newnote = []
    var lowest = 9999999999999
    for note in selection:
        if note == null:
            continue
        var currentnoteval = note.values.duplicate()
        if currentnoteval.stime < lowest:
            lowest = currentnoteval.stime
        newnote.append(currentnoteval)
    for note in newnote:
        note.stime -= lowest
        if note.has("etime"):
            note.etime -= lowest
    copy_data = {}
    for note in newnote:
        copy_data[note.object.get_parent().get_parent().name] = []
    for note in newnote:
        objcount += 1
        copy_data[note.object.get_parent().get_parent().name].append(note)
    DisplayServer.clipboard_set(JSON.stringify(copy_data))
    if logged:
        log_action("Copied " + str(objcount) + " objects")
    lowest_stime = lowest
    return copy_data
func paste(stime, logged = true, select = false):

    EditorGlobals.deselect()
    var getclipboard = DisplayServer.clipboard_get()
    var jsang = JSON.new()
    var error = jsang.parse(getclipboard)
    var dup_copy_Data = {}
    if error == OK:
        dup_copy_Data = JSON.parse_string(getclipboard)
    else:
        log_action("Invalid copy data. Try recopying the note again")
        return

    var objcount = 0

    for lane in dup_copy_Data.keys():
        var grabbedlane = editor.get_node("VSplitContainer/HSplitContainer/bottom").get_node(lane)
        if grabbedlane == null:
            grabbedlane = editor.get_node("VSplitContainer/HSplitContainer/bottom/interpolator").get_node(lane)
        for object: Dictionary in dup_copy_Data[lane]:
            object.stime += stime
            if object.has("etime"):
                object.etime += stime
            if object.has("layer") and !keeplayer:
                object.layer = layer
                preview.reload_layer(layer)
            if object.has("refs"):
                object.erase("refs")
            objcount += 1
        grabbedlane.add_bulk(dup_copy_Data[lane], false, select)
    if logged:
        log_action("Pasted " + str(objcount) + " objects")
    preview.reload_layer(layer)
    if keeplayer:
        emit_signal("reload")

func copyforward():
    var copydata = copy(false)
    var stime_next = -9999
    for lane in copydata.keys():
        for object: Dictionary in copydata[lane]:
            if stime_next < object.stime:
                stime_next = object.stime
            if object.has("etime"):
                if stime_next < (object.etime):
                    stime_next = object.etime
    paste(stime_next + lowest_stime, true, true)







func add_history(node: ColorRect, actionname: String, callable: Callable, objects):
    var new_history = {
        "action_name": actionname, 
        "node": node, 
        "callable": callable, 
        "objects": objects
    }
    action_history.append(new_history)

func undo():
    var currentaction = action_history.pop_back()
    if currentaction == null: return
    currentaction["callable"].call(currentaction["objects"], true)
    log_action("Undo " + currentaction["action_name"])
    reload_preview()

func redo():
    var currentaction = undo_history.pop_back()
    if currentaction == null: return
    currentaction["callable"].call(currentaction["objects"], true)
    reload_preview()

func log_action(actionname: String):
    var action = str(Time.get_time_string_from_system()) + " - " + str(actionname)
    log_text.text = log_text.text + "\n" + str(action)
    log_text.set_deferred("scroll_vertical", log_text.get_v_scroll_bar().max_value)

var disable: Array = []

func set_scrollspeed(speed):
    disable = ["prev"]
    pixel_per_second = 400 * speed
    emit_signal("reload", ["scrollspeed"])
    disable = []

func set_layer(lay):
    layer = lay
    emit_signal("reload", ["xpos", "velocity", "prevreload", "prev", "visibleonly"])

var editordata = {
    "config": {
        "musicvol": 1, 
        "hitsoundvol": 1, 
        "playerspeed": 1.4, 
        "prevquality": 1,
        "legacy_occlusion": false,
        "autosave_interval": 120.0,
        "allow_scrolling_while_playing": false
    }
}

func save_editor_data():
    var editorfile = FileAccess.open("user://user.json", FileAccess.WRITE)
    editorfile.store_var(editordata)
    if editordata.has("config"):
        if editordata.config.has("prevquality"):
            preview.get_parent().get_parent().scaling_3d_scale = editordata.config["prevquality"]
        if editordata.config.has("legacy_occlusion"):
            legacy_occlusion = editordata.config["legacy_occlusion"]
        if editordata.config.has("autosave_interval"):
            autosave_interval = editordata.config["autosave_interval"]
        if editordata.config.has("allow_scrolling_while_playing"):
            allow_scrolling_while_playing = editordata.config["allow_scrolling_while_playing"]
    else:
        editordata["config"] = {
                            "musicvol": 1, 
                            "hitsoundvol": 1, 
                            "playerspeed": 1.4, 
                            "prevquality": 1
                        }
    editorfile.close()

func _exit_tree() -> void :
    save_editor_data()

var playchart = {}

func progress_to_easing(progress, easing = "l"):
    if easing == "l":
        return Tween.interpolate_value(0, 1.0, progress, 1, Tween.TRANS_LINEAR, Tween.EASE_OUT)
    if easing == "0":
        return 0
    if easing == "1":
        return 1
    if easing == "si":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_SINE, Tween.EASE_IN)
    if easing == "2i":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUAD, Tween.EASE_IN)
    if easing == "3i":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_CUBIC, Tween.EASE_IN)
    if easing == "4i":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUART, Tween.EASE_IN)
    if easing == "5i":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUINT, Tween.EASE_IN)
    if easing == "eli":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_ELASTIC, Tween.EASE_IN)
    if easing == "exi":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_EXPO, Tween.EASE_IN)
    if easing == "bai":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_BACK, Tween.EASE_IN)

    if easing == "so":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_SINE, Tween.EASE_OUT)
    if easing == "2o":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
    if easing == "3o":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_CUBIC, Tween.EASE_OUT)
    if easing == "4o":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUART, Tween.EASE_OUT)
    if easing == "5o":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUINT, Tween.EASE_OUT)
    if easing == "elo":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_ELASTIC, Tween.EASE_OUT)
    if easing == "exo":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_EXPO, Tween.EASE_OUT)
    if easing == "bao":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_BACK, Tween.EASE_OUT)

    if easing == "sio":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
    if easing == "2io":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
    if easing == "3io":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
    if easing == "4io":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUART, Tween.EASE_IN_OUT)
    if easing == "5io":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUINT, Tween.EASE_IN_OUT)
    if easing == "elio":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_ELASTIC, Tween.EASE_IN_OUT)
    if easing == "exio":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_EXPO, Tween.EASE_IN_OUT)
    if easing == "baio":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_BACK, Tween.EASE_IN_OUT)

    if easing == "l":
        return Tween.interpolate_value(0, 1.0, progress, 1, Tween.TRANS_LINEAR, Tween.EASE_OUT)
    if easing == "0":
        return 0
    if easing == "1":
        return 1
    if easing == "si":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_SINE, Tween.EASE_IN)
    if easing == "2i":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUAD, Tween.EASE_IN)
    if easing == "3i":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_CUBIC, Tween.EASE_IN)
    if easing == "4i":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUART, Tween.EASE_IN)
    if easing == "5i":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUINT, Tween.EASE_IN)

    if easing == "so":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_SINE, Tween.EASE_OUT)
    if easing == "2o":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
    if easing == "3o":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_CUBIC, Tween.EASE_OUT)
    if easing == "4o":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUART, Tween.EASE_OUT)
    if easing == "5o":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUINT, Tween.EASE_OUT)

    if easing == "sio":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
    if easing == "2io":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
    if easing == "3io":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
    if easing == "4io":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUART, Tween.EASE_IN_OUT)
    if easing == "5io":
        return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_QUINT, Tween.EASE_IN_OUT)

    return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_LINEAR, Tween.EASE_OUT)

func reset_all_variables():
    editorwindow = null

    chartpath = ""

    pixel_per_second = 400
    xsnap = 1
    ysnap = 5
    layer = 0

    parents = {}
    offset = 0.0
    basebpm = 128.0
    bpmchanges = []
    currentbpm = 128.0
    beat_per_second = 60.0 / basebpm
    ms_time = 0.0
    raw_time = 0.0
    beat_time = 0.0
    songid = 1

    selection = []
    copy_data = {}
    action_history = []
    undo_history = []
##  log_text = null     This is commented cause I think its unideal to flush logs

    speedchanges = {}
    currentspeed = {}
    n_speed = {}
    rawplayerspeed = 1
    playerspeed = 1.0 * rawplayerspeed
    audioplaying = false
    speedchanged = true
    scrolling = false

    tweens = {}
    tweenvalues = {}


    trackpos = 0.0
    gimmicklane = []
    camocclude = [-25, 25]

    showtri = false
    keeplayer = false
    collmask = false
    note_quant = false
    opaq = false

    keepspeed = {}

    lasttime = 0
    disable = []
    speedchanges_optimizer = {}
    n_speed = {}
    lowest_stime = 0
    editordata = {
        "config": {
            "musicvol": 1, 
            "hitsoundvol": 1, 
            "playerspeed": 1.4, 
            "prevquality": 1
        }
    }
    playchart = {}

func chart_path_uri():
    if OS.has_feature("release_build"):
        return "user://Charts"
    else:
        return "res://Kasaneditor/Charts"
        
