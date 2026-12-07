@tool
extends EditorPlugin

func _enter_tree():


    add_custom_type("MarkdownLabel", "RichTextLabel", preload("markdownlabel.gd"), preload("icon.svg"))


func _exit_tree():
    remove_custom_type("MarkdownLabel")
