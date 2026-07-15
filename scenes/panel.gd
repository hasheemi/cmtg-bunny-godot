@tool
extends EditorScript

func _run():
	# 1. Get the current scene tree running inside the editor
	var root = get_scene()
	
	# 2. Find your parent "Panel" node (Change "Panel" if yours has a different name)
	var panel_node = root.find_child("Panel", true, false)
	
	if panel_node:
		var index = 1
		for child in panel_node.get_children():
			if child is ColorRect:
				child.name = "Tile_" + str(index)
				index += 1
		print("Successfully renamed ", index - 1, " tiles!")
	else:
		print("Could not find a node named 'Panel' in the active scene!")
