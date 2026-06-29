extends Camera3D

var player: CharacterBody3D
const OFFSET = Vector3(0, 7, 4)
const SMOOTH_SPEED = 5.0

# Сила сдвига камеры за мышкой (чем больше цифра, тем дальше она уплывает)
const MOUSE_SHIFT_STRENGTH = 2.0

func _ready() -> void:
	player = get_tree().current_scene.find_child("Player", true, false)
	rotation_degrees = Vector3(-45, 0, 0)

func _physics_process(delta: float) -> void:
	if player:
		# 1. Получаем позицию мышки на экране (от -1.0 до 1.0)
		var viewport_size = get_viewport().get_visible_rect().size
		var mouse_pos = get_viewport().get_mouse_position()
		
		var mouse_x_normalized = (mouse_pos.x / viewport_size.x) * 2.0 - 1.0
		var mouse_y_normalized = (mouse_pos.y / viewport_size.y) * 2.0 - 1.0
		
		# Ограничиваем значения, чтобы мышь вне окна не ломала камеру
		mouse_x_normalized = clamp(mouse_x_normalized, -1.0, 1.0)
		mouse_y_normalized = clamp(mouse_y_normalized, -1.0, 1.0)
		
		# 2. Вычисляем смещение от мышки по осям X и Z
		var mouse_offset = Vector3(
			mouse_x_normalized * MOUSE_SHIFT_STRENGTH,
			0,
			mouse_y_normalized * MOUSE_SHIFT_STRENGTH
		)
		
		# 3. Считаем финальную точку (позиция игрока + базовый отступ + сдвиг мыши)
		var target_pos = player.global_position + OFFSET + mouse_offset
		
		# Плавный полет камеры
		global_position = global_position.lerp(target_pos, SMOOTH_SPEED * delta)
