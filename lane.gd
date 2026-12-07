extends ColorRect

var fields: Array = []
var basevalue: Dictionary = {}
var objects: Array = []
var can_place: bool = false
var is_placing: bool = false
var notetype = 0

var is_single: bool = false
var previewpos: Vector2 = Vector2(0, 0)

var lastscrollspeed = EditorGlobals.pixel_per_second

@onready var track: Node2D = $track

var baseobject
@onready var previewnote: Node2D = $laneconfig / previewnote

@onready var control: Dictionary = {
    "add": Callable(self, "add_object"), 
    "del": Callable(self, "delete_object"), 
    "add_bulk": Callable(self, "add_bulk"), 
    "del_bulk": Callable(self, "delete_bulk")
}

func init_base_value():
    fields = []
    for n in $laneconfig / value.get_children():
        var currentkey = str(n.name)
        var type = str(n.get_node("type").value)
        basevalue[currentkey] = {}
        if type == "float":
            basevalue[currentkey]["defaultvalue"] = float(n.get_node("defaultvalue").value)
        if type == "int":
            basevalue[currentkey]["defaultvalue"] = int(n.get_node("defaultvalue").value)
        if type == "text":
            basevalue[currentkey]["defaultvalue"] = str(n.get_node("defaultvalue").value)

        var newfield = {
            "field": str(n.name), 
            "type": type, 
            "display": str(n.get_node("field").value)
        }
        fields.append(newfield)
    previewnote.visible = true
    previewnote.modulate.a = 0
    if $laneconfig.find_child("basenote") != null:
        $laneconfig / basenote.queue_free()
    previewnote.reparent($track)
    is_single = $laneconfig / mode.value == "single"

func set_note_type(type):
    notetype = type

var basenote = preload("res://scenes/basenote.tscn")
var baseev = preload("res://scenes/baseev.tscn")
func _ready() -> void :
    connect("visibility_changed", visibility_changed)
    connect("mouse_entered", func(): can_place = true)
    connect("mouse_exited", func(): can_place = false)
    init_base_value()

    if basevalue.has("ypos"):
        baseobject = basenote
    else:
        baseobject = baseev

    EditorGlobals.connect("reload", reload)

func visibility_changed():
    if visible and lastscrollspeed != EditorGlobals.pixel_per_second:
        for object in objects:
            set_notepos(object, false, [])
        lastscrollspeed = EditorGlobals.pixel_per_second

func reload(disable = []):
    if disable.has("scrollspeed"):
        if visible:
            for object in objects:
                set_notepos(object, false, disable)
            lastscrollspeed = EditorGlobals.pixel_per_second
        return
    if not disable.has("notes"):
        for object in objects:
            reload_note(object, false, disable)
    if str(name) == "velocity" and not disable.has("velocity"):
        for layer in EditorGlobals.speedchanges.keys():
            reload_speedlayer(layer)

func sortbystime():
    objects.sort_custom( func(a, b): return a.values.stime < b.values.stime)

func sortspeed(a, b):
    return a.stime < b.stime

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

    return Tween.interpolate_value(0, 1.0, progress, 1.0, Tween.TRANS_LINEAR, Tween.EASE_OUT)

func cut_speed(speed):
    var speeds_cutted = []
    var cut_count = speed.cuts
    for n in range(0, cut_count + 1):
        var newspeedchange = speed.duplicate()
        var progress = (n / float(cut_count))
        var newstime = ((speed.etime - speed.stime) * progress) + speed.stime
        var newspeed = speed.value + ((speed.evalue - speed.value) * progress_to_easing(progress, speed.easing))
        newspeedchange.stime = newstime
        if progress >= 1:
            newspeedchange.stime -= 1e-06
        newspeedchange.value = newspeed
        if newspeedchange.has("beatvalue"):
            newspeedchange.beatvalue = newstime
        speeds_cutted.append(newspeedchange)
    return speeds_cutted

func cut_bpm_linear(speed):
    var speeds_cutted = []
    var cut_count = speed.cuts
    for n in range(0, cut_count + 1):
        var newspeedchange = speed.duplicate()
        var progress = (n / float(cut_count))
        var newstime = ((speed.etime - speed.stime) * progress) + speed.stime
        var newspeed = speed.value + ((speed.evalue - speed.value) * progress_to_easing(progress, "l"))
        newspeedchange.stime = newstime
        if progress >= 1:
            newspeedchange.stime -= 1e-06
        newspeedchange.value = newspeed
        if newspeedchange.has("beatvalue"):
            newspeedchange.beatvalue = newstime
        speeds_cutted.append(newspeedchange)
    return speeds_cutted

var cooldown = false

func find_index(array: Array, speedinfo):
    var i = array.bsearch_custom(speedinfo, func(a, b): return b.stime >= a.stime, false)
    return i

func speedlane(speedobj):
    var speed = speedobj.values
    var layer = speed.layer
    if !EditorGlobals.speedchanges.has(layer):
        EditorGlobals.speedchanges[layer] = [{"value": 1, "stime": 0, "layer": layer}, {"value": 1, "stime": 999999, "layer": layer}]
    if !speed.has("refs"):
        speed["refs"] = []
    else:
        for ref in speed["refs"]:
            EditorGlobals.speedchanges[ref.layer].erase(ref)
            EditorGlobals.n_speed.erase(ref.layer)
        if speed["refs"].size() > 0:
            reload_speedlayer(speed["refs"][0].layer)
        speed["refs"] = []

    var speedlayer: Array = EditorGlobals.speedchanges[layer]
    var vspeed = {
            "value": speed["value"], 
            "stime": speed["stime"], 
            "layer": layer, 
            "obj": speedobj
        }


    if speed.etime - speed.stime > 0:
        var interpolated = cut_speed(speedobj.values)
        for ispeed in interpolated:
            var newispeed = {
                "value": ispeed["value"], 
                "stime": ispeed["stime"], 
                "layer": layer, 
                "obj": speedobj
            }
            var index = (find_index(speedlayer, newispeed))
            speedlayer.insert(index, newispeed)
            speed["refs"].append(newispeed)
    else:
        var index = (find_index(speedlayer, vspeed))
        speedlayer.insert(index, vspeed)
        speed["refs"].append(vspeed)
    reload_speedlayer(layer)
    EditorGlobals.n_speed.erase(layer)

func eventlane(eventobj):
    var ev = eventobj.values
    var layer = ev.layer
    if !EditorGlobals.tweens.has(layer):
        EditorGlobals.tweens[layer] = {}
    if !EditorGlobals.tweens[layer].has(str(name)):
        EditorGlobals.tweens[layer][str(name)] = [{"stime": -99999, "value": basevalue["value"]["defaultvalue"], "easing": "0"}, {"stime": 99999999, "value": basevalue["value"]["defaultvalue"], "easing": "0"}]
    if !ev.has("refs"):
        ev["refs"] = []
    else:
        for ref in ev["refs"]:
            EditorGlobals.tweens[ref["layer"]][str(name)].erase(ref)
        ev["refs"] = []

    var tweentrack = EditorGlobals.tweens[layer][str(name)]
    var vspeed = {"stime": ev.stime, "value": ev.value, "easing": ev.easing, "layer": layer}

    if ev.etime - ev.stime > 0:
        var secondev = {"stime": ev.etime - 1e-05, "value": ev.evalue, "easing": "0", "layer": layer}
        tweentrack.append(secondev)
        ev["refs"].append(tweentrack.back())
    tweentrack.append(vspeed)
    ev["refs"].append(tweentrack.back())

    tweentrack.sort_custom(sortspeed)

func reload_speedlayer(layer):
    var speedlayer = EditorGlobals.speedchanges[layer]
    var n = 0
    var sum = 0
    var previous = speedlayer.front()
    for sp in speedlayer:
        sum += (sp.stime - previous.stime) * previous.value
        sp["sum"] = sum
        previous = sp

func reconfigurespeedlayer(layer):
    var speedlayer = EditorGlobals.speedchanges[int(layer)]
    var n = 0
    var sum = 0
    var previous = speedlayer.front()
    for sp in speedlayer:
        var delta = (sp.stime - previous.stime)
        if delta <= 1e-06:
            delta = 0
        sum += delta * previous.value
        sp["sum"] = sum
        previous = sp

func speedlane_normal(dummy = null):
    if str(name) == "velocity":
        EditorGlobals.speedchanges = {}
        EditorGlobals.currentspeed = {}
        var speedlayers = {}
        for obj in objects:
            if speedlayers.has(int(obj.values.layer)): continue
            speedlayers[int(obj.values.layer)] = []
        for layers in speedlayers.keys():
            var speed = {
                "value": 1, 
                "stime": 0
            }
            speedlayers[layers].append(speed)
        for obj in objects:
            var currentlayer = obj.values.layer
            obj.values["refs"] = []
            var speed = {
                "value": obj.values["value"], 
                "stime": obj.values["stime"]
            }

            if obj.values.etime - obj.values.stime > 0:
                var interpolated = cut_speed(obj.values)
                for ispeed in interpolated:
                    var newispeed = {
                        "value": ispeed["value"], 
                        "stime": ispeed["stime"]
                    }
                    speedlayers[int(obj.values.layer)].append(newispeed)
                    obj.values["refs"].append(speedlayers[int(obj.values.layer)].back())
            else:
                speedlayers[int(obj.values.layer)].append(speed)
                obj.values["refs"].append(speedlayers[int(obj.values.layer)].back())
        for layers in speedlayers.keys():
            var speed = {
                "value": 1, 
                "stime": 99999999
            }
            speedlayers[layers].append(speed)












        EditorGlobals.speedchanges = speedlayers
        EditorGlobals.reload_preview()

func bpmlane():
    if str(name) == "bpm":
        EditorGlobals.bpmchanges = []
        var bpmchanges = []
        sortbystime()
        var bpmchange = {
            "value": EditorGlobals.basebpm, 
            "stime": 0, 
            "beatvalue": 0
        }
        bpmchanges.append(bpmchange)
        var n = 0
        var oldbpm = bpmchange
        var newtimingsum = 0
        for obj in objects:
            var bpmchangenew = {
                "value": obj.values["value"] * ((obj.values["numerator"] / 4.0) / (obj.values["denominator"] / 4.0)), 
                "stime": obj.values["stime"], 
                "beatvalue": obj.values["stime"], 
            }
            newtimingsum += (bpmchangenew.stime - oldbpm.beatvalue)

            if obj.values.curve != "x" and (objects.size() - 1 >= n + 1):
                bpmchangenew.easing = obj.values.curve
                bpmchangenew.etime = objects[n + 1].values.stime
                bpmchangenew.evalue = objects[n + 1].values.value
                bpmchangenew.cuts = (bpmchangenew.etime - bpmchangenew.stime) / 0.1
                var starttime = obj.values["stime"]
                var endtime = bpmchangenew.etime
                var bpmchange_interpolated = cut_speed(bpmchangenew)
                var intoldbpm = bpmchange_interpolated[0]
                for bpm in bpmchange_interpolated:
                    var newbepm = bpm.duplicate()
                    var alpha = (bpm.stime - starttime) / (endtime - starttime)
                    newtimingsum += ((bpm.stime - intoldbpm.beatvalue) * 1 / (intoldbpm.value / EditorGlobals.basebpm))

                    newbepm.stime = newtimingsum
                    bpmchanges.append(newbepm)
                    intoldbpm = newbepm
                oldbpm = intoldbpm
            else:
                bpmchanges.append(bpmchangenew)
                oldbpm = bpmchangenew.duplicate()
            n += 1
        bpmchange = {
            "value": EditorGlobals.basebpm, 
            "stime": 99999
        }
        bpmchanges.append(bpmchange)
        EditorGlobals.bpmchanges = bpmchanges
        EditorGlobals.reload_preview()

func set_notepos(note, previewreload = true, disable = []):
    var notedata = note.values
    var xpos = notedata.stime * EditorGlobals.pixel_per_second
    if str(name) == "bpm": xpos = notedata.stime * EditorGlobals.pixel_per_second
    if not is_single:
        var ydistance = $down.global_position.y - $up.global_position.y
        var ypos = notedata.ypos * ydistance
        note.global_position.y = $down.global_position.y - ypos
    else:
        note.global_position.y = track.global_position.y

    if notedata.has("etime"):
        note.get_node("long").visible = (notedata.etime - notedata.stime) >= 0
        if (notedata.etime - notedata.stime) >= 0:
            note.get_node("long").size.x = (notedata.etime - notedata.stime) * EditorGlobals.pixel_per_second

    note.position.x = xpos

func reload_note(note, previewreload = true, disable = []):
    var notedata = note.values
    if notedata.has("layer") and not (disable.has("layer")):
            if notedata.layer == EditorGlobals.layer:
                note.modulate.a = 1
                note.get_node("note").visible = true
                note.hidenote = false
                if notedata.has("value"):
                    note.modulate.a = 1
                    note.visible = true
                note.get_node("note").get_node("collision").monitorable = true
            else:
                if notedata.has("value"):

                    note.visible = false
                else:
                    note.modulate.a = 0.25
                note.get_node("note").visible = false
                note.hidenote = true
                note.get_node("note").get_node("collision").monitorable = false
    if note.has_node("Label") and note.get_node("note").visible:
        note.get_node("Label").text = str(notedata.value)

        note.get_node("long/resize").visible = false
        if notedata.has("etime"):
            if notedata["etime"] != notedata["stime"]:
                note.get_node("long/resize").visible = true
        if note.has_node("long") and notedata.has("evalue"):
            note.get_node("long").text = str(notedata.evalue) + "   "
        else:
            if note.has_node("long"):
                note.get_node("long").text = "   "
    if disable.has("visibleonly"):
        return
    if not (disable.has("xpos")):
        var xpos = notedata.stime * EditorGlobals.pixel_per_second
        if str(name) == "bpm": xpos = notedata.stime * EditorGlobals.pixel_per_second
        if not is_single:
            var ydistance = $down.global_position.y - $up.global_position.y
            var ypos = notedata.ypos * ydistance
            note.global_position.y = $down.global_position.y - ypos
        else:
            note.global_position.y = track.global_position.y

        if notedata.has("etime"):
            note.get_node("long").visible = (notedata.etime - notedata.stime) >= 0
            if (notedata.etime - notedata.stime) >= 0:
                note.get_node("long").size.x = (notedata.etime - notedata.stime) * EditorGlobals.pixel_per_second

        note.position.x = xpos
    if disable.has("lengthonly"):
        return
    if notedata.has("type"):
        note.get_node("Note").visible = false
        note.get_node("Gimmick").visible = false
        note.get_node("Catch").visible = false
        note.get_node("Release").visible = false
        note.get_node("Mine").visible = false
        if notedata.type == 0:
            note.get_node("Note").visible = true
        if notedata.type == 1:
            note.get_node("Catch").visible = true
        if notedata.type == 2:
            note.get_node("Release").visible = true
        if notedata.type == 3:
            note.get_node("Mine").visible = true
        if notedata.type == 4:
            note.get_node("Gimmick").visible = true

    if str(name) == "velocity" and not (disable.has("velocity")):
        speedlane(note)
        reload_speedlayer(notedata.layer)
    if str(name) == "gimmick" and not (disable.has("gimmick")):
        reload_gimmicks()
    if str(get_parent().name) == "interpolator":
        eventlane(note)
    if str(name) == "bpm" and not (disable.has("bpm")):
        bpmlane()
    if previewreload:
        if notedata.has("prevnote"):
            notedata.prevnote.values = notedata
            notedata.prevnote.reload()
            if not (disable.has("prevreload")):
                EditorGlobals.preview.reload_layer(notedata.layer)

func reload_gimmicks():
    var gimmicks = []
    EditorGlobals.gimmicklane = []
    for obj in objects:
        var gimmicktype = "audio"
        if obj.values.has("gimmicktype"):
            gimmicktype = obj.values["gimmicktype"]
        var gimmicknew = {
            "stime": obj.values["stime"], 
            "etime": obj.values["etime"], 
            "value": obj.values["value"], 
            "desc": obj.values["desc"], 
            "gimmicktype": gimmicktype, 
        }
        gimmicks.append(gimmicknew)
    EditorGlobals.gimmicklane = gimmicks

var linecount = 1000
func _draw() -> void :
    var gridpos = snappedf(track.global_position.x, EditorGlobals.pixel_per_second)
    var startpos = track.global_position.x - gridpos
    linecount = 150 * EditorGlobals.xsnap
    var dist = (EditorGlobals.pixel_per_second / float(EditorGlobals.xsnap))
    for n in range(0, linecount):
        var currentpos = startpos + n * dist
        if currentpos <= 0 or currentpos > size.x:
            continue
        var linecolor = Color(1.0, 1.0, 1.0, 1.0)
        var linesize = 6
        if (int(n)) % int(EditorGlobals.xsnap):
            linecolor = Color.WEB_GRAY
            linesize = 2.0
        draw_line(Vector2(currentpos, 0), Vector2(currentpos, size.y), linecolor, linesize)
    if is_single == false:
        var pixels = $down.global_position.y - $up.global_position.y
        var ydist = pixels * (1.0 / (EditorGlobals.ysnap - 1))
        for n in range(0, EditorGlobals.ysnap - 1):
            var lineypos = $down.position.y - ydist * n
            draw_line(Vector2(0, lineypos), Vector2(size.x, lineypos), Color.WEB_GRAY, 2.0)

func add_bulk(note_datas, bulk = true, select = false):
    var object = []
    for note in note_datas:
        var newnote = add_object(note, true, ["prevreload"])
        if select:
            newnote.modulate.g = 0
            newnote.modulate.b = 0
            EditorGlobals.selection.append(newnote)
        object.append(newnote)
    EditorGlobals.reload_preview()
    if !bulk:
        EditorGlobals.add_history(self, "add note", control["del_bulk"], object)
func delete_bulk(note_datas, bulk = false):
    var object = []
    for note in note_datas:
        var del_obj = delete_object(note, true)
        object.append(del_obj)
    if !bulk:
        EditorGlobals.add_history(self, "delete note", control["add_bulk"], object)

func add_object(data, bulk = false, fromload = false, disable = []):
    if !bulk:
        EditorGlobals.deselect()
    var newobject: Node = baseobject.instantiate()
    newobject.visible = true
    track.add_child(newobject)
    if str(name) == "velocity":
        var monitor: Area2D = newobject.get_node("note/collision")
        monitor.set_collision_layer_value(1, true)
        monitor.set_collision_layer_value(2, true)

    var newvalue = basevalue.duplicate()
    if not (data == null):
        newvalue = data.duplicate()
    newvalue["object"] = newobject

    if newvalue.has("refs") and str(name) == "velocity":
        newvalue["refs"] = []

    newobject.values = newvalue
    newobject.get_node("note").get_node("del").connect("pressed", delete_object.bind(newobject))
    newobject.get_node("note").connect("pressed", edit_object.bind(newobject))
    if newobject.values.has("layer"):
        newobject.values["layer"] = int(newvalue.layer)
    if newobject.values.has("evalue") and newobject.has_node("long") and newobject.has_node("long/resize"):
        newobject.get_node("long").get_node("resize").connect("button_down", resize.bind(newobject))

    if newobject.values.has("stime"):
        var dec = float(newobject.values.stime) - int(newobject.values.stime)



    if data.has("ypos"):
        var newnote = EditorGlobals.preview.create_note(newvalue)
        newobject.values["prevnote"] = newnote

    objects.append(newobject)
    if fromload:
        reload_note(newobject, false, disable)
    else:
        reload_note(newobject, true, ["prevreload"])




    if not bulk:
        EditorGlobals.add_history(self, "add note", control["del"], newobject)
    else:
        return newobject

func edit_object(value):
    EditorGlobals.editorwindow.edit_object(value, fields)

func note_delete_anim(note):
    if note.values.has("prevnote"):
        if !note.values.prevnote == null:
            note.values.prevnote.queue_free()
    if note.values.has("refs") and str(name) == "velocity":
        var layer = int(note.values.layer)
        for ref in note.values["refs"]:
            EditorGlobals.speedchanges[layer].erase(ref)
        reload_speedlayer(layer)
        EditorGlobals.preview.reload_layer(layer)
    if note.values.has("refs") and str(get_parent().name) == "interpolator":
        var layer = int(note.values.layer)
        for ref in note.values["refs"]:
            EditorGlobals.tweens[layer][str(name)].erase(ref)
    var tw = get_tree().create_tween().set_parallel(true)
    tw.tween_property(note, "modulate:a", 0, 0.2)
    tw.tween_property(note, "scale", Vector2(0.01, 0.01), 0.2)
    tw.play()
    await get_tree().create_timer(0.2).timeout
    if note == null:
        return
    note.queue_free()
    objects.erase(note)
    if str(name) == "bpm":
        bpmlane()
    if str(name) == "gimmick":
        reload_gimmicks()

func resize(data):
    if data == null: return
    if Input.is_key_pressed(KEY_CTRL): return
    resizevalue = data.values.duplicate()
    previewnote.visible = true
    previewnote.modulate.a = 1
    previewpos = data.position
    is_placing = true
    delete_object_no_anim(data, false)

func delete_object_no_anim(data, bulk = false):
    if data == null:
        return
    var note = data
    if note.values.has("prevnote"):
        if !note.values.prevnote == null:
            note.values.prevnote.queue_free()
    if note.values.has("refs") and str(name) == "velocity":
        var layer = int(note.values.layer)
        for ref in note.values["refs"]:
            EditorGlobals.speedchanges[layer].erase(ref)
        reload_speedlayer(layer)
        EditorGlobals.reload_preview()
    if note.values.has("refs") and str(get_parent().name) == "interpolator":
        var layer = int(note.values.layer)
        for ref in note.values["refs"]:
            EditorGlobals.tweens[layer][str(name)].erase(ref)
    if note == null:
        return
    note.queue_free()
    objects.erase(note)
    if str(name) == "bpm":
        bpmlane()
    if str(name) == "gimmick":
        reload_gimmicks()

    var value = data.values
    if not bulk:
        EditorGlobals.add_history(self, "delete note", control["add"], value)
    else:
        return value

func delete_object(data, bulk = false):
    if data == null:
        return
    note_delete_anim(data)
    var value = data.values
    if not bulk:
        EditorGlobals.add_history(self, "delete note", control["add"], value)
    else:
        return value

func snap_x(value) -> float:
    return snappedf(value, (1.0 / EditorGlobals.xsnap) * EditorGlobals.pixel_per_second)

var delay = 60
func _process(delta: float) -> void :
    if !visible: return
    track.position.x = 250 - EditorGlobals.trackpos
    if str(name) == "bpm": track.position.x = 250 - (EditorGlobals.pixel_per_second * EditorGlobals.raw_time)





















    queue_redraw()

    if is_placing:
        previewnote.position = previewpos
        if basevalue.has("etime"):
            var distance = get_global_mouse_position().x - previewnote.global_position.x
            distance = snap_x(distance)
            previewnote.get_node("long").size.x = distance
        if previewnote.has_node("Gimmick"):
            previewnote.get_node("Note").visible = false
            previewnote.get_node("Gimmick").visible = false
            previewnote.get_node("Catch").visible = false
            previewnote.get_node("Release").visible = false
            previewnote.get_node("Mine").visible = false
            if notetype == 0:
                previewnote.get_node("Note").visible = true
            if notetype == 1:
                previewnote.get_node("Catch").visible = true
            if notetype == 2:
                previewnote.get_node("Release").visible = true
            if notetype == 3:
                previewnote.get_node("Mine").visible = true
            if notetype == 4:
                previewnote.get_node("Gimmick").visible = true
        return

    if can_place:
        previewnote.visible = true
        previewnote.global_position = get_global_mouse_position()

        var xpos = previewnote.global_position.x - track.global_position.x
        xpos = snap_x(xpos)
        previewnote.global_position.x = track.global_position.x + xpos

        if is_single:
            previewnote.global_position.y = track.global_position.y
        else:
            previewnote.global_position.y = clampf(previewnote.global_position.y, $up.global_position.y, $down.global_position.y)
            var ypos = (previewnote.global_position.y - $up.global_position.y)
            ypos = snappedf(ypos, ($down.global_position.y - $up.global_position.y) / clamp(EditorGlobals.ysnap - 1, 1, 99999))
            previewnote.global_position.y = $up.global_position.y + ypos
    else:
        previewnote.visible = false

func _unhandled_key_input(event: InputEvent) -> void :
    if Input.is_key_pressed(KEY_CTRL):
        return
    if event is InputEventKey:
        if event.pressed and event.keycode == KEY_1:
            notetype = 0
        if event.pressed and event.keycode == KEY_2:
            notetype = 1
        if event.pressed and event.keycode == KEY_3:
            notetype = 2
        if event.pressed and event.keycode == KEY_4:
            notetype = 3
        if event.pressed and event.keycode == KEY_5:
            notetype = 4

var resizevalue = null
func _input(event: InputEvent) -> void :
    if !visible: return
    if Input.is_action_just_pressed("ui_paste") and can_place:
        var stime = snappedf((previewnote.global_position.x - track.global_position.x) / EditorGlobals.pixel_per_second, (1.0 / EditorGlobals.xsnap))
        EditorGlobals.paste(stime)
    if Input.is_key_pressed(KEY_CTRL):
        return
    if Input.is_action_just_pressed("flip"):
        if str(name) == "lane":
            var objcount = 0
            for note in EditorGlobals.selection:
                if note == null:
                    continue
                if note.values.has("ypos"):
                    note.values.ypos = 1 - note.values.ypos
                    note.get_parent().get_parent().reload_note(note, true)
                    objcount += 1
            EditorGlobals.log_action("Flipped " + str(objcount) + " notes")
        elif str(get_parent().name) == "interpolator":
            var objcount = 0
            for note in EditorGlobals.selection:
                if note == null:
                    continue
                if note.get_parent().get_parent() != self:
                    continue
                note.values.value = - note.values.value
                note.values.evalue = - note.values.evalue
                note.get_parent().get_parent().reload_note(note, true)
                objcount += 1
            if objcount > 0:
                EditorGlobals.log_action("Flipped " + str(objcount) + " event values")
    if Input.is_action_just_pressed("fliplr"):
        if str(get_parent().name) == "interpolator":
            var objcount = 0
            for note in EditorGlobals.selection:
                if note == null:
                    continue
                if note.get_parent().get_parent() != self:
                    continue
                var tempevalue = note.values.evalue
                note.values.evalue = note.values.value
                note.values.value = tempevalue
                note.get_parent().get_parent().reload_note(note, true)
                objcount += 1
            if objcount > 0:
                EditorGlobals.log_action("Flipped " + str(objcount) + " event values")
    if event is InputEventKey and event.pressed and event.keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
        var focused = get_viewport().gui_get_focus_owner()
        if focused: focused.release_focus()

    if Input.is_action_just_pressed("l") or (event is InputEventKey and event.pressed and event.keycode == KEY_RIGHT):
            for note in EditorGlobals.selection:
                if note == null:
                    continue
                if note.get_parent().get_parent() != self:
                    continue
                if note.values.has("stime"):
                    note.values.stime = snappedf(note.values.stime + (1.0 / EditorGlobals.xsnap), (1.0 / EditorGlobals.xsnap))
                    note.values.etime = snappedf(note.values.etime + (1.0 / EditorGlobals.xsnap), (1.0 / EditorGlobals.xsnap))
                    note.get_parent().get_parent().reload_note(note, true)
    if Input.is_action_just_pressed("j") or (event is InputEventKey and event.pressed and event.keycode == KEY_LEFT):
            for note in EditorGlobals.selection:
                if note == null:
                    continue
                if note.get_parent().get_parent() != self:
                    continue
                if note.values.has("stime"):
                    note.values.stime = snappedf(note.values.stime - (1.0 / EditorGlobals.xsnap), (1.0 / EditorGlobals.xsnap))
                    note.values.etime = snappedf(note.values.etime - (1.0 / EditorGlobals.xsnap), (1.0 / EditorGlobals.xsnap))
                    note.get_parent().get_parent().reload_note(note, true)
    if Input.is_action_just_pressed("i") or (event is InputEventKey and event.pressed and event.keycode == KEY_UP):
            for note in EditorGlobals.selection:
                if note == null:
                    continue
                if note.get_parent().get_parent() != self:
                    continue
                if note.values.has("ypos"):
                    note.values.ypos = note.values.ypos + (1.0 / (EditorGlobals.ysnap - 1))
                    note.get_parent().get_parent().reload_note(note, true)
    if Input.is_action_just_pressed("k") or (event is InputEventKey and event.pressed and event.keycode == KEY_DOWN):
            for note in EditorGlobals.selection:
                if note == null:
                    continue
                if note.get_parent().get_parent() != self:
                    continue
                if note.values.has("ypos"):
                    note.values.ypos = note.values.ypos - (1.0 / (EditorGlobals.ysnap - 1))
                    note.get_parent().get_parent().reload_note(note, true)

    if event is InputEventMouseButton:
        if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and can_place:
            previewnote.modulate.a = 0
        if event.pressed and event.button_index == 1 and can_place:
            previewpos = previewnote.position
            is_placing = true
            previewnote.modulate.a = 1
        elif not event.pressed and event.button_index == 1 and is_placing:
            var stime = snappedf((previewnote.global_position.x - track.global_position.x) / EditorGlobals.pixel_per_second, (1.0 / EditorGlobals.xsnap))

            previewnote.modulate.a = 0
            var value = {}
            for val in basevalue.keys():
                value[val] = basevalue[val]["defaultvalue"]
            if value.has("ypos"):
                var ydistance = $down.global_position.y - $up.global_position.y
                var ypos = snappedf(($down.global_position.y - previewnote.global_position.y) / ydistance, 1.0 / clamp(EditorGlobals.ysnap - 1, 1, 99999))
                value.ypos = ypos
                value.type = notetype
            if value.has("stime"):
                value.stime = stime
            if value.has("layer"):
                value.layer = EditorGlobals.layer
            if basevalue.has("etime"):
                var etime = snappedf(previewnote.get_node("long").size.x / EditorGlobals.pixel_per_second, (1.0 / EditorGlobals.xsnap))

                previewnote.get_node("long").size.x = 0
                value.etime = etime + stime
            is_placing = false

            if value.has("value") and str(get_parent().name) == "interpolator":
                var getvalue = EditorGlobals.getvalue(EditorGlobals.layer, str(name), value["stime"])
                if getvalue != null:
                    value["value"] = getvalue
                    value["evalue"] = getvalue

            if resizevalue != null:
                var newvalues = resizevalue.duplicate()
                newvalues.etime = value.etime
                value = newvalues
                resizevalue = null
            add_object(value)

func save():
    sortbystime()
    var saveobject = []
    for obj in objects:
        var objvalues = obj.values.duplicate()




        objvalues.erase("object")
        if objvalues.has("prevnote"):
            objvalues.erase("prevnote")
        if objvalues.has("vtime"):
            objvalues.erase("vtime")
        if objvalues.has("refs"):
            objvalues.erase("refs")
        if objvalues.has("obj"):
            objvalues.erase("obj")
        saveobject.append(objvalues)
    return saveobject
