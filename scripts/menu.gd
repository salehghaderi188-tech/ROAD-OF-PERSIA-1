extends Control
var lang="fa"
func _ready():
 var c=ConfigFile.new()
 if c.load("user://rop.cfg")==OK: lang=str(c.get_value("ui","lang","fa"))
 build()
func t(fa,en): return fa if lang=="fa" else en
func label(box,text,size,color):
 var l=Label.new(); l.text=text; l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; l.add_theme_font_size_override("font_size",size); l.add_theme_color_override("font_color",color); box.add_child(l)
func build():
 for n in get_children(): n.queue_free()
 var bg=ColorRect.new(); bg.color=Color(0.01,0.02,0.035); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(bg)
 var scroll=ScrollContainer.new(); scroll.name="MenuScroll"; scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); scroll.offset_left=20; scroll.offset_top=12; scroll.offset_right=-20; scroll.offset_bottom=-12; scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; add_child(scroll)
 var center=CenterContainer.new(); center.size_flags_horizontal=Control.SIZE_EXPAND_FILL; center.size_flags_vertical=Control.SIZE_EXPAND_FILL; scroll.add_child(center)
 var v=VBoxContainer.new(); v.custom_minimum_size=Vector2(540,0); v.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; v.add_theme_constant_override("separation",10); center.add_child(v)
 var langbtn=Button.new(); langbtn.text="EN" if lang=="fa" else "فا"; langbtn.pressed.connect(toggle_lang); v.add_child(langbtn)
 label(v,"R-YUZ.GAME  |  PRESENTS",17,Color(0.95,0.55,0.28))
 label(v,"ROAD OF PERSIA",44,Color.WHITE)
 label(v,t("جاده‌های پارس — نبض آسفالت","ROADS OF PERSIA — THE PULSE OF ASPHALT"),21,Color(0.88,0.9,0.94))
 label(v,"DIFFERENT ROADS. ONE DESTINATION.",13,Color(0.58,0.68,0.78))
 add_button(v,t("دو زمانی — ثبت رکورد","TIME TRIAL — SET A RECORD"),func():GameManager.start_mode("time_trial"))
 add_button(v,t("اسپرینت البرز","ALBORZ SPRINT"),func():GameManager.start_mode("sprint"))
 add_button(v,t("نبرد دریفت","DRIFT BATTLE"),func():GameManager.start_mode("drift"))
 add_button(v,t("رانندگی آزاد با ترافیک","FREE TRAFFIC RUN"),func():GameManager.start_mode("traffic"))
 add_button(v,t("چالش گروهی رانندگان","CREW SHOWDOWN"),func():GameManager.start_mode("crew"))
 add_button(v,t("تعقیب‌وگریز پلیس","POLICE PURSUIT"),func():GameManager.start_mode("pursuit"))
 add_button(v,t("شکار امتیاز چک‌پوینت","CHECKPOINT SCORE"),func():GameManager.start_mode("checkpoint"))
 add_button(v,t("گاراژ سه‌بعدی و تیونینگ","3D GARAGE & TUNING"),garage)
 add_button(v,t("تنظیمات","SETTINGS"),settings)
 add_button(v,t("راهنمای نقشه","MAP GUIDE"),map_info)
 add_button(v,t("حالت داستانی","STORY MODE"),story)
 add_button(v,t("خروج","EXIT"),func():get_tree().quit())
 label(v,t("نسخه آزمایشی 0.13 — ویژه بررسی","TEST BUILD 0.13 — PLAYTEST"),12,Color.GRAY)
func add_button(v,txt,cb):
 var b=Button.new(); b.text=txt; b.custom_minimum_size.y=48; b.pressed.connect(cb); v.add_child(b)
func toggle_lang():
 lang="en" if lang=="fa" else "fa"; var c=ConfigFile.new(); c.set_value("ui","lang",lang); c.save("user://rop.cfg"); build()
 GameManager.language=lang
func drive(): get_tree().change_scene_to_file("res://scenes/main.tscn")
func garage(): get_tree().change_scene_to_file("res://scenes/garage.tscn")
func settings():
 var overlay=Control.new(); overlay.name="SettingsOverlay"; overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(overlay)
 var shade=ColorRect.new(); shade.color=Color(0,0,0,0.82); shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); overlay.add_child(shade)
 var center=CenterContainer.new(); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); overlay.add_child(center)
 var panel=PanelContainer.new(); panel.custom_minimum_size=Vector2(520,0); center.add_child(panel)
 var scroll=ScrollContainer.new(); scroll.custom_minimum_size=Vector2(520,500); scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; panel.add_child(scroll)
 var content=VBoxContainer.new(); content.add_theme_constant_override("separation",10); scroll.add_child(content)
 var title=Label.new(); title.text=t("تنظیمات موبایل و بازی","MOBILE & GAME SETTINGS"); title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; title.add_theme_font_size_override("font_size",24); content.add_child(title)
 add_setting_label(content,t("روش فرمان","STEERING CONTROL"))
 var controls=OptionButton.new(); controls.add_item(t("دکمه‌های لمسی","TOUCH BUTTONS")); controls.add_item(t("فرمان لمسی","ON-SCREEN WHEEL")); controls.add_item(t("ژیروسکوپ / شیب دستگاه","GYRO / DEVICE TILT")); controls.select(maxi(["touch","wheel","tilt"].find(GameManager.control_mode),0)); content.add_child(controls)
 controls.item_selected.connect(func(index): GameManager.control_mode=["touch","wheel","tilt"][index]; GameManager.save_profile())
 add_setting_label(content,t("حساسیت ژیروسکوپ","GYRO SENSITIVITY"))
 var sensitivity=HSlider.new(); sensitivity.min_value=0.5; sensitivity.max_value=2.0; sensitivity.step=0.05; sensitivity.value=GameManager.gyro_sensitivity; content.add_child(sensitivity)
 sensitivity.value_changed.connect(func(value): GameManager.gyro_sensitivity=value)
 sensitivity.drag_ended.connect(func(_changed): GameManager.save_profile())
 var calibrate=Button.new(); calibrate.text=t("تنظیم مرکز ژیروسکوپ","CALIBRATE TILT CENTER"); content.add_child(calibrate)
 calibrate.pressed.connect(func():
  var gravity=Input.get_gravity()
  if gravity.length()>6.0:
   GameManager.gyro_center_x=gravity.x
   GameManager.save_profile()
   calibrate.text=t("مرکز ثبت شد؛ گوشی را ثابت نگه دار","CENTER SAVED — HOLD STEADY")
  else:
   calibrate.text=t("حسگر در این دستگاه در دسترس نیست","SENSOR UNAVAILABLE ON THIS DEVICE")
 )
 add_setting_label(content,t("حالت دوربین","CAMERA MODE"))
 var cameras=OptionButton.new(); cameras.add_item(t("تعقیب از پشت","CHASE")); cameras.add_item(t("کاپوت","HOOD")); cameras.add_item(t("کابین آزمایشی","COCKPIT PROTOTYPE")); cameras.select(maxi(["chase","hood","cockpit"].find(GameManager.camera_mode),0)); content.add_child(cameras)
 cameras.item_selected.connect(func(index): GameManager.camera_mode=["chase","hood","cockpit"][index]; GameManager.save_profile())
 add_setting_label(content,t("کیفیت گرافیک / باتری","GRAPHICS / BATTERY PRESET"))
 var quality=OptionButton.new(); quality.add_item(t("کم — دستگاه‌های اقتصادی","LOW — ENTRY DEVICES")); quality.add_item(t("استاندارد","STANDARD")); quality.add_item(t("بالا — دستگاه‌های قوی","HIGH — PREMIUM")); quality.select(maxi(["low","standard","high"].find(GameManager.graphics_quality),1)); content.add_child(quality)
 quality.item_selected.connect(func(index): GameManager.graphics_quality=["low","standard","high"][index]; GameManager.save_profile())
 var diagnostics=Label.new(); diagnostics.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; diagnostics.text=t("سیستم: ","DEVICE: ")+OS.get_name()+"\n"+t("حسگر شیب: ","TILT SENSOR: ")+("OK" if Input.get_gravity().length()>6.0 else t("در دسترس نیست؛ دکمه لمسی جایگزین است","UNAVAILABLE; TOUCH FALLBACK ACTIVE")); content.add_child(diagnostics)
 var close=Button.new(); close.text=t("بستن","CLOSE"); close.pressed.connect(func(): overlay.queue_free()); content.add_child(close)
func add_setting_label(parent,text):
 var row=Label.new(); row.text=text; row.add_theme_font_size_override("font_size",16); parent.add_child(row)
func map_info():
 var d=AcceptDialog.new(); d.title=t("نقشه فصل اول","SEASON ONE MAP"); d.dialog_text=t("تهران، کرج و محور البرز. نقشه فعلی بلوک‌آوت سه‌بعدی است؛ هندسه دقیق جغرافیایی باید از داده OSM وارد شود.","Tehran, Karaj and Alborz. Current 3D route is a blockout; accurate geography requires importing OSM data."); add_child(d); d.popup_centered()
func story():
 GameManager.start_mode("story")
