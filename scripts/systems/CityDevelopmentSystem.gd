class_name CityDevelopmentSystem
extends RefCounted

var buildings := {
    "granary":{"name":"Амбар","cost":35,"food":3,"gold":0,"science":0,"stability":1},
    "market":{"name":"Рынок","cost":55,"food":0,"gold":5,"science":0,"stability":0},
    "academy":{"name":"Академия","cost":90,"food":0,"gold":0,"science":6,"stability":1},
    "barracks":{"name":"Казармы","cost":70,"food":0,"gold":0,"science":0,"stability":0},
    "walls":{"name":"Стены","cost":85,"food":0,"gold":0,"science":0,"stability":4}
}

func build(city_id: String, building_id: String) -> bool:
    if not buildings.has(building_id):
        return false
    var building: Dictionary = buildings[building_id]
    if Game.state.gold < int(building.cost):
        Game.log_event("Не хватает золота.")
        return false
    for city in Game.state.cities:
        if city.id == city_id:
            var list: Array = city.get("buildings",[])
            if building_id in list:
                Game.log_event("Здание уже построено.")
                return false
            Game.state.gold -= int(building.cost)
            list.append(building_id)
            city["buildings"] = list
            Game.log_event("В городе %s построено: %s." % [city.name,building.name])
            return true
    return false

func process_turn() -> void:
    for city in Game.state.cities:
        for id in city.get("buildings",[]):
            var b: Dictionary = buildings.get(id,{})
            Game.state.food += int(b.get("food",0))
            Game.state.gold += int(b.get("gold",0))
            Game.state.science += int(b.get("science",0))
            Game.state.stability += int(b.get("stability",0))

func building_list(city_id: String) -> Array:
    for city in Game.state.cities:
        if city.id == city_id:
            return city.get("buildings",[])
    return []
