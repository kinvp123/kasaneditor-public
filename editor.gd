extends Control



@onready var music = $music
@onready var inittime = Time.get_ticks_msec()
var lastsaved = 0.0
var elapsedtime = 0
var easingslist = [
    "l", 
    "0", 
    "1", 


    "si", 
    "2i", 
    "3i", 
    "4i", 
    "5i", 
    "eli", 
    "exi", 
    "bai", 


    "so", 
    "2o", 
    "3o", 
    "4o", 
    "5o", 
    "elo", 
    "exo", 
    "bao", 


    "sio", 
    "2io", 
    "3io", 
    "4io", 
    "5io", 
    "elio", 
    "exio", 
    "baio"
]













@onready var db
func _notification(what):
    if what == NOTIFICATION_WM_CLOSE_REQUEST:
        if EditorGlobals.chartpath != "":
            var popup = get_node_or_null("popups/unsavedchanges")
            if popup:
                popup.show_prompt("Save before quitting?",
                    func(): save(); get_tree().quit(),
                    func(): get_tree().quit()
                )
            else:
                get_tree().quit()
        else:
            get_tree().quit()

func _ready() -> void :
    get_tree().set_auto_accept_quit(false)
    
    EditorGlobals.audioplayer = music
    EditorGlobals.editor = self
    music.play()
    music.stream_paused = true

    $multipurposewindow / contents / editorwindow / File / File / export.pressed.connect(export)
    %loading.get_parent().visible = false
    $eventsmode.pressed.connect(setmode)




var events = false
var collmask = 1

@onready var lane = $VSplitContainer / HSplitContainer / bottom / lane
@onready var bpm = $VSplitContainer / HSplitContainer / bottom / bpm
@onready var gimmick = $VSplitContainer / HSplitContainer / bottom / gimmick
@onready var interpolator = $VSplitContainer / HSplitContainer / bottom / interpolator
@onready var velocity = $VSplitContainer / HSplitContainer / bottom / velocity

func setmode():
    lane.visible = false
    bpm.visible = false
    gimmick.visible = false
    interpolator.visible = false
    if events:
        lane.visible = true
        bpm.visible = true
        events = false
        collmask = 1
    else:
        collmask = 2
        gimmick.visible = true
        interpolator.visible = true
        events = true

func _physics_process(delta: float) -> void :
    var time = music.playback_position
    if !music.stream_paused:
        EditorGlobals.audioplaying = true
    else:
        EditorGlobals.audioplaying = false
    time = maxf(time, 0.0)
    var raw = time + EditorGlobals.offset / 1000.0
    EditorGlobals.raw_time = maxf(raw, 0.0)
    EditorGlobals.ms_time = EditorGlobals.integrate_ms_time(time + EditorGlobals.offset / 1000.0)
    EditorGlobals.beat_time = (time + EditorGlobals.offset / 1000.0) / EditorGlobals.beat_per_second

func _process(delta: float) -> void :
    elapsedtime = (Time.get_ticks_msec() - inittime) / 1000.0
    if selecting == 2 and music.stream_paused:
        var mouse_x = get_global_mouse_position().x
        var vp_w = get_viewport_rect().size.x
        var edge = 80.0
        var scroll_speed = delta * EditorGlobals.beat_per_second * 2.0
        if mouse_x > vp_w - edge:
            var strength = (mouse_x - (vp_w - edge)) / edge
            var newpos = maxf(0.0, EditorGlobals.audioplayer.playback_position + scroll_speed * strength)
            music.seek(newpos)
        elif mouse_x < edge:
            var strength = (edge - mouse_x) / edge
            var newpos = maxf(0.0, EditorGlobals.audioplayer.playback_position - scroll_speed * strength)
            music.seek(newpos)
    if EditorGlobals.autosave_interval > 0 and elapsedtime > lastsaved:
        lastsaved += EditorGlobals.autosave_interval
        if EditorGlobals.chartpath != "" and music.stream_paused:
            save(true)
    if EditorGlobals.collmask:
        $leftclick.set_collision_mask_value(1, true)
        $leftclick.set_collision_mask_value(2, true)
        $rightclick.set_collision_mask_value(1, true)
        $rightclick.set_collision_mask_value(2, true)
    else:
        $leftclick.collision_mask = collmask
        $rightclick.collision_mask = collmask

var selecting = 0
@onready var line = $line
@onready var leftclick = $leftclick
func _input(event: InputEvent) -> void :
    if event is InputEventMouseButton:
        if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
            if selecting == 2:
                leftclick.global_position = Vector2(-99999, -99999)
                leftclick.get_node("Polygon2D").polygon[1].x = 0
                leftclick.get_node("Polygon2D").polygon[2] = Vector2(0, 0)
                leftclick.get_node("Polygon2D").polygon[3].y = 0
                leftclick.get_node("CollisionPolygon2D").polygon = leftclick.get_node("Polygon2D").polygon
                selecting = 0
                return
            line.clear_points()
            line.add_point(get_global_mouse_position())
            $rightclick / CollisionPolygon2D.polygon = []
            selecting = 1
            lastnotedel = []
        if not event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and selecting == 1:
            line.clear_points()
            $rightclick / CollisionPolygon2D.polygon = []
            selecting = 0

        if event.pressed and event.button_index == MOUSE_BUTTON_LEFT and Input.is_key_pressed(KEY_CTRL):
            EditorGlobals.deselect()
            leftclick.global_position = get_global_mouse_position()
            selecting = 2
        if not event.pressed and event.button_index == MOUSE_BUTTON_LEFT and selecting == 2:
            leftclick.global_position = Vector2(-99999, -99999)
            setbox(Vector2.ZERO)
            selecting = 0

    if event is InputEventMouseMotion:
        if selecting == 1:
            line.add_point(get_global_mouse_position())
            var poly = []
            for point in line.points:
                poly.append(point + Vector2(0, 10))
            for n in range(0, line.points.size() - 1):
                var currentpoint = line.points[line.points.size() - 1 - n]
                currentpoint += Vector2(0, -10)
                poly.append(currentpoint)
            $rightclick / CollisionPolygon2D.polygon = poly
        if selecting == 2:
            setbox(get_global_mouse_position() - leftclick.global_position)

    if Input.is_action_just_pressed("tab"):
        setmode()
    if Input.is_action_just_pressed("tilda"):
        if events:
            if interpolator.get_node("xpos").visible == false:
                interpolator.get_node("xpos").visible = true
                interpolator.get_node("ypos").visible = true
                interpolator.get_node("zpos").visible = true
                interpolator.get_node("xrot").visible = true
                interpolator.get_node("yrot").visible = true
                interpolator.get_node("zrot").visible = true
                interpolator.get_node("opacity").visible = true
                interpolator.get_node("scrl").visible = true

                interpolator.get_node("xpos2").visible = false
                interpolator.get_node("ypos2").visible = false
                interpolator.get_node("zpos2").visible = false
                interpolator.get_node("xrot2").visible = false
                interpolator.get_node("yrot2").visible = false
                interpolator.get_node("zrot2").visible = false
                interpolator.get_node("xyzposmult").visible = false
                interpolator.get_node("xyzrotmult").visible = false
            else:
                interpolator.get_node("xpos").visible = false
                interpolator.get_node("ypos").visible = false
                interpolator.get_node("zpos").visible = false
                interpolator.get_node("xrot").visible = false
                interpolator.get_node("yrot").visible = false
                interpolator.get_node("zrot").visible = false
                interpolator.get_node("opacity").visible = false
                interpolator.get_node("scrl").visible = false

                interpolator.get_node("xpos2").visible = true
                interpolator.get_node("ypos2").visible = true
                interpolator.get_node("zpos2").visible = true
                interpolator.get_node("xrot2").visible = true
                interpolator.get_node("yrot2").visible = true
                interpolator.get_node("zrot2").visible = true
                interpolator.get_node("xyzposmult").visible = true
                interpolator.get_node("xyzrotmult").visible = true


var lastnotedel = []
func delete_note(area):
    var note = area.get_parent().get_parent()
    var track = area.get_parent().get_parent().get_parent().get_parent()
    if !track.visible or note.modulate.a == 0.5: return
    if lastnotedel.size() != 0:
        if lastnotedel.has(str(note.name)):
            return
    lastnotedel.append(str(note.name))
    note.get_parent().get_parent().delete_object(note)
func select_note(area):
    var note = area.get_parent().get_parent()
    var track = area.get_parent().get_parent().get_parent().get_parent()
    if !track.visible or note.modulate.a == 0.5: return
    note.modulate.g = 0
    note.modulate.b = 0
    if not EditorGlobals.selection.has(note):
        EditorGlobals.selection.append(note)
        
func setbox(d: Vector2) -> void:
    var r: Rect2 = Rect2(Vector2.ZERO, d).abs()
    r.size = r.size.max(Vector2(1, 1))
    var pts: PackedVector2Array = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
    leftclick.get_node("Polygon2D").polygon = pts
    leftclick.get_node("CollisionPolygon2D").polygon = pts

func _unhandled_input(event: InputEvent) -> void :
    if event is InputEventKey:
        if event.pressed and event.keycode == KEY_SPACE:
            music.stream_paused = !music.stream_paused
        if event.pressed and event.keycode == KEY_R:
            EditorGlobals.reload_preview()

    if event.is_action_pressed("selectall"):
        for obj in lane.objects:
            if obj.values["layer"] != EditorGlobals.layer:
                continue
            if not EditorGlobals.selection.has(obj):
                EditorGlobals.selection.append(obj)
                obj.modulate.g = 0
                obj.modulate.b = 0
        for obj in velocity.objects:
            if obj.values["layer"] != EditorGlobals.layer:
                continue
            if not EditorGlobals.selection.has(obj):
                EditorGlobals.selection.append(obj)
                obj.modulate.g = 0
                obj.modulate.b = 0
        for track in interpolator.get_children():
            for obj in track.objects:
                if obj.values["layer"] != EditorGlobals.layer:
                    continue
                if not EditorGlobals.selection.has(obj):
                    EditorGlobals.selection.append(obj)
                    obj.modulate.g = 0
                    obj.modulate.b = 0

    if event.is_action_pressed("ui_copy"):
        EditorGlobals.copy()
    if event.is_action_pressed("ui_copy_fwd"):
        EditorGlobals.copyforward()
    if event.is_action_pressed("ui_save"):
        if EditorGlobals.editor.get_node("popups").visible: return
        save()
    if event.is_action_pressed("ui_undo"):
        EditorGlobals.undo()
    if event.is_action_pressed("selectalllayer"):
        for obj in lane.objects:
            if not EditorGlobals.selection.has(obj):
                EditorGlobals.selection.append(obj)
                obj.modulate.g = 0
                obj.modulate.b = 0
        for obj in gimmick.objects:
            if not EditorGlobals.selection.has(obj):
                EditorGlobals.selection.append(obj)
                obj.modulate.g = 0
                obj.modulate.b = 0
        for obj in velocity.objects:
            if not EditorGlobals.selection.has(obj):
                EditorGlobals.selection.append(obj)
                obj.modulate.g = 0
                obj.modulate.b = 0
        for track in interpolator.get_children():
            for obj in track.objects:
                if not EditorGlobals.selection.has(obj):
                    EditorGlobals.selection.append(obj)
                    obj.modulate.g = 0
                    obj.modulate.b = 0

    if event is InputEventMouseButton and not (Input.is_action_pressed("scrolldownctrl") or Input.is_action_pressed("scrollupctrl")):
        EditorGlobals.scrolling = true
        if !music.stream_paused and !EditorGlobals.allow_scrolling_while_playing:
            EditorGlobals.scrolling = false
            return
        if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            var newbeat = snappedf(EditorGlobals.raw_time - EditorGlobals.offset / 1000.0 - (EditorGlobals.beat_per_second * (1.0 / EditorGlobals.xsnap) * EditorGlobals.currentbpm), EditorGlobals.beat_per_second * (1.0 / EditorGlobals.xsnap) * EditorGlobals.currentbpm)




            var paused = music.stream_paused
            music.stream_paused = false
            if newbeat <= 0:
                newbeat = 0
            music.seek(newbeat)
            music.stream_paused = paused
        if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
            var newbeat = snappedf(EditorGlobals.raw_time - EditorGlobals.offset / 1000.0 + (EditorGlobals.beat_per_second * (1.0 / EditorGlobals.xsnap) * EditorGlobals.currentbpm), EditorGlobals.beat_per_second * (1.0 / EditorGlobals.xsnap) * EditorGlobals.currentbpm)


            var paused = music.stream_paused
            music.stream_paused = false
            music.seek(newbeat)
            music.stream_paused = paused
        await get_tree().create_timer(0.01).timeout
        EditorGlobals.scrolling = false
    if Input.is_key_pressed(KEY_X) or Input.is_key_pressed(KEY_DELETE):
        if EditorGlobals.selection.size() != 0:
            var sortednote = {}
            var objcount = 0
            for note in EditorGlobals.selection:
                if is_instance_valid(note):
                    sortednote[note.get_parent().get_parent()] = []
            for note in EditorGlobals.selection:
                sortednote[note.get_parent().get_parent()].append(note)
                objcount += 1
            for lane in sortednote.keys():
                lane.delete_bulk(sortednote[lane])
            EditorGlobals.log_action("Deleted " + str(objcount) + " objects")
            EditorGlobals.selection = []



func check_dupes() -> bool:
    var seen = {}
    var found = false
    for obj in lane.objects:
        if not is_instance_valid(obj) or obj.is_queued_for_deletion(): continue
        var v = obj.values
        if not v.has("stime") or not v.has("layer"): continue
        var yp = v.get("ypos", 0)
        var key = str(v.stime) + "|" + str(v.layer) + "|" + str(yp)
        if seen.has(key):
            EditorGlobals.log_action("Duplicate notes detected at beat=" + str(v.stime) + " time=" + str(v.stime / EditorGlobals.beat_per_second) + " layer=" + str(v.layer))
            found = true
        else:
            seen[key] = true
    return found

func save(backup = false):
    if EditorGlobals.chartpath == "": return
    if check_dupes():
        EditorGlobals.log_action("Save aborted: fix duplicate notes first")
        return
    EditorGlobals.log_action("Saved!")
    var save_data = {}
    save_data["basebpm"] = EditorGlobals.basebpm
    save_data["offset"] = EditorGlobals.offset
    save_data["songid"] = EditorGlobals.songid
    save_data["keepspeed"] = EditorGlobals.keepspeed
    save_data["parents"] = EditorGlobals.parents
    save_data.notes = lane.save()
    save_data.speedchanges = velocity.save()
    save_data.gimmick = gimmick.save()

    for node in interpolator.get_children():
        if node.is_class("Label"): continue
        save_data[str(node.name)] = node.save()

    save_data.bpmchange = bpm.save()
    var filename = "chart.json"
    if backup:
        filename = ("backup " + str(Time.get_datetime_string_from_system()) + ".json").validate_filename()
    var file = FileAccess.open(EditorGlobals.chartpath + "/" + filename, FileAccess.WRITE)
    file.store_string(JSON.stringify(save_data, "\t"))
    file.close()
    if backup:
        trim_backups()

func trim_backups():
    var path = EditorGlobals.chartpath
    var dir = DirAccess.open(path)
    if dir == null: return
    var backups = []
    dir.list_dir_begin()
    var fname = dir.get_next()
    while fname != "":
        if fname.begins_with("backup") and fname.ends_with(".json"):
            backups.append(fname)
        fname = dir.get_next()
    dir.list_dir_end()
    backups.sort()
    while backups.size() > 3:
        DirAccess.remove_absolute(path + "/" + backups[0])
        backups.remove_at(0)

func export(noreplace = false):
    if check_dupes():
        EditorGlobals.log_action("Export aborted: fix duplicate notes first")
        return
    var exportdata = {}
    exportdata["basebpm"] = EditorGlobals.basebpm
    exportdata["offset"] = EditorGlobals.offset
    exportdata["song"] = "SONGIDHERE"

    var keepspeed = []
    for layer in EditorGlobals.keepspeed.keys():
        var c = "'" + str(layer) + "'"
        if noreplace:
            c = str(layer)
        keepspeed.append(c)
    exportdata["keepspeed"] = keepspeed


    var exportnotes = []
    var notes = lane.save()
    var layeravailable = {}
    for note in notes:
        var value = note
        var etime = value.etime
        if value.etime - value.stime <= 0:
            etime = -1
        layeravailable[value.layer] = true
        var newnotedata = [value.type + 1, value.stime, etime, value.ypos, int(value.layer)]
        exportnotes.append(newnotedata)
    exportdata["notes"] = exportnotes

    var tempspeedchanges = EditorGlobals.speedchanges.duplicate(true)
    var newspeedchanges = {}
    var sortedkeys = tempspeedchanges.keys().duplicate()
    sortedkeys.sort_custom( func(a, b): return int(a) < int(b))
    var lowestnegative = 0
    for layer in sortedkeys:
        if layeravailable.has(layer):
            layeravailable.erase(layer)
        var c = "😉" + str(layer) + "😊"
        if noreplace:
            c = str(layer)
        newspeedchanges[c] = tempspeedchanges[layer]
        if layer < lowestnegative: lowestnegative = layer
    for layer in layeravailable.keys():
        var c = "😉" + str(layer) + "😊"
        if noreplace:
            c = str(layer)
        newspeedchanges[c] = [
            {
            "value": 1, 
            "stime": 0
            }, {
            "value": 1, 
            "stime": 99999999
            }
        ]
    var speedchanges = JSON.stringify(newspeedchanges)
    speedchanges = speedchanges.replace("value", "speed")
    speedchanges = speedchanges.replace("stime", "beat")
    exportdata["speedchanges"] = JSON.parse_string(speedchanges)

    var tempevents = EditorGlobals.tweens.duplicate(true)
    var newevents = {}
    var sortedevents = tempevents.keys().duplicate()
    sortedevents.sort_custom( func(a, b): return int(a) < int(b))
    if sortedevents.size() >= 1:
        lowestnegative = sortedevents[0]
        if sortedevents[0] == -99999: lowestnegative = sortedevents[1]
        for layer in sortedevents:
            var layername = "😉" + str(layer) + "😊"
            if noreplace:
                layername = int(layer)
            if int(layer) == -99999:
                layername = "camera"
            var tracks = tempevents[layer].keys()
            newevents[layername] = {}
            for track in tracks:
                newevents[layername][track] = tempevents[layer][track]
                for ev in newevents[layername][track]:

                    var easename = ev.easing
                    if !easingslist.has(easename):
                        easename = "so"

                    var c = "'" + str(easename) + "'"
                    if noreplace:
                        c = str(easename)
                    ev.easing = c

        var events = JSON.stringify(newevents)
    exportdata["events"] = newevents

    var gimmicks = EditorGlobals.gimmicklane.duplicate(true)
    var newgimmicks = []
    for g in gimmicks:
        var dupgim = g
        if !noreplace:
            dupgim["desc"] = "&" + dupgim["desc"] + "&"
            dupgim["desc"] = dupgim["desc"].replace("]", "😊")
            dupgim["desc"] = dupgim["desc"].replace("[", "😉")
            dupgim["value"] = "&" + dupgim["value"] + "&"
            dupgim["value"] = dupgim["value"].replace("]", "😊")
            dupgim["value"] = dupgim["value"].replace("[", "😉")
            dupgim["gimmicktype"] = "&" + dupgim["gimmicktype"] + "&"
        newgimmicks.append(dupgim)
    exportdata["gimmick"] = newgimmicks

    var bpmchanges = JSON.stringify(EditorGlobals.bpmchanges.duplicate(true))
    bpmchanges = bpmchanges.replace("value", "bpm")
    bpmchanges = bpmchanges.replace("stime", "beat")
    exportdata["bpms"] = JSON.parse_string(bpmchanges)
    if exportdata["bpms"] == []:
        exportdata["bpms"] = [{"beat": 0, "bpm": EditorGlobals.basebpm}]

    var textfile = JSON.stringify(exportdata, "\t")
    textfile = textfile.replace("[", "{")
    textfile = textfile.replace("]", "}")
    textfile = textfile.replace("\"", "")
    textfile = textfile.replace(":", "=")
    textfile = textfile.replace("😉", "[")
    textfile = textfile.replace("😊", "]")
    textfile = textfile.replace("&", "`")
    textfile = textfile.replace("obj= ", "--obj")
    textfile = textfile.replace("SONGIDHERE", "\"rbxassetid://" + str(EditorGlobals.songid) + "\"")
    var file = FileAccess.open(EditorGlobals.chartpath + "/" + "base", FileAccess.WRITE)
    file.store_string(textfile)
    file.close()
    DisplayServer.clipboard_set(textfile)
    EditorGlobals.log_action("Exported!")


    if noreplace:
        exportdata["song"] = "rbxassetid://" + str(EditorGlobals.songid)
        DisplayServer.clipboard_set(JSON.stringify(exportdata, "\t"))
        return exportdata

func playtest():
    var exportdata = {}
    exportdata["basebpm"] = EditorGlobals.basebpm
    exportdata["offset"] = EditorGlobals.offset
    exportdata["song"] = "SONGIDHERE"

    var keepspeed = []
    for layer in EditorGlobals.keepspeed.keys():
        keepspeed.append(str(layer))
    exportdata["keepspeed"] = keepspeed

    var exportnotes = []
    var notes = lane.save()
    var layeravailable = {}
    for note in notes:
        var value = note
        var etime = value.etime
        if value.etime - value.stime <= 0:
            etime = -1
        layeravailable[value.layer] = true
        var newnotedata = [value.type + 1, value.stime, etime, value.ypos, value.layer]
        exportnotes.append(newnotedata)
    exportdata["notes"] = exportnotes

    var tempspeedchanges = EditorGlobals.speedchanges.duplicate(true)
    var newspeedchanges = {}
    var sortedkeys = tempspeedchanges.keys().duplicate()
    sortedkeys.sort_custom( func(a, b): return int(a) < int(b))
    var lowestnegative = 0
    for layer in sortedkeys:
        if layeravailable.has(layer):
            layeravailable.erase(layer)
        newspeedchanges[str(layer)] = tempspeedchanges[layer]
        if layer < lowestnegative: lowestnegative = layer
    for layer in layeravailable.keys():
        newspeedchanges[str(layer)] = [
            {
            "value": 1, 
            "stime": 0
            }, {
            "value": 1, 
            "stime": 99999999
            }
        ]
    var speedchanges = JSON.stringify(newspeedchanges)

    speedchanges = speedchanges.replace("value", "speed")
    speedchanges = speedchanges.replace("stime", "beat")
    exportdata["speedchanges"] = JSON.parse_string(speedchanges)

    var tempevents = EditorGlobals.tweens.duplicate(true)
    var newevents = {}
    var sortedevents = tempevents.keys().duplicate()
    sortedevents.sort_custom( func(a, b): return int(a) < int(b))
    if sortedevents.size() >= 1:
        lowestnegative = sortedevents[0]
        if sortedevents[0] == -99999: lowestnegative = sortedevents[1]
        for layer in sortedevents:
            var layername = str(layer)
            if int(layer) == -99999:
                layername = "camera"
            var tracks = tempevents[layer].keys()
            newevents[layername] = {}
            for track in tracks:
                newevents[layername][track] = tempevents[layer][track]
                for ev in newevents[layername][track]:
                    ev.easing = str(ev.easing)
        var events = JSON.stringify(newevents)
    exportdata["events"] = newevents

    var gimmicks = EditorGlobals.gimmicklane.duplicate(true)
    var newgimmicks = []
    for g in gimmicks:
        var dupgim = g
        dupgim["desc"] = dupgim["desc"]
        dupgim["value"] = dupgim["value"]
        dupgim["gimmicktype"] = dupgim["gimmicktype"]
        newgimmicks.append(dupgim)
    exportdata["gimmick"] = newgimmicks

    var bpmchanges = JSON.stringify(EditorGlobals.bpmchanges.duplicate(true))
    bpmchanges = bpmchanges.replace("value", "bpm")
    bpmchanges = bpmchanges.replace("stime", "beat")
    exportdata["bpms"] = JSON.parse_string(bpmchanges)
    if exportdata["bpms"] == []:
        exportdata["bpms"] = [{"beat": 0, "bpm": EditorGlobals.basebpm}]

    var textfile = JSON.stringify(exportdata, "\t")
    textfile = textfile.replace("SONGIDHERE", "rbxassetid://" + str(EditorGlobals.songid))
    var file = FileAccess.open(EditorGlobals.chartpath + "/" + "base.json", FileAccess.WRITE)
    file.store_string(textfile)
    file.close()

func store_speeds():
    var speeds = []
    var tempspeedchanges = EditorGlobals.speedchanges.duplicate(true)
    var newspeedchanges = []
    var sortedkeys = tempspeedchanges.keys().duplicate()
    sortedkeys.sort_custom( func(a, b): return int(a) < int(b))
    var lowestnegative = 0
    for layer in sortedkeys:
        newspeedchanges.append(tempspeedchanges[layer])
        if layer < lowestnegative: lowestnegative = layer
    for layer in newspeedchanges:
        pass

func load_chart(chart):

    $preview / contents / VBoxContainer / AspectRatioContainer / SubViewportContainer.visible = false
    lane.visible = false
    velocity.visible = false
    bpm.visible = false
    $preview.visible = false
    EditorGlobals.log_action("Loading folder...\nDon't worry if it lags it's not gonna take long.")
    EditorGlobals.log_action("Unless the chart file is big... :3")
    await get_tree().create_timer(0.5).timeout
    var count = 2
    var prog = 0
    if chart.has("keepspeed"):
        EditorGlobals.keepspeed = chart["keepspeed"]
    if chart.has("parents"):
        EditorGlobals.parents = chart["parents"]
    %loading.get_parent().visible = true
    var fullprog = chart.bpmchange.size() + chart.speedchanges.size() + chart.notes.size()

    for ev in interpolator.get_children():
        if ev.is_class("Label"): continue
        if !chart.has(str(ev.name)): continue
        for key in chart[str(ev.name)]:
            fullprog += 1
    for note in chart.bpmchange:
        bpm.add_object(note, true, true, ["prevreload"])
        prog += 1
        count -= 1
        if count <= 0:
            count = 15
            %loading.get_node("ProgressBar").value = prog / float(fullprog) * 99
            %loading.get_node("log").text = "Inserting BPM changes..."
            await get_tree().process_frame
    for note in chart.speedchanges:
        velocity.add_object(note, true, true, ["prevreload"])
        prog += 1
        count -= 1
        if count <= 0:
            count = 15
            %loading.get_node("ProgressBar").value = prog / float(fullprog) * 99
            %loading.get_node("log").text = "Inserting speed changes..."

            await get_tree().process_frame
    for note in chart.notes:
        lane.add_object(note, true, true, ["prevreload"])
        prog += 1
        count -= 1
        if count <= 0:
            count = 50
            %loading.get_node("ProgressBar").value = prog / float(fullprog) * 99
            %loading.get_node("log").text = "Placing notes..."
            await get_tree().process_frame
    for ev in interpolator.get_children():
        if ev.is_class("Label"): continue
        if !chart.has(str(ev.name)): continue
        for key in chart[str(ev.name)]:
            ev.add_object(key, true, true, ["prevreload"])
            prog += 1
            count -= 1
            if count <= 0:
                count = 15
                %loading.get_node("ProgressBar").value = prog / float(fullprog) * 99
                %loading.get_node("log").text = "Placing events..."
                await get_tree().process_frame
    if chart.has("gimmick"):
        for gm in chart["gimmick"]:
            gimmick.add_object(gm, true, true, ["prevreload"])
            prog += 1
            count -= 1
            if count <= 0:
                count = 15
                %loading.get_node("ProgressBar").value = prog / float(fullprog) * 99
                %loading.get_node("log").text = "Placing gimmick cards..."
            await get_tree().process_frame
    %loading.get_node("log").text = "Baking SV... Might take a while for this one..."
    await get_tree().process_frame
    bpm.reload(["notes"])
    velocity.reload(["notes"])
    lane.reload()
    inittime = Time.get_ticks_msec()
    lastsaved = (inittime / 1000.0) + EditorGlobals.autosave_interval
    %loading.get_parent().visible = false
    EditorGlobals.preview.reload_notes()
    lane.visible = true
    velocity.visible = true
    bpm.visible = true
    $preview.visible = true
    $preview / contents / VBoxContainer / AspectRatioContainer / SubViewportContainer.visible = true
    EditorGlobals.log_action("Folder loaded!")


var songlist = []
#func findchart():
    #currentsongdata = {}
    #currentdiffnumber = 0
    #var getsonglist = await db.read("dev/songlist")
    #var chartlistbutton: OptionButton = %Upl
    #currentsongdata = {}
    #currentdiffnumber = 0
    #var getsonglist = await db.read("dev/songlist")
    #var chartlistbutton: OptionButton = %Upload.get_node("chart/chartlist")
    #songlist = getsonglist
    #chartlistbutton.clear()
    #chartlistbutton.add_item("Loaded!")
    #for song in getsonglist:
        #chartlistbutton.add_item(song.songname)
#var currentsongdata = {}
#var currentdiffnumber = 0
