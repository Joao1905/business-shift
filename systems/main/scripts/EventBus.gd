extends Node
# Sem class_name — autoload já fornece o nome global.

# Emited by Map
signal map_turn_started(new_turn_number: int)
signal stage_started(stage: int)

# Emited by Battle
signal battle_started(opponent)
signal battle_won(opponent, attribute_used: FactoryStatsData.Type)
signal battle_lost(opponent, attribute_used: FactoryStatsData.Type)
signal battle_resolved(result: int)
signal business_model_changed(factory: Factory, new_model: FactoryStatsData.Type, old_model: FactoryStatsData.Type)

# Emited by Hires
signal employee_hired(employee_id: String)

# Emitted by Factory Changes/Initialization
signal factory_name_assigned(factory: Factory)
signal stat_changed(factory: Factory, stat_type: FactoryStatsData.Type, value: int)
signal balance_changed(new_balance: int)

# Emitted by Main
signal game_reset()
