extends Node3D
var car:CharacterBody3D
var hud:Label
var speed:Label
var lang="fa"
func _ready():
 var cfg=ConfigFile.new()
 if cfg.load("user://rop.cfg")==OK: lang=str(cfg.get_value("ui","lang","fa"))
 input_setup(); world_setup(); car_setup(); hud_setup()
func t(fa,en): return fa if lang=="fa" else en
func input_setup():
 for a in ["accelerate","brake","reverse","left","right","nitro","drift"]:
  if not InputMap.has_action(a): InputMap.add_action(a)
 for pair in [["accelerate",KEY_W],["brake",KEY_S],["left",KEY_A],["right",KEY_D]]:
  var e=InputEventKey.new(); e.physical_keycode=pair[1]; InputMap.action_add_event(pair[0],e)
func box(n,p,s,col,solid=true):
 var body=StaticBody3D.new()
 body.name=n+"Body"
 body.position=p
 add_child(body)
 var mesh=BoxMesh.new()
 mesh.size=s
 var visual=MeshInstance3D.new()
 visual.name=n
 visual.mesh=mesh
 var mat=StandardMaterial3D.new()
 mat.albedo_color=col
 mat.roughness=0.9
 visual.material_override=mat
 body.add_child(visual)
 if solid:
  var collision=CollisionShape3D.new()
  var shape=BoxShape3D.new()
  shape.size=s
  collision.shape=shape
  body.add_child(collision)
 return visual
func world_setup():
 var env=WorldEnvironment.new(); var e=Environment.new(); e.background_mode=Environment.BG_SKY; e.sky=Sky.new(); e.sky.sky_material=ProceduralSkyMaterial.new(); e.ambient_light_source=Environment.AMBIENT_SOURCE_SKY; env.environment=e; add_child(env)
 var sun=DirectionalLight3D.new(); sun.rotation_degrees=Vector3(-42,-25,0); add_child(sun)
 box("Terrain",Vector3(0,-1,-220),Vector3(240,1,600),Color(0.32,0.29,0.23))
 box("Asphalt",Vector3(0,-0.35,-220),Vector3(14,0.25,600),Color(0.07,0.075,0.08))
 for z in range(-500,80,12): box("LaneMark",Vector3(0,-0.19,z),Vector3(0.16,0.04,5),Color(0.94,0.9,0.78),false)
 for side in [-1,1]:
  for z in range(-500,50,20):
   box("Barrier",Vector3(side*8,0.35,z),Vector3(0.18,0.7,18),Color(0.52,0.55,0.57))
  for i in range(14):
   var z=-i*38.0-20
   if side<0: box("RockSlope",Vector3(side*27,12,z),Vector3(26,26,42),Color(0.34,0.32,0.29))
   else:
    box("Building",Vector3(side*24,8,z),Vector3(12,16,16),Color(0.42,0.43,0.44))
 add_road_sign(Vector3(-10,0,-70),t("تهران ←   کرج →","TEHRAN ←   KARAJ →"),t("پیچ خطرناک","DANGEROUS CURVE"))
 add_road_sign(Vector3(10,0,-230),t("خروجی بعدی","NEXT EXIT"),t("محدودیت سرعت ۸۰","SPEED LIMIT 80"))
func add_road_sign(p,top,bottom):
 box("SignPost",p+Vector3(0,2,0),Vector3(0.15,4,0.15),Color(0.5,0.5,0.5))
 box("SignBoard",p+Vector3(0,3.5,0),Vector3(5,1.6,0.2),Color(0.02,0.28,0.16))
 var l=Label3D.new(); l.text=top+"\n"+bottom; l.font_size=26; l.pixel_size=0.012; l.position=p+Vector3(-2.3,3.3,0.12); add_child(l)
func car_setup():
 car=CharacterBody3D.new(); car.position=Vector3(0,1,0); add_child(car)
 var shape=CollisionShape3D.new(); var boxshape=BoxShape3D.new(); boxshape.size=Vector3(2,1,4); shape.shape=boxshape; car.add_child(shape)
 var packed=load(CarCatalog.car(0).path)
 if packed is PackedScene:
  var model=packed.instantiate(); model.scale=Vector3.ONE*2.0; car.add_child(model)
 else:
  var body=MeshInstance3D.new(); body.mesh=BoxMesh.new(); car.add_child(body)
 var cam=Camera3D.new(); cam.position=Vector3(0,5,10); cam.rotation_degrees=Vector3(-18,0,0); car.add_child(cam); cam.current=true
func hud_setup():
 var layer=CanvasLayer.new(); add_child(layer)
 hud=Label.new(); hud.position=Vector2(24,18); hud.add_theme_font_size_override("font_size",22); hud.text=t("گردنه البرز — مسیر آزمایشی","ALBORZ PASS — TEST ROUTE"); layer.add_child(hud)
 speed=Label.new(); speed.position=Vector2(24,52); layer.add_child(speed)
 var row=HBoxContainer.new(); row.anchor_top=1; row.anchor_bottom=1; row.offset_top=-92; row.offset_bottom=-18; row.anchor_left=0.1; row.anchor_right=0.9; row.alignment=BoxContainer.ALIGNMENT_CENTER; layer.add_child(row)
 for item in [["◀","left"],["▶","right"],["ترمز","brake"],["گاز","accelerate"],["عقب","reverse"],["نیترو","nitro"],["دریفت","drift"]]:
  var b=Button.new(); b.text=item[0]; b.custom_minimum_size=Vector2(110,64); var action=item[1]; b.button_down.connect(func():Input.action_press(action)); b.button_up.connect(func():Input.action_release(action)); row.add_child(b)
 var menu=Button.new(); menu.text="MENU"; menu.anchor_left=1.0; menu.anchor_right=1.0; menu.offset_left=-112; menu.offset_right=-20; menu.offset_top=18; menu.offset_bottom=62; menu.pressed.connect(func():get_tree().change_scene_to_file("res://scenes/menu.tscn")); layer.add_child(menu)
func _physics_process(delta):
 if car==null:return
 var throttle=Input.get_action_strength("accelerate")-Input.get_action_strength("reverse")
 var braking=Input.get_action_strength("brake")
 var steer=Input.get_action_strength("right")-Input.get_action_strength("left")
 var boost=1.0+0.45*Input.get_action_strength("nitro")
 var grip=0.65 if Input.is_action_pressed("drift") else 1.0
 car.rotate_y(-steer*1.5*delta)
 var forward=-car.global_transform.basis.z
 var target=forward*throttle*24.0*boost
 car.velocity.x=move_toward(car.velocity.x,target.x,20.0*delta)
 car.velocity.z=move_toward(car.velocity.z,target.z,20.0*delta)
 if braking>0.0:
  car.velocity.x=move_toward(car.velocity.x,0.0,32.0*braking*delta)
  car.velocity.z=move_toward(car.velocity.z,0.0,32.0*braking*delta)
 if grip<1.0:
  car.velocity.x=move_toward(car.velocity.x,forward.x*car.velocity.length(),5.0*delta)
  car.velocity.z=move_toward(car.velocity.z,forward.z*car.velocity.length(),5.0*delta)
 car.velocity.y-=22*delta
 car.move_and_slide()
 speed.text=t("سرعت: ","SPEED: ")+str(int(Vector2(car.velocity.x,car.velocity.z).length()*3.6))+" km/h"
