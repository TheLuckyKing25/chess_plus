@tool
class_name BoardPresetGenerator
extends Resource

@export var preset_name:String

@export_category("Board Size")
@export_range(4,16,1)
var rank: int = 8:
	set(value):
		tile_amount = value*file*levels
		rank = value

@export_range(4,16,1)
var file: int = 8:
	set(value):
		tile_amount = rank*value*levels
		file = value

@export_range(1,3,1)
var levels:int = 1:
	set(value):
		tile_amount = rank*file*value
		levels = value

@export_custom(PROPERTY_HINT_NONE,"",PROPERTY_USAGE_READ_ONLY|PROPERTY_USAGE_EDITOR)
var tile_amount:int = file*rank*levels
