class_name FactoryStats
extends RefCounted

var initialized: bool = false
var parent: Factory = null
var stats : Dictionary[FactoryStatsData.Type, int] = {}

func _init(parent_factory: Factory) -> void:
	parent = parent_factory
	set_stat(FactoryStatsData.Type.LABOR, 10)
	set_stat(FactoryStatsData.Type.TECHNOLOGY, 10)
	set_stat(FactoryStatsData.Type.PRODUCTION, 10)

func get_stat(stat: FactoryStatsData.Type)-> int: 
	return stats.get(stat, 0)

func set_stat(stat: FactoryStatsData.Type, value: int) -> void:
	# Ensure something changed
	if (get_stat(stat) == value):
		return
		
	# Assign and emit
	if not initialized: initialized = true
	stats[stat] = value
	EventBus.stat_changed.emit.call_deferred(parent, stat, value)
