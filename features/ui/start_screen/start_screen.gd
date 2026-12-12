extends UIBaseClass

const SETTINGS_MENU = preload("uid://0fccgu7f77gg")
const JOIN_MENU = preload("uid://cvr8wyhalupas")


@export var new_match_button: SceneTransitionButton
@export var join_match_button: SceneTransitionButton
@export var rulebook_button: SceneTransitionButton
@export var settings_button: SceneTransitionButton
@export var exit_button: SceneTransitionButton


func _ready() -> void:
	new_match_button.pressed.connect(push_scene.emit.bind(new_match_button.transition_to_scene))
	join_match_button.pressed.connect(push_scene.emit.bind(join_match_button.transition_to_scene))
	rulebook_button.pressed.connect(push_scene.emit.bind(rulebook_button.transition_to_scene))
	settings_button.pressed.connect(push_scene.emit.bind(settings_button.transition_to_scene))
	exit_button.pressed.connect(pop_scene.emit.bind())
