class_name Factory
extends RefCounted

# Factory Name
var factory_name: String = "":
	set(value):
		factory_name = value
		EventBus.factory_name_assigned.emit.call_deferred(self)

# Factory Balance
var _balance: int = 0:
	set(value):
		_balance = value
		EventBus.balance_changed.emit.call_deferred(value)

# Factory Stats and Model
var factory_stats: FactoryStats = FactoryStats.new(self)
var factory_model : FactoryStatsData.Type = 0:
	set(value):
		EventBus.business_model_changed.emit.call_deferred(self, value, factory_model)
		factory_model = value
var active_status: Array[Status] = []  # can be Array, O(n) is irrelevant for ~20 statuses

# Initialization
func _init(factory_name: String) -> void:
	self.factory_name = factory_name

# ---- Balance ----
func get_balance() -> int:
	return self._balance

func try_spend_money(money_to_spend: int) -> bool:
	if _balance < money_to_spend:
		return false
	self._balance -= money_to_spend
	return true

func add_balance(money: int) -> void:
	if money <= 0: return
	self._balance += money
	
# ---- Status Modifier (Player and Opponent) ----

# Called whenever you want to calculate attributes based on active status
func get_stat_breakdown(attr: FactoryStatsData.Type) -> Dictionary:
	var stat_attr: StatModifier.Attribute = _factory_attr_to_status_att(attr)
	var mods: Dictionary = _aggregate_modifiers(stat_attr, Status.Target.PLAYER)

	return {
		"base":       factory_stats.stats[attr],
		"flat_terms": mods.flat_terms,
		"pct_terms":  mods.pct_terms,
		"flat":       mods.flat,
		"pct":        mods.pct,
		"final":      maxf(0.0, (factory_stats.stats[attr] + mods.flat) * (1.0 + mods.pct)),
	}

func get_opponent_modifiers(attr: FactoryStatsData.Type, enemy: EnemyFactory) -> Dictionary:
	var stat_attr: StatModifier.Attribute = _factory_attr_to_status_att(attr)
	var mods: Dictionary = _aggregate_modifiers(stat_attr, Status.Target.OPPONENT)

	return {
		"base":       enemy.factory_stats.stats[attr],
		"flat_terms": mods.flat_terms,
		"pct_terms":  mods.pct_terms,
		"flat":       mods.flat,
		"pct":        mods.pct,
		"final":      maxf(0.0, (enemy.factory_stats.stats[attr] + mods.flat) * (1.0 + mods.pct)),
	}

func _aggregate_modifiers(attr: StatModifier.Attribute, for_target: Status.Target) -> Dictionary:
	var flat_terms: Array = []
	var pct_terms:  Array = []
	for status in active_status:
		var modifiers: Array[StatModifier] = status.get_player_modifiers() if for_target == Status.Target.PLAYER else status.get_opponent_modifiers()
		for stat_modifier in modifiers:
			if stat_modifier.attribute != attr and stat_modifier.attribute != StatModifier.Attribute.ALL:
				continue
			var term := {"name": stat_modifier.display_name, "value": stat_modifier.value}
			match stat_modifier.mode:
				StatModifier.Mode.FLAT: flat_terms.append(term)
				StatModifier.Mode.PERCENT: pct_terms.append(term)
	var flat: float = 0.0
	for t in flat_terms: flat += t.value
	var pct: float = 0.0
	for t in pct_terms:  pct += t.value
	return {"flat_terms": flat_terms, "pct_terms": pct_terms, "flat": flat, "pct": pct}

func _factory_attr_to_status_att(factory_attr: FactoryStatsData.Type) -> StatModifier.Attribute:
	var map: Dictionary[FactoryStatsData.Type, StatModifier.Attribute] = {
		FactoryStatsData.Type.LABOR: StatModifier.Attribute.LABOR,
		FactoryStatsData.Type.TECHNOLOGY: StatModifier.Attribute.TECH,
		FactoryStatsData.Type.PRODUCTION: StatModifier.Attribute.PRODUCTION,
	}
	return map[factory_attr]

# Called by Events and HireEmployees UIs when player chooses an option
func apply_status(e: Status) -> void:
	if e == null or e.state != Status.State.PENDING:
		return
	if e.stack_policy == Status.StackPolicy.REJECT and has_status(e.definition_id):
		return
	active_status.append(e)
	e.activate(self)

func has_status(def_id: String) -> bool:
	for e in active_status:
		if e.definition_id == def_id:
			return true
	return false

func get_status_by_definition(def_id: String) -> Array[Status]:
	return active_status.filter(func(e): return e.definition_id == def_id)
	
# Guard for checking if a given factory belongs to player
func is_player_factory() -> bool: 
	return self == GameData.factory
