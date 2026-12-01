class_name ThreeEqualMenStatus
extends Status

const ALL_BONUS: float = 0.05

var _n_earned_bonuses: int = 0
var _already_earned_this_stage: bool = false
var _used_business_models: Dictionary[FactoryStatsData.Type, bool] = {
	FactoryStatsData.Type.LABOR: false,
	FactoryStatsData.Type.TECHNOLOGY: false,
	FactoryStatsData.Type.PRODUCTION: false,
}

func _init() -> void:
	definition_id = "three_equal_men"
	display_name  = "Three Equal Men"
	stack_policy  = StackPolicy.STACK
	duration      = Duration.PERMANENT

func _on_activate() -> void:
	EventBus.stage_started.connect(_on_stage_started)
	EventBus.business_model_changed.connect(_on_business_model_changed)

func _disconnect_other_signals() -> void:
	if EventBus.stage_started.is_connected(_on_stage_started):
		EventBus.stage_started.disconnect(_on_stage_started)
	if EventBus.business_model_changed.is_connected(_on_business_model_changed):
		EventBus.business_model_changed.disconnect(_on_business_model_changed)

func _on_stage_started() -> void:
	_already_earned_this_stage = false
	for key in _used_business_models.keys():
		_used_business_models[key] = false
	
func _on_business_model_changed(factory: Factory, new_model: FactoryStatsData.Type, old_model: FactoryStatsData.Type) -> void:
	# Ensure player factory
	if (not factory.is_player_factory()):
		return
	
	_used_business_models[new_model] = true
	if 	not _already_earned_this_stage \
		and _used_business_models[FactoryStatsData.Type.LABOR] \
		and _used_business_models[FactoryStatsData.Type.TECHNOLOGY] \
		and _used_business_models[FactoryStatsData.Type.PRODUCTION]:
		_n_earned_bonuses += 1
		_already_earned_this_stage = true

func get_player_modifiers() -> Array[StatModifier]:
	if not _n_earned_bonuses: return []
	var m: StatModifier = StatModifier.new()
	m.display_name = self.display_name
	m.attribute = StatModifier.Attribute.ALL
	m.mode = StatModifier.Mode.PERCENT
	m.value = ALL_BONUS * _n_earned_bonuses
	return [m]
