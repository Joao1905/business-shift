class_name BattleController
extends Node

# Outer elements
@onready var main_controller: MainController = $".." as MainController
@onready var map_controller : MapController = $"../Map" as MapController

# Renderers
@onready var player_renderer: BattleRenderer = %PlayerRenderer
@onready var enemy_renderer: BattleRenderer = %EnemyRenderer

# Menu Handler
@onready var battle_menu_handler : BattleMenuHandler = %BattleMenuHandler

# ------------------------------------------------
# Battle Start / Setup
# ------------------------------------------------

func _ready() -> void:
	map_controller.map_node_clicked.connect(_on_node_clicked)
	battle_menu_handler.takeover_option_selected.connect(_on_takeover_option_selected)
	battle_menu_handler.shift_option_selected.connect(_on_shift_option_selected)
	battle_menu_handler.reevaluate_option_selected.connect(_on_reevaluate_option_selected)
	
func _on_node_clicked(node: MapNode) -> void:
	if (not _is_battle(node)):
		return;
		
	# Load Battle Screen
	_setup_battle()
	main_controller.load_screen(MainController.SCREENS.BATTLE);
	EventBus.battle_started.emit.call_deferred()

func _is_battle(node: MapNode) -> bool:
	return node.type in [
		MapNode.MapNodeType.BATTLE,
		MapNode.MapNodeType.BATTLE_PLUS,
		MapNode.MapNodeType.BOSS,
		MapNode.MapNodeType.FINAL_BOSS]

func _setup_battle() -> void:
	# Set up enemy factory
	GameData.enemy_factory = EnemyFactory.new("Mysterious Factory...")
	GameData.enemy_factory.initialize_enemy_stats(GameData.factory)
	
	# Set up renderers
	player_renderer.load_factory(GameData.factory)
	enemy_renderer.load_factory(GameData.enemy_factory)

# ------------------------------------------------
# Battle options callbacks
# ------------------------------------------------
func _on_takeover_option_selected() -> void:
	pass

func _on_shift_option_selected(data: FactoryStatsData) -> void:
	GameData.factory.factory_model = data.type
	battle_menu_handler.reset_menu()
	
func _on_reevaluate_option_selected() -> void:
	# Get highest stat, and multiply that in the original reference by 0.8
	var stats: Dictionary = GameData.factory.factory_stats.stats
	var max_value: int = stats.values().max()
	var highest_key = stats.find_key(max_value)
	GameData.factory.factory_stats.set_stat(highest_key, roundi(max_value * 0.8))
	
	# Return to map
	main_controller.load_screen(main_controller.SCREENS.MAP)
