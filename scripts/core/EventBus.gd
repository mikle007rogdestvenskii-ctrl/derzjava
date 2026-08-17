class_name EventBus
extends RefCounted

signal notification(title: String, body: String)
signal resource_changed()
signal map_changed()
signal diplomacy_changed()
signal war_changed()
signal market_changed()
signal game_ended(victory: bool)

func notify(title: String, body: String) -> void:
    notification.emit(title, body)

func resources() -> void:
    resource_changed.emit()

func map() -> void:
    map_changed.emit()

func diplomacy() -> void:
    diplomacy_changed.emit()

func war() -> void:
    war_changed.emit()

func market() -> void:
    market_changed.emit()

func ended(victory: bool) -> void:
    game_ended.emit(victory)
