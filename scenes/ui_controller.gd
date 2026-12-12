class_name UIController
extends Control


@export var starting_scene: PackedScene


func _ready() -> void:
	var loaded_scene: UIBaseClass = starting_scene.instantiate()
	connect_scene_signals(loaded_scene)
	add_child(loaded_scene)


func connect_scene_signals(scene:UIBaseClass):
	if not is_instance_valid(scene):
		return
	scene.pop_scene.connect(_pop_scene)
	scene.push_scene.connect(_push_scene)
	scene.reset_to_first_scene.connect(_clear_scene_stack)


func disconnect_scene_signals(scene:UIBaseClass):
	scene.pop_scene.disconnect(_pop_scene)
	scene.push_scene.disconnect(_push_scene)
	scene.reset_to_first_scene.disconnect(_clear_scene_stack)


func _push_scene(scene: PackedScene):
	var prev_scene: UIBaseClass = get_children().back()
	disconnect_scene_signals(prev_scene)
	prev_scene.hide()

	var new_scene: UIBaseClass = scene.instantiate()
	var loaded_scene: UIBaseClass = find_child(new_scene.name,false) if find_child(new_scene.name,false) else new_scene
	connect_scene_signals(loaded_scene)
	add_child(loaded_scene)


func _pop_scene():
	var last_scene: UIBaseClass = get_children().back()
	disconnect_scene_signals(last_scene)
	remove_child(last_scene)
	last_scene.queue_free()

	var prev_scene: UIBaseClass = get_children().back()
	if not is_instance_valid(prev_scene):
		get_tree().quit()
		return
	connect_scene_signals(prev_scene)
	prev_scene.show()


func _clear_scene_stack():
	pass
