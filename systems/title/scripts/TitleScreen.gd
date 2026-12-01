class_name TitleScreen
extends Control

@onready var main: Control = $".."

@onready var new_game_button: Button = %NewGameButton
@onready var factory_dialog: FactoryDialog = %FactoryDialog

func _ready() -> void:
	new_game_button.pressed.connect(_on_new_game_pressed);
	factory_dialog.confirmed.connect(_on_confirmed);
	factory_dialog.dismissed.connect(_on_dismissed);

func reset() -> void:
	GameData.factory = null
	factory_dialog.clear_input()

# New Game Pressed
func _on_new_game_pressed() -> void:
	factory_dialog.visible = true

func _on_confirmed(factory_name: String) -> void:
	# Initialize factory
	GameData.factory = Factory.new(factory_name)
	GameData.factory.factory_model = FactoryStatsData.Type.LABOR
	GameData.factory.factory_stats.set_all(GameData.INITIAL_STATS) 
	
	# Set Visible
	factory_dialog.visible = false
	main.load_screen(MainController.SCREENS.MAP)
	
func _on_dismissed() -> void:
	factory_dialog.visible = false;
