extends UIBaseClass

signal setting_value_changed()

@export var apply_button: Button
@export var back_button: Button
@export var default_button: Button

@export var fullscreen_checkbox: CheckBox

@export_group("Sliders")
@export var master_slider: Slider
@export var music_slider: Slider
@export var ui_slider: Slider
@export var game_slider: Slider


var config_file: SettingsConfig


func _connect_to_back_button(function:Callable):
	back_button.pressed.connect(function)


func _ready():
	back_button.pressed.connect(pop_scene.emit.bind())
	config_file = SettingsConfig.new()
	load_settings_from_config(config_file)

	apply_button.pressed.connect(_on_apply_pressed)
	back_button.pressed.connect(_on_back_pressed)
	default_button.pressed.connect(_on_default_pressed)

	setting_value_changed.connect(_on_setting_changed)
	master_slider.drag_ended.connect(setting_value_changed.emit)
	music_slider.drag_ended.connect(setting_value_changed.emit)
	ui_slider.drag_ended.connect(setting_value_changed.emit)
	game_slider.drag_ended.connect(setting_value_changed.emit)


func load_settings_from_config(config: SettingsConfig):
	var video_settings = config.load_video_settings()
	fullscreen_checkbox.button_pressed = video_settings.get(config.KEY_FULLSCREEN)

	var audio_settings = config.load_audio_settings()
	master_slider.set_volume(audio_settings.get(config.KEY_MASTER_VOLUME))
	music_slider.set_volume(audio_settings.get(config.KEY_MUSIC_VOLUME))
	ui_slider.set_volume(audio_settings.get(config.KEY_UI_VOLUME))
	game_slider.set_volume(audio_settings.get(config.KEY_GAME_VOLUME))


#region Display Settings
#Fullscreen
func _on_check_box_toggled(toggled_on:bool) -> void:
	var window_mode: DisplayServer.WindowMode = (
			DisplayServer.WINDOW_MODE_FULLSCREEN if toggled_on
			else DisplayServer.WINDOW_MODE_WINDOWED
		)
	DisplayServer.window_set_mode(window_mode)
	setting_value_changed.emit()


#Resolution
func _on_option_button_item_selected(index: int) -> void:
	pass # Replace with function body.

#endregion

func _on_apply_pressed() -> void:
	apply_button.disabled = true
	config_file.save_video_settings(config_file.KEY_FULLSCREEN, fullscreen_checkbox.is_pressed())

	config_file.save_audio_settings(config_file.KEY_MASTER_VOLUME, master_slider.value)
	config_file.save_audio_settings(config_file.KEY_MUSIC_VOLUME, music_slider.value)
	config_file.save_audio_settings(config_file.KEY_UI_VOLUME, ui_slider.value)
	config_file.save_audio_settings(config_file.KEY_GAME_VOLUME, game_slider.value)

func _on_back_pressed() -> void:
	load_settings_from_config(config_file)


func _on_default_pressed() -> void:
	apply_button.disabled = false
	fullscreen_checkbox.button_pressed = false
	master_slider.value = 100
	music_slider.value = 100
	ui_slider.value = 100
	game_slider.value =  100


func _on_setting_changed(value_changed: bool) -> void:
	apply_button.disabled = !value_changed


class SettingsConfig extends ConfigFileHandler:

	const FILE_PATH: String = "user://settings.ini"
	const SECTION_VIDEO: StringName = &"video"
	const KEY_FULLSCREEN: StringName = &"fullscreen"

	const SECTION_AUDIO: StringName = &"audio"
	const KEY_MASTER_VOLUME: StringName = &"master_volume"
	const KEY_MUSIC_VOLUME: StringName = &"music_volume"
	const KEY_UI_VOLUME: StringName = &"ui_volume"
	const KEY_GAME_VOLUME: StringName = &"game_volume"

	const DEFAULT_CONFIG: Dictionary = {
		"KeyBindings": {
			"Interact": "mouse_1"
		},
		SECTION_VIDEO: {
			KEY_FULLSCREEN: true
		},
		SECTION_AUDIO: {
			KEY_MASTER_VOLUME: 100.0,
			KEY_MUSIC_VOLUME: 100.0,
			KEY_UI_VOLUME: 100.0,
			KEY_GAME_VOLUME: 100.0
		}
	}


	func _init():
		if !FileAccess.file_exists(FILE_PATH):
			set_config_with_dictionary(DEFAULT_CONFIG.duplicate(true))
			config.save(FILE_PATH)
		else:
			config.load(FILE_PATH)


	func load_audio_settings() -> Dictionary[String,Variant]:
		var audio_settings:Dictionary[String,Variant] = {}
		for key:String in config.get_section_keys(SECTION_AUDIO):
			audio_settings[key] = config.get_value(SECTION_AUDIO, key)
		return audio_settings


	func load_video_settings() -> Dictionary[String,Variant]:
		var video_settings: Dictionary[String,Variant] = {}
		for key:String in config.get_section_keys(SECTION_VIDEO):
			video_settings[key] = config.get_value(SECTION_VIDEO, key)
		return video_settings


	func save_audio_settings(key: String, value: Variant) -> void:
		config.set_value(SECTION_AUDIO, key, value)
		config.save(FILE_PATH)


	func save_video_settings(key: String, value: Variant) -> void:
		config.set_value(SECTION_VIDEO, key, value)
		config.save(FILE_PATH)
