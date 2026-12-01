class_name FactoryStats
extends RefCounted

var initialized: bool = false
var parent: Factory = null
var stats : Dictionary[FactoryStatsData.Type, int] = {}
	
# Stats Initialization
func _init(parent_factory: Factory, default_stats: Dictionary[FactoryStatsData.Type, int] = 
{FactoryStatsData.Type.LABOR: 10, FactoryStatsData.Type.TECHNOLOGY: 10, FactoryStatsData.Type.PRODUCTION: 10}) -> void:
	parent = parent_factory
	for stat: FactoryStatsData.Type in default_stats.keys():
		set_stat(stat, default_stats[stat])

func get_stat(stat: FactoryStatsData.Type)-> int: 
	return stats.get(stat, 0)

func set_stat(stat: FactoryStatsData.Type, value: int) -> void:
	# Ensure something changed
	if (get_stat(stat) == value):
		return
	
	if (value < 0):
		value = 0
	
	# Assign and emit
	if not initialized: initialized = true
	stats[stat] = value
	EventBus.stat_changed.emit.call_deferred(parent, stat, value)

func set_all(value: int) -> void:
	for stat: FactoryStatsData.Type in stats.keys():
		set_stat(stat, value)
