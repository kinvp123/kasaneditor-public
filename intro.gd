extends PanelContainer
signal chart_selected(path)

@onready var chartlistbutton = $Content/Main/Panel2/Recent/Actions2/DetectedCharts

@onready var newchartbutton = $Content/Main/Actions/CreateChart
@onready var existingchartbutton = $Content/Main/Actions/OpenChart
@onready var guidebutton = $Content/Main/Actions/ViewGuide
@onready var openchartpathbutton = $Content/Main/Actions/OpenChartPath

@onready var newchartreturnbutton = $Content/NewChart/ContentTable/Return
@onready var newchartadvbutton = $Content/NewChart/ContentTable/ChangeSettings
@onready var audiobutton = $Content/NewChart/Information/Name/Audio
@onready var createchartbutton = $Content/NewChart/Information/CreateChart

@onready var guidereturnbutton = $Content/Guide/ContentTable/Return

var last_visited
var current_visit

var new_chart_adv_open = false
var audio_selected = false
var pending_audio_ext = "mp3"

@onready var mainpanel = $Content/Main
@onready var createchartpanel = $Content/NewChart
@onready var createchartadvpanel = $Content/NewChart/Advanced
@onready var guidepanel = $Content/Guide


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    populate_list()
    ensure_relevant_folders()
    #createchartbutton.visible = false
    
    newchartbutton.connect("pressed", show_create_chart_panel.bind())
    newchartreturnbutton.connect("pressed", return_to_prev.bind())
    guidereturnbutton.connect("pressed", return_to_prev.bind())
    newchartadvbutton.connect("pressed", show_create_chart_panel_adv.bind())
    guidebutton.connect("pressed", show_guide.bind())
    audiobutton.connect("pressed", func(): $Content/NewChart/Information/Name/Audio/FileDialog.visible = true)
    createchartbutton.connect("pressed", create_chart.bind())
    existingchartbutton.connect("pressed", func(): $Content/Main/Actions/OpenChart/FileDialog.visible = true)
    openchartpathbutton.connect("pressed", OS.shell_open.bind(ProjectSettings.globalize_path(EditorGlobals.chart_path_uri())))
    
    for ext in ["mp3", "ogg"]:
        DirAccess.remove_absolute("res://Kasaneditor/tempaudio/base." + ext)
        DirAccess.remove_absolute("user://tempaudio/base." + ext)

func get_tempdir() -> String:
    return "user://tempaudio/" if OS.has_feature("standalone") else "res://Kasaneditor/tempaudio/"
    
func _on_file_dialog_file_selected(path: String) -> void:
    $Content/NewChart/Information/Name/Audio/FileDialog.visible = false
    audio_selected = true
    audiobutton.text = "Change Audio File"

    var ext = path.get_extension().to_lower()
    pending_audio_ext = "ogg" if ext == "ogg" else "mp3"

    var tempdir = get_tempdir()
    DirAccess.make_dir_recursive_absolute(tempdir)
    var err = DirAccess.copy_absolute(path, tempdir + "base." + pending_audio_ext)
    if err != OK:
        EditorGlobals.log_action("Failed to copy audio into tempaudio: " + str(err))
        
func show_create_chart_panel():
    mainpanel.visible = false
    createchartpanel.visible = true
    current_visit = createchartpanel
    last_visited = mainpanel
    
func show_create_chart_panel_adv():
    createchartadvpanel.visible = !new_chart_adv_open
    new_chart_adv_open = !new_chart_adv_open

func show_guide():
    mainpanel.visible = false
    guidepanel.visible = true
    current_visit = guidepanel
    last_visited = mainpanel
    
func return_to_prev():
    last_visited.visible = true
    current_visit.visible = false

func ensure_metadata(path: String) -> void:
    if FileAccess.file_exists(path + "/metadata.txt"):
        return
    var meta = FileAccess.open(path + "/metadata.txt", FileAccess.WRITE)
    if meta == null: return
    meta.store_line(path.get_file())
    meta.store_line("nil")
    meta.store_line("nil")
    meta.store_line("Exposition")
    meta.store_line("0")
    meta.store_line("")
    meta.close()

func populate_list():
    var chartDir = ""
    if OS.has_feature("release_build"):
        chartDir = "user://Charts/"
    else:
        chartDir = "res://Kasaneditor/Charts/"
    var dir = DirAccess.open(chartDir)
    var chartList = dir.get_directories()
    
    var stupidIndexForOrderWhoTheFuckDesignedThisShit = 1
    for chart in chartList:
        ensure_metadata(chartDir + chart)
        var newchartbutton = chartlistbutton.duplicate()
        newchartbutton.visible = true
        newchartbutton.text = chart
        newchartbutton.connect("pressed", loadchart.bind(chartDir + newchartbutton.text))
        chartlistbutton.get_parent().add_child(newchartbutton)
        chartlistbutton.get_parent().move_child(newchartbutton, stupidIndexForOrderWhoTheFuckDesignedThisShit)
        stupidIndexForOrderWhoTheFuckDesignedThisShit += 1
        
func loadchart(path):
    ensure_metadata(path)
    chart_selected.emit(path)

@onready var chartname = $Content/NewChart/Information/Name/Name
@onready var artist = $Content/NewChart/Information/Artist
@onready var charter = $Content/NewChart/Information/Charter
@onready var diff = $Content/NewChart/Information/Difficulty/Name
@onready var chartconst = $Content/NewChart/Information/Difficulty/Constant
@onready var custom_diff = $Content/NewChart/Information/CustomDiff

func copy_audio_to_chart(chartpath: String) -> bool:
    var src = get_tempdir() + "base." + pending_audio_ext
    if not FileAccess.file_exists(src):
        EditorGlobals.log_action("No temp audio found at " + src)
        return false
    var dst = chartpath + "/base." + pending_audio_ext
    if FileAccess.file_exists(dst):
        return true
    var err = DirAccess.rename_absolute(src, dst)
    if err != OK:
        EditorGlobals.log_action("Failed to move audio to chart folder: " + str(err))
        return false
    return true

func create_chart() -> void:
    var chartDirPath: String = "res://Kasaneditor/Charts/"
    if OS.has_feature("release_build"):  chartDirPath = "user://Charts/"
    var chartDir = DirAccess.open(chartDirPath)
    
    if chartDir == null:
        DirAccess.make_dir_recursive_absolute(chartDirPath)
        chartDir = DirAccess.open(chartDirPath)
    chartDir.make_dir(chartname.text + "/")
    var metadata = FileAccess.open(chartDirPath + chartname.text + "/" + "metadata.txt", FileAccess.WRITE)
    
    metadata.store_line(chartname.text)
    metadata.store_line(artist.text)
    metadata.store_line(charter.text)
    metadata.store_line(diff.text)
    metadata.store_line(str(chartconst.value))
    metadata.store_line(custom_diff.text)

    var chartpath = chartDirPath + chartname.text
    if not copy_audio_to_chart(chartpath):
        EditorGlobals.log_action("Chart created but audio is missing, base." + pending_audio_ext + " not found")
        return
    loadchart(chartpath)
        
func ensure_relevant_folders() -> void:
    var path = ""
    if OS.has_feature("release_build"):
        path = "user://"
    else:
        path = "res://Kasaneditor/"
    var dir = DirAccess.open(path)
    var dict = DirAccess.get_directories_at(ProjectSettings.globalize_path(path))
    if "Charts" not in dict:
        dir.make_dir("Charts")
        print("chart folder created")
    if "tempaudio" not in dict:
        dir.make_dir("tempaudio")
        print("tempaudio folder created")
  
        
func _physics_process(delta: float) -> void:
    if chartname.text and artist.text and charter.text != "" and audio_selected:
        if diff.text != "Custom":
            if custom_diff.text == "":
                createchartbutton.visible = true
        else:
            createchartbutton.visible = false
        
        
func _on_file_chart_loaded() -> void:
    self.visible = false


func _on_file_dialog_dir_selected(dir: String) -> void:
    chart_selected.emit(dir)
