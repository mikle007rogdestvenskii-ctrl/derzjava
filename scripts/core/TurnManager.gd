class_name TurnManager
extends RefCounted

signal turn_started(turn: int)
signal turn_finished(turn: int)
signal year_changed(year: int)

var phases := [
    "season",
    "economy",
    "population",
    "market",
    "diplomacy",
    "war",
    "events",
    "ai"
]

func run_turn() -> void:
    if Game.state.game_over:
        return
    for phase in phases:
        _run_phase(phase)
    Game.state.turn += 1
    if Game.state.turn % 4 == 1:
        Game.state.year += 1
        year_changed.emit(Game.state.year)
    turn_finished.emit(Game.state.turn)

func _run_phase(phase: String) -> void:
    match phase:
        "season":
            _season()
        "economy":
            Game.economy.process_turn()
        "population":
            Game.cities.process_turn()
        "market":
            Game.smuggling.update_market()
        "diplomacy":
            Game.diplomacy.process_turn()
        "war":
            Game.warfare.process_turn()
        "events":
            Game.events.process_turn()
        "ai":
            Game.ai.process_turn()

func _season() -> void:
    var seasons := ["Весна","Лето","Осень","Зима"]
    Game.state.season = seasons[(Game.state.turn - 1) % 4]
