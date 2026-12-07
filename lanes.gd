extends Panel

@onready var basenote = $note
@onready var threeD_note = preload("res://scenes/basenotepreview.tscn")
func _ready() -> void :
    basenote.visible = false
    EditorGlobals.preview = self
    EditorGlobals.connect("reload_prev", reload_notes)
    EditorGlobals.gimmickobj = get_parent().get_parent().get_node("bg").get_node("Camera3D2").get_node("gimmick")

var notes = []
var notes3D = []
var realnotes = []
var macronotes = []
@onready var player = get_parent().get_parent().get_node("player")

var links = []

func delmacro():
    for note in macronotes:
        notes.erase(note)
        note.queue_free()
    macronotes = []

var layers = {}

func create_note(notedata, macro = false):
    lasttime = 0

    var getlayer = str(notedata.layer)
    if not layers.has(getlayer):
        var layerbase: Node3D = get_parent().get_parent().get_node("baselayer")
        var newlayer = layerbase.duplicate()
        $centerall.add_child(newlayer)
        layers[getlayer] = newlayer

    var newnote = threeD_note.instantiate()
    newnote.values = notedata
    newnote.visible = true
    layers[getlayer].add_child(newnote)

    newnote.connect("tree_exited", func(): notes.erase(newnote);realnotes.erase(newnote))

    var get_index_ = notes.rfind_custom( func(a): return a.values.stime >= notedata.stime)
    if get_index_ == -1: get_index_ = notes.size()
    notes.insert(get_index_, newnote)

    var note = realnotes.find_custom( func(a): return a.values.stime == newnote.values.stime)
    if note != -1:
        note = realnotes[note]
        var exist = false
        if links.any( func(a): return ((a.att1 == note) or (a.att2 == note))):
            exist = true
        if links.any( func(a): return ((a.att1 == note) or (a.att2 == note))):
            exist = true



    if newnote.values.layer >= 0:
        get_index_ = realnotes.rfind_custom( func(a): return a.values.stime >= notedata.stime)
        if get_index_ == -1: get_index_ = realnotes.size()
        realnotes.insert(get_index_, newnote)

    if macro:
        macronotes.append(newnote)

    newnote.gameplay = self
    newnote.player = player
    newnote.reload()


    return newnote

var layeroffset = {}
var layerrot = {}
var layeropac = {}
var layerscrl = {}

var trilane = 0
var showtri = false

var opaq = false

var pspeed = 1.29 * EditorGlobals.playerspeed * EditorGlobals.rawplayerspeed
var lasttime = 0
@onready var cam = get_parent().get_parent().get_node("bg").get_node("Camera3D2")

func searchnote(a):
    var newa = a
    if is_instance_valid(newa):
        return newa.values.stime + 1 > EditorGlobals.beat_time
    else:
        return false
func searchnote2(a):
    var newa = a
    if is_instance_valid(newa):
        return (newa.values.stime - 2 <= EditorGlobals.beat_time)
    else:
        return false
var frameskip = 0
var closest = -1
var closest2 = -1
func _physics_process(delta: float) -> void :
    var time = EditorGlobals.audioplayer.playback_position
    frameskip -= 1
    if frameskip <= 0:
        closest = realnotes.find_custom(searchnote)
        closest2 = realnotes.rfind_custom(searchnote2) + 1
        frameskip = 30
    EditorGlobals.raw_time = time + EditorGlobals.offset / 1000.0
    EditorGlobals.ms_time = EditorGlobals.integrate_ms_time(time + EditorGlobals.offset / 1000.0)
    EditorGlobals.beat_time = EditorGlobals.ms_time / EditorGlobals.beat_per_second




    for index in range(closest, closest2):
        if index == -1: continue
        if index == 0 and realnotes.size() == 0: continue
        if index >= realnotes.size(): continue
        var note = realnotes[index]
        if not is_instance_valid(note):
            continue
        var notedata = note.values
        if notedata.stime - EditorGlobals.beat_time < 0:
            if (notedata.etime - EditorGlobals.beat_time >= -1) and notedata.type != 3 and note.hit == false and notedata.layer >= 0:
                note.hit_effect()
                note.hit = true
        else:
            note.hit = false

func _process(delta: float) -> void :







    cam.position = Vector3(0, 0, 2.356 + clampf(((16.0 / 9.0) / (get_parent().get_parent().get_parent().get_parent().ratio) - 1) * 1.4, 0, 5))
    cam.get_node("bar").position = Vector3(clampf(((16.0 / 9.0) / (get_parent().get_parent().get_parent().get_parent().ratio) - 1) * 1.4, 0, 5), 0, 0)
    cam.rotation_degrees = Vector3(0, 0, 0)
    if EditorGlobals.tweenvalues.has(-99999):

        var posmult = Vector3(1, 1, 1)













        if EditorGlobals.tweenvalues[-99999].has("zpos"):
            cam.position.z += EditorGlobals.tweenvalues[-99999]["zpos"] * posmult.z
        if EditorGlobals.tweenvalues[-99999].has("ypos"):
            cam.position.y += EditorGlobals.tweenvalues[-99999]["ypos"] * posmult.y
        if EditorGlobals.tweenvalues[-99999].has("xpos"):
            cam.position.x += EditorGlobals.tweenvalues[-99999]["xpos"] * posmult.x

        if EditorGlobals.tweenvalues[-99999].has("xrot"):
            cam.rotation_degrees.x += EditorGlobals.tweenvalues[-99999]["xrot"]
        if EditorGlobals.tweenvalues[-99999].has("yrot"):
            cam.rotation_degrees.y += EditorGlobals.tweenvalues[-99999]["yrot"]
        if EditorGlobals.tweenvalues[-99999].has("zrot"):
            cam.rotation_degrees.z += EditorGlobals.tweenvalues[-99999]["zrot"]

        # xpos2/ypos2/zpos2 control WorldEnvironment background color (R, G, B, 0-1), default 0,0,0
        var world_env: WorldEnvironment = get_parent().get_parent().get_node("bg").get_node("WorldEnvironment")
        if world_env:
            var env = world_env.environment
            if env:
                var env_color = Color(0.0, 0.0, 0.0)
                if EditorGlobals.tweenvalues[-99999].has("xpos2"):
                    env_color.r = clampf(EditorGlobals.tweenvalues[-99999]["xpos2"], 0.0, 1.0)
                if EditorGlobals.tweenvalues[-99999].has("ypos2"):
                    env_color.g = clampf(EditorGlobals.tweenvalues[-99999]["ypos2"], 0.0, 1.0)
                if EditorGlobals.tweenvalues[-99999].has("zpos2"):
                    env_color.b = clampf(EditorGlobals.tweenvalues[-99999]["zpos2"], 0.0, 1.0)
                env.background_color = env_color

        # xrot2/yrot2/zrot2 control MeshInstance3D albedo color (R, G, B), xyzrotmult controls Alpha, default 0,0,0,0
        var mesh_col: MeshInstance3D = get_parent().get_parent().get_node("bg").get_node("MeshInstance3D")
        if mesh_col:
            var mat = mesh_col.get_surface_override_material(0)
            if mat:
                var col = Color(0.0, 0.0, 0.0, 0.0)
                if EditorGlobals.tweenvalues[-99999].has("xrot2"):
                    col.r = clampf(EditorGlobals.tweenvalues[-99999]["xrot2"], 0.0, 1.0)
                if EditorGlobals.tweenvalues[-99999].has("yrot2"):
                    col.g = clampf(EditorGlobals.tweenvalues[-99999]["yrot2"], 0.0, 1.0)
                if EditorGlobals.tweenvalues[-99999].has("zrot2"):
                    col.b = clampf(EditorGlobals.tweenvalues[-99999]["zrot2"], 0.0, 1.0)
                if EditorGlobals.tweenvalues[-99999].has("xyzrotmult"):
                    col.a = clampf(EditorGlobals.tweenvalues[-99999]["xyzrotmult"], 0.0, 1.0)
                mat.albedo_color = col

    layeroffset = {}
    layerrot = {}
    layeropac = {}
    showtri = EditorGlobals.showtri
    var posoffset = Vector3(-1.38, ( - 0.425 + 0.6) / 2.0, 0)
    if EditorGlobals.layer == -99999:
        posoffset = Vector3.ZERO
    var mesh: MeshInstance3D = get_parent().get_parent().get_node("bg").get_node("MeshInstance3D")

    opaq = EditorGlobals.opaq
    if opaq:
        mesh.get_surface_override_material(0).transparency = 0
    else:
        mesh.get_surface_override_material(0).transparency = 1
    get_parent().get_parent().get_node("spatialcenter").visible = false
    if showtri == true:
        get_parent().get_parent().get_node("spatialcenter").visible = true
        get_parent().get_parent().get_node("spatialcenter").position = posoffset
        get_parent().get_parent().get_node("spatialcenter").rotation_degrees = Vector3.ZERO
    for layer in EditorGlobals.tweenvalues.keys():
        if not layers.has(str(layer)):
            var layerbase: Node3D = get_parent().get_parent().get_node("baselayer")
            var newlayer = layerbase.duplicate()
            $centerall.add_child(newlayer)
            layers[str(layer)] = newlayer

        var getlayer: Node3D = layers[str(layer)]
        if layers.has(str(layer)):
            if EditorGlobals.parents.has((str(layer))):
                var getparent = EditorGlobals.parents[str(layer)]
                if not layers.has(getparent):
                    var layerbase: Node3D = get_parent().get_parent().get_node("baselayer")
                    var newlayer = layerbase.duplicate()
                    $centerall.add_child(newlayer)
                    layers[getparent] = newlayer
                if layers.has(getparent):
                    getparent = layers[EditorGlobals.parents[str(layer)]]
                    getlayer.reparent(getparent)
        var scrollspeed: float = 1
        if EditorGlobals.tweenvalues[layer].has("scrl"):
            scrollspeed = EditorGlobals.tweenvalues[layer]["scrl"]

        layerscrl[layer] = scrollspeed
        if EditorGlobals.tweenchanged[layer] == false: continue
        var pos = Vector3(0, 0, 0)
        if EditorGlobals.tweenvalues[layer].has("zpos"):
            getlayer.position.z = EditorGlobals.tweenvalues[layer]["zpos"] / (0.6 + 0.425)
        if EditorGlobals.tweenvalues[layer].has("ypos"):
            getlayer.position.y = EditorGlobals.tweenvalues[layer]["ypos"] / (0.6 + 0.425)
        if EditorGlobals.tweenvalues[layer].has("xpos"):
            getlayer.position.x = EditorGlobals.tweenvalues[layer]["xpos"] * 1.29











        var rot = Vector3(0, 0, 0)
        if EditorGlobals.tweenvalues[layer].has("zrot"):
            getlayer.rotation_degrees.z = EditorGlobals.tweenvalues[layer]["zrot"]
        if EditorGlobals.tweenvalues[layer].has("yrot"):
            getlayer.rotation_degrees.y = EditorGlobals.tweenvalues[layer]["yrot"]
        if EditorGlobals.tweenvalues[layer].has("xrot"):
            getlayer.rotation_degrees.x = EditorGlobals.tweenvalues[layer]["xrot"]














        var opac: float = 1
        if EditorGlobals.tweenvalues[layer].has("opacity"):
            opac = EditorGlobals.tweenvalues[layer]["opacity"]

        layerrot[layer] = rot
        layeroffset[layer] = pos
        layeropac[layer] = opac

        if showtri == true and EditorGlobals.layer == layer:
            get_parent().get_parent().get_node("spatialcenter").visible = true
            get_parent().get_parent().get_node("spatialcenter").position = getlayer.position + posoffset
            get_parent().get_parent().get_node("spatialcenter").rotation_degrees = getlayer.rotation_degrees

    var cspeed = 1.29 * EditorGlobals.playerspeed * EditorGlobals.rawplayerspeed
    for note in notes:

        if note == null:
            notes.erase(note)
            continue

        var notedata = note.values
        var spmult = 1
        if layerscrl.has(notedata.layer):
            spmult = layerscrl[notedata.layer]
        if notedata.etime - EditorGlobals.beat_time < 0:
            note.visible = false
            continue
        var currenttime = EditorGlobals.beat_time
        var currentstime = notedata.vtime
        if EditorGlobals.currentspeed.has(notedata.layer):
            currenttime = EditorGlobals.currentspeed[notedata.layer]
        pspeed = cspeed
        if EditorGlobals.keepspeed.has(str(notedata.layer)):
            if EditorGlobals.keepspeed[str(notedata.layer)] == true:
                pspeed = 1.29
        var distance = (currentstime - currenttime) * pspeed * spmult
        if not EditorGlobals.legacy_occlusion:
            if (note.notelength + distance < EditorGlobals.camocclude[0] or distance > EditorGlobals.camocclude[1]):
                if !note.holding:
                    note.visible = false
                    note.process_mode = Node.PROCESS_MODE_DISABLED
                    continue
                else:
                    note.visible = true
            else:
                note.visible = true
        note.visible = true
        note.position.x = distance
        if not EditorGlobals.legacy_occlusion:
            if (note.get_node("holdtail").global_position.x < EditorGlobals.camocclude[0] or note.global_position.x > EditorGlobals.camocclude[1]) and (note.global_position.x < EditorGlobals.camocclude[0] or note.get_node("holdtail").global_position.x > EditorGlobals.camocclude[1]) and !note.holding:
                note.visible = false
                continue
        if layeropac.has(notedata.layer):
            if layeropac[notedata.layer] == 0 and note.opac == layeropac[notedata.layer]:
                note.visible = false
                continue








        note.get_node("holdtail").position.x = distance
        note.process_mode = Node.PROCESS_MODE_INHERIT
        note.speedmult = 1
        if layerscrl.has(notedata.layer):
            note.speedmult = layerscrl[notedata.layer]
        note.eachframe(delta)
        var lastpos = note.position
        note.position.x = 0
        note.hitpos = note.global_position
        note.position = lastpos
















        if layeropac.has(notedata.layer):
            if note.opac != layeropac[notedata.layer]:
                for notetype in note.get_node("Circle").get_children():
                    if notetype.visible:
                        notetype.modulate.a = layeropac[notedata.layer]
                    else:
                        notetype.modulate.a = 0
                note.get_node("holdtail").get_node("baby").modulate.a = layeropac[notedata.layer]
                var test: MeshInstance3D = note.get_node("hold")
                test.get_surface_override_material(0).albedo_color.a = layeropac[notedata.layer]
            note.opac = layeropac[notedata.layer]

@onready var baselink = get_parent().get_parent().get_node("beam")
func create_link(note1, note2):
    return
    var newlink = baselink.duplicate()

    newlink.att1 = note1
    newlink.att2 = note2

    newlink.att1.tree_exited.connect( func(): removelink(newlink))
    newlink.att2.tree_exited.connect( func(): removelink(newlink))

    newlink.parent = self
    links.append(newlink)

    get_parent().get_parent().add_child(newlink)

func removelink(link):
    links.erase(link)

func reload_notes():

    var lastnote = null
    for note in notes:
        if note == null:
            notes.erase(note)
            continue

        note.player = player
        var visualtime = EditorGlobals.integrate_beat_time_fast(note.values.stime, note.values.layer)
        note.values.vtime = visualtime

        var getlayer = str(note.values.layer)
        if not layers.has(getlayer):
            var layerbase: Node3D = get_parent().get_parent().get_node("baselayer")
            var newlayer = layerbase.duplicate()
            $centerall.add_child(newlayer)
            layers[getlayer] = newlayer
        note.reparent(layers[getlayer])
        note.reload()
        lastnote = note

func reload_layer(layer):
    if EditorGlobals.disable.has("prevreload"): return
    for note in notes:
        if note == null:
            notes.erase(note)
            continue

        if note.values.layer != layer: continue
        note.player = player

        var getlayer = str(note.values.layer)
        if not layers.has(getlayer):
            var layerbase: Node3D = get_parent().get_parent().get_node("baselayer")
            var newlayer = layerbase.duplicate()
            $centerall.add_child(newlayer)
            layers[getlayer] = newlayer
        note.reparent(layers[getlayer])




        note.reload()

var stand = true

func _on_player_body_entered(body: Node) -> void :
    stand = true

func _on_player_body_exited(body: Node) -> void :
    stand = false
