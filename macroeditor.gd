extends CodeEdit
signal reload_macro

func _on_file_chart_loaded() -> void:
    var macro_path = EditorGlobals.chartpath + "/macro.lua"
    if !FileAccess.file_exists(macro_path):
        return
    var file = FileAccess.open(macro_path, FileAccess.READ)
    text = file.get_as_text()

func _input(event: InputEvent) -> void:
    if event is InputEventKey:
        if event.as_text() == "Ctrl+S" and EditorGlobals.chartpath != "":
            var macro_path = EditorGlobals.chartpath + "/macro.lua"
            var file_write = FileAccess.open(macro_path, FileAccess.WRITE)
            file_write.store_string(text)
            get_tree().create_timer(0.064).timeout.connect(save_reload)
            
func save_reload() -> void:
    if EditorGlobals.macro_reload_on_save:
        reload_macro.emit()
        EditorGlobals.log_action("Macro reloaded.")
                
        
