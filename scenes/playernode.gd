extends Node

@export var titlefield3d: Label3D
@export var artistfield3d: Label3D
@export var difffield3d: Label3D

func _ready() -> void:
    EditorGlobals.meta_loaded.connect(onparse)
    onparse()

func onparse() -> void:
    titlefield3d.text = EditorGlobals.title
    artistfield3d.text = EditorGlobals.artist
    difffield3d.text = EditorGlobals.diff
