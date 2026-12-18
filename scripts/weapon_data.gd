class_name WeaponCatalog
extends RefCounted

const DATA = {
	"AK-47": {"damage":36.0,"rpm":600.0,"magazine":30,"reload":2.35,"spread":0.005,"recoil":1.45,"head":3.5,"auto":true,"price":2700,"color":Color(0.34,0.15,0.055)},
	"M4A1-S": {"damage":31.0,"rpm":660.0,"magazine":25,"reload":2.65,"spread":0.003,"recoil":0.95,"head":3.4,"auto":true,"price":2900,"color":Color(0.12,0.15,0.14)},
	"AWP": {"damage":112.0,"rpm":42.0,"magazine":5,"reload":3.25,"spread":0.001,"recoil":4.0,"head":4.0,"auto":false,"price":4750,"color":Color(0.23,0.3,0.16)},
	"Desert Eagle": {"damage":55.0,"rpm":240.0,"magazine":7,"reload":2.1,"spread":0.007,"recoil":2.8,"head":3.8,"auto":false,"price":700,"color":Color(0.39,0.42,0.45)}
}
const GRENADES = ["Smoke", "Flashbang", "HE", "Molotov"]

static func get_weapon(id: String) -> Dictionary:
	return DATA.get(id, DATA["AK-47"])
