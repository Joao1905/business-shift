class_name BattleController
extends Node

# Outer elements
@onready var main_controller: MainController = $".." as MainController
@onready var map_controller : MapController = $"../Map" as MapController

# Inner elements
@onready var player_margin : Node = %PlayerMargin
@onready var enemy_margin : Node = %EnemyMargin

# Renderers
@onready var player_renderer: BattleRenderer = %PlayerRenderer
@onready var enemy_renderer: BattleRenderer = %EnemyRenderer

# Menu Handler
@onready var battle_menu_handler : BattleMenuHandler = %BattleMenuHandler

# Post-battle
@onready var post_battle_container : PostBattleContainer = %PostBattleContainer

# ------------------------------------------------
# Battle Start / Setup
# ------------------------------------------------

var _changed_business_model: bool = false

func _ready() -> void:
	map_controller.map_node_clicked.connect(_on_node_clicked)
	battle_menu_handler.takeover_option_selected.connect(_on_takeover_option_selected)
	battle_menu_handler.shift_option_selected.connect(_on_shift_option_selected)
	battle_menu_handler.reevaluate_option_selected.connect(_on_reevaluate_option_selected)
	
func _on_node_clicked(node: MapNode) -> void:
	if (not _is_battle(node)):
		return;
	
	# Reset environment
	_changed_business_model = false	
	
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
	# Display
	player_margin.visible = true
	enemy_margin.visible = true
	post_battle_container.visible = false
	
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
	if not GameData.enemy_factory:
		return push_error("No enemy factory")
		
	# Calculate battle results
	var result: BattleResult = BattleTakeover.calculate_results(GameData.factory ,GameData.enemy_factory, _changed_business_model)
	
	# Check who won/lost
	if result.battle_result > 0:
		EventBus.battle_won.emit(GameData.enemy_factory, GameData.factory.factory_model)
		GameData.factory.add_balance(BattleTakeover.MONEY_ON_VICTORY)
	if result.battle_result < 0:
		EventBus.battle_lost.emit(GameData.enemy_factory, GameData.factory.factory_model)
		
	# Signal as resolved
	EventBus.battle_resolved.emit(result.battle_result)
	
	# Refresh stat and show results
	var stat_increment: int = mini(result.battle_result, 80)
	var new_stat: int = maxi(GameData.factory.factory_stats.get_stat(GameData.factory.factory_model) + stat_increment, 0)
	GameData.factory.factory_stats.set_stat(GameData.factory.factory_model, new_stat)
	result.stat_increment = stat_increment;
	
	# Display
	player_margin.visible = false
	enemy_margin.visible = false
	post_battle_container.show_postbattle(result)
	
	# Await before continuing
	await get_tree().create_timer(3.0).timeout
	redirect_battle_end(new_stat)
	
func redirect_battle_end(new_stat: int) -> void:
	if (new_stat > 0):
		main_controller.load_screen(main_controller.SCREENS.MAP)
	else:
		main_controller.load_screen(main_controller.SCREENS.GAME_OVER)


func _on_shift_option_selected(data: FactoryStatsData) -> void:
	_changed_business_model = true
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
