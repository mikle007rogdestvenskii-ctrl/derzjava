class_name CombatSystem
extends RefCounted

var stances := {
    "assault":{"name":"Штурм","attack":1.25,"defense":0.80,"loss":1.20},
    "balanced":{"name":"Сбалансировано","attack":1.00,"defense":1.00,"loss":1.00},
    "fortify":{"name":"Укрепиться","attack":0.75,"defense":1.35,"loss":0.75},
    "raid":{"name":"Налёт","attack":1.10,"defense":0.70,"loss":0.65}
}

func resolve(attacker: int, defender: int, stance: String) -> Dictionary:
    if not stances.has(stance):
        stance = "balanced"
    var rule: Dictionary = stances[stance]
    var a := float(attacker) * float(rule.attack) * Game.rng.randf_range(0.85,1.15)
    var d := float(defender) * float(rule.defense) * Game.rng.randf_range(0.85,1.15)
    var victory := a > d
    var margin := abs(a-d)
    var attacker_loss := int(round(max(1,defender/5.0) * float(rule.loss)))
    var defender_loss := int(round(max(1,attacker/4.0) * float(rule.loss)))
    if margin > max(a,d) * 0.35:
        if victory:
            defender_loss += 2
        else:
            attacker_loss += 2
    return {
        "victory":victory,
        "attacker_loss":attacker_loss,
        "defender_loss":defender_loss,
        "margin":margin,
        "stance":stance
    }

func battle(target: String, stance := "balanced") -> bool:
    if not Game.state.enemies.has(target):
        return false
    var enemy: Dictionary = Game.state.enemies[target]
    var result := resolve(Game.army_system.attack_power(),int(enemy.weapons),stance)
    Game.state.weapons = max(0,int(Game.state.weapons)-int(result.attacker_loss))
    enemy.weapons = max(0,int(enemy.weapons)-int(result.defender_loss))
    if result.victory:
        Game.state.reputation = min(100,int(Game.state.reputation)+3)
        Game.state.prestige += 2
        Game.log_event("⚔ Победа: %s. Потери оружия: %d." % [enemy.name,result.attacker_loss])
        if enemy.weapons <= 0:
            enemy.alive = false
            Game.state.territories[target] = true
            Game.log_event("🏰 Враг разгромлен. Его земля присоединена.")
        return true
    Game.state.stability = max(0,int(Game.state.stability)-5)
    Game.state.reputation = max(0,int(Game.state.reputation)-2)
    Game.log_event("⚔ Поражение. Потери оружия: %d." % result.attacker_loss)
    return false

func siege_strength(city: Dictionary) -> int:
    var base := int(city.get("level",1)) * 3
    base += int(city.get("garrison",0))
    base += int(city.get("walls",0))
    return base

func siege(attacker: int, city: Dictionary) -> Dictionary:
    var defense := siege_strength(city)
    var result := resolve(attacker,defense,"assault")
    if result.victory:
        city["loyalty"] = max(0,int(city.get("loyalty",50))-15)
    else:
        city["loyalty"] = max(0,int(city.get("loyalty",50))-4)
    return result

func morale_bonus(morale: int) -> float:
    return clamp(0.70 + float(morale)/250.0,0.65,1.15)

func terrain_bonus(terrain: String, attacker := true) -> float:
    match terrain:
        "mountain":
            return 0.75 if attacker else 1.25
        "river":
            return 0.85 if attacker else 1.15
        "forest":
            return 0.90
        "plains":
            return 1.00
    return 1.0

func calculate_army_value() -> int:
    return Game.army_system.attack_power() + Game.army_system.defense_power()

func casualty_ratio(result: Dictionary) -> float:
    var total := float(result.attacker_loss) + float(result.defender_loss)
    if total <= 0:
        return 0.0
    return float(result.attacker_loss) / total
