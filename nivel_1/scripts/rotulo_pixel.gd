@tool
extends Label

# Letras dibujadas como sprites, no dependen de fuentes instaladas.
const ATLAS = preload("res://nivel_1/assets/ui/letras_pixel.png")
const CARACTERES = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 /:!¡-%?·ÁÉÍÓÚÑÜ"
@export var escala_pixel = 2
@export var tinta = Color("f4d698")

func _draw():
	var frase = text.to_upper()
	var escala = float(escala_pixel)
	var ancho = frase.length() * 6 * escala
	# Ajusta los títulos largos al panel sin cortar letras.
	if ancho > size.x and frase.length() > 0:
		escala = maxf(1.0, floorf(size.x / (frase.length() * 6)))
		ancho = frase.length() * 6 * escala
	var inicio = 0.0
	if horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
		inicio = floorf((size.x - ancho) / 2)
	var alto = floorf((size.y - 10 * escala) / 2)
	for i in range(frase.length()):
		var indice = CARACTERES.find(frase[i])
		if indice == -1:
			indice = CARACTERES.find("?")
		var recorte = Rect2(indice * 6, 0, 6, 10)
		var destino = Rect2(inicio + i * 6 * escala, alto, 6 * escala, 10 * escala)
		draw_texture_rect_region(ATLAS, Rect2(destino.position + Vector2(1, 2), destino.size), recorte, Color("37261d"))
		draw_texture_rect_region(ATLAS, destino, recorte, tinta)
