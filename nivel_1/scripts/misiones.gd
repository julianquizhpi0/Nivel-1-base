extends RefCounted

# Una misión completada nunca vuelve a estar pendiente.
var recolectar = false
var fabricar = false
var construir = false

func cantidad_completada():
	var total = 0
	if recolectar:
		total += 1
	if fabricar:
		total += 1
	if construir:
		total += 1
	return total

func texto_mision(texto, completada):
	if completada:
		return "[color=#a8d699][s]" + texto + "[/s][/color]"
	return texto
