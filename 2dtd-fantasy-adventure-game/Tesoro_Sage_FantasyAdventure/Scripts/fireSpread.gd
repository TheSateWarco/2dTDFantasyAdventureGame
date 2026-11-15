extends TileMapLayer

@export var burningScene: PackedScene
@export var burntSourceId: int
@export var burntAtlasCoords: Vector2i

var burningTiles = {}

var fireEffects = {}

var directions =[
	Vector2i.UP,
	Vector2i.DOWN,
	Vector2i.LEFT,
	Vector2i.RIGHT
]
var spreadChance = 0.4

func getTileData(tilePosition:Vector2i):
	var tileData = get_cell_tile_data(tilePosition)
	if tileData == null:
		return null
		
	return tileData
	
func isFlammable(tilePosition:Vector2i)->bool:
	var tileData = getTileData(tilePosition)
	if tileData == null:
		return false
	return tileData.get_custom_data("flammable")
	
func getBurnTime(tilePosition:Vector2i)->float:
	var tileData = getTileData(tilePosition)
	if tileData == null:
		return 0.0
		
	return tileData.get_custom_data("burnTime")
	
func igniteTile(tilePosition: Vector2i):
	if not isFlammable(tilePosition):
		return
	if burningTiles.has(tilePosition):
		return
	var burnTime = getBurnTime(tilePosition)
	burningTiles[tilePosition] = burnTime
	var fire = burningScene.instantiate()
	add_child(fire)
	fire.position = map_to_local(tilePosition)
	fireEffects[tilePosition]=fire
	

	


func _on_timer_timeout() -> void:
	var burnedTiles = []
	for tile in burningTiles.keys():
	# Update burning tiles.
		burningTiles[tile] -= 1.0
	# Reduce their remaining time.
		if burningTiles[tile] <=0:
			print("Removing fire at: ", tile)
			burnedTiles.append(tile)
			if fireEffects.has(tile):
				fireEffects[tile].queue_free()
				fireEffects.erase(tile)
	# Remove expired fires.
	for tile in burnedTiles:
		burningTiles.erase(tile)
	# Replace burned tiles.
		set_cell(tile, burntSourceId, burntAtlasCoords)
		

	# PASS 2
	var newFires = []
	# Check neighboring tiles.
	for tile in burningTiles.keys():
		for direction in directions:
			var neighbor = tile + direction
	# Check flammability.
			if not isFlammable(neighbor):
				continue
			if burningTiles.has(neighbor):
				continue	
	# Apply random spread chance.
			if randf()<=spreadChance:
				newFires.append(neighbor)
	# Ignite successful neighbors.
	for tile in newFires:
		igniteTile(tile)
