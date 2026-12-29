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
 var d=AcceptDialog.new(); d.title=t("تنظیمات","SETTINGS"); d.dialog_text=t("کلیدها: W گاز، S ترمز، A/D فرمان، X عقب، Shift نیترو و Space دریفت.","Controls: W accelerate, S brake, A/D steer, X reverse, Shift nitro and Space drift."); add_child(d); d.popup_centered()
func map_info():
 var d=AcceptDialog.new(); d.title=t("نقشه فصل اول","SEASON ONE MAP"); d.dialog_text=t("تهران، کرج و محور البرز. نقشه فعلی بلوک‌آوت سه‌بعدی است؛ هندسه دقیق جغرافیایی باید از داده OSM وارد شود.","Tehran, Karaj and Alborz. Current 3D route is a blockout; accurate geography requires importing OSM data."); add_child(d); d.popup_centered()
func story():
 GameManager.start_mode("story")
