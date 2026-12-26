extends Control
func _ready():
	for i in 30: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://shot_blank.png"); print("blank done ", RenderingServer.get_video_adapter_name())
