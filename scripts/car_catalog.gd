extends RefCounted
class_name CarCatalog
const CARS = [
 {"fa":"یوز اسپرت","en":"YUZ SPORT","class_fa":"اسپرت","class_en":"SPORT","path":"res://assets/vehicles/yuz_sport.glb","power":420,"mass":1280},
 {"fa":"یوز تیونینگ","en":"YUZ TUNING","class_fa":"اسپرت تیونینگ","class_en":"TUNED SPORT","path":"res://assets/vehicles/yuz_tuning.glb","power":510,"mass":1250},
 {"fa":"شاهین","en":"FALCON","class_fa":"اسپرت","class_en":"SPORT","path":"res://assets/vehicles/falcon.glb","power":390,"mass":1320},
 {"fa":"عقاب طلایی","en":"GOLDEN EAGLE","class_fa":"کوپه","class_en":"COUPE","path":"res://assets/vehicles/golden_eagle.glb","power":360,"mass":1400},
 {"fa":"گراز","en":"BOAR","class_fa":"آفرود","class_en":"OFF-ROAD","path":"res://assets/vehicles/boar.glb","power":300,"mass":1850},
 {"fa":"کوه","en":"MOUNTAIN","class_fa":"آفرود","class_en":"OFF-ROAD","path":"res://assets/vehicles/mountain.glb","power":280,"mass":1950},
 {"fa":"لاک‌پشت","en":"TURTLE","class_fa":"شهری","class_en":"CITY","path":"res://assets/vehicles/turtle.glb","power":150,"mass":1150},
 {"fa":"زنبور","en":"WASP","class_en":"CITY","class_fa":"شهری","path":"res://assets/vehicles/bee.glb","power":180,"mass":1050},
 {"fa":"مگس","en":"FLY","class_fa":"شهری","class_en":"CITY","path":"res://assets/vehicles/fly.glb","power":160,"mass":1020},
 {"fa":"پشه","en":"MOSQUITO","class_fa":"شهری","class_en":"CITY","path":"res://assets/vehicles/mosquito.glb","power":140,"mass":980},
 {"fa":"کرکس","en":"VULTURE","class_fa":"کوپه","class_en":"COUPE","path":"res://assets/vehicles/vulture.glb","power":330,"mass":1450}
]
static func car(i:int)->Dictionary: return CARS[posmod(i,CARS.size())]
