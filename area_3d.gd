extends Area3D

@onready var cooking_camera: Camera3D = $"../CookingCamera"
@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var cooking_label: Label = $CanvasLayer/CookingLabel
@onready var cutlet_mesh: Node3D = $CutletMesh  # Твой 3D стейк

# НАСТРОЙКА УГЛОВ ПРЯМО ИЗ ИНСПЕКТОРА GODOT (Справа)
@export var steak_flat_x: float = 90.0  # Меняй это число (0, 90, -90), чтобы уложить стейк ровно
@export var steak_flat_y: float = 23.0  # Поворот вдоль решетки мангала
@export var steak_flat_z: float = 0.0

var player_inside: bool = false
var current_player: CharacterBody3D = null
var is_cooking: bool = false

# Переменные для мини-игры
var side_a_progress: float = 0.0
var side_b_progress: float = 0.0
var is_side_a: bool = true 
const COOK_SPEED = 25.0 

# Переменные для физики полета стейка (высота Y)
var cutlet_base_y: float = 0.0
var cutlet_jump_velocity: float = 0.0
const GRAVITY: float = -15.0

# Переменные для изолированного вращения
var current_flip_angle: float = 0.0
var target_flip_angle: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	cooking_label.add_theme_font_size_override("font_size", 32)

func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		player_inside = true
		current_player = body

func _on_body_exited(body: Node3D) -> void:
	if body.name == "Player":
		player_inside = false
		current_player = null

func _process(delta: float) -> void:
	if player_inside and not is_cooking and Input.is_action_just_pressed("ui_accept"):
		start_cooking_mini_game()
	elif is_cooking and Input.is_action_just_pressed("ui_cancel"):
		stop_cooking_mini_game()
	
	if is_cooking:
		# 1. Считаем проценты прожарки сторон
		if is_side_a:
			side_a_progress = move_toward(side_a_progress, 100.0, COOK_SPEED * delta)
		else:
			side_b_progress = move_toward(side_b_progress, 100.0, COOK_SPEED * delta)
		
		# --- БЛОК ОПРЕДЕЛЕНИЯ СТАТУСА ---
		var status_a = "[Сырой]"
		if side_a_progress >= 45.0 and side_a_progress < 85.0: 
			status_a = "[Хороший]"
		elif side_a_progress >= 85.0: 
			status_a = "[Идеальный]"

		var status_b = "[Сырой]"
		if side_b_progress >= 45.0 and side_b_progress < 85.0: 
			status_b = "[Хороший]"
		elif side_b_progress >= 85.0: 
			status_b = "[Идеальный]"
		# -------------------------------
		
		# 2. Текст на экране с динамическими статусами
		cooking_label.text = "СТОРОНА А (Мясо): " + str(int(side_a_progress)) + "% " + status_a + "\n" + "СТОРОНА Б (Корочка): " + str(int(side_b_progress)) + "% " + status_b + "\n[ПРОБЕЛ] - ПЕРЕВЕРНУТЬ СТЕЙК | [Q] - ВЫХОД"
		
		# 3. Переворот на Пробел
		if Input.is_action_just_pressed("ui_accept"):
			flip_cutlet()
			
		# 4. Физика прыжка стейка строго ВВЕРХ (ось Y)
		if cutlet_mesh.transform.origin.y > cutlet_base_y or cutlet_jump_velocity > 0:
			cutlet_jump_velocity += GRAVITY * delta
			cutlet_mesh.transform.origin.y += cutlet_jump_velocity * delta
		else:
			cutlet_mesh.transform.origin.y = cutlet_base_y
			cutlet_jump_velocity = 0.0
		
		# 5. МАТЕМАТИЧЕСКИ ЧИСТЫЙ КУВЫРОК
		current_flip_angle = move_toward(current_flip_angle, target_flip_angle, 720.0 * delta)
		cutlet_mesh.rotation_degrees = Vector3(steak_flat_x + current_flip_angle, steak_flat_y, steak_flat_z)

		if side_a_progress >= 100.0 and side_b_progress >= 100.0:
			finish_cooking()

func start_cooking_mini_game() -> void:
	is_cooking = true
	side_a_progress = 0.0
	side_b_progress = 0.0
	is_side_a = true
	
	cutlet_base_y = cutlet_mesh.transform.origin.y
	cutlet_mesh.transform.origin.y = cutlet_base_y
	
	# Сбрасываем кувырок в ноль при старте игры
	current_flip_angle = 0.0
	target_flip_angle = 0.0
	cutlet_mesh.rotation_degrees = Vector3(steak_flat_x, steak_flat_y, steak_flat_z)
	
	cutlet_mesh.visible = true
	canvas_layer.visible = true
	
	if current_player:
		current_player.set_physics_process(false)
		current_player.visible = false
	
	cooking_camera.current = true

func stop_cooking_mini_game() -> void:
	is_cooking = false
	canvas_layer.visible = false
	cutlet_mesh.visible = false
	
	if current_player:
		current_player.set_physics_process(true)
		current_player.visible = true
	
	var main_camera = get_tree().current_scene.find_child("Camera3D", true, false)
	if main_camera:
		main_camera.current = true

func flip_cutlet() -> void:
	is_side_a = !is_side_a
	cutlet_jump_velocity = 4.5
	target_flip_angle += 180.0  # Просто прибавляем 180 градусов к анимации
	print("Стейк ровно перевернулся!")

func finish_cooking() -> void:
	print("Стейк готов!")
	stop_cooking_mini_game()
