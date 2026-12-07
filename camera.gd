extends Camera3D
var camocclude = [-10, 10]
func _process(delta: float) -> void :
    camocclude = [-25 + (position.x - 0) - (position.z - 2.356), 25 + (position.x - 0) + (position.z - 2.356)]
    EditorGlobals.camocclude = camocclude
