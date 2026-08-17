class_name PopulationSystem
extends RefCounted

var growth_base := 0.08

func process() -> void:
    for city in Game.state.cities:
        var growth := calculate_growth(city)
        city.population += growth
        Game.state.population += growth
        apply_needs(city)

func calculate_growth(city: Dictionary) -> int:
    var p := int(city.population)
    var chance := growth_base
    if Game.state.food > Game.state.population * 2:
        chance += 0.10
    if Game.state.stability > 75:
        chance += 0.08
    if Game.has_tech("medicine"):
        chance += 0.06
    if Game.state.season == "Зима":
        chance -= 0.05
    return 1 if Game.rng.randf() < chance and p < 30 else 0

func apply_needs(city: Dictionary) -> void:
    if Game.state.food < Game.state.population:
        Game.state.stability = max(0, Game.state.stability - 3)
    if Game.state.stability < 30:
        city.loyalty = max(0, int(city.get("loyalty",50)) - 2)
    else:
        city.loyalty = min(100, int(city.get("loyalty",50)) + 1)
