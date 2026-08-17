class_name AIPlanner
extends RefCounted

func choose_action(id: String) -> String:
    var enemy: Dictionary = Game.state.enemies.get(id,{})
    if enemy.is_empty() or not enemy.get("alive",false):
        return "none"
    var gold := int(enemy.get("gold",0))
    var weapons := int(enemy.get("weapons",0))
    var relation := int(Game.state.relations.get(id,50))
    if relation < 25 and weapons > Game.state.weapons:
        return "threaten"
    if gold < 35:
        return "trade"
    if weapons < 8:
        return "arm"
    if relation > 70:
        return "ally"
    return "develop"

func execute(id: String) -> void:
    var action := choose_action(id)
    var e: Dictionary = Game.state.enemies[id]
    match action:
        "threaten":
            Game.state.relations[id] = max(0,int(Game.state.relations[id])-4)
            Game.state.stability = max(0,int(Game.state.stability)-2)
            Game.log_event("%s угрожает войной." % e.name)
        "trade":
            e.gold = int(e.gold) + 8
            Game.state.relations[id] = min(100,int(Game.state.relations[id])+2)
        "arm":
            if e.gold >= 8:
                e.gold = int(e.gold)-8
                e.weapons = int(e.weapons)+2
        "ally":
            Game.state.relations[id] = min(100,int(Game.state.relations[id])+1)
        "develop":
            e.gold = int(e.gold)+4
