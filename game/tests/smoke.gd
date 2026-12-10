extends SceneTree

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var packed := load("res://scenes/bootstrap.tscn") as PackedScene
    if packed == null:
        push_error("Smoke: launch scene could not be loaded")
        quit(1)
        return
    var scene := packed.instantiate()
    root.add_child(scene)
    var button := scene.get_node_or_null("Center/Stack/TestButton") as Button
    var status := scene.get_node_or_null("Center/Stack/Status") as Label
    if button == null or status == null:
        push_error("Smoke: launch controls missing")
        quit(1)
        return
    button.pressed.emit()
    if status.text != "Input received. The launch scene is working.":
        push_error("Smoke: button response incorrect")
        quit(1)
        return
    print("PASS: bootstrap scene loads and input signal updates status")
    quit(0)
