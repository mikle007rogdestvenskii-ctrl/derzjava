extends Control

signal province_clicked(id: String)

var provinces: Dictionary = {}
var selected := ""
var nodes: Dictionary = {}

func setup(data: Dictionary) -> void:
    provinces = data
    queue_redraw()

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _draw() -> void:
    var positions := {
        "capital":Vector2(250,300),
        "north":Vector2(250,150),
        "west":Vector2(110,310),
        "east":Vector2(390,310),
        "south":Vector2(250,460),
        "mountain":Vector2(110,150),
        "river":Vector2(390,150)
    }
    for id in provinces:
        var p: Dictionary = provinces[id]
        var pos: Vector2 = positions.get(id,Vector2(250,300))
        var owned := p.get("owner","neutral") == "player"
        var c := Color("#9d7b45") if owned else Color("#40352b")
        if id == selected:
            c = Color("#d2aa5b")
        draw_circle(pos, 48, c)
        draw_circle(pos, 44, Color("#241b16"))
        draw_string(ThemeDB.fallback_font, pos + Vector2(-35,5), str(p.get("short",id)), HORIZONTAL_ALIGNMENT_CENTER,70,14,Color("#eadfc8"))

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed:
        var positions := {
            "capital":Vector2(250,300),"north":Vector2(250,150),
            "west":Vector2(110,310),"east":Vector2(390,310),
            "south":Vector2(250,460),"mountain":Vector2(110,150),
            "river":Vector2(390,150)
        }
        for id in positions:
            if event.position.distance_to(positions[id]) < 50:
                selected = id
                province_clicked.emit(id)
                queue_redraw()
                break
