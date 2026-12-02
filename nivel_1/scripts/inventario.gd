extends RefCounted

# Diccionario de materiales y lista de herramientas.
var materiales = {"madera": 0, "piedra": 0, "cuerda": 0}
var herramientas = []
var recetas = {
	"pico": {"madera": 2, "piedra": 3, "cuerda": 0},
	"hacha": {"madera": 2, "piedra": 2, "cuerda": 0},
	"espada": {"madera": 2, "piedra": 1, "cuerda": 2}
}

func agregar(material, cantidad):
	materiales[material] += cantidad

func puede_fabricar(herramienta):
	if herramienta in herramientas:
		return false
	for material in recetas[herramienta]:
		if materiales[material] < recetas[herramienta][material]:
			return false
	return true

func fabricar(herramienta):
	if not puede_fabricar(herramienta):
		return false
	for material in recetas[herramienta]:
		materiales[material] -= recetas[herramienta][material]
	herramientas.append(herramienta)
	return true
