class_name TechnologySystem
extends RefCounted

var unlocked: Array = []

func research(id: String) -> bool:
    if Game.has_tech(id):
        return false
    var t := Data.tech(id)
    if t.is_empty():
        return false
    var prereq: Array = t.get("requires", [])
    for req in prereq:
        if not Game.has_tech(req):
            Game.log_event("Нужна технология: " + str(Data.tech(req).get("name",req)))
            return false
    var cost := int(t.get("cost",999))
    if Game.state.science < cost:
        return false
    Game.state.science -= cost
    Game.state.techs.append(id)
    unlocked.append(id)
    Game.log_event("Исследована технология: " + str(t.name))
    return true

func available() -> Array:
    var result := []
    for id in Data.technologies:
        if Game.has_tech(id):
            continue
        var t := Data.tech(id)
        var ok := true
        for req in t.get("requires", []):
            if not Game.has_tech(req):
                ok = false
        if ok:
            result.append(id)
    return result
