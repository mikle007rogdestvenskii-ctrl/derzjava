extends Node

var state: Dictionary = {}
var rng := RandomNumberGenerator.new()
var economy: EconomySystem
var cities: CitySystem
var diplomacy: DiplomacySystem
var warfare: WarfareSystem
var smuggling: SmugglingSystem
var events: EventSystem
var ai: AISystem
var politics: PoliticsSystem
var factions: FactionSystem
var trade: TradeSystem
var technology: TechnologySystem
var provinces: ProvinceSystem
var turn_manager: TurnManager
var event_bus: EventBus
var population_system: PopulationSystem
var politics_system: PoliticsSystem
var faction_system: FactionSystem
var trade_system: TradeSystem
var army_system: ArmySystem
var city_development: CityDevelopmentSystem
var negotiation: NegotiationSystem
var statistics: StatisticsSystem
var disasters: DisasterSystem
var ai_planner: AIPlanner
var difficulty_system: DifficultySystem
var quest_system: QuestSystem
var balance_system: BalanceSystem
var combat: CombatSystem
var narrative: NarrativeSystem
var map_generation: MapGenerationSystem
var tutorial: TutorialSystem
var content: ContentSystem

func _ready() -> void:
    rng.randomize()
    economy = EconomySystem.new()
    cities = CitySystem.new()
    diplomacy = DiplomacySystem.new()
    warfare = WarfareSystem.new()
    smuggling = SmugglingSystem.new()
    events = EventSystem.new()
    ai = AISystem.new()
    politics = PoliticsSystem.new()
    factions = FactionSystem.new()
    trade = TradeSystem.new()
    technology = TechnologySystem.new()
    provinces = ProvinceSystem.new()
    provinces.load_world()
    turn_manager = TurnManager.new()
    event_bus = EventBus.new()
    population_system = PopulationSystem.new()
    politics_system = politics
    faction_system = factions
    trade_system = trade
    army_system = ArmySystem.new()
    city_development = CityDevelopmentSystem.new()
    negotiation = NegotiationSystem.new()
    statistics = StatisticsSystem.new()
    disasters = DisasterSystem.new()
    ai_planner = AIPlanner.new()
    difficulty_system = DifficultySystem.new()
    quest_system = QuestSystem.new()
    balance_system = BalanceSystem.new()
    combat = CombatSystem.new()
    narrative = NarrativeSystem.new()
    map_generation = MapGenerationSystem.new()
    tutorial = TutorialSystem.new()
    content = ContentSystem.new()
    content.load_all()
    new_game()

func new_game() -> void:
    state = {
        "version": 8,
        "difficulty": "normal",
        "turn": 1,
        "max_turns": 60,
        "season": "Весна",
        "year": 1,
        "prestige": 0,
        "game_over": false,
        "victory": false,
        "gold": 80,
        "weapons": 6,
        "food": 20,
        "science": 20,
        "population": 5,
        "stability": 70,
        "reputation": 55,
        "government": "monarchy",
        "laws": ["open_trade"],
        "techs": [],
        "focus": "food",
        "cities": [
            {"id":"capital","name":"Столица","population":5,"focus":"food","level":1}
        ],
        "goods": {"spices":0,"silk":0,"elixirs":0,"potions":0},
        "market": {"spices":3,"silk":5,"elixirs":8,"potions":12},
        "relations": {"north":50,"south":50},
        "wars": [],
        "territories": {"capital":true},
        "enemies": {
            "north":{"name":"Северная Империя","gold":65,"weapons":8,"population":6,"alive":true,"territory":2},
            "south":{"name":"Южный Союз","gold":75,"weapons":5,"population":7,"alive":true,"territory":2}
        },
        "log": ["Ход 1: эпоха трёх держав начинается."]
    }

func log_event(text: String) -> void:
    state["log"].push_front("Х%d: %s" % [state["turn"], text])
    if state["log"].size() > 40:
        state["log"].pop_back()

func has_tech(id: String) -> bool:
    return id in state["techs"]

func set_focus(id: String) -> void:
    state["focus"] = id
    log_event("Фокус государства: " + id)

func end_turn() -> void:
    if state["game_over"]:
        return
    if state["turn"] >= state["max_turns"]:
        log_event("Партия завершена. Итоговый счёт: %d." % score())
        return
    economy.process_turn()
    cities.process_turn()
    if not has_tech("medicine"):
        pass
    smuggling.process_focus()
    trade.process_turn()
    politics.process_turn()
    factions.process_turn()
    provinces.process_turn()
    diplomacy.process_turn()
    warfare.process_turn()
    events.process_turn()
    ai.process_turn()
    population_system.process()
    army_system.process_turn()
    city_development.process_turn()
    disasters.process_turn()
    statistics.snapshot()
    quest_system.process_turn()
    narrative.process_turn()
    tutorial.process()
    for enemy_id in state["enemies"]:
        ai_planner.execute(enemy_id)
    event_bus.resources()
    event_bus.market()
    event_bus.diplomacy()
    state["turn"] += 1
    if state["turn"] % 4 == 1:
        state["year"] += 1
        state["season"] = ["Весна","Лето","Осень","Зима"][(state["year"]-1) % 4]
    state["prestige"] = max(0, int(state["prestige"]) + int(state["reputation"]/25) - 1)
    if state["stability"] <= 0:
        state["game_over"] = true
        state["victory"] = false
        log_event("Государство рухнуло: стабильность достигла нуля.")
    elif state["territories"].size() >= 5 or score() >= 700:
        state["game_over"] = true
        state["victory"] = true
        log_event("🏆 Великая победа! Держава вошла в историю.")
    else:
        log_event("Начался новый ход.")

func research(id: String) -> void:
    technology.research(id)

func research_legacy(id: String) -> void:
    var t := Data.tech(id)
    if t.is_empty() or has_tech(id):
        return
    var cost := int(t.get("cost", 999))
    if state["science"] < cost:
        log_event("Недостаточно науки для технологии.")
        return
    state["science"] -= cost
    state["techs"].append(id)
    log_event("Исследована технология: " + str(t.get("name", id)))

func change_government(id: String) -> void:
    var g := Data.government(id)
    if g.is_empty():
        return
    if state["government"] == id:
        return
    var cost := int(g.get("change_cost", 0))
    if state["gold"] < cost:
        log_event("Недостаточно золота для смены правительства.")
        return
    state["gold"] -= cost
    state["government"] = id
    state["stability"] = max(0, state["stability"] - 8)
    log_event("Установлена форма правления: " + str(g.get("name", id)))

func enact_law(id: String) -> void:
    var law := Data.law(id)
    if law.is_empty() or id in state["laws"]:
        return
    var cost := int(law.get("cost", 0))
    if state["gold"] < cost:
        log_event("Недостаточно золота для закона.")
        return
    state["gold"] -= cost
    state["laws"].append(id)
    log_event("Принят закон: " + str(law.get("name", id)))

func score() -> int:
    return int(state["gold"]) + int(state["weapons"])*4 + int(state["population"])*10 + int(state["science"]) + int(state["stability"])*2 + int(state["reputation"])*2 + int(state["territories"].size())*8

func buy_goods(id: String) -> void:
    if not Data.goods.has(id):
        return
    var price := int(state["market"][id])
    if state["gold"] < price:
        log_event("Недостаточно золота для покупки.")
        return
    state["gold"] -= price
    state["goods"][id] += 1
    log_event("Куплена 1 ед. %s." % Data.good(id).get("name",id))

func reset() -> void:
    new_game()
