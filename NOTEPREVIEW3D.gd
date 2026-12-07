extends Node3D

var values: Dictionary = {}
var note3d: Node3D
var holding = false
var hitpos: Vector3 = Vector3.ZERO
var player: RigidBody3D
var queue_reload = false
var speedmult = 1
var opac = 1
var gameplay
var notelength = 0
var backstatic = false
var lastspeedmult = 0
var onscreen = true
var checkskip = false

func _ready() -> void :
    $VisibleOnScreenNotifier3D.connect("screen_entered", func(): onscreen = true)
    $VisibleOnScreenNotifier3D.connect("screen_exited", func(): onscreen = false)
    var hold: MeshInstance3D = $hold
    hold.set_surface_override_material(0, hold.get_surface_override_material(0).duplicate(true))
var ishold: bool = false
var holddist: float = 0

func quant_color(stime: float) -> Color:
    var t = snapped(fmod(abs(stime), 1.0), 0.0001)
    if is_zero_approx(t) or is_equal_approx(t, 1.0):
        return Color(1.0, 0.181, 0.332, 1.0)
    for div in [2, 3, 4, 6, 8]:
        if is_zero_approx(fmod(t * div, 1.0)):
            match div:
                2: return Color(0.254, 0.695, 0.97, 1.0)
                3, 6: return Color(0.822, 0.453, 1.0, 1.0)
                4: return Color(0.781, 0.781, 0.0, 1.0)
                8: return Color(1.0, 0.541, 0.0, 1.0)
    return Color(0.392, 0.392, 0.392, 1.0)

func apply_quant_color() -> void:
    var skip_types = [1, 3, 4]
    var qc: Color
    if values.has("type") and values.type == 1:
        qc = Color.YELLOW
    elif EditorGlobals.note_quant and not (values.has("type") and values.type in skip_types):
        qc = quant_color(values.stime)
    else:
        qc = Color.WHITE
    for child in $Circle.get_children():
        if child.name != "tap2":
           child.modulate = qc
    for child in $holdtail.get_children():
        child.modulate = qc
    var hold_mat = $hold.get_surface_override_material(0)
    if hold_mat:
        hold_mat.albedo_color = qc

func reload():



    queue_reload = false
    ishold = values.etime - values.stime > 0

    var visualtime = EditorGlobals.integrate_beat_time_fast(values.stime, values.layer)
    values.vtime = visualtime
    var visualdistance: float = EditorGlobals.integrate_beat_time_fast(values.etime, values.layer) - values.vtime

    notelength = visualdistance * 1.29 * EditorGlobals.playerspeed * EditorGlobals.rawplayerspeed

    if EditorGlobals.keepspeed.has(str(values.layer)):
        if EditorGlobals.keepspeed[str(values.layer)] == true:
            notelength = visualdistance * 1.29
    $holdtail.position.x = notelength
    $hold.scale.x = (get_node("holdtail").position.x - get_node("Circle").position.x)
    $hold.position.x = $hold.scale.x / 2.0
    $hold2.scale.x = (get_node("holdtail").position.x - get_node("Circle").position.x)
    $hold2.position.x = $hold2.scale.x / 2.0
    if values.etime > 0:
        values.vetime = EditorGlobals.integrate_beat_time_fast(values.etime, values.layer)
        $holdtail.visible = true
    else:
        values.vetime = -1
        $holdtail.visible = false

    if EditorGlobals.legacy_occlusion:
        position.y = -0.425 + (values.ypos) * (0.6 + 0.425)
        $VisibleOnScreenNotifier3D.aabb = AABB(Vector3(-999, -999, -999), Vector3(9999, 9999, 9999))
    else:
        position.y = - (0.6 + 0.425) / 2.0 + (values.ypos) * (0.6 + 0.425)
        $VisibleOnScreenNotifier3D.aabb = AABB(Vector3( - 0.2, - 0.5, 0), Vector3(holddist + 1, 0.5, 1))
        if not ishold:
            $VisibleOnScreenNotifier3D.aabb = AABB(Vector3( - 0.2, - 0.5, 0), Vector3(0.3, 0.5, 1))
    holddist = notelength
    if values.has("type"):
        $Circle / tap.visible = false
        $Circle.get_node("Gimmick").visible = false
        $Circle.get_node("Catch").visible = false
        $Circle.get_node("Release").visible = false
        $Circle.get_node("Mine").visible = false
        $Circle.get_node("tap2").visible = false
        $hold2.visible = false
        $hold.visible = true
        $holdtail.visible = true

        if values.type == 0:
            $Circle.get_node("tap2").visible = true
            $Circle.get_node("tap").visible = true
        elif values.type == 1:
            $Circle.get_node("Catch").visible = true
            $hold.visible = false
            $hold2.visible = false
            $holdtail.visible = false
        elif values.type == 2:
            $Circle.get_node("Release").visible = true
            $Circle.get_node("tap2").visible = true
            $hold.visible = false
            $hold2.visible = true
        elif values.type == 3:
            $Circle.get_node("Mine").visible = true
            $Circle.get_node("tap2").visible = true
            $hold.visible = false
            $hold2.visible = true
        elif values.type == 4:
            $Circle.get_node("Gimmick").visible = true
            $Circle.get_node("tap2").visible = true
        else:
            $Circle.get_node("tap").visible = true

    apply_quant_color()

@onready var hitobj = $hiteff3d
func destroyme(animname, obj):
    obj.queue_free()
func hit_effect():
    var copyhitobj = hitobj.duplicate()
    EditorGlobals.preview.add_child(copyhitobj)
    copyhitobj.visible = true
    copyhitobj.global_position = hitpos
    var animplayer: AnimationPlayer = copyhitobj.get_node("AnimationPlayer")
    animplayer.play("hiteffect")
    animplayer.speed_scale = EditorGlobals.audioplayer.pitch_scale
    player.gravity_scale = EditorGlobals.audioplayer.pitch_scale
    player.position.y = hitpos.y - 0.25
    player.position.x = -1.6
    player.position.z = 0
    player.linear_velocity = Vector3( - 0.5, 2, 0) * EditorGlobals.audioplayer.pitch_scale
    player.rotation_degrees = Vector3(0, 0, 0)
    player.rotation_degrees.z = randi_range(-15, 15) * (1.0 / EditorGlobals.audioplayer.pitch_scale)
    animplayer.animation_finished.connect(destroyme.bind(copyhitobj))
    if values.type == 0 or values.type == 5:
        $tap.stop()
        $tap.play()
    else:
        if values.type != 4:
           $catch.stop()
           $catch.play()

var hit: bool = false
var hs = false
func eachframe(delta: float) -> void :


    if !values.has("etime"): return
    if values.etime - EditorGlobals.beat_time <= 0:

        visible = false
        return
    if !visible: return
    if holddist == 0:
        $holdtail.visible = false
    else:
        $holdtail.visible = true
    if values.etime - EditorGlobals.beat_time <= 0:
        visible = false
    elif !ishold:
        $hold.scale.x = 0
        $hold2.scale.x = 0
        $Circle.position.x = 0
        $hold.position.x = 0
        $hold2.position.x = 0
        visible = true
        holding = false
    else:
        visible = true
    if ishold and values.stime - EditorGlobals.beat_time <= 0:
        holding = true


        position.x = 0
        var visualdistance = EditorGlobals.integrate_beat_time_fast(values.etime, values.layer) - EditorGlobals.integrate_beat_time_fast(EditorGlobals.beat_time, values.layer)

        notelength = visualdistance * 1.29 * EditorGlobals.playerspeed * EditorGlobals.rawplayerspeed
        if EditorGlobals.keepspeed.has(str(values.layer)):
            if EditorGlobals.keepspeed[str(values.layer)] == true:
                notelength = visualdistance * 1.29
        notelength = notelength * speedmult
        $holdtail.position.x = notelength
        $hold.scale.x = notelength
        $hold.position.x = (get_node("holdtail").position.x + get_node("Circle").position.x) / 2.0
        $hold2.scale.x = notelength
        $hold2.position.x = (get_node("holdtail").position.x + get_node("Circle").position.x) / 2.0
        backstatic = false
        $VisibleOnScreenNotifier3D.aabb = AABB(Vector3( - 0.2, - 0.5, - 0.5), Vector3($hold.scale.x + 1, 1, 1)) if not EditorGlobals.legacy_occlusion else AABB(Vector3(-999, -999, -999), Vector3(9999, 9999, 9999))
    elif ishold and values.stime - EditorGlobals.beat_time > 0:







        visible = true
        if speedmult != lastspeedmult:
            backstatic = false
        lastspeedmult = speedmult
        $holdtail.position.x = holddist * speedmult
        if backstatic: return
        holding = false
        $Circle.position.z = 0
        $Circle.position.x = 0
        $Circle.position.y = 0
        $holdtail.position.x = holddist * speedmult
        lastspeedmult = speedmult
        $holdtail.position.z = -0.007
        $hold.position.z = -0.006
        $hold.scale = Vector3(1, 1, 0.445)
        $hold.rotation_degrees = Vector3(90, 0, 0)
        $holdtail.position.y = 0
        $hold.position.y = 0
        $hold.scale.x = abs((get_node("holdtail").position.x - get_node("Circle").position.x))
        $hold.position.x = (get_node("holdtail").position.x + get_node("Circle").position.x) / 2.0
        
        $hold2.position.z = -0.006
        $hold2.scale = Vector3(1, 1, 0.445)
        $hold2.rotation_degrees = Vector3(90, 0, 0)
        $hold2.position.y = 0
        $hold2.scale.x = abs((get_node("holdtail").position.x - get_node("Circle").position.x))
        $hold2.position.x = (get_node("holdtail").position.x + get_node("Circle").position.x) / 2.0
        
        $VisibleOnScreenNotifier3D.aabb = AABB(Vector3( - 0.2, - 0.5, - 0.5), Vector3($hold.scale.x + 1, 1, 1)) if not EditorGlobals.legacy_occlusion else AABB(Vector3(-999, -999, -999), Vector3(9999, 9999, 9999))
        backstatic = true

func _exit_tree() -> void :
    if note3d == null: return
    queue_free()
