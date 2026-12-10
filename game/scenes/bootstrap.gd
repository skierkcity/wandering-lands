extends Control

@onready var status: Label = %Status
@onready var test_button: Button = %TestButton

func _ready() -> void:
    test_button.pressed.connect(_on_test_pressed)

func _on_test_pressed() -> void:
    status.text = "Input received. The launch scene is working."
