extends Node2D

var values: Dictionary = {}
var note3d: Node3D
var holding = false
func _ready() -> void :
    pass
var ishold: bool = false
var holddist: float = 0

func quant_color(stime: float) -> Color:
    var t = snapped(fmod(abs(stime), 1.0), 0.0001)
    if is_zero_approx(t) or is_equal_approx(t, 1.0):
        return Color.RED
    for div in [2, 3, 4, 6, 8]:
        if is_zero_approx(fmod(t * div, 1.0)):
            match div:
                2: return Color.DODGER_BLUE
                3, 6: return Color.MEDIUM_PURPLE
                4: return Color.YELLOW
                8: return Color.ORANGE_RED
    return Color(0.25, 0.25, 0.25)

func reload():
    ishold = values.etime - values.stime > 0
    var visualdistance: float = EditorGlobals.integrate_beat_time(values.etime, values.layer) - values.vtime
    var notelength: float = visualdistance * 500 * EditorGlobals.playerspeed
    $long.size.x = notelength
    holddist = notelength

    note3d.visible = visible
    note3d.get_node("holdtail").position.x = (($long.size.x / 500.0) / EditorGlobals.playerspeed) * 1.29
    note3d.get_node("hold").scale.x = (note3d.get_node("holdtail").position.x - note3d.get_node("Circle").position.x)
    note3d.get_node("hold").position.x = ((note3d.get_node("holdtail").position.x - note3d.get_node("Circle").position.x)) / 2.0
    note3d.position.y = -0.425 + (values.ypos) * (0.6 + 0.425)
    note3d.position.x = (global_position.x - 425) / 500.0 * 1.29 + -1.38
    if holding:
        note3d.position.x = -1.38
    holding = false

    if values.has("type"):
        note3d.get_node("tap").visible = false
        note3d.get_node("Gimmick").visible = false
        note3d.get_node("Catch").visible = false
        note3d.get_node("Release").visible = false
        note3d.get_node("Mine").visible = false

        $long.visible = true
        if values.type == 0:
            note3d.get_node("tap").visible = true
        elif values.type == 1:
            note3d.get_node("Catch").visible = true
            $long.visible = false
        elif values.type == 2:
            note3d.get_node("Release").visible = true
            $long.visible = false
        elif values.type == 3:
            note3d.get_node("Mine").visible = true
            $long.visible = false
        elif values.type == 4:
            note3d.get_node("Gimmick").visible = true
        else:
            note3d.get_node("tap").visible = true

    var skip_types = [1, 3, 4]
    if EditorGlobals.note_quant and not (values.has("type") and values.type in skip_types):
        var qc = quant_color(values.stime)
        $Note.modulate = qc
        if $long.visible:
            $long.modulate = qc
    elif not EditorGlobals.note_quant:
        $Note.modulate = Color.WHITE
        $long.modulate = Color.WHITE

    var ypos = values.ypos * get_parent().size.y
    position.y = get_parent().size.y - ypos

@onready var hitobj = $hiteffect
func destroyme(animname, obj):
    obj.queue_free()
func hit_effect():
    var copyhitobj = hitobj.duplicate()
    get_parent().get_parent().add_child(copyhitobj)
    copyhitobj.visible = true
    copyhitobj.global_position.x = 425
    copyhitobj.global_position.y = global_position.y
    copyhitobj.get_node("Sprite2D").rotation_degrees = randf_range(0, 360)
    copyhitobj.get_node("AnimationPlayer").play("hiteffect")

    var animplayer: AnimationPlayer = copyhitobj.get_node("AnimationPlayer")
    animplayer.animation_finished.connect(destroyme.bind(copyhitobj))

var hit: bool = false
func _process(delta: float) -> void :
    if !values.has("etime"): return

    if visible and global_position.x < 1920 * 2:
        note3d.visible = true
        note3d.get_node("holdtail").position.x = (($long.size.x / 500.0) / EditorGlobals.playerspeed) * 1.29
        note3d.get_node("hold").scale.x = (note3d.get_node("holdtail").position.x - note3d.get_node("Circle").position.x)
        note3d.get_node("hold").position.x = ((note3d.get_node("holdtail").position.x - note3d.get_node("Circle").position.x)) / 2.0
        note3d.position.y = -0.425 + (values.ypos) * (0.6 + 0.425)
        note3d.position.x = (global_position.x - 425) / 500.0 * 1.288 + -1.38
        if holding:
            note3d.position.x = -1.38
        holding = false
    else:
        note3d.visible = false

    if values.etime - EditorGlobals.beat_time <= 0:
        visible = false
        if hit == false and EditorGlobals.audioplaying and (values.etime - EditorGlobals.beat_time >= -1) and values.type != 3 and !EditorGlobals.scrolling:
            hit_effect()
            $AudioStreamPlayer.stop()
            $AudioStreamPlayer.volume_db = linear_to_db(EditorGlobals.editordata.config.get("hitsoundvol", 1.0))
            $AudioStreamPlayer.play()
        hit = true
        return
    if values.etime - EditorGlobals.beat_time <= 0:
        visible = false
    elif !ishold:
        $long.size.x = holddist
        $tap.position.x = 0 - $tap.size.x / 2.0
        $long.position.x = 0
        visible = true
        hit = false
        holding = false
    else:
        visible = true
    if ishold and values.stime - EditorGlobals.beat_time <= 0:
        holding = true
        if hit == false and EditorGlobals.audioplaying and (values.etime - EditorGlobals.beat_time >= -1) and values.type != 3 and !EditorGlobals.scrolling:
            hit_effect()
            $AudioStreamPlayer.stop()
            $AudioStreamPlayer.volume_db = linear_to_db(EditorGlobals.editordata.config.get("hitsoundvol", 1.0))
            $AudioStreamPlayer.play()
        hit = true
        $tap.global_position.x = 425 - $tap.size.x / 2.0
        var visualdistance = EditorGlobals.integrate_beat_time(values.etime, values.layer) - EditorGlobals.integrate_beat_time(EditorGlobals.beat_time, values.layer)
        var notelength = visualdistance * 500 * EditorGlobals.playerspeed
        $long.size.x = notelength
        $long.global_position.x = 425
    elif ishold and values.stime - EditorGlobals.beat_time > 0:
        holding = false
        $long.size.x = holddist
        $tap.position.x = 0 - $tap.size.x / 2.0
        $long.position.x = 0
        visible = true
        hit = false

    if visible and global_position.x < 1920 * 2:
        note3d.visible = true
        note3d.get_node("holdtail").position.x = (($long.size.x / 500.0) / EditorGlobals.playerspeed) * 1.29
        note3d.get_node("hold").scale.x = (note3d.get_node("holdtail").position.x - note3d.get_node("Circle").position.x)
        note3d.get_node("hold").position.x = ((note3d.get_node("holdtail").position.x - note3d.get_node("Circle").position.x)) / 2.0
        note3d.position.y = -0.425 + (values.ypos) * (0.6 + 0.425)
        note3d.position.x = (global_position.x - 425) / 500.0 * 1.288 + -1.38
        if holding:
            note3d.position.x = -1.38
    else:
        note3d.visible = false

func _exit_tree() -> void :
    if note3d == null: return
    note3d.queue_free()
