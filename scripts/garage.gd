extends Control

const CAR_CATALOG = preload("res://scripts/car_catalog.gd")
var idx=0
var lang="fa"
var model:Node3D
var info:Label
func _ready():
 var c=ConfigFile.new()
 if c.load("user://rop.cfg")==OK: lang=str(c.get_value("ui","lang","fa"))
 make_ui(); show_car()
func t(fa,en): return fa if lang=="fa" else en
func make_ui():
 var bg=ColorRect.new(); bg.color=Color(0.018,0.03,0.05); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(bg)
 var row=HBoxContainer.new(); row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(row)
 var panel=VBoxContainer.new(); panel.custom_minimum_size=Vector2(300,0); row.add_child(panel)
 var title=Label.new(); title.text=t("گاراژ خودروها","VEHICLE GARAGE"); title.add_theme_font_size_override("font_size",26); panel.add_child(title)
 info=Label.new(); info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; panel.add_child(info)
 var prev=Button.new(); prev.text=t("خودروی قبلی","PREVIOUS"); prev.pressed.connect(previous); panel.add_child(prev)
 var next=Button.new(); next.text=t("خودروی بعدی","NEXT"); next.pressed.connect(following); panel.add_child(next)
 var tune=Label.new(); tune.text=t("تیونینگ نمایشی","TUNING PREVIEW"); panel.add_child(tune)
 var engine=HSlider.new(); engine.min_value=0.8; engine.max_value=1.25; engine.value=1.0; engine.value_changed.connect(func(value): model.scale=Vector3.ONE*2.0*value); panel.add_child(engine)
 var credits=Label.new(); credits.text=t("اعتبار: ","CREDITS: ")+"%d" % GameManager.credits; panel.add_child(credits)
 var unlock=Button.new(); unlock.text=t("خرید / انتخاب خودرو","BUY / SELECT VEHICLE"); unlock.pressed.connect(func():
  if GameManager.buy_or_select(idx):
   credits.text=t("اعتبار: ","CREDITS: ")+"%d" % GameManager.credits
   show_car()
  else:
   info.text += "\n"+t("اعتبار کافی نیست.","NOT ENOUGH CREDITS.")
 ); panel.add_child(unlock)
 var back=Button.new(); back.text=t("بازگشت","BACK"); back.pressed.connect(func():get_tree().change_scene_to_file("res://scenes/menu.tscn")); panel.add_child(back)
 var sub=SubViewportContainer.new(); sub.size_flags_horizontal=Control.SIZE_EXPAND_FILL; sub.size_flags_vertical=Control.SIZE_EXPAND_FILL; row.add_child(sub)
 var vp=SubViewport.new(); vp.size=Vector2i(900,650); vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS; sub.add_child(vp)
 var world=Node3D.new(); vp.add_child(world)
 var cam=Camera3D.new(); cam.position=Vector3(3,2.4,5); world.add_child(cam); cam.look_at(Vector3.ZERO)
 var light=DirectionalLight3D.new(); light.rotation_degrees=Vector3(-45,-25,0); world.add_child(light)
 var floor=MeshInstance3D.new(); floor.mesh=PlaneMesh.new(); floor.position.y=-0.6; world.add_child(floor)
 model=Node3D.new(); world.add_child(model)
func show_car():
 for n in model.get_children(): n.queue_free()
 var car=CAR_CATALOG.car(idx)
 info.text=t(car.fa,car.en)+"\n"+t("کلاس: ","CLASS: ")+t(car.class_fa,car.class_en)+"\n"+t("قدرت هدف: ","TARGET POWER: ")+str(car.power)+" HP\n"+t("وزن هدف: ","TARGET MASS: ")+str(car.mass)+" kg"
 if ResourceLoader.exists(car.path):
  var packed:Resource=load(car.path)
  if packed is PackedScene:
   var instance=packed.instantiate(); model.add_child(instance); instance.scale=Vector3.ONE*2.0
   return
 info.text += "\n"+t("مدل سه‌بعدی این خودرو هنوز به کاتالوگ متصل نشده است.","3D model is not mapped for this vehicle yet.")
func previous(): idx=posmod(idx-1,CAR_CATALOG.CARS.size()); show_car()
func following(): idx=posmod(idx+1,CAR_CATALOG.CARS.size()); show_car()
