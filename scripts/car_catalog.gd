extends RefCounted
class_name CarCatalog

# Every path below matches the filename produced by tools/extract_vehicle_models.py.
# Performance figures are provisional gameplay values, not measured real-world specs.
const CARS = [
	{"fa":"عقرب","en":"AGHRAB","class_fa":"اسپرت","class_en":"SPORT","path":"res://assets/vehicles_3d/aghrab.glb","power":390,"mass":1320},
	{"fa":"آهو","en":"AHU","class_fa":"شهری","class_en":"CITY","path":"res://assets/vehicles_3d/ahu.glb","power":180,"mass":1080},
	{"fa":"گرگ","en":"GORG","class_fa":"اسپرت","class_en":"SPORT","path":"res://assets/vehicles_3d/gorg.glb","power":360,"mass":1380},
	{"fa":"خرس","en":"KHERS","class_fa":"آفرود","class_en":"OFF-ROAD","path":"res://assets/vehicles_3d/khers.glb","power":310,"mass":1850},
	{"fa":"مورچه","en":"MORCHE","class_fa":"شهری","class_en":"CITY","path":"res://assets/vehicles_3d/morche.glb","power":150,"mass":980},
	{"fa":"نهنگ","en":"NAHANG","class_fa":"سنگین","class_en":"HEAVY","path":"res://assets/vehicles_3d/nahang.glb","power":280,"mass":2100},
	{"fa":"پلنگ","en":"PALANG","class_fa":"اسپرت","class_en":"SPORT","path":"res://assets/vehicles_3d/palang.glb","power":430,"mass":1290},
	{"fa":"پلنگ برفی","en":"SNOWP","class_fa":"آفرود","class_en":"OFF-ROAD","path":"res://assets/vehicles_3d/snowp.glb","power":340,"mass":1720},
	{"fa":"یوز اسپرت","en":"YUZ SPORT","class_fa":"اسپرت","class_en":"SPORT","path":"res://assets/vehicles_3d/yuz.glb","power":420,"mass":1280},
	{"fa":"یوز تیونینگ","en":"YUZ TUNING","class_fa":"اسپرت تیونینگ","class_en":"TUNED SPORT","path":"res://assets/vehicles_3d/yuzT.glb","power":510,"mass":1250},
	{"fa":"زنبور","en":"ZANBOUR","class_fa":"شهری","class_en":"CITY","path":"res://assets/vehicles_3d/zanbour.glb","power":170,"mass":1020}
]

static func car(i: int) -> Dictionary:
	return CARS[posmod(i, CARS.size())]
