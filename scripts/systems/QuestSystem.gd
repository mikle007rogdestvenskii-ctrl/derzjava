class_name QuestSystem
extends RefCounted

var active: Array = []
var completed: Array = []
var definitions: Dictionary = {
    "first_city":{
        "name":"Строитель",
        "desc":"Оснoвать второй город.",
        "reward":{"gold":50,"prestige":5}
    },
    "merchant":{
        "name":"Купеческий дом",
        "desc":"Заработать 100 золота на торговле.",
        "reward":{"gold":40,"reputation":5}
    },
    "shadow":{
        "name":"Тени рынка",
        "desc":"Успешно провести пять караванов.",
        "reward":{"gold":80,"prestige":10}
    },
    "scholar":{
        "name":"Покровитель наук",
        "desc":"Исследовать три технологии.",
        "reward":{"science":25,"prestige":8}
    },
    "conqueror":{
        "name":"Завоеватель",
        "desc":"Получить пять территорий.",
        "reward":{"gold":100,"prestige":15}
    }
}

var progress := {
    "merchant_gold":0,
    "caravans":0
}

func _init() -> void:
    active = definitions.keys()

func process_turn() -> void:
    check_first_city()
    check_merchant()
    check_shadow()
    check_scholar()
    check_conqueror()

func check_first_city() -> void:
    if "first_city" in completed:
        return
    if Game.state.cities.size() >= 2:
        complete("first_city")

func check_merchant() -> void:
    if "merchant" in completed:
        return
    if Game.state.gold >= 180:
        complete("merchant")

func check_shadow() -> void:
    if "shadow" in completed:
        return
    if progress.caravans >= 5:
        complete("shadow")

func check_scholar() -> void:
    if "scholar" in completed:
        return
    if Game.state.techs.size() >= 3:
        complete("scholar")

func check_conqueror() -> void:
    if "conqueror" in completed:
        return
    if Game.state.territories.size() >= 5:
        complete("conqueror")

func caravan_success() -> void:
    progress.caravans += 1

func complete(id: String) -> void:
    if id in completed or not definitions.has(id):
        return
    completed.append(id)
    var q: Dictionary = definitions[id]
    var reward: Dictionary = q.reward
    for key in reward:
        if Game.state.has(key):
            Game.state[key] += int(reward[key])
    Game.log_event("🏅 Задание выполнено: %s" % q.name)
