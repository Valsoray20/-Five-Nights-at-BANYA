#nonitor
extends StaticBody3D


@export var camera_manager: CanvasLayer 

func interact():

	camera_manager.toggle_monitor()
