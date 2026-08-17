class_name ContentSystem
extends RefCounted

var cache: Dictionary = {}

func load_all() -> void:
    cache["goods"] = Data.goods
    cache["technologies"] = Data.technologies
    cache["governments"] = Data.governments
    cache["laws"] = Data.laws
    cache["events"] = Data.events

func goods_list() -> Array:
    return cache.get("goods",{}).keys()

func technology_list() -> Array:
    return cache.get("technologies",{}).keys()

func event_count() -> int:
    return cache.get("events",[]).size()

func find_good_by_name(text:String) -> String:
    var needle := text.to_lower()
    for id in goods_list():
        var name := str(cache["goods"][id].get("name","")).to_lower()
        if needle in name:
            return id
    return ""

func technology_cost(id:String) -> int:
    return int(cache.get("technologies",{}).get(id,{}).get("cost",0))

func technology_description(id:String) -> String:
    return str(cache.get("technologies",{}).get(id,{}).get("desc",""))

func law_cost(id:String) -> int:
    return int(cache.get("laws",{}).get(id,{}).get("cost",0))

func event_names() -> Array:
    var result := []
    for event in cache.get("events",[]):
        result.append(str(event.get("name","")))
    return result

func validate() -> Array:
    var errors := []
    for id in goods_list():
        var g: Dictionary = cache.goods[id]
        if not g.has("base_price"):
            errors.append("Товар без base_price: "+id)
    for id in technology_list():
        var t: Dictionary = cache.technologies[id]
        if int(t.get("cost",0)) < 0:
            errors.append("Отрицательная цена технологии: "+id)
    return errors

func summary() -> Dictionary:
    return {
        "goods":goods_list().size(),
        "technologies":technology_list().size(),
        "laws":cache.get("laws",{}).size(),
        "governments":cache.get("governments",{}).size(),
        "events":event_count(),
        "errors":validate().size()
    }
