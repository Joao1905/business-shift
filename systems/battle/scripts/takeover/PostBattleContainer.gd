class_name PostBattleContainer
extends Node

# Main result
@onready var battle_result_label : Label = %BattleResult

# Renderers
@onready var player_renderer : BattleRenderer = %PlayerRendererPB
@onready var enemy_renderer : BattleRenderer = %EnemyRendererPB

# Player Result
@onready var player_stat_bar : StatBar = %PlayerStatBar
@onready var player_stat_label : Label = $"%PlayerStatBar/Label"

# Enemy Result
@onready var enemy_stat_bar : StatBar = %EnemyStatBar
@onready var enemy_stat_label : Label = $"%EnemyStatBar/Label"

# Stat Balance
@onready var stat_balance: Label = %StatBalance

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func show_postbattle(result: BattleResult) -> void:
	# Show whether win or loss
	battle_result_label.text = get_battle_won(result);
	
	# Show proper renderers
	player_renderer.load_factory(GameData.factory)
	enemy_renderer.load_factory(GameData.enemy_factory)
	
	# Show player stat bar
	player_stat_label.text = get_stat_name(result.player_stat)
	player_stat_bar.value = result.player_stat.value
	set_bar_color(player_stat_bar, get_stat_color(result.player_stat))
	
	# Show enemy stat bar
	enemy_stat_label.text = get_stat_name(result.enemy_stat)
	enemy_stat_bar.value = result.enemy_stat.value
	set_bar_color(enemy_stat_bar, get_stat_color(result.enemy_stat))
	
	# Show final stat balance
	stat_balance.text = get_stat_balance(result)
	self.visible = true
	

func get_battle_won(result: BattleResult) -> String:
	var outcome: String
	match signi(result.battle_result):  # use sign() if battle_result is a float
		1: outcome = "won"
		-1: outcome = "lost"
		_: outcome = "tied"
	return "Battle %s!" % outcome

func get_stat_name(stat: TakeoverStats) -> String:
	return FactoryStatsRegistry.entries[stat.attribute].label
	
func get_stat_color(stat: TakeoverStats) -> Color:
	return FactoryStatsRegistry.entries[stat.attribute].color

func set_bar_color(stat_bar: StatBar, color: Color) -> void:
	var style := stat_bar.get_theme_stylebox("fill").duplicate() as StyleBoxFlat
	style.bg_color = color
	stat_bar.add_theme_stylebox_override("fill", style)

func get_stat_balance(result: BattleResult) -> String:
	return "%s %+d!" % [get_stat_name(result.player_stat), result.stat_increment]
