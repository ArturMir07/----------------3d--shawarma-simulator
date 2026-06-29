extends Node3D

func _ready() -> void:
	# Этот код сам найдет все ваши блоки травы при старте игры
	# и автоматически сделает их твердыми для Мелстрой-кота
	for child in get_children():
		if child is MeshInstance3D:
			child.create_trimesh_collision()
