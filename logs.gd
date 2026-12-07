extends RichTextLabel

func _ready() -> void :
    bbcode_enabled = true
    EditorGlobals.log_text = self
