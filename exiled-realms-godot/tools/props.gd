extends SceneTree
func _init():
	for c in ["Terrain3D", "Terrain3DMaterial", "Terrain3DInstancer", "Terrain3DCollision", "LimboHSM", "LimboState"]:
		print(c, ": ", ClassDB.class_get_property_list(c, true).map(func(p): return p.name)); print("   ", ClassDB.class_get_method_list(c, true).map(func(p): return p.name))
	quit()
