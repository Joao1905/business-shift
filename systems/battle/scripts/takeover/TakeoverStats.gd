class_name TakeoverStats

var attribute: FactoryStatsData.Type
var value: int

func _init(attribute: FactoryStatsData.Type, value: int) -> void:
	self.attribute = attribute
	self.value = value
