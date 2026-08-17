class_name NarrativeSystem
extends RefCounted

var chapters := [
    {"turn":1,"title":"Глава I — Порог","text":"Ты получил государство, несколько городов и множество проблем. Первое решение определит темп всей кампании."},
    {"turn":10,"title":"Глава II — Вес власти","text":"Соседи уже знают твоё имя. Теперь каждое решение влияет не только на казну, но и на престиж."},
    {"turn":20,"title":"Глава III — Тени рынка","text":"Через границы идут караваны. Чёрный рынок способен обогатить державу — или разрушить её репутацию."},
    {"turn":30,"title":"Глава IV — Железо","text":"Война становится неизбежным инструментом политики. Но победа на поле боя ещё не означает победу государства."},
    {"turn":40,"title":"Глава V — Наследие","text":"Твои города растут, фракции требуют своего, а соседние державы меняют отношение к тебе."},
    {"turn":50,"title":"Глава VI — Последний рывок","text":"До конца кампании осталось немного. Решения последних ходов определят, каким тебя запомнят."}
]

var seen: Array = []
var choices: Dictionary = {}

func process_turn() -> void:
    for chapter in chapters:
        if int(chapter.turn) == Game.state.turn and not chapter.title in seen:
            seen.append(chapter.title)
            Game.log_event("📖 %s" % chapter.title)
            Game.log_event(chapter.text)

func offer_choice(id: String, options: Array) -> Dictionary:
    choices[id] = {
        "turn":Game.state.turn,
        "options":options
    }
    return choices[id]

func resolve_choice(id: String, index: int) -> bool:
    if not choices.has(id):
        return false
    var c: Dictionary = choices[id]
    var options: Array = c.options
    if index < 0 or index >= options.size():
        return false
    var option: Dictionary = options[index]
    apply_effects(option.get("effects",{}))
    Game.log_event("Решение: " + str(option.get("name","Выбор")))
    choices.erase(id)
    return true

func apply_effects(effects: Dictionary) -> void:
    for key in effects:
        if Game.state.has(key):
            Game.state[key] += int(effects[key])

func royal_advice() -> Array:
    var result := []
    if Game.state.gold < 40:
        result.append("Казначей: расходы растут быстрее доходов.")
    if Game.state.food < Game.state.population:
        result.append("Интендант: запасов хлеба недостаточно.")
    if Game.state.stability < 40:
        result.append("Советник: народ близок к волнениям.")
    if Game.state.reputation < 30:
        result.append("Посол: соседи перестали доверять нам.")
    if Game.state.science > 100:
        result.append("Учёные: мы готовы к технологическому рывку.")
    if result.is_empty():
        result.append("Совет двора не видит немедленной угрозы.")
    return result

func epilogue() -> String:
    var s := Game.state
    if not s.victory:
        return "Твоя держава не пережила испытание. Но история всегда помнит ошибки."
    if s.prestige >= 35:
        return "Летописцы назвали тебя Великим правителем. Твоё имя пережило столетия."
    if s.territories.size() >= 5:
        return "Ты создал империю, изменившую карту континента."
    if s.reputation >= 80:
        return "Ты доказал, что могущество можно построить не только мечом."
    return "Держава выстояла. Теперь следующий правитель будет строить на твоём наследии."
