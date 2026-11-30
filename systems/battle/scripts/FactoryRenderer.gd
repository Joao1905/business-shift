class_name FactoryRenderer
extends Node2D


# Assets
const CORE_TILE: Texture2D = preload("res://systems/battle/assets/images/core_tile.png")
const ROOF_TILE: Texture2D = preload("res://systems/battle/assets/images/roof_tile.png")
const GAS_TANK: Texture2D = preload("res://systems/battle/assets/images/gas_tank.png")
const CHIMNEY: Texture2D = preload("res://systems/battle/assets/images/chimney.png")
const SMOKE_SHADER: Shader = preload("res://systems/battle/assets/shaders/smoke.gdshader")

# Draw order of the layers (higher = in front)
enum Z { CHIMNEYS, STRUCTURE, GAS_TANKS, SMOKE }

@export var offset: Vector2 = Vector2.ZERO

@export_range(0.1, 10.0, 0.1, "or_greater") var factory_scale := 1.0:
	set(value):
		factory_scale = value
		scale = Vector2.ONE * value

## Size of the drawing area. The factory is centered on, and sits at the bottom of, this rectangle.
@export var canvas_size := Vector2(360.0, 240.0):
	set(value):
		canvas_size = value
		_queue_rebuild()

@export_group("Stats")
## Labor Stat
@export_range(0.0, 1000.0, 1.0, "or_greater") var labor := 0.0:
	set(value):
		labor = value
		_queue_rebuild()
		
## Technology Stat
@export_range(0.0, 1000.0, 1.0, "or_greater") var technology := 0.0:
	set(value):
		technology = value
		_queue_rebuild()
		
## Production Stat
@export_range(0.0, 1000.0, 1.0, "or_greater") var production := 0.0:
	set(value):
		production = value
		_queue_rebuild()

var _structure_layer: Node2D
var _tank_layer: Node2D
var _chimney_layer: Node2D
var _smoke_layer: Node2D
var _rebuild_queued := false

func _ready() -> void:
	_structure_layer = _add_layer("Structure", Z.STRUCTURE)
	_tank_layer = _add_layer("GasTanks", Z.GAS_TANKS)
	_chimney_layer = _add_layer("Chimneys", Z.CHIMNEYS)
	_smoke_layer = _add_layer("Smoke", Z.SMOKE)
	_rebuild()


# ---------------------------------------------------------------------------
# Rebuild pipeline
# ---------------------------------------------------------------------------

## Schedules a single rebuild at the end of the frame, however many stats changed.
func _queue_rebuild() -> void:
	# Discard if already scheduled or if not ready for rendering
	if _rebuild_queued or not is_node_ready():
		return
	
	# Schedule for rebuild and calls rebuild at end of frame
	_rebuild_queued = true
	_rebuild.call_deferred()

## Calls for a rebuild, emptying everything and remaking each layer from scratch, individually
func _rebuild() -> void:
	# Empty everything
	_rebuild_queued = false
	for layer in [_structure_layer, _tank_layer, _chimney_layer, _smoke_layer]:
		_clear_layer(layer)

	# Render from scratch
	var structure_rect := _build_structure()
	_build_gas_tanks()
	var chimney_mouths := _build_chimneys(structure_rect)
	_build_smoke(chimney_mouths)


# ---------------------------------------------------------------------------
# Structure
# ---------------------------------------------------------------------------

## Builds the tile grid and returns its covered rectangle area (needed to place the chimneys).
func _build_structure() -> Rect2:
	var tile_size := CORE_TILE.get_size()
	var columns := _structure_columns()
	var rows := _structure_rows()
	var structure_size := Vector2(columns, rows) * tile_size # Total pixel size of structure

	# Centered horizontally, bottom edge should touch with the canvas bottom
	var origin := Vector2(floorf(canvas_size.x/2.0 - structure_size.x/2.0), canvas_size.y - structure_size.y)

	# Render tiles by looping through rows and columns
	for row in rows:
		var tile := ROOF_TILE if row == 0 else CORE_TILE # Top row is the roof
		for column in columns:
			_add_part(_structure_layer, tile, origin + Vector2(column, row) * tile_size)

	return Rect2(origin, structure_size)

# ---------------------------------------------------------------------------
# Gas tanks
# ---------------------------------------------------------------------------

func _build_gas_tanks() -> void:
	var tank_size := GAS_TANK.get_size()

	# Anchor: bottom-left corner of the first tank sits at the canvas' bottom-left, plus the margin
	var origin := Vector2(TANK_MARGIN.x, canvas_size.y - tank_size.y - TANK_MARGIN.y)

	for i in _tank_count():
		_add_part(_tank_layer, GAS_TANK, origin + Vector2(i * (tank_size.x + TANK_GAP), 0.0))

# ---------------------------------------------------------------------------
# Chimneys
# ---------------------------------------------------------------------------

## Places the chimneys on the roof and returns the top-center point of each (where smoke spawns).
func _build_chimneys(structure_rect: Rect2) -> PackedVector2Array:
	var chimney_size := CHIMNEY.get_size()
	var y := structure_rect.position.y - chimney_size.y + CHIMNEY_VERTICAL_OFFSET # Standing on top of the roof, with an offset downwards
	var mouths := PackedVector2Array()

	for x in _chimney_x_positions(structure_rect, chimney_size.x):
		_add_part(_chimney_layer, CHIMNEY, Vector2(x, y))
		mouths.append(Vector2(x + chimney_size.x / 2.0, y))

	return mouths

## Mimics a horizontal flexbox with `justify-content: space-between` and a 10px side padding.
func _chimney_x_positions(structure_rect: Rect2, chimney_width: float) -> PackedFloat32Array:
	var count := _chimney_count()
	var positions := PackedFloat32Array()

	# Center if single chimney
	if count == 1:
		positions.append(roundf(structure_rect.get_center().x - chimney_width / 2.0))
		return positions

	# Calculate render start position, and gap between chimneys
	var left := structure_rect.position.x + CHIMNEY_PADDING
	var inner_width := structure_rect.size.x - CHIMNEY_PADDING * 2.0
	var gap := (inner_width - count * chimney_width) / (count - 1) # Space left over, split evenly

	for i in count:
		positions.append(roundf(left + i * (chimney_width + gap))) # Rounded to stay pixel-perfect

	return positions


# ---------------------------------------------------------------------------
# Smoke
# ---------------------------------------------------------------------------

func _build_smoke(chimney_mouths: PackedVector2Array) -> void:
	var per_chimney := _particles_per_chimney()
	var total := per_chimney * chimney_mouths.size()
	if total == 0:
		return

	# Initialize MultiMesh for performatic rendering of smoke meshes
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.use_custom_data = true
	multimesh.mesh = _make_unit_quad()
	multimesh.instance_count = total

	# Initialize rendering seed
	var rng := RandomNumberGenerator.new()
	rng.seed = SMOKE_SEED

	var index := 0
	for mouth in chimney_mouths:
		for i in per_chimney:
			# Instance position = chimney mouth; the shader handles all movement from there
			multimesh.set_instance_transform_2d(index, Transform2D(0.0, mouth))
			# Four random numbers per particle; the shader derives its whole trajectory from them
			multimesh.set_instance_custom_data(index, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
			index += 1

	var instance := MultiMeshInstance2D.new()
	instance.multimesh = multimesh
	instance.material = _make_smoke_material()
	_smoke_layer.add_child(instance)


## A 1x1 pixel square; the shader scales it to the real particle size.
func _make_unit_quad() -> QuadMesh:
	var quad := QuadMesh.new()
	quad.size = Vector2(1,1)
	return quad


func _make_smoke_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SMOKE_SHADER
	material.set_shader_parameter("particle_size", _smoke_particle_size())
	material.set_shader_parameter("emit_width", CHIMNEY.get_width() * SMOKE_SPAWN_WIDTH_RATIO)
	return material


# ---------------------------------------------------------------------------
# Stat formulas
# ---------------------------------------------------------------------------

func _structure_columns() -> int:
	return 5 + floori(labor / 220.0)


func _structure_rows() -> int:
	return 3 + floori(labor / 220.0)


func _tank_count() -> int:
	return floori(technology / 230.0)


func _chimney_count() -> int:
	return 1 + floori(production / 350.0)


func _smoke_particle_size() -> float:
	return 1.0 + floorf(technology / 180.0)


func _particles_per_chimney() -> int:
	return 5 + floori(production / 3.0)

# --- Layout ---
const TANK_MARGIN := Vector2(10.0, 10.0) # Offset from the canvas' bottom-left corner
const TANK_GAP := 5.0 # Horizontal gap between gas tanks
const CHIMNEY_PADDING := 10.0 # Inner left/right padding of the roof, so chimneys don't touch roof edges
const CHIMNEY_VERTICAL_OFFSET := 6.0 # How much the chimney is pulled downwards so it fits nicely with the roof
const SMOKE_SPAWN_WIDTH_RATIO := 0.8 # Smoke spawns across this fraction of the chimney width
const SMOKE_SEED := 1234 # Fixed seed for generating smoke patterns

# ---------------------------------------------------------------------------
# Node helpers
# ---------------------------------------------------------------------------

## Create an empty Node2D, assign a name and a position, and attach to main Node2D
func _add_layer(layer_name: String, z: int) -> Node2D:
	var layer := Node2D.new()
	layer.name = layer_name
	layer.z_index = z
	layer.position += offset
	add_child(layer)
	return layer

## Given a layer, empties it and schedules it for deletion at the end of frame
func _clear_layer(layer: Node) -> void:
	for child in layer.get_children():
		layer.remove_child(child)
		child.queue_free()

## Attaches a texture to a given layer
func _add_part(parent: Node, tex: Texture2D, pos: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.texture = tex
	s.position = pos
	parent.add_child(s)
	return s
