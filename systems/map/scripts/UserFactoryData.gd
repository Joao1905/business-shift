extends Node

@export var battle_renderer : BattleRenderer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	assert(battle_renderer)
	EventBus.factory_name_assigned.connect(_refresh_renderer_name)
	EventBus.stat_changed.connect(_refresh_renderer_stats)
	
# Factory Name Updater
func _refresh_renderer_name(factory: Factory) -> void:
	# Ensure user factory
	if (not factory.is_player_factory()):
		return
		
	battle_renderer.factory_name = GameData.factory.factory_name

# Stat Updater
func _refresh_renderer_stats(factory: Factory, stat_type: FactoryStatsData.Type) -> void:
	# Ensure user factory
	if (not factory.is_player_factory()):
		return
	
	# Retrieve stats ref
	var stats = GameData.factory.factory_stats;
	var stat_value = stats.get_stat(stat_type);
	
	# Assign change (refresh happens automatically via setter)
	match stat_type:
		FactoryStatsData.Type.LABOR: battle_renderer.labor = stat_value
		FactoryStatsData.Type.TECHNOLOGY: battle_renderer.technology = stat_value
		FactoryStatsData.Type.PRODUCTION: battle_renderer.production = stat_value
