class_name BattleRenderer
extends PanelContainer

# Input
var factory_name : String = "":
	set(value):
		factory_name = value
		factory_label.text = factory_name
		
## Labor Stat
var labor := 0.0:
	set(value):
		labor = value
		factory_renderer.labor = labor

## Technology Stat
var technology := 0.0:
	set(value):
		technology = value
		factory_renderer.technology = technology

## Production Stat
var production := 0.0:
	set(value):
		production = value
		factory_renderer.production = production

@onready var factory_label : Label = %FactoryName
@onready var factory_renderer : FactoryRenderer = %FactoryRenderer

func load_factory(factory: Factory) -> void:
	# Set name
	factory_name = factory.factory_name
	
	# Set stats
	labor = factory.factory_stats.get_stat(FactoryStatsData.Type.LABOR)
	technology = factory.factory_stats.get_stat(FactoryStatsData.Type.TECHNOLOGY)
	production = factory.factory_stats.get_stat(FactoryStatsData.Type.PRODUCTION)
