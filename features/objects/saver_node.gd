@tool
class_name SaverNode
extends Node


@export var properties_to_save: Array[String] = []
@export_tool_button("Refresh Choices") var refresh_choices = notify_property_list_changed


func _validate_property(property: Dictionary) -> void:
	if property.name != &"properties_to_save" or not Engine.is_editor_hint():
		return

	var parent := get_parent()
	if parent == null:
		return

	var parent_script := parent.get_script() as Script
	if parent_script == null:
		return

	var choices := PackedStringArray()
	for info in parent_script.get_script_property_list():
		var usage: int = info.usage
		if (usage & PROPERTY_USAGE_EDITOR) and (usage & PROPERTY_USAGE_SCRIPT_VARIABLE):
			choices.append(info.name)

	if choices.is_empty():
		return

	choices.sort()
	property.hint = PROPERTY_HINT_TYPE_STRING
	property.hint_string = "%d/%d:%s" % [TYPE_STRING, PROPERTY_HINT_ENUM, ",".join(choices)]
