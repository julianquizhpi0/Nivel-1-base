extends Node

# Conserva los datos cuando cambia la escena; no guarda en disco.
var herramientas = []
var vida = 100
var energia = 100
var experiencia = 0
var piedras_colocadas = 0
var construccion = 0
var comida = 0

func reiniciar():
	herramientas = []
	vida = 100
	energia = 100
	experiencia = 0
	piedras_colocadas = 0
	construccion = 0
	comida = 0
