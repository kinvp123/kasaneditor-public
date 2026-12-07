extends VBoxContainer

@onready var filepick: FileDialog = $FileDialog

func _ready() -> void :
    EditorGlobals.file_node = self
    $close.connect("pressed", close_chart)
    $openfolder.connect("pressed", openfolder)
    filepick.connect("dir_selected", folderselected)
    $save.connect("pressed", save)
    $openchartpath.connect("pressed", OS.shell_open.bind(ProjectSettings.globalize_path(EditorGlobals.chartpath)))

var opened = false
var _pending_path: String = ""
var _pending_ogg: bool = false
var _pending_mp3: bool = false

signal chart_loaded

func do_close():
    EditorGlobals.save_editor_data()
    EditorGlobals.process_mode = Node.PROCESS_MODE_DISABLED
    EditorGlobals.reset_all_variables()
    EditorGlobals.process_mode = Node.PROCESS_MODE_INHERIT
    DisplayServer.window_set_title("Kasaneditor")
    get_tree().reload_current_scene()

func popup_active() -> bool:
    var p = EditorGlobals.editor.get_node_or_null("popups")
    return p != null and p.visible

func get_unsaved_popup():
    return EditorGlobals.editor.get_node_or_null("popups/unsavedchanges")

func close_chart():
    if popup_active(): return
    if EditorGlobals.chartpath == "":
        do_close()
        return
    var popup = get_unsaved_popup()
    if popup:
        popup.show_prompt("Save before closing?",
            func(): EditorGlobals.editor.save(); do_close(),
            func(): do_close()
        )
    else:
        do_close()

func save():
    if popup_active(): return
    EditorGlobals.editor.save()

func openfolder():
    filepick.popup_centered()

func copy_dir(src: String, dst: String) -> void:
    var dir = DirAccess.open(src)
    if dir == null: return
    DirAccess.make_dir_recursive_absolute(dst)
    dir.list_dir_begin()
    var cname = dir.get_next()
    while cname != "":
        if cname != "." and cname != "..":
            var s = src + "/" + cname
            var d = dst + "/" + cname
            if dir.current_is_dir():
                copy_dir(s, d)
            else:
                DirAccess.copy_absolute(s, d)
        cname = dir.get_next()
    dir.list_dir_end()

func ensure_in_chart_root(path: String) -> String:
    var root = EditorGlobals.chart_path_uri()
    if path.begins_with(root):
        return path
    var folder = path.get_file()
    var dst = root + "/" + folder
    var n = 1
    while DirAccess.dir_exists_absolute(dst):
        n += 1
        dst = root + "/" + folder + str(n)
    EditorGlobals.log_action("Copying external chart into " + root)
    copy_dir(path, dst)
    return dst

func get_backups(path) -> Array:
    var dir = DirAccess.open(path)
    if dir == null: return []
    var backups = []
    dir.list_dir_begin()
    var fname = dir.get_next()
    while fname != "":
        if fname.begins_with("backup") and fname.ends_with(".json"):
            backups.append(fname)
        fname = dir.get_next()
    dir.list_dir_end()
    backups.sort()
    return backups

func get_latest_backup(path) -> String:
    var backups = get_backups(path)
    if backups.is_empty(): return ""
    return backups[-1]

func backup_newer_than_chart(path) -> bool:
    var latest = get_latest_backup(path)
    if latest == "": return false
    var chart_str = FileAccess.get_file_as_string(path + "/chart.json")
    var backup_str = FileAccess.get_file_as_string(path + "/" + latest)
    return chart_str != backup_str

func show_popup(popup_name: String, latest: String, path: String):
    var popup = EditorGlobals.editor.get_node_or_null("popups/" + popup_name)
    if popup == null:
        EditorGlobals.log_action("popup not found: " + popup_name + ", loading backup")
        load_from_backup(path, latest)
        return
    popup.show_prompt(latest, path)

func fix_audio_naming(path: String) -> void:
    if FileAccess.file_exists(path + "/base.mp3") or FileAccess.file_exists(path + "/base.ogg"):
        return
    var dir = DirAccess.open(path)
    if dir == null: return
    var mp3file = ""
    var oggfile = ""
    dir.list_dir_begin()
    var fname = dir.get_next()
    while fname != "":
        var ext = fname.get_extension().to_lower()
        if ext == "mp3" and mp3file == "":
            mp3file = fname
        elif ext == "ogg" and oggfile == "":
            oggfile = fname
        fname = dir.get_next()
    dir.list_dir_end()
    if mp3file == "" and oggfile == "":
        return
    if mp3file != "":
        DirAccess.rename_absolute(path + "/" + mp3file, path + "/base.mp3")
        if oggfile != "":
            DirAccess.remove_absolute(path + "/" + oggfile)
    else:
        DirAccess.rename_absolute(path + "/" + oggfile, path + "/base.ogg")

func folderselected(path):
    if EditorGlobals.chartpath != "":
        EditorGlobals.log_action("Active chart detected, closing...")
        do_close()
        return
    path = ensure_in_chart_root(path)
    fix_audio_naming(path)
    var mp3exist = FileAccess.file_exists(path + "/base.mp3")
    var oggexist = FileAccess.file_exists(path + "/base.ogg")
    var issongexist = mp3exist or oggexist
    if not issongexist:
        EditorGlobals.log_action("Can't find base.mp3 or base.ogg!")
        return

    var chartexist = FileAccess.file_exists(path + "/chart.json")
    var latest = get_latest_backup(path)

    _pending_path = path
    _pending_ogg = oggexist
    _pending_mp3 = mp3exist

    if not chartexist and latest != "":
        show_popup("nofile", latest, path)
    elif chartexist and latest != "" and backup_newer_than_chart(path):
        show_popup("filedesync", latest, path)
    elif chartexist:
        open_chart(path, oggexist, mp3exist)
        load_from_chart(path)
    else:
        open_chart(path, oggexist, mp3exist)
        chart_loaded.emit()
        
func read_metadata(path: String) -> Dictionary:
    var meta = FileAccess.open(path + "/metadata.txt", FileAccess.READ)
    if meta == null: return {}
    var data = {
        "name": meta.get_line(),
        "artist": meta.get_line(),
        "charter": meta.get_line(),
        "diff": meta.get_line(),
        "const": meta.get_line().to_float(),
        "custom_diff": meta.get_line()
    }
    meta.close()
    return data

func open_chart(path: String, oggexist: bool, mp3exist: bool):
    EditorGlobals.chartpath = path
    var data = read_metadata(path)
    if data:
        DisplayServer.window_set_title("Kasaneditor // " + data.name + " (" + data.diff + " " + str(data.const) + ")")
    else:
        DisplayServer.window_set_title("Kasaneditor // Legacy Chart (no metadata)")
    var audioplayer = EditorGlobals.audioplayer
    if oggexist:
        audioplayer.stream = path + "/base.ogg"
    elif mp3exist:
        audioplayer.stream = path + "/base.mp3"
    audioplayer.play(0)
    audioplayer.stream_paused = true
    $openfolder.visible = false
    $save.visible = true
    if FileAccess.file_exists("res://editoronly.txt"):
        $export.visible = true
    $close.visible = true
    opened = true

func load_from_chart(path):
    var file = FileAccess.get_file_as_string(path + "/chart.json")
    var chart = JSON.parse_string(file)
    apply_chart(chart)
    

func load_from_backup(path, fname):
    var file = FileAccess.get_file_as_string(path + "/" + fname)
    var chart = JSON.parse_string(file)
    apply_chart(chart)

func apply_chart(chart):
    EditorGlobals.editor.load_chart(chart)
    get_parent().get_parent().get_node("Song Info").get_node("basebpm").get_node("basebpm").value = chart.basebpm
    get_parent().get_parent().get_node("Song Info").get_node("offset").get_node("LineEdit").value = chart.offset
    if chart.has("songid"):
        get_parent().get_parent().get_node("Song Info").get_node("songid").get_node("songid").text = str(chart.songid)
        EditorGlobals.songid = str(chart.songid)
    chart_loaded.emit()
    EditorGlobals.log_action("Loaded " + EditorGlobals.chartpath)

func _on_intro_chart_selected(path: Variant) -> void:
    folderselected(path)

func _on_chart_loaded() -> void:
    if FileAccess.file_exists(EditorGlobals.chartpath + "/metadata.txt"):
        $songinfo.text = "Track Info:"
        var metadata = FileAccess.open(EditorGlobals.chartpath + "/metadata.txt", FileAccess.READ)
    var metadata = FileAccess.open(EditorGlobals.chartpath + "/metadata.txt", FileAccess.READ)
    if metadata:
        $metadata/left/name.text = metadata.get_line()
        $metadata/left/artist.text = metadata.get_line()
        $metadata/right/charter.text = metadata.get_line()
        $metadata/right/diff.text = metadata.get_line() + " " + metadata.get_line()
        
        EditorGlobals.title = $metadata/left/name.text
        EditorGlobals.artist = $metadata/left/artist.text
        EditorGlobals.charter = $metadata/right/charter.text
        EditorGlobals.diff = $metadata/right/diff.text
        EditorGlobals.meta_loaded.emit()
        
    else:
        $metadata.visible = false
        $songinfo.text = "No metadata!"
        
    
    
