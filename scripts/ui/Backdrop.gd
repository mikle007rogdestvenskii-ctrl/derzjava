extends Control

func _ready() -> void:
    queue_redraw()

func _draw() -> void:
    var s := size
    draw_rect(Rect2(Vector2.ZERO,s), Color("#15110e"))
    # parchment-like central field
    draw_rect(Rect2(10,10,s.x-20,s.y-20), Color("#201914"), true)
    draw_circle(Vector2(s.x*0.78, s.y*0.16), s.y*0.22, Color("#2b2119"))
    draw_circle(Vector2(s.x*0.16, s.y*0.84), s.y*0.24, Color("#1d1814"))
    # subtle heraldic lines
    for i in range(1,8):
        var y := 120.0 + i*105.0
        draw_line(Vector2(18,y), Vector2(s.x-18,y), Color(0.8,0.68,0.45,0.035), 1.0)
