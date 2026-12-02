extends Control

func _ready():
	$Datos.text = "Herramientas: " + str(Progreso.herramientas) + "\nExperiencia: " + str(Progreso.experiencia) + "\nPiedras colocadas: " + str(Progreso.piedras_colocadas) + "\nConstrucción: " + str(Progreso.construccion) + "%" + "\nAlimentos: " + str(Progreso.comida)
	$Volver.pressed.connect(volver)

func volver():
	get_tree().change_scene_to_file("res://nivel_1/escenas/nivel_1.tscn")
