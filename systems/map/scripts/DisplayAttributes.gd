extends MarginContainer

@onready var labor: ProgressBar = $VBoxContainer/Labor
@onready var technology: ProgressBar = $VBoxContainer/Technology
@onready var production: ProgressBar = $VBoxContainer/Production
@onready var stage_label: Label = $VBoxContainer/MarginContainer/HBoxContainer/Stage
@onready var balance_label: Label = $VBoxContainer/MarginContainer/HBoxContainer/Balance

var _map_turn: int = 0
var _map_stage: int = 0

func _ready() -> void:
	EventBus.stat_changed.connect(_on_stat_change)
	EventBus.map_turn_started.connect(_on_map_turn_started)
	EventBus.stage_started.connect(_on_stage_started)
	EventBus.balance_changed.connect(_on_balance_change)
	EventBus.game_reset.connect(_on_reset)
	
	stage_label.text = "stage 0, turn 0"
	balance_label.text = "$ 0"

func _on_stat_change(factory: Factory, stat_type: FactoryStatsData.Type, value: int) -> void:
	# Ensure player factory
	if (not factory.is_player_factory()):
		return
	
	match stat_type:
		FactoryStatsData.Type.LABOR: labor.value = value
		FactoryStatsData.Type.TECHNOLOGY: technology.value = value
		FactoryStatsData.Type.PRODUCTION: production.value = value

func _on_map_turn_started(new_turn_number: int) -> void:
	_map_turn = new_turn_number
	stage_label.text = "stage " + str(_map_stage) + ", turn " + str(_map_turn%7)

func _on_stage_started(stage: int) -> void:
	_map_stage = stage
	stage_label.text = "stage " + str(_map_stage) + ", turn " + str(_map_turn%7)

func _on_balance_change(new_balance: int) -> void:
	balance_label.text = "$ " + str(new_balance)
	
func _on_reset() -> void:
	stage_label.text = "stage 0, turn 0"
	balance_label.text = "$ 0"
