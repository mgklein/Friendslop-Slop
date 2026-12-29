extends Node3D


func interact():
	Global.update_mission_status(true)
	print("mission complete")
	self.queue_free()
