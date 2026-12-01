extends Button

@onready var help_margin: MarginContainer = $"../../HelpMargin"

func _ready() -> void:
	pressed.connect(on_help_pressed)
	
func on_help_pressed() -> void:
	help_margin.visible = not help_margin.visible
