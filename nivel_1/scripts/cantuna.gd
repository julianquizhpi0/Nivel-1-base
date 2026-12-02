extends CharacterBody2D

# Valores modificables desde el Inspector de Godot.
@export var velocidad = 125.0
var bloqueado = false
var cargando = false
var fila = 0
var tiempo_animacion = 0.0
@onready var dibujo = $Sprite2D

func _physics_process(delta):
	if bloqueado:
		velocity = Vector2.ZERO
		dibujo.frame = fila * 3
		return
	var direccion = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_physical_key_pressed(KEY_W):
		direccion.y -= 1
	if Input.is_physical_key_pressed(KEY_S):
		direccion.y += 1
	if Input.is_physical_key_pressed(KEY_A):
		direccion.x -= 1
	if Input.is_physical_key_pressed(KEY_D):
		direccion.x += 1
	direccion = direccion.limit_length(1.0)
	var rapidez = velocidad
	if cargando:
		rapidez *= 0.65
	velocity = direccion * rapidez
	move_and_slide()
	position.x = clampf(position.x, 18, 1422)
	position.y = clampf(position.y, 46, 900)
	# Las filas de la hoja de sprites corresponden a abajo, izquierda, derecha y arriba.
	if direccion != Vector2.ZERO:
		if abs(direccion.x) > abs(direccion.y):
			if direccion.x < 0:
				fila = 1
			else:
				fila = 2
		elif direccion.y < 0:
			fila = 3
		else:
			fila = 0
		tiempo_animacion += delta
		dibujo.frame = fila * 3 + 1 + int(tiempo_animacion * 7) % 2
	else:
		dibujo.frame = fila * 3
	$Carga.visible = cargando
