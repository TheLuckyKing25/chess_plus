class_name ConfigFileHandler


var config:ConfigFile = ConfigFile.new()


func set_config_with_dictionary(dict: Dictionary) -> void:
	for section in dict.keys():
		for key in dict.get(section).keys():
			config.set_value(section,key,dict.get(section).get(key))


func get_config_as_dictionary() -> Dictionary:
	var dict: Dictionary = {}
	var sections:Array = config.get_sections()
	for section:StringName in sections:
		dict.set(section,{})
		var keys:Array = config.get_section_keys(section)
		for key:StringName in keys:
			dict.get(section).set(key,config.get_value(section,key))
	return dict
