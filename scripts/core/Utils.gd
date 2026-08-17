class_name Utils
extends RefCounted

static func clamp_percent(value: float) -> float:
    return clamp(value, 0.0, 1.0)

static func percent(value: float, total: float) -> float:
    if total <= 0.0:
        return 0.0
    return clamp_percent(value / total)

static func weighted_choice(rng: RandomNumberGenerator, entries: Array) -> Variant:
    if entries.is_empty():
        return null
    var total := 0.0
    for entry in entries:
        total += float(entry.get("weight",1.0))
    if total <= 0:
        return entries[0].get("value")
    var roll := rng.randf_range(0.0,total)
    var cursor := 0.0
    for entry in entries:
        cursor += float(entry.get("weight",1.0))
        if roll <= cursor:
            return entry.get("value")
    return entries.back().get("value")

static func signed(value: int) -> String:
    if value > 0:
        return "+%d" % value
    return "%d" % value

static func compact_number(value: int) -> String:
    if abs(value) >= 1000000:
        return "%.1fM" % (float(value)/1000000.0)
    if abs(value) >= 1000:
        return "%.1fk" % (float(value)/1000.0)
    return str(value)

static func deep_merge(base: Dictionary, extra: Dictionary) -> Dictionary:
    var result := base.duplicate(true)
    for key in extra:
        if result.has(key) and result[key] is Dictionary and extra[key] is Dictionary:
            result[key] = deep_merge(result[key], extra[key])
        else:
            result[key] = extra[key]
    return result
