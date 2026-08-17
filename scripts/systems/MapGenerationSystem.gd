class_name MapGenerationSystem
extends RefCounted

var terrain_types := ["plains","river","forest","mountain","coast"]
var generated: Dictionary = {}

func generate(width: int, height: int, seed_value := 0) -> Dictionary:
    generated.clear()
    var local_rng := RandomNumberGenerator.new()
    if seed_value == 0:
        local_rng.randomize()
    else:
        local_rng.seed = seed_value
    for y in range(height):
        for x in range(width):
            var id := "%d_%d" % [x,y]
            var terrain := choose_terrain(x,y,width,height,local_rng)
            generated[id] = {
                "x":x,
                "y":y,
                "terrain":terrain,
                "income":income_for(terrain),
                "defense":defense_for(terrain),
                "owner":"neutral"
            }
    connect_rivers(local_rng)
    return generated

func choose_terrain(x:int,y:int,width:int,height:int,rng:RandomNumberGenerator) -> String:
    var edge := x == 0 or y == 0 or x == width-1 or y == height-1
    if edge and rng.randf() < 0.35:
        return "coast"
    var roll := rng.randf()
    if roll < 0.10:
        return "mountain"
    if roll < 0.25:
        return "forest"
    if roll < 0.38:
        return "river"
    return "plains"

func income_for(terrain:String) -> int:
    match terrain:
        "plains": return 3
        "river": return 5
        "forest": return 2
        "mountain": return 2
        "coast": return 4
    return 1

func defense_for(terrain:String) -> int:
    match terrain:
        "mountain": return 6
        "forest": return 4
        "river": return 4
        "coast": return 3
    return 2

func connect_rivers(rng:RandomNumberGenerator) -> void:
    for id in generated:
        var cell: Dictionary = generated[id]
        if cell.terrain == "river" and rng.randf() < 0.25:
            cell["river_bonus"] = 1

func neighbors(x:int,y:int,width:int,height:int) -> Array:
    var result := []
    var dirs := [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]
    for d in dirs:
        var nx := x+d.x
        var ny := y+d.y
        if nx >= 0 and ny >= 0 and nx < width and ny < height:
            result.append("%d_%d" % [nx,ny])
    return result

func region_value(id:String) -> int:
    if not generated.has(id):
        return 0
    var c: Dictionary = generated[id]
    return int(c.income) + int(c.defense)

func richest_regions(limit := 5) -> Array:
    var ids := generated.keys()
    ids.sort_custom(func(a,b): return region_value(a) > region_value(b))
    return ids.slice(0,min(limit,ids.size()))

func strategic_regions() -> Array:
    var result := []
    for id in generated:
        var c: Dictionary = generated[id]
        if c.terrain == "mountain" or c.terrain == "river":
            result.append(id)
    return result
