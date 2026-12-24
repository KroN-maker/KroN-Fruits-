class_name CombatRules
extends RefCounted

# Centralized combat scaling so balancing stays consistent across all attacks.

static func melee_damage(base_damage: int, stat_points: int, combo_step: int) -> int:
    var combo_multiplier: float = 1.0 if combo_step <= 1 else (1.12 if combo_step == 2 else 1.4)
    var stat_multiplier: float = 1.0 + float(maxi(0, stat_points)) * 0.04
    return maxi(1, int(round(float(base_damage) * combo_multiplier * stat_multiplier)))

static func fruit_damage(base_damage: int, stat_points: int, awakened: bool) -> int:
    var stat_multiplier: float = 1.0 + float(maxi(0, stat_points)) * 0.035
    var awakening_multiplier: float = 1.5 if awakened else 1.0
    return maxi(1, int(round(float(base_damage) * stat_multiplier * awakening_multiplier)))

static func fruit_radius(base_radius: float, awakened: bool) -> float:
    return maxf(0.1, base_radius * (1.2 if awakened else 1.0))
