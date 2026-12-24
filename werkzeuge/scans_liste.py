# Welche Scans wofuer. Modelle: ph = Name bei Poly Haven, nur/ohne = Teile (regulaerer Ausdruck), dreh = Grad um x, y, z (Blender),
# gr = Massstab (Zahl oder je Achse), auf = Bezugspunkt "boden" (Mitte unten), "roh" (wie geliefert) oder ein Teil, dessen Mitte nach pos kommt
MODELLE = {
    # Waffen: Griff im Ursprung, Lauf nach +y, Klingen nach +z
    "waffe_pistole": dict(ph="service_pistol", nur=r"_a($|_)", ohne="bullet|magazine", dreh=(0, 0, 90), gr=1.0, auf="trigger", pos=(0, .040, .010), tris=9000, tex=1024),
    "waffe_jagdgewehr": dict(ph="bolt_action_rifle_7_62", ohne="bullet", dreh=(0, 0, 90), gr=1.0, auf="trigger", pos=(0, .042, -.006), tris=12000, tex=1024),
    "waffe_brechstange": dict(ph="crowbar_01", gr=1.35, auf="roh", pos=(0, 0, .12), dreh=(0, 0, 180), tris=2300, tex=1024),
    "waffe_feueraxt": dict(ph="wooden_axe_03", gr=1.2, auf="roh", pos=(0, 0, 0), dreh=(0, 0, 180), tris=3800, tex=1024),
    "waffe_messer": dict(ph="fish_knife", gr=1.35, auf="roh", pos=(0, 0, .09), tris=2700, tex=1024),
    "waffe_bratpfanne": dict(ph="brass_pan_01", gr=1.25, auf="roh", dreh=(-90, 0, 0), pos=(0, 0, .32), tris=3000, tex=1024),
    "waffe_machete": dict(ph="machete", gr=1.0, auf="roh", dreh=(0, 0, 180), pos=(0, 0, .11), tris=3000, tex=1024),
    "waffe_baseballschlaeger": dict(ph="baseball_bat", gr=1.0, auf="roh", pos=(0, 0, .06), tris=2600, tex=1024),
    "waffe_beil": dict(ph="hatchet", gr=1.45, auf="roh", dreh=(0, 0, 180), pos=(0, 0, 0), tris=4000, tex=1024),
    "waffe_vorschlaghammer": dict(ph="sledgehammer_01", gr=.95, auf="roh", dreh=(0, 0, 90), pos=(0, 0, .42), tris=2600, tex=1024),
    "waffe_rohrzange": dict(ph="pipe_wrench", gr=1.25, auf="roh", dreh=(0, 0, 90), pos=(0, 0, .15), tris=4000, tex=1024),
    "waffe_katana": dict(ph="antique_katana_01", gr=1.0, auf="roh", dreh=(0, 0, 135), pos=(0, 0, .12), tris=5000, tex=1024),
    # Beute
    "beute_dose": dict(ph="long_life_food", nur="beans", tris=900), "beute_verband": dict(ph="medical_box", gr=.42, tris=1800), "beute_lampe": dict(ph="pastic_torch_6v", gr=.9, dreh=(0, 0, 180), tris=2000),
    "beute_feuerzeug": dict(ph="vintage_lighter", gr=1.0, tris=1500), "beute_buch": dict(ph="book_encyclopedia_set_01", nur="book01$", dreh=(0, 90, 0), tris=1200), "beute_munition": dict(ph="ammo_box", gr=.55, tris=1800),
    "beute_kanister": dict(ph="metal_jerrycan_green", gr=.9, dreh=(0, 0, 90), tris=2600), "beute_enteiser": dict(ph="plastic_jerrycan", gr=.95, tris=1800), "beute_hydraulik": dict(ph="oil_tin", gr=1.1, tris=1200),
    "beute_thermoskanne": dict(ph="modified_thermos", tris=2000), "beute_handschuhe": dict(ph="garden_gloves_01", tris=2200), "beute_fernglas": dict(ph="binoculars", ohne="strap", tris=3000), "beute_stiefel": dict(ph="rubber_boots", nur="boots_(l|r)$", tris=3000),
    "beute_gas": dict(ph="propane_tank", gr=.75, tris=2000), "beute_spray": dict(ph="lubricant_spray", gr=1.2, tris=1500), "beute_bolzenschneider": dict(ph="bolt_cutters_01", dreh=(90, 0, 0), gr=.8, tris=2500), "beute_klebeband_neu": dict(ph="medical_tape", gr=2.6, tris=600),
    # Einrichtung, die Spielobjekte darstellt
    "schreibtisch": dict(ph="metal_office_desk", gr=(.80, .80, .96), tris=3500, tex=1024, dazu=[dict(ph="classic_laptop", gr=.75, pos=(-.35, .06, .755), dreh=(0, 0, 12), tris=1800, tex=1024)]),
    "papierkorb": dict(ph="metal_trash_can", nur=r"^metal_trash_can(_handle.*)?$", gr=(.78, .78, .92), tris=2500), "generator": dict(ph="portable_generator", gr=1.7, tris=7000, tex=1024),
    "funkgeraet": dict(ph="vintage_radio_transceiver", gr=1.0, tris=8000, tex=1024), "feuertonne": dict(ph="barrel_stove", gr=1.0, tris=4000, tex=1024),
    "kiste_holz": dict(ph="wooden_military_crate", gr=1.1, tris=5000, tex=1024, deckel="lid"),
}
D = lambda ph, **k: dict(ph=ph, **k)
DEKO = {"d_" + k: v for k, v in {
    "auto": D("covered_car", tris=6000, tex=1024), "betonsperre": D("concrete_road_barrier_02", gr=1.15, tris=2500, tex=1024), "karton": D("cardboard_box_01", gr=1.15, tris=1500, tex=1024), "stapelkiste": D("plastic_crate_02", tris=2000),
    "muellsack": D("trashbag", tris=1500), "reifen": D("old_tyre", dreh=(90, 0, 0), tris=1000), "fass_blau": D("barrel_03", tris=1473, tex=1024), "tonne_blau": D("Barrel_02", tris=1500), "gasflasche": D("small_lpg_tank", tris=2500), "sackkarre": D("hand_truck", tris=4000),
    "fernseher": D("Television_01", tris=1900), "radio": D("boombox", tris=3500), "kamera": D("security_camera_02", auf="roh", tris=3000), "uhr": D("wall_clock", auf="roh", tris=1500), "schild_nass": D("WetFloorSign_01", tris=228), "wagen": D("industrial_storage_cart", tris=5000, tex=1024),
    "sofa": D("sofa_02", tris=2700, tex=1024), "kissen": D("throw_pillows_01", gr=.8, tris=1500), "hocker": D("metal_stool_01", tris=2500), "registrierkasse": D("CashRegister_01", gr=.8, tris=3500), "dart": D("dartboard", auf="roh", tris=1500), "feuermelder": D("fire_alarm", auf="roh", gr=1.4, tris=1000),
    "schaltkasten": D("utility_box_01", tris=2500, tex=1024), "klima": D("exterior_aircon_unit", nur="rusted", auf="mitte", tris=4000), "lampe": D("hanging_industrial_lamp", auf="roh", tris=3500), "tafel": D("standing_chalkboard_01", tris=1200, tex=1024),
    "werkzeugschrank": D("metal_tool_chest", tris=5000, tex=1024), "behaelter": D("plastic_container", tris=1500), "zement": D("cement_bag", tris=844), "schrank": D("painted_wooden_cabinet", tris=2000, tex=1024), "rack": D("worn_metal_rack", tris=2500, tex=1024),
    "suchgeraet": D("metal_detector", tris=3000), "weste": D("life_jacket", dreh=(90, 0, 0), tris=2500), "klemmbrett": D("clipboard", tris=1200), "wein": D("wine_bottles_01", tris=4000), "konserven": D("long_life_food", tris=3000), "eimer": D("drain_cleaner", tris=1200), "muetze_gas": D("old_gas_mask", nur="mask", tris=3500),
}.items()}
FLAECHEN = {
    "boden": dict(ph="granite_tile_03", res="2k", grau=.46, kontrast=1.0), "wand": dict(ph="concrete_wall_007", res="2k", grau=.62, kontrast=1.25), "lack": dict(ph="green_metal_rust", grau=.80, kontrast=.9), "bretter": dict(ph="weathered_planks", hell=1.0),
    "holz": dict(ph="plywood", hell=1.1), "stoff": dict(ph="rough_linen", grau=.80), "leder": dict(ph="brown_leather", grau=.72), "tonne": dict(ph="rusty_metal_04"), "beton": dict(ph="concrete_floor_worn_001", grau=.62, res="2k"), "wellblech": dict(ph="container_side", grau=.72, kontrast=2.0),
}
