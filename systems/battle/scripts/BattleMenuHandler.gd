class_name BattleMenuHandler
extends Control

@onready var main_controller: MainController = $"/root/Main" as MainController
@onready var player_battle_menu: UiMenu = %PlayerBattleMenu

@onready var takeover_option: UiMenuOption = %TakeoverOption
@onready var shift_option: UiMenuOption = %ShiftOption
@onready var reevaluate_option: UiMenuOption = %ReevaluateOption

# Signal Propagations
signal takeover_option_selected()
signal shift_option_selected(data: FactoryStatsData)
signal reevaluate_option_selected()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Reevaluate Handling
	takeover_option.menu_option_selected.connect(_on_takeover_option)
	reevaluate_option.menu_option_selected.connect(_on_reevaluate_option)
	
	# Shift Handling
	for data in FactoryStatsRegistry.entries:
		var opt := UiMenuOption.create(data.label, data.color)
		shift_option.add_child(opt)
		opt.menu_option_selected.connect(_on_shift_option.bind(data))
		
func _on_takeover_option() -> void:
	takeover_option_selected.emit()

func _on_shift_option(data: FactoryStatsData) -> void:
	shift_option_selected.emit(data)
	
func _on_reevaluate_option() -> void:
	reevaluate_option_selected.emit()

func reset_menu() -> void:
	player_battle_menu.reset()
