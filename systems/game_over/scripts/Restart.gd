extends Button

@onready var game_over: Control = $"../.."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(_on_pressed)
	
func _on_pressed() -> void:
	game_over.main.reset_game()
