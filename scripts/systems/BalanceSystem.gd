class_name BalanceSystem
extends RefCounted

func resource_pressure() -> Dictionary:
    var s := Game.state
    return {
        "food":food_pressure(),
        "gold":gold_pressure(),
        "stability":stability_pressure(),
        "science":science_pressure()
    }

func food_pressure() -> float:
    var need := max(1,int(Game.state.population))
    return clamp(float(Game.state.food)/need,0.0,3.0)

func gold_pressure() -> float:
    return clamp(float(Game.state.gold)/100.0,0.0,3.0)

func stability_pressure() -> float:
    return clamp(float(Game.state.stability)/100.0,0.0,1.0)

func science_pressure() -> float:
    return clamp(float(Game.state.science)/100.0,0.0,3.0)

func title() -> String:
    var s := Game.state
    if s.stability < 20:
        return "На грани распада"
    if s.gold < 20 and s.food < s.population:
        return "В тяжёлом положении"
    if s.gold > 150 and s.stability > 70:
        return "Процветающая держава"
    if s.territories.size() >= 4:
        return "Региональная сила"
    return "Растущая держава"

func advice() -> Array:
    var result := []
    var p := resource_pressure()
    if p.food < 1.0:
        result.append("Нужно увеличить производство продовольствия.")
    if p.gold < 0.3:
        result.append("Сократи расходы или развивай торговлю.")
    if p.stability < 0.35:
        result.append("Прими меры для восстановления стабильности.")
    if p.science < 0.2:
        result.append("Выдели больше внимания исследованиям.")
    if result.is_empty():
        result.append("Держава находится в устойчивом состоянии.")
    return result
