extends RefCounted
class_name CarCatalog

const CARS: Array[Dictionary] = [
	{"name":"یوز اسپرت","class":"اسپرت","path":"res:// یوز اسپرت .glb","hp":620,"top_speed":340,"accel":3.2,"handling":92,"scale":1.0},
	{"name":"یوز تیونینگ","class":"اسپرت تیونینگ","path":"res:// یوز تیونینگ .glb","hp":780,"top_speed":365,"accel":2.8,"handling":95,"scale":1.0},
	{"name":"شاهین","class":"کوپه","path":"res:// شاهین .glb","hp":480,"top_speed":295,"accel":4.1,"handling":86,"scale":1.0},
	{"name":"عقاب طلایی","class":"سوپراسپرت","path":"res:// عقاب طلایی .glb","hp":720,"top_speed":355,"accel":3.0,"handling":91,"scale":1.0},
	{"name":"لاک‌پشت","class":"آفرود","path":"res:// لاک پشت .glb","hp":410,"top_speed":230,"accel":5.4,"handling":82,"scale":1.0},
	{"name":"زنبور","class":"شهری اسپرت","path":"res:// زنبور  (1).glb","hp":390,"top_speed":255,"accel":4.8,"handling":89,"scale":1.0},
	{"name":"مگس","class":"شهری","path":"res:// مگس .glb","hp":260,"top_speed":210,"accel":6.2,"handling":84,"scale":1.0},
	{"name":"پشه","class":"شهری سبک","path":"res:// پشه .glb","hp":220,"top_speed":195,"accel":6.8,"handling":88,"scale":1.0},
	{"name":"کرکس","class":"آفرود","path":"res:// کرکس .glb","hp":520,"top_speed":275,"accel":4.6,"handling":83,"scale":1.0},
	{"name":"گراز","class":"آفرود قدرتمند","path":"res:// گراز .glb","hp":560,"top_speed":265,"accel":4.5,"handling":80,"scale":1.0},
	{"name":"کوه","class":"آفرود سنگین","path":"res:// کوه .glb","hp":600,"top_speed":245,"accel":5.0,"handling":76,"scale":1.0}
]

static func get_car(index: int) -> Dictionary:
	return CARS[clampi(index, 0, CARS.size() - 1)].duplicate(true)
