extends SceneTree
## Stellt sich an feste Orte und speichert je ein Bild, siehe fotos.sh. L: Name -> Standpunkt, Blickpunkt
func _initialize():
	await process_frame
	root.get_node("Einstellungen").vollbild=false; root.get_node("Einstellungen").stufe=int(OS.get_environment("STUFE")) if OS.has_environment("STUFE") else 1
	change_scene_to_file("res://szenen/raum.tscn"); await process_frame; await process_frame
	var sp=current_scene.get_node("Spieler"); var w=current_scene.get_node("Welt"); w.stunde=float(OS.get_environment("STUNDE")) if OS.has_environment("STUNDE") else 11.0
	var t0=Time.get_ticks_msec()
	while not current_scene.netz_fertig and Time.get_ticks_msec()-t0<60000: await process_frame
	print("Wege nach ",Time.get_ticks_msec()-t0," ms, Gegner ",get_nodes_in_group("gegner").size())
	for g in get_nodes_in_group("gegner"): g.set_physics_process(false)
	sp.hud._wurzel.visible=OS.has_environment("HUD"); sp.set_physics_process(false)
	var L={"kel1":[Vector3(-10,-3.4,6),Vector3(4,-2.6,-2)],"kel2":[Vector3(9,-3.4,-5),Vector3(-4,-2.6,2)],"kel3":[Vector3(-1.4,-3.4,30),Vector3(-1,-2.6,15)],"kelt":[Vector3(-17,0,-5.5),Vector3(-19.4,-1.5,0)],"kelt2":[Vector3(-13,-3.4,1.8),Vector3(-19,-2.4,1.8)],"tow0":[Vector3(15,0,-14),Vector3(19,7,-25.5)],"tow1":[Vector3(20.2,0,-24.4),Vector3(17,3,-27.5)],"tow2":[Vector3(20.8,9.25,-23.6),Vector3(18,10.4,-29)],"tow3":[Vector3(21.5,9.25,-28),Vector3(14,9.5,-19)],"kab0":[Vector3(-12,0,-18),Vector3(-14.5,3,-26)],"kab1":[Vector3(-13.5,2.8,-28.2),Vector3(-2,3.8,-31)],"kab2":[Vector3(3.3,2.8,-32.6),Vector3(-10,3.9,-29.4)],"lou0":[Vector3(2,0,20),Vector3(11,4,26)],"lou1":[Vector3(9,3.6,29.4),Vector3(17,4.4,30)],"lou2":[Vector3(18.6,3.6,31.6),Vector3(4,2.4,18)],"frost2":[Vector3(-22,0,18),Vector3(-42,2,28)],"frost3":[Vector3(28,0,6),Vector3(20,.2,-6)],"frost":[Vector3(15,0,6),Vector3(36,1.2,-5)],"halle":[Vector3(-17,0,11),Vector3(4,1.5,24)],"halle2":[Vector3(1,0,22),Vector3(14,1.6,17)],"zentrale":[Vector3(10,0,25),Vector3(18,1,31)],"laeden":[Vector3(22,0,19),Vector3(38,2,24)],"burger":[Vector3(25,0,20),Vector3(25,1.8,30)],"duty":[Vector3(35,0,27),Vector3(41,0.8,28.5)],"fracht":[Vector3(-22,0,18),Vector3(-42,2,28)],"fracht2":[Vector3(-30,0,31),Vector3(-22,0.8,28)],"container":[Vector3(-39.5,0,33),Vector3(-45,1.2,36)],"gates":[Vector3(15,0,6),Vector3(36,1.2,-5)],"dienst":[Vector3(-14.6,0,7.5),Vector3(-17,1.3,-4)],"funk":[Vector3(-17.8,0,3.2),Vector3(-19.6,0.9,7)],"vorfeld":[Vector3(-15,0,-11),Vector3(-25,2,-22)],"vorfeld2":[Vector3(38,0,-14),Vector3(24,1.5,-34)],"hangar":[Vector3(-28,0,-21),Vector3(-40,2,-31)],"hangar2":[Vector3(-49,0,-24),Vector3(-37,1.8,-31)],"winter":[Vector3(45,0,-37.5),Vector3(37,1,-43)],"winter2":[Vector3(36,0,-30),Vector3(40,2,-37)],"autos":[Vector3(20,0,-19),Vector3(12,0.8,-14)],"anfang2":[Vector3(9,0,-3),Vector3(-12.5,1,6)],"anfang":[Vector3(-8.6,0,6.6),Vector3(4,1.2,-4)],"tor":[Vector3(3,0,4),Vector3(0,1.6,9)]}
	var nur=OS.get_environment("NUR").split(",") if OS.has_environment("NUR") else L.keys()
	for n in nur:
		sp.inventar.hinzu(&"lampe"); sp.lampe.visible = n.begins_with("kel")
		if n.begins_with("frost"): w.stunde=24*3+11.0
		var v=L[n][0]; sp.global_position=v+Vector3(0,.02,0); sp.reset_physics_interpolation(); var d=L[n][1]-(v+Vector3(0,1.68,0)); sp._blick=Vector2(atan2(-d.x,-d.z),atan2(d.y,Vector2(d.x,d.z).length()))
		for i in (25 if n.begins_with("frost") else 14): await process_frame
		root.get_texture().get_image().save_jpg("res://bau/fotos/%s.jpg"%n,0.85)
		print(n," ",w.ort(v)[0]," Zeichenrufe ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," Dreiecke ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	quit()
