class_name VitalState
extends RefCounted

var hp: float = 100.0
var armor: float = 100.0
var last_region: String = "body"

func reset() -> void:
	hp = 100.0
	armor = 100.0

func apply_damage(raw: float, region: String, head_multiplier: float = 3.5) -> Dictionary:
	if hp <= 0.0:
		return {"damage":0.0,"killed":false,"region":region}
	var value = raw * (head_multiplier if region == "head" else (0.72 if region == "limb" else 1.0))
	if armor > 0.0:
		var absorbed = minf(armor, value * 0.34)
		armor -= absorbed
		value -= absorbed
	var applied = minf(hp, value)
	hp = maxf(0.0, hp - value)
	last_region = region
	return {"damage":applied,"killed":hp <= 0.0,"region":region}
