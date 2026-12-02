class_name BattleTakeover
extends Node

const TAKEOVER_STAT_ADV_BONUS: float = 1.2
const NO_SHIFT_MODEL_BONUS: float = 1.2
const MONEY_ON_VICTORY: int = 150

static func _get_enemy_best_stat(enemy: EnemyFactory) -> FactoryStatsData.Type:
	var stats: Dictionary = enemy.factory_stats.stats
	var max_value: int = stats.values().max()
	var highest_key: FactoryStatsData.Type = stats.find_key(max_value)
	print("Enemy first data")
	print(max_value)
	print(highest_key)
	print()
	return highest_key

static func _apply_advantages_by_ref(player_stat: TakeoverStats, enemy_stat: TakeoverStats) -> void: 	# [player_stat, enemy_stat]
	var player_stat_used = player_stat.attribute
	var enemy_stat_used = enemy_stat.attribute
	if 	(player_stat_used == FactoryStatsData.Type.TECHNOLOGY and enemy_stat_used == FactoryStatsData.Type.LABOR) or \
		(player_stat_used == FactoryStatsData.Type.LABOR and enemy_stat_used == FactoryStatsData.Type.PRODUCTION) or \
		(player_stat_used == FactoryStatsData.Type.PRODUCTION and enemy_stat_used == FactoryStatsData.Type.TECHNOLOGY):
		player_stat.value = int(TAKEOVER_STAT_ADV_BONUS*float(player_stat.value))
		
	if 	(enemy_stat_used == FactoryStatsData.Type.TECHNOLOGY and player_stat_used == FactoryStatsData.Type.LABOR) or \
		(enemy_stat_used == FactoryStatsData.Type.LABOR and player_stat_used == FactoryStatsData.Type.PRODUCTION) or \
		(enemy_stat_used == FactoryStatsData.Type.PRODUCTION and player_stat_used == FactoryStatsData.Type.TECHNOLOGY):
		enemy_stat.value = int(TAKEOVER_STAT_ADV_BONUS*float(enemy_stat.value))


static func calculate_results(player: Factory, enemy: EnemyFactory, changed_business_model: bool) -> BattleResult:
	var enemy_best_stat_type: FactoryStatsData.Type = _get_enemy_best_stat(enemy)
	
	# Apply Statuses
	var player_stats_breakdown: Dictionary = player.get_stat_breakdown(player.factory_model)
	var enemy_stats_breakdown: Dictionary = player.get_opponent_modifiers(enemy_best_stat_type, enemy)
	print("player_stats_breakdown: "+str(player_stats_breakdown))
	print("enemy_stats_breakdown: "+str(enemy_stats_breakdown))
	print()
	
	# Get stats after Statuses
	var player_stats: TakeoverStats = TakeoverStats.new(player.factory_model, player_stats_breakdown.final)
	var enemy_stats: TakeoverStats = TakeoverStats.new(enemy_best_stat_type, enemy_stats_breakdown.final)
	print("player_stats: "+str(player_stats.value))
	print("enemy_stats: "+str(enemy_stats.value))
	print()
	
	# Get final stats
	_apply_advantages_by_ref(player_stats, enemy_stats)
	if not changed_business_model:
		player_stats.value = int(NO_SHIFT_MODEL_BONUS*float(player_stats.value))
	
	print("final_player_stats: "+str(player_stats.value))
	print("final_enemy_stats: "+str(enemy_stats.value))
	var result: int = player_stats.value - enemy_stats.value
	print("result: "+str(result))
	
	return BattleResult.new(result, player_stats, enemy_stats)
