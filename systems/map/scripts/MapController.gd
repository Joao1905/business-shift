class_name MapController
extends Node

var global_turn: int = 0:
	set(value):
		global_turn = value
		GameData.global_turn = value
	
var global_stage: int = 0:
	set(value):
		global_stage = value
		GameData.global_stage = value

@export var root: MapNode
signal map_node_clicked(node: MapNode)
var current_node: MapNode = null:
	set(value):
		current_node = value
		GameData.current_node = value

func _ready() -> void:
	assert(root != null, MapErrors.UNASSIGNED_ROOT_ERROR)
	_initialize()

func reset() -> void:
	_reset_globals()
	_reset_map()

func _reset_globals() -> void:
	self.global_turn = 0
	self.global_stage = 0


func _reset_map() -> void:
	if (current_node):
		_reset_nodes(root)
	_initialize()
	EventBus.stage_started.emit(self.global_stage)
	EventBus.map_turn_started.emit(self.global_stage)


func notify_node_click(node: MapNode) -> void:
	if node.state != MapNode.MapNodeState.SELECTABLE:
		return
		
	if node.coordinates == MapConfigs.LAST_NODE_COORD:
		_update_globals(node)
		map_node_clicked.emit(node)	
		return _reset_map()
	
	_disable_not_chosen_nodes()
	
	current_node = node
	current_node.state = MapNode.MapNodeState.COMPLETED
	for child in node.children:
		child.state = MapNode.MapNodeState.SELECTABLE
	
	_update_globals(node)
	map_node_clicked.emit(node)	


func _initialize() -> void:
	current_node = null


func _disable_not_chosen_nodes() -> void:
	if not current_node:
		return
		
	for child in current_node.children:
		child.state = MapNode.MapNodeState.DISABLED


func _reset_nodes(node: MapNode) -> void:
	# Since a node can have multiple parents, it might be reset multiple times, but that is fine
	node.initialize()
	for child in node.children:
		_reset_nodes(child)


func _update_globals(clicked_node: Node) -> void:
	self.global_turn += 1
	EventBus.map_turn_started.emit(self.global_turn)
	
	if (clicked_node.coordinates == MapConfigs.LAST_NODE_COORD):
		self.global_stage += 1
		EventBus.stage_started.emit(self.global_stage)
