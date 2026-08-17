class_name DisasterSystem
extends RefCounted

var disasters := [
    {"id":"fire","name":"Городской пожар","chance":0.06},
    {"id":"famine","name":"Голод","chance":0.05},
    {"id":"plague","name":"Моровая болезнь","chance":0.035},
    {"id":"flood","name":"Наводнение","chance":0.045},
    {"id":"rebellion","name":"Восстание","chance":0.025}
]

func process_turn() -> void:
    for disaster in disasters:
        if Game.rng.randf() < float(disaster.chance) * difficulty_factor():
            trigger(disaster.id)
            break

func difficulty_factor() -> float:
    match Game.state.get("difficulty","normal"):
        "easy":
            return 0.65
        "hard":
            return 1.25
        "legendary":
            return 1.55
    return 1.0

func trigger(id: String) -> void:
    match id:
        "fire":
            Game.state.gold = max(0,int(Game.state.gold)-15)
            Game.state.stability = max(0,int(Game.state.stability)-3)
            Game.log_event("🔥 Пожар уничтожил часть запасов.")
        "famine":
            Game.state.food = max(0,int(Game.state.food)-12)
            Game.state.stability = max(0,int(Game.state.stability)-8)
            Game.log_event("🌾 Засуха привела к голоду.")
        "plague":
            var loss := max(1,int(Game.state.population/8))
            Game.state.population = max(1,int(Game.state.population)-loss)
            Game.state.stability = max(0,int(Game.state.stability)-7)
            Game.log_event("☠ Болезнь унесла %d жителей." % loss)
        "flood":
            Game.state.food = max(0,int(Game.state.food)-7)
            Game.state.gold = max(0,int(Game.state.gold)-8)
            Game.log_event("🌊 Наводнение разрушило склады.")
        "rebellion":
            Game.state.stability = max(0,int(Game.state.stability)-14)
            Game.state.reputation = max(0,int(Game.state.reputation)-4)
            Game.log_event("⚠ В провинции вспыхнуло восстание.")
