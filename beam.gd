extends Node3D

var att1: Node3D
var att2: Node3D

var parent

@onready var draw: MeshInstance3D = $MeshInstance3D

func _ready() -> void :
    draw.set_surface_override_material(0, draw.get_surface_override_material(0).duplicate(true))

func _process(delta: float) -> void :

    if (att1 != null and att2 != null):
        visible = false
        if !att1.visible: return
        if !att2.visible: return
        visible = true
        if !is_instance_valid(att1) or !is_instance_valid(att2):
            parent.removelink(self)
        scale = Vector3(1, att1.global_position.distance_to(att2.global_position), 1)

        var transparency = 0.5
        var dist: float = abs((att1.global_position.x - att2.global_position.x))
        if dist < 1:
            transparency = (1 - dist) / 1.0 * 0.3
        else:
            transparency = 0
        var surf = draw.get_surface_override_material(0)
        draw.get_surface_override_material(0).albedo_color.a = transparency

        global_position = (att1.global_position)
        var dir = att2.global_position - (att1.global_position)
        scale = Vector3(1, 1, att1.global_position.distance_to(att2.global_position))
        look_at_from_position((att1.global_position + att2.global_position) / 2.0, att2.global_position, Vector3.UP)

    else:

        visible = false
