extends Control

var map: Control
var info: Label
var conquer: Button

func setup(parent: Control) -> void:
    map = load("res://scripts/map/WorldMap.gd").new()
    map.position = Vector2(0,80)
    map.size = Vector2(540,520)
    add_child(map)
    map.setup(Game.provinces.provinces)
    map.province_clicked.connect(_on_province)
    info = Label.new()
    info.position = Vector2(15,15)
    info.size = Vector2(510,60)
    info.add_theme_font_size_override("font_size",16)
    add_child(info)
    conquer = Button.new()
    conquer.text = "ЗАХВАТИТЬ ПРОВИНЦИЮ"
    conquer.position = Vector2(15,610)
    conquer.size = Vector2(510,48)
    conquer.pressed.connect(_conquer)
    add_child(conquer)

func _on_province(id: String) -> void:
    var p: Dictionary = Game.provinces.provinces.get(id,{})
    info.text = "%s\nДоход: %d  •  Защита: %d  •  %s" % [
        p.get("name",""),p.get("income",0),p.get("defense",0),p.get("terrain","")
    ]
    conquer.disabled = p.get("owner","neutral") == "player"

func _conquer() -> void:
    if Game.provinces.selected != "":
        Game.provinces.conquer(Game.provinces.selected)
        map.queue_redraw()
        _on_province(Game.provinces.selected)
