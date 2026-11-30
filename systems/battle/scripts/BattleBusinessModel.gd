extends Node

@onready var business_model_label: Label = %PlayerBusinessModelLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventBus.business_model_changed.connect(_business_model_changed)

func _business_model_changed(factory: Factory, new_value: FactoryStatsData.Type, old_value: FactoryStatsData.Type) -> void:
	# Ensure player factory
	if (not factory.is_player_factory()):
		return
	
	# Assign current model
	business_model_label.text = FactoryStatsRegistry.entries[new_value].label
	business_model_label.add_theme_color_override("font_color", FactoryStatsRegistry.entries[new_value].color)
	
