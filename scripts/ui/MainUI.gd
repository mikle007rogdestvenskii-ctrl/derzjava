extends Control

var tab := "empire"
var map_ui: Control
var content: VBoxContainer
var stats: Label
var log_label: Label
var title: Label
var subtitle: Label
var nav_buttons: Dictionary = {}
var status_banner: Label

const BG := Color("#17120f")
const PANEL := Color("#2a211b")
const PANEL_2 := Color("#33271f")
const GOLD := Color("#d6ae64")
const TEXT := Color("#eadfc8")
const MUTED := Color("#a99b86")
const RED := Color("#c56f63")
const GREEN := Color("#89aa79")

func _ready() -> void:
    build()
    render()

func mk_label(text: String, size: int = 15, color := TEXT) -> Label:
    var l := Label.new()
    l.text = text
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return l

func mk_button(text: String, accent := false) -> Button:
    var b := Button.new()
    b.text = text
    b.custom_minimum_size = Vector2(0,44)
    b.add_theme_font_size_override("font_size",14)
    var normal := StyleBoxFlat.new()
    normal.bg_color = PANEL_2 if not accent else Color("#59462a")
    normal.corner_radius_top_left = 8
    normal.corner_radius_top_right = 8
    normal.corner_radius_bottom_left = 8
    normal.corner_radius_bottom_right = 8
    normal.border_width_left = 1
    normal.border_width_right = 1
    normal.border_width_top = 1
    normal.border_width_bottom = 1
    normal.border_color = Color(0.84,0.68,0.39,0.25)
    b.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate()
    hover.bg_color = Color("#6b5430")
    b.add_theme_stylebox_override("hover", hover)
    return b

func build() -> void:
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for x in ["margin_left","margin_right","margin_top","margin_bottom"]:
        margin.add_theme_constant_override(x,14)
    add_child(margin)
    var root := VBoxContainer.new()
    root.add_theme_constant_override("separation",8)
    margin.add_child(root)

    title = mk_label("ДЕРЖАВА",26,GOLD)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(title)
    subtitle = mk_label("ПУТЬ ИМПЕРИЙ",11,MUTED)
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(subtitle)

    stats = mk_label("",13,TEXT)
    stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(stats)

    status_banner = mk_label("",12,TEXT)
    status_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(status_banner)

    var tabs := HBoxContainer.new()
    for id in ["empire","map","market","tech","world","politics"]:
        var names = {"empire":"ДЕРЖАВА","map":"КАРТА","market":"РЫНОК","tech":"ЗНАНИЯ","world":"МИР","politics":"ДВОР"}
        var b := mk_button(names[id])
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.pressed.connect(func(t=id): tab=t; render())
        tabs.add_child(b)
        nav_buttons[id] = b
    root.add_child(tabs)

    var sep := HSeparator.new()
    root.add_child(sep)

    content = VBoxContainer.new()
    content.size_flags_vertical = Control.SIZE_EXPAND_FILL
    content.add_theme_constant_override("separation",6)
    root.add_child(content)

    log_label = mk_label("",10,MUTED)
    log_label.custom_minimum_size = Vector2(0,115)
    root.add_child(log_label)

    var actions := HBoxContainer.new()
    var save := mk_button("Сохранить")
    save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    save.pressed.connect(func(): SaveManager.save_game(1); Game.log_event("Игра сохранена."); render())
    actions.add_child(save)
    var end := mk_button("ЗАВЕРШИТЬ ХОД",true)
    end.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    end.pressed.connect(func(): Game.end_turn(); render())
    actions.add_child(end)
    root.add_child(actions)

func clear() -> void:
    for c in content.get_children():
        c.queue_free()

func render() -> void:
    var s := Game.state
    stats.text = "Год %d • %s  |  ХОД %d/%d\n💰 %d   ⚔ %d   🌾 %d   👥 %d   📜 %d   ⭐ %d   🏛 %d" % [
        s.year,s.season,s.turn,s.max_turns,s.gold,s.weapons,s.food,s.population,s.science,s.reputation,s.stability
    ]
    if s.game_over:
        status_banner.text = "🏆 ВЕЛИКАЯ ПОБЕДА" if s.victory else "☠ ГОСУДАРСТВО ПОГИБЛО"
        status_banner.add_theme_color_override("font_color", GREEN if s.victory else RED)
    else:
        status_banner.text = "Фокус: %s  •  Престиж: %d" % [focus_name(s.focus),s.prestige]
    clear()
    match tab:
        "empire": empire()
        "map": world_map()
        "market": market()
        "tech": technologies()
        "world": world()
        "politics": politics()
    log_label.text = "ХРОНИКА\n" + "\n".join(s.log.slice(0,6))

func focus_name(id:String) -> String:
    return {"food":"Земледелие","industry":"Военное дело","research":"Наука","trade":"Торговля","smuggling":"Контрабанда"}.get(id,id)

func section(text:String) -> void:
    var l := mk_label(text,17,GOLD)
    content.add_child(l)

func focus(id: String, text: String) -> void:
    var b := mk_button(text, Game.state.focus == id)
    b.pressed.connect(func(): Game.set_focus(id); render())
    content.add_child(b)

func empire() -> void:
    section("ФОКУС ГОСУДАРСТВА")
    focus("food","🌾 Земледелие — рост населения")
    focus("industry","⚔️ Военное дело — оружие")
    focus("research","📜 Наука — исследования")
    focus("trade","💰 Торговля — золото и репутация")
    if Game.has_tech("smuggling"):
        focus("smuggling","🕶️ Контрабанда — риск ради прибыли")
    section("ДЕРЖАВА")
    content.add_child(mk_label("Города: %d    Территории: %d    Правительство: %s" % [
        Game.state.cities.size(),Game.state.territories.size(),Game.state.government
    ],12,MUTED))
    var city := mk_button("🏗 ОСНОВАТЬ ГОРОД  •  80 золота")
    city.pressed.connect(func(): Game.cities.found_city(); render())
    content.add_child(city)

func world_map() -> void:
    clear()
    var holder := Control.new()
    holder.custom_minimum_size = Vector2(0,650)
    content.add_child(holder)
    var m := load("res://scripts/ui/MapUI.gd").new()
    holder.add_child(m)
    m.setup(holder)

func market() -> void:
    section("ЧЁРНЫЙ РЫНОК")
    if not Game.has_tech("smuggling"):
        content.add_child(mk_label("Исследуй «Тайные пути», чтобы открыть чёрный рынок.",13,MUTED))
        return
    content.add_child(mk_label("Цены меняются каждый ход. Скупай дёшево — продавай дорого.",12,MUTED))
    for id in Data.goods:
        var g := Data.good(id)
        var price := int(Game.state.market[id])
        var owned := int(Game.state.goods[id])
        var row := HBoxContainer.new()
        var info := mk_label("%s %s\nЦена %d  •  На складе %d" % [g.icon,g.name,price,owned],12)
        info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(info)
        var buy := mk_button("КУПИТЬ")
        buy.custom_minimum_size = Vector2(92,44)
        buy.pressed.connect(func(gid=id): Game.buy_goods(gid); render())
        row.add_child(buy)
        var sell := mk_button("ПРОДАТЬ")
        sell.custom_minimum_size = Vector2(92,44)
        sell.pressed.connect(func(gid=id): Game.smuggling.sell(gid); render())
        row.add_child(sell)
        content.add_child(row)
    content.add_child(mk_label("Риск конфискации: %d%%" % int(Game.smuggling.risk()*100),12,RED))

func technologies() -> void:
    section("ДРЕВО ЗНАНИЙ")
    content.add_child(mk_label("Инвестируй науку в технологии, которые меняют экономику и риск.",12,MUTED))
    for id in Data.technologies:
        var t := Data.tech(id)
        var owned := Game.has_tech(id)
        var b := mk_button(("%s  %s\n%s" % ["✓" if owned else "○",t.name,t.desc]))
        b.disabled = owned
        b.pressed.connect(func(tid=id): Game.research(tid); render())
        content.add_child(b)

func world() -> void:
    section("ДЕРЖАВЫ")
    for id in Game.state.enemies:
        var e: Dictionary = Game.state.enemies[id]
        content.add_child(mk_label("%s   ⚔ %d   💰 %d   👥 %d" % [e.name,e.weapons,e.gold,e.population],13,TEXT))
        var row := HBoxContainer.new()
        var attack := mk_button("⚔ ВОЙНА",true)
        attack.disabled = not e.alive or Game.state.game_over
        attack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        attack.pressed.connect(func(eid=id): Game.warfare.attack(eid); render())
        row.add_child(attack)
        var improve := mk_button("🤝 ДИПЛОМАТИЯ")
        improve.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        improve.pressed.connect(func(eid=id): Game.diplomacy.improve(eid); render())
        row.add_child(improve)
        content.add_child(row)

func politics() -> void:
    section("ДВОР И ЗАКОНЫ")
    content.add_child(mk_label("Правительство: " + str(Game.state.government),13,TEXT))
    for id in Data.governments:
        var g := Data.government(id)
        var b := mk_button("🏛 %s  •  %d золота" % [g.name,g.change_cost])
        b.disabled = Game.state.government == id
        b.pressed.connect(func(gid=id): Game.change_government(gid); render())
        content.add_child(b)
    section("ЗАКОНЫ")
    for id in Data.laws:
        var law := Data.law(id)
        var b := mk_button("📜 %s  •  %d золота" % [law.name,law.cost])
        b.disabled = id in Game.state.laws
        b.pressed.connect(func(lid=id): Game.enact_law(lid); render())
        content.add_child(b)
