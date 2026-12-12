class_name BoardSearch


var board_state: Dictionary = {}


func _find_moves_of_piece(board_data: BoardObject, piece:PieceObject) -> Dictionary[TileObject,StringName]:
	var movement: Dictionary[TileObject,StringName] = {}
	var starting_tile: TileObject = board_data.tile_grid.get_tile_at_position(piece.position_vector)
	movement = piece.movement_component.movement.generate_movement_map(starting_tile, board_data, piece)
	piece.movement_component.reset_movement()
	return movement


func generate_pseudo_legal_moves(board_data: BoardObject) -> Dictionary[PieceObject,Dictionary]:
	var destinations: Dictionary[PieceObject,Dictionary] = {}

	# get selectable pieces
	var selectable_pieces: Array = board_data.valid_selections.filter(
		func(item:Object) -> bool: return (item is PieceObject)
	)

	# get the moves a piece can make
	for piece:PieceObject in selectable_pieces:
		var valid_moves_of_piece: Dictionary[TileObject,StringName] = _find_moves_of_piece(board_data, piece)
		destinations.set(piece, valid_moves_of_piece)

	return destinations


#func _filter_legal_moves(board_data:BoardObject) -> void:
	#var move_list: Array = []
	#for piece:PieceObject in pseudo_legal_moves.keys():
		#var occupied_tile: TileObject = board_data.tile_grid.find_tile_occupied_by(piece)
		#for tile:TileObject in pseudo_legal_moves.get(piece):
			#var constructed_move:BoardChange = board_data.construct_move(occupied_tile,tile)
			#move_list.append(constructed_move.change_data)
	#Debug.Printer.print_pretty_json("Legal Moves",move_list)


static func search(board_data: BoardObject, depth:int):
	var board_search: BoardSearch = BoardSearch.new()
	var pseudo_legal_moves:Dictionary = board_search.generate_pseudo_legal_moves(board_data)
	var board_change_list: Array[BoardChange] = generate_change_list(board_data,pseudo_legal_moves)
	print(Debug.Printer.bold_string("-".repeat(40)))
	Debug.Printer.print_pretty_json("Search Branches",board_change_list,2,false,true)
	for change in board_change_list:
		board_data.make_move(change)
		if depth > 0:
			print_rich(Debug.Printer.color_string("\nSearch Depth: {0}\n".format([Debug.Printer.color_string(str(depth),"SKY_BLUE")]), "GOLD"))
			search(board_data, depth - 1)
		else:
			print_rich(Debug.Printer.color_string("\nEnd of search depth.\n", "GOLD"))

		board_data.unmake_move(change)
		print(Debug.Printer.bold_string("-".repeat(40)))
	return pseudo_legal_moves


static func generate_change_list(board_data: BoardObject, pseudo_legal_moves:Dictionary[PieceObject,Dictionary]) -> Array[BoardChange]:
	var board_change_list: Array[BoardChange] = []
	for piece: PieceObject in pseudo_legal_moves.keys():
		for tile in pseudo_legal_moves.get(piece).keys():
			var starting_tile:TileObject = board_data.tile_grid.find_tile_occupied_by(piece)
			var change_data:BoardChange = board_data.construct_move(starting_tile,tile)
			board_change_list.append(change_data)
	return board_change_list
