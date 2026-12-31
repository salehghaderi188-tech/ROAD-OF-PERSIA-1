extends RefCounted
class_name CarCatalog
const CARS = [
 {"fa":"عقرب","en":"AGHRAB","class_fa":"کوپه","class_en":"COUPE","path":"res://assets/vehicles_3d/aghrab.glb","power":420,"mass":1280},
 {"fa":"آهو","en":"AHU","class_fa":"شهری","class_en":"CITY","path":"res://assets/vehicles_3d/ahu.glb","power":510,"mass":1250},
 {"fa":"گرگ","en":"GORG","class_fa":"آفرود","class_en":"OFF-ROAD","path":"res://assets/vehicles_3d/gorg.glb","power":390,"mass":1320},
 {"fa":"خرس","en":"KHERS","class_fa":"آفرود","class_en":"OFF-ROAD","path":"res://assets/vehicles_3d/khers.glb","power":360,"mass":1400},
 {"fa":"مورچه","en":"MORCHE","class_fa":"شهری","class_en":"CITY","path":"res://assets/vehicles_3d/morche.glb","power":300,"mass":1850},
 {"fa":"نهنگ","en":"NAHANG","class_fa":"کوپه","class_en":"COUPE","path":"res://assets/vehicles_3d/nahang.glb","power":280,"mass":1950},
 {"fa":"پلنگ","en":"PALANG","class_fa":"اسپرت","class_en":"SPORT","path":"res://assets/vehicles_3d/palang.glb","power":150,"mass":1150},
 {"fa":"پلنگ برفی","en":"SNOWP","class_fa":"آفرود","class_en":"OFF-ROAD","path":"res://assets/vehicles_3d/snowp.glb","power":180,"mass":1050},
 {"fa":"یوز اسپرت","en":"YUZ SPORT","class_fa":"اسپرت","class_en":"SPORT","path":"res://assets/vehicles_3d/yuz.glb","power":160,"mass":1020},
 {"fa":"یوز تیونینگ","en":"YUZ TUNING","class_fa":"اسپرت تیونینگ","class_en":"TUNED SPORT","path":"res://assets/vehicles_3d/yuzT.glb","power":140,"mass":980},
 {"fa":"زنبور","en":"ZANBOUR","class_fa":"شهری","class_en":"CITY","path":"res://assets/vehicles_3d/zanbour.glb","power":330,"mass":1450},
]
static func car(i:int)->Dictionary: return CARS[posmod(i,CARS.size())]
