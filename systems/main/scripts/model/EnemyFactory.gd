class_name EnemyFactory
extends Factory

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	
func initialize_enemy_stats():	
	# Initialize new stats randomly
	var new_stats : Dictionary[FactoryStatsData.Type, int] = {}
	for k: FactoryStatsData.Type in FactoryStatsData.Type.values():
		new_stats[k] = 30 + GameData.global_turn*13 + randi_range(-10, 10)
	
	# Initialize
	self.factory_stats = FactoryStats.new(self, new_stats)
