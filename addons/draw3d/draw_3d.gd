@tool

class_name Draw3D
extends MeshInstance3D












const MATERIAL_POINT_SIZE: int = 8



@export var circle_resolution: int = 32


@export var draw_vertex_points: bool = false



@export var default_color: Color = Color.WHITE


var _default_material: StandardMaterial3D
var _default_points_material: StandardMaterial3D


func _ready() -> void :
    mesh = ImmediateMesh.new()
    _setup_materials()


func _setup_materials() -> void :










    _default_material = StandardMaterial3D.new()
    _default_material.vertex_color_use_as_albedo = true
    _default_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

    _default_points_material = _default_material.duplicate()




    _default_points_material.use_point_size = true
    _default_points_material.point_size = MATERIAL_POINT_SIZE



static func random_color() -> Color:
    return Color(randf_range(0, 1), randf_range(0, 1), randf_range(0, 1))





func clear() -> void :
    mesh.clear_surfaces()


func _points_test(clear: bool = false) -> void :
    if clear: clear()

    mesh.surface_begin(Mesh.PRIMITIVE_POINTS, null)
    for i in 100:
        mesh.surface_set_color(random_color())
        mesh.surface_add_vertex(Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)))
    mesh.surface_end()


func _line_test(clear: bool = false) -> void :
    if clear: clear()

    mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP, null)
    for i in 50:
        mesh.surface_set_color(random_color())
        mesh.surface_add_vertex(Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)))
    mesh.surface_end()















func _draw_primitive(
        primitive_type: int, 
        vertices: Array, 
        color: Color = default_color, 
        custom_material: BaseMaterial3D = null) -> void :

    if vertices[0] is Vector3:

        mesh.surface_begin(primitive_type, null)
        for v in vertices:
            mesh.surface_set_color(color)
            mesh.surface_add_vertex(v)
        mesh.surface_end()
    elif vertices[0] is Array:


        mesh.surface_begin(primitive_type, null)
        for i in vertices.size():
            mesh.surface_set_color(vertices[i][1])
            mesh.surface_add_vertex(vertices[i][0])
        mesh.surface_end()

    var material
    if custom_material:
        material = custom_material
    elif primitive_type == Mesh.PRIMITIVE_POINTS:
        material = _default_points_material
    else:
        material = _default_material

    var last_surface_idx = mesh.get_surface_count() - 1
    mesh.surface_set_material(last_surface_idx, material)










func draw_points(vertices: Array, color: Color = default_color) -> void :
    _draw_primitive(Mesh.PRIMITIVE_POINTS, vertices, color)







func draw_line(vertices: Array, color: Color = default_color) -> void :
    _draw_primitive(Mesh.PRIMITIVE_LINE_STRIP, vertices, color)

    if draw_vertex_points:
        draw_points(vertices, color)








func draw_line_loop(vertices: Array, color: Color = default_color) -> void :

    var looped_vertices = vertices.duplicate()
    looped_vertices.push_back(vertices[0])
    draw_line(looped_vertices, color)

    if draw_vertex_points:
        draw_points(vertices, color)










func circle(position: Vector3 = Vector3.ZERO, 
        basis: Basis = Basis.IDENTITY, color: Color = default_color) -> void :



    var resolution = circle_resolution
    var transform = Transform3D(basis, position)

    var circle = []
    for i in resolution:
        var angle = TAU / resolution * i
        var angle_vector = Vector3(cos(angle), 0, sin(angle))
        angle_vector = transform * angle_vector
        circle.append(angle_vector)

    draw_line_loop(circle, color)





func _compute_arc(angle_from: float, angle_to: float, 
        transform: Transform3D = Transform3D.IDENTITY) -> PackedVector3Array:


    var arc2 = PackedVector2Array()

    var angle_total = angle_to - angle_from
    if angle_total > TAU:
        print("Angle is > TAU. We won't draw.")
        return PackedVector3Array()

    var resolution = lerp(1, circle_resolution + 1, angle_total / TAU)

    for i in resolution:
        var t = i / float(resolution - 1)
        var angle = lerp(angle_from, angle_to, t)
        var angle_vector = Vector2(cos(angle), sin(angle))
        arc2.push_back(angle_vector)


    var arc3 = PackedVector3Array()
    for p in arc2:
        arc3.push_back(Vector3(p.x, p.y, 0))


    for i in arc3.size():
        arc3[i] = transform * arc3[i]

    return arc3











func arc(position: Vector3, basis: Basis, angle_from: float, angle_to: float, 
        draw_origin: bool = false, color: Color = default_color) -> void :

    var arc: PackedVector3Array
    var transform = Transform3D(basis, position)

    if draw_origin:
        arc = PackedVector3Array()
        arc.push_back(transform * Vector3.ZERO)
        arc.append_array(_compute_arc(angle_from, angle_to, transform))
        draw_line_loop(arc, color)
    else:
        arc = _compute_arc(angle_from, angle_to, transform)
        draw_line(arc, color)










func cube(position: Vector3 = Vector3.ZERO, basis: Basis = Basis.IDENTITY, 
        color: Color = default_color) -> void :


    var vertices: = [

        Vector3(-1, -1, 1), 
        Vector3(1, -1, 1), 
        Vector3(1, 1, 1), 
        Vector3(-1, 1, 1), 

        Vector3(-1, -1, -1), 
        Vector3(1, -1, -1), 
        Vector3(1, 1, -1), 
        Vector3(-1, 1, -1), 
    ]

    var transform = Transform3D(basis, position)

    for i in vertices.size():
        vertices[i] = transform * vertices[i]

    draw_line_loop(vertices.slice(0, 4), color)
    draw_line_loop(vertices.slice(4, 8), color)
    for i in 4:
        draw_line([vertices[i], vertices[i + 4]], color)























func _basis_from_normal(normal: Vector3) -> Basis:

    var Y = normal.normalized()
    var X = Vector3(Y.y, - Y.x, 0)

    if X.length_squared() == 0: X = Vector3(-1, 0, 0)

    var Z = X.cross(Y)
    return Basis(X, Y, Z)


func _ensure_normalized(normal: Vector3) -> bool:



    if normal.is_normalized() == false:
        print("Normal vector should be normalized. We won't draw.")
        return false

    return true






func circle_normal(position: Vector3, normal: Vector3, radius: float = 1.0, 
        color: Color = default_color) -> void :

    if !_ensure_normalized(normal): return

    var basis = _basis_from_normal(normal)
    basis = basis.scaled(Vector3(radius, radius, radius))
    circle(position, basis, color)






func arc_normal(position: Vector3, normal: Vector3, angle_from: float, angle_to: float, 
        radius: float = 1.0, draw_origin: bool = false, color: Color = default_color) -> void :

    if !_ensure_normalized(normal): return

    var basis = _basis_from_normal(normal)
    basis = basis.scaled(Vector3(radius, radius, radius))
    arc(position, basis, angle_from, angle_to, draw_origin, color)






func cube_normal(position: Vector3, normal: Vector3, size: Vector3 = Vector3.ONE, 
        color: Color = default_color) -> void :

    if !_ensure_normalized(normal): return

    var basis = _basis_from_normal(normal)
    basis = basis.scaled(size)
    cube(position, basis, color)



func cube_up(position: Vector3 = Vector3.ZERO, size: Vector3 = Vector3.ONE, 
        color: Color = default_color) -> void :

    var basis: = Basis.IDENTITY.scaled(size)
    cube(position, basis, color)





func _scale_basis(scale: float) -> Basis:
    return Basis.IDENTITY.scaled(Vector3(scale, scale, scale))



func circle_XZ(center: Vector3 = Vector3.ZERO, radius: float = 1.0, 
        color: Color = default_color) -> void :

    var orientation = _scale_basis(radius)
    circle(center, orientation, color)



func circle_XY(center: Vector3 = Vector3.ZERO, radius: float = 1.0, 
        color: Color = default_color) -> void :

    var orientation = _scale_basis(radius)
    orientation = orientation.rotated(Vector3.RIGHT, TAU / 4)
    circle(center, orientation, color)



func arc_XY(center: Vector3, angle_from: float, angle_to: float, 
        radius: float = 1.0, draw_origin = false, color: Color = default_color):

    arc(center, _scale_basis(radius), angle_from, angle_to, draw_origin, color)
