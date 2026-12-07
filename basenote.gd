extends Node2D

var values = {}
var visibilitynotifier = VisibleOnScreenNotifier2D.new()
var hidenote: bool = false:
    set(what):
        hidenote = what
var changed = false
var inscreen = false






func enablebox(yes = false):
    if yes and not hidenote:
        $note.visible = true
        inscreen = true
    else:
        $note.visible = false
        inscreen = false

    if visible and modulate.a == 1.0:
        $note.visible = true
        inscreen = true
    else:
        $note.visible = false
        inscreen = false
