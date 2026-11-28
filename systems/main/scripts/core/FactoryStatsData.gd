class_name FactoryStatsData
extends Resource

enum Type { LABOR = 0, TECHNOLOGY = 1, PRODUCTION = 2 }

@export var type: Type
@export var label: String = ""
@export var color: Color = Color.WHITE
