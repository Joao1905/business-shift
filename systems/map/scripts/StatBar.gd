class_name StatBar
extends ProgressBar

var _label : Label;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Hide original bar
	show_percentage = false
	
	# Create replacing label instead
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	# Reserve the same height the percentage text used to take, plus some offset
	custom_minimum_size.y = maxf(custom_minimum_size.y, _label.get_minimum_size().y+4)
	
	# Attach to properly update, and call once for initial version
	value_changed.connect(_progressbar_changed)
	_progressbar_changed(value)
	
func _progressbar_changed(new_value: float) -> void:
	_label.text = "%d/%d" % [new_value, max_value]
