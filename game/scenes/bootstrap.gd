extends Control

## Temporary dev entry until the real title/settlement flow is approved.
const GRAYBOX_SCENE := "res://scenes/graybox_village.tscn"

@onready var status: Label = %Status
@onready var test_button: Button = %TestButton
@onready var graybox_button: Button = %GrayboxButton

func _ready() -> void:
    test_button.pressed.connect(_on_test_pressed)
    graybox_button.pressed.connect(_on_graybox_pressed)

func _on_test_pressed() -> void:
    status.text = "Input received. The launch scene is working."

func _on_graybox_pressed() -> void:
    get_tree().change_scene_to_file(GRAYBOX_SCENE)
