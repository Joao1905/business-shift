class_name EnemyFactory
extends Factory


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	
func initialize_enemy_stats(player: Factory):
	# Retrieve old stats
	var stats: Dictionary[FactoryStatsData.Type, int] = player.factory_stats.stats
	
	# Initialize new stats randomly
	var new_stats : Dictionary[FactoryStatsData.Type, int] = {}
	for k in stats.keys():
		new_stats[k] = stats[k] + randi_range(-150, 100)
	
	# Ensure at least one is less than player (beatable)
	var rkey = FactoryStatsData.Type.values().pick_random()
	new_stats[rkey] = randi_range(-100, -20)
	
	# Initialize
	self.factory_stats = FactoryStats.new(self, new_stats)
