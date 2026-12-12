extends UIBaseClass

signal time_control_selected(time_sec:int, increment_sec:int)
signal back_button_pressed()
signal continue_button_pressed()
signal board_verified(rank_count: int, file_count: int, FEN_notation: FEN)
signal start_button_pressed()
signal host_button_pressed()


@export var back_button: SceneTransitionButton
@export var continue_button: SceneTransitionButton
@export var host_button: SceneTransitionButton
@export var start_button: SceneTransitionButton


var row_num: int = 8
var column_num: int = 8

#func _ready() -> void:
	#if NetworkManager.is_online and NetworkManager.my_player == 1:
		#queue_free()
		#return

func _ready() -> void:
	start_button.pressed.connect(push_scene.emit.bind(start_button.transition_to_scene))
	host_button.pressed.connect(push_scene.emit.bind(host_button.transition_to_scene))
	continue_button.pressed.connect(push_scene.emit.bind(continue_button.transition_to_scene))
	back_button.pressed.connect(pop_scene.emit.bind())


func connect_to_scene_buttons(
		back_pressed: Callable,
		continue_pressed: Callable,
		start_pressed: Callable,
		host_pressed: Callable,
		):
	%BackButton.pressed.connect(back_pressed)
	%ContinueButton.pressed.connect(continue_pressed)
	%StartButton.pressed.connect(start_pressed)
	%HostButton.pressed.connect(host_pressed)


func disconnect_from_scene_buttons(
		back_pressed: Callable,
		continue_pressed: Callable,
		start_pressed: Callable,
		host_pressed: Callable,
		):
	%BackButton.pressed.disconnect(back_pressed)
	%ContinueButton.pressed.disconnect(continue_pressed)
	%StartButton.pressed.disconnect(start_pressed)
	%HostButton.pressed.disconnect(host_pressed)


#func _on_host_game_button_pressed() -> void:
	#host_button_pressed.emit()


func _on_opponent_connected() -> void:
	board_verified.emit(row_num, column_num, FEN.new(%BoardStateFEN.text))
	if %TimeControl/CheckBox.button_pressed:
		time_control_selected.emit(%TimeControl/MinutesPerPlayer/SpinBox.value * 60, %TimeControl/IncrementPerMove/SpinBox.value)
	start_button_pressed.emit()


#func _on_back_button_pressed() -> void:
	#back_button_pressed.emit()
#
#
#func _on_continue_button_pressed() -> void:
	#board_verified.emit(row_num,column_num,FEN.new(%BoardStateFEN.text))
	#continue_button_pressed.emit()


func _on_row_number_spin_box_value_changed(value: float) -> void:
	row_num = value as int


func _on_column_number_spin_box_value_changed(value: float) -> void:
	column_num = value as int


func _on_board_state_fen_text_changed() -> void:
	%PieceLayoutERRORLabel.hide()
	var split_text = FEN.new(%BoardStateFEN.text)

	var row_representation = split_text.piece_placement.split("/",false)
	if row_representation.size() != row_num:
		%PieceLayoutERRORLabel.show()
		return
	for row in row_representation:
		var column_length = 0
		for column in row:
			match column:
				"K","Q","N","R","B","P":
					column_length += 1
				"k","q","n","r","b","p":
					column_length += 1
				"0","1","2","3","4","5","6","7","8","9":
					column_length += column.to_int()

		if column_length != column_num:
			%PieceLayoutERRORLabel.show()
			return
	board_verified.emit(row_num, column_num, FEN.new(%BoardStateFEN.text))


#func _on_start_button_pressed():
	#board_verified.emit(row_num,column_num,FEN.new(%BoardStateFEN.text))
	#if %TimeControl/CheckBox.button_pressed:
		#time_control_selected.emit(%TimeControl/MinutesPerPlayer/SpinBox.value * 60, %TimeControl/IncrementPerMove/SpinBox.value)
	#start_button_pressed.emit()


func _on_check_box_toggled(toggled_on: bool) -> void:
	%TimeControl/MinutesPerPlayer.visible = toggled_on
	%TimeControl/IncrementPerMove.visible = toggled_on
