extends VBoxContainer
@export var fps: Label

func _process(delta: float) -> void:
    fps.text = "%s FPS" % [Engine.get_frames_per_second()]
    
    if Engine.get_frames_per_second() < 15:
        fps.modulate = Color(1.0, 0.0, 0.0, 1.0)
    elif Engine.get_frames_per_second() >= 15 and Engine.get_frames_per_second() < 40:
        fps.modulate = Color(1.0, 1.0, 0.0, 1.0)
    else:
        fps.modulate = Color(1.0, 1.0, 1.0, 1.0)
