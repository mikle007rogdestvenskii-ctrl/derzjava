class_name TutorialSystem
extends RefCounted

var steps := [
    {"id":"focus","title":"Выбери направление","body":"Нажми один из фокусов державы. Земледелие даёт рост, промышленность — оружие, наука — исследования, торговля — деньги."},
    {"id":"turn","title":"Заверши ход","body":"Когда решения приняты, нажми «Завершить ход». Системы экономики, дипломатии, AI и события сработают автоматически."},
    {"id":"tech","title":"Развивай знания","body":"Открой вкладку «Знания». Технологии требуют науки и иногда других технологий."},
    {"id":"market","title":"Попробуй рынок","body":"Тайные пути открывают чёрный рынок. Покупай товары дёшево и продавай дороже, но помни о конфискациях."},
    {"id":"diplomacy","title":"Говори с соседями","body":"Высокие отношения позволяют создавать торговые маршруты и заключать выгодные соглашения."},
    {"id":"war","title":"Меч — последний аргумент","body":"Война приносит территории, но снижает стабильность. Сильная экономика должна поддерживать армию."},
    {"id":"victory","title":"Создай наследие","body":"Наращивай территории, престиж и богатство. Победа достигается не одним способом."}
]

var seen: Array = []

func current_step() -> Dictionary:
    for step in steps:
        if not step.id in seen:
            return step
    return {}

func mark(id:String) -> void:
    if not id in seen:
        seen.append(id)

func process() -> void:
    if Game.state.turn == 1:
        mark_if_focus()
    if Game.state.turn > 1:
        mark("turn")
    if Game.state.techs.size() > 0:
        mark("tech")
    if Game.has_tech("smuggling"):
        mark("market")
    if Game.trade.routes.size() > 0:
        mark("diplomacy")
    if Game.state.wars.size() > 0:
        mark("war")
    if Game.state.territories.size() >= 5 or Game.state.victory:
        mark("victory")

func mark_if_focus() -> void:
    if Game.state.focus != "food":
        mark("focus")

func completion() -> float:
    if steps.is_empty():
        return 1.0
    return float(seen.size())/steps.size()

func text() -> String:
    var step := current_step()
    if step.is_empty():
        return "Обучение завершено."
    return "%s\n%s" % [step.title,step.body]
