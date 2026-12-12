extends Control

## Temporary dev entry until the real title/settlement flow is approved.
const GRAYBOX_SCENE := "res://scenes/graybox_village.tscn"

@onready var status: Label = %Status
@onready var test_button: Button = %TestButton
@onready var graybox_button: Button = %GrayboxButton
@onready var build_label: Label = %BuildLabel

func _ready() -> void:
    test_button.pressed.connect(_on_test_pressed)
    graybox_button.pressed.connect(_on_graybox_pressed)
    build_label.text = "build " + build_id()

func _on_test_pressed() -> void:
    status.text = "Input received. The launch scene is working."

func _on_graybox_pressed() -> void:
    get_tree().change_scene_to_file(GRAYBOX_SCENE)


## Build ID passed by the CI web post-process as "build=<sha>"; "dev" otherwise.
static func build_id() -> String:
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("build="):
            var id := arg.substr(6)
            if id.length() >= 7 and id.length() <= 40 and id.is_valid_hex_number():
                return id
    return "dev"
