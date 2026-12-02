extends Node2D

# Este script conecta el mapa, el inventario y la interfaz del nivel 1.
const Inventario = preload("res://nivel_1/scripts/inventario.gd")
const Misiones = preload("res://nivel_1/scripts/misiones.gd")
var inventario = Inventario.new()
var misiones = Misiones.new()
var vida = 100
var energia = 100
var experiencia = 0
var golpes = 0
var piedras_extraidas = 0
var piedras_colocadas = 0
var construccion = 0
var herramienta = "ninguna"
var modal = false
var terminado = false
var cerca = null
var tiempo_golpe = 0.0
var modo_aviso = "inicio"
# Estado de las nuevas tareas y minijuegos.
var encargo_flores = false
var flores = 0
var cuerdas_entregadas = false
var comida = 0
var golpes_tronco = 0
var golpes_espada = 0
var tronco_cortado = false
var herramienta_en_forja = ""
var golpes_forja = 0
var meta_forja = 3
var aguja = 0.0
var direccion_aguja = 1.0
var letras = 0.0
var mensaje_tiempo = 0.0
var boton_aviso = ""
var sombra_vista = false


@onready var jugador = $Mapa/Cantuna
@onready var ui = $Interfaz/Pantalla
@onready var panel = $Interfaz/Pantalla/Fabricacion
@onready var aviso = $Interfaz/Pantalla/Aviso
@onready var precision = $Interfaz/Pantalla/Precision
@onready var colocacion = $Interfaz/Pantalla/Colocacion

func _ready():
	Progreso.reiniciar()
	panel.hide()
	aviso.hide()
	ui.get_node("Fabricacion/Pico").pressed.connect(fabricar_pico)
	ui.get_node("Fabricacion/Hacha").pressed.connect(fabricar_hacha)
	ui.get_node("Fabricacion/Espada").pressed.connect(fabricar_espada)
	ui.get_node("Fabricacion/Cerrar").pressed.connect(cerrar_panel)
	ui.get_node("Aviso/Continuar").pressed.connect(cerrar_aviso)
	precision.get_node("Golpear").pressed.connect(golpear_forja)
	precision.get_node("Volver").pressed.connect(volver_taller)
	colocacion.get_node("Izquierda").pressed.connect(elegir_hueco.bind(0))
	colocacion.get_node("Derecha").pressed.connect(elegir_hueco.bind(2))
	colocacion.get_node("Centro").pressed.connect(elegir_hueco.bind(1))
	colocacion.get_node("Volver").pressed.connect(cerrar_colocacion)
	actualizar_interfaz()
	mostrar_aviso("EL CONSTRUCTOR", "Quito colonial, al atardecer. El atrio de San Francisco necesita tus manos.\n\nHabla con Doña Rosa, recoge madera y piedra, fabrica tus herramientas y coloca tres piedras en el atrio. Sigue las misiones del panel derecho. Puedes descansar con Rosa o comer con 4.", "Comenzar", "inicio")

func _process(delta):
	if tiempo_golpe > 0:
		tiempo_golpe -= delta
	if mensaje_tiempo > 0:
		mensaje_tiempo -= delta
		ui.get_node("Mensaje").modulate.a = clampf(mensaje_tiempo, 0.45, 1.0)
	if aviso.visible:
		# La frase aparece letra por letra. El botón permite saltar el efecto.
		letras += delta * 55
		var texto = aviso.get_node("Texto")
		texto.visible_characters = min(int(letras), texto.text.length())
		if letras >= texto.text.length():
			aviso.get_node("Continuar").text = boton_aviso
	if precision.visible:
		# El indicador rebota automáticamente entre los extremos.
		aguja += delta * (0.50 + meta_forja * 0.035) * direccion_aguja
		if aguja >= 1.0:
			aguja = 1.0
			direccion_aguja = -1.0
		elif aguja <= 0.0:
			aguja = 0.0
			direccion_aguja = 1.0
		precision.get_node("Pista/Aguja").position.x = aguja * 455.0
	if modal or terminado:
		return
	if $Mapa/Sombra.visible and jugador.position.distance_to($Mapa/Sombra.position) < 85:
		$Mapa/Sombra.hide()
		sombra_vista = true
		mensaje("Una sombra desaparece entre los árboles...")
	cerca = buscar_objeto()
	if cerca == null:
		ui.get_node("Indicacion").text = "WASD / flechas · E interactuar · 1/2/3 herramientas · 4 comer"
	else:
		ui.get_node("Indicacion").text = "[E] " + str(cerca.get_meta("nombre"))
		if cerca.get_meta("tipo") in ["roca", "tronco", "muneco"]:
			ui.get_node("Indicacion").text = "[Espacio / E] " + str(cerca.get_meta("nombre"))

func _unhandled_key_input(event):
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if modal:
		if precision.visible:
			if event.keycode == KEY_SPACE:
				golpear_forja()
			elif event.keycode == KEY_ESCAPE:
				volver_taller()
		elif event.keycode == KEY_ESCAPE and panel.visible:
			cerrar_panel()
		elif event.keycode == KEY_ESCAPE and colocacion.visible:
			cerrar_colocacion()
		elif event.keycode in [KEY_ENTER, KEY_KP_ENTER] and aviso.visible:
			cerrar_aviso()
		return
	if terminado:
		return
	if event.keycode == KEY_E or event.keycode == KEY_SPACE:
		interactuar()
	elif event.keycode == KEY_1:
		equipar("pico")
	elif event.keycode == KEY_2:
		equipar("hacha")
	elif event.keycode == KEY_3:
		equipar("espada")
	elif event.keycode == KEY_4:
		comer()

func buscar_objeto():
	var resultado = null
	var distancia_minima = 65.0
	for objeto in get_tree().get_nodes_in_group("interactuable"):
		if not objeto.visible:
			continue
		var distancia = jugador.global_position.distance_to(objeto.global_position)
		if distancia < distancia_minima:
			distancia_minima = distancia
			resultado = objeto
	return resultado

func interactuar():
	var objeto = buscar_objeto()
	if objeto == null:
		return
	var tipo = objeto.get_meta("tipo")
	if tipo in ["madera", "piedra"]:
		recoger(objeto, tipo)
	elif tipo == "flor":
		flores += 1
		objeto.hide()
		mensaje("Flor recogida: %d/3. Vuelve con Rosa." % flores)
		actualizar_interfaz()
	elif tipo == "mesa":
		if misiones.recolectar:
			abrir_panel()
		else:
			mensaje("Primero reúne todos los materiales.")
	elif tipo == "roca":
		picar_roca(objeto)
	elif tipo == "tronco":
		cortar_tronco(objeto)
	elif tipo == "muneco":
		entrenar(objeto)
	elif tipo == "atrio":
		colocar_piedra()
	elif tipo == "florista":
		hablar_rosa()
	elif tipo == "cofre":
		comida += 1
		objeto.hide()
		mensaje("¡Cofre secreto! Encontraste un alimento.")
		actualizar_interfaz()

func recoger(objeto, material):
	var cantidad = objeto.get_meta("cantidad")
	inventario.agregar(material, cantidad)
	objeto.hide()
	mensaje("Recogiste %d de %s." % [cantidad, material])
	comprobar_materiales()

func hablar_rosa():
	energia = 100
	if not encargo_flores:
		encargo_flores = true
		for i in range(1, 4):
			$Mapa.get_node("Flor" + str(i)).show()
		mostrar_aviso("DOÑA ROSA", "Se me cayeron tres flores cerca del atrio. Si me ayudas a encontrarlas, te daré las cuerdas para tus herramientas. Aquí puedes descansar siempre que quieras.", "Buscar flores", "dialogo")
	elif flores == 3 and not cuerdas_entregadas:
		cuerdas_entregadas = true
		inventario.agregar("cuerda", 2)
		comida += 2
		mostrar_aviso("DOÑA ROSA", "¡Gracias, Cantuña! Toma dos cuerdas y dos alimentos. Los necesitarás para seguir trabajando cuando caiga la noche.", "Gracias", "dialogo")
	elif not cuerdas_entregadas:
		mostrar_aviso("DOÑA ROSA", "Encontraste %d de mis tres flores. Busca al oeste, al sur y cerca de la iglesia. He recuperado tu energía." % flores, "Continuar", "dialogo")
	else:
		mostrar_aviso("DOÑA ROSA", "Descansa, muchacho. La noche se acerca y aún tienes mucho trabajo. Tu energía ha vuelto al máximo.", "Continuar", "dialogo")
	comprobar_materiales()

func comprobar_materiales():
	if not misiones.recolectar:
		if inventario.materiales["madera"] >= 6 and inventario.materiales["piedra"] >= 6 and inventario.materiales["cuerda"] >= 2:
			misiones.recolectar = true
			experiencia += 30
			mensaje("¡Misión 1 completada! Ve a la mesa de trabajo.")
	actualizar_interfaz()

func comer():
	if comida <= 0:
		mensaje("No tienes alimento. Busca un cofre o descansa con Rosa.")
	elif energia == 100:
		mensaje("Ya tienes toda tu energía.")
	else:
		comida -= 1
		energia = mini(100, energia + 40)
		mensaje("Alimento consumido: +40 energía.")
	actualizar_interfaz()

func equipar(nombre):
	if nombre in inventario.herramientas:
		herramienta = nombre
		mensaje("Equipaste: " + nombre)
	else:
		mensaje("Todavía no fabricaste esa herramienta.")
	actualizar_interfaz()

func abrir_panel():
	modal = true
	jugador.bloqueado = true
	panel.show()
	actualizar_fabricacion()

func cerrar_panel():
	panel.hide()
	modal = false
	jugador.bloqueado = false

func fabricar_pico():
	fabricar("pico")

func fabricar_hacha():
	fabricar("hacha")

func fabricar_espada():
	fabricar("espada")

func fabricar(nombre):
	if not inventario.puede_fabricar(nombre):
		return
	herramienta_en_forja = nombre
	golpes_forja = 0
	meta_forja = 3
	if nombre == "hacha":
		meta_forja = 4
	elif nombre == "espada":
		meta_forja = 5
	aguja = 0.0
	direccion_aguja = 1.0
	panel.hide()
	precision.show()
	precision.get_node("Titulo").text = "FORJAR: " + nombre.to_upper()
	precision.get_node("Detalle").text = "Golpea en verde. 0/%d aciertos." % meta_forja

func golpear_forja():
	if not precision.visible:
		return
	if aguja >= 0.40 and aguja <= 0.60:
		golpes_forja += 1
		precision.get_node("Detalle").text = "¡Buen golpe! %d/%d aciertos." % [golpes_forja, meta_forja]
	else:
		precision.get_node("Detalle").text = "Fuera de la zona verde. %d/%d aciertos." % [golpes_forja, meta_forja]
	# Evita sumar aciertos repitiendo clics sobre la misma posición.
	aguja = 0.0
	direccion_aguja = 1.0
	if golpes_forja >= meta_forja:
		if inventario.fabricar(herramienta_en_forja):
			herramienta = herramienta_en_forja
			mensaje("¡Fabricaste: " + herramienta + "!")
		if inventario.herramientas.size() == 3 and not misiones.fabricar:
			misiones.fabricar = true
			experiencia += 30
			mensaje("¡Misión 2 completada! Prueba tus herramientas.")
			if not sombra_vista:
				$Mapa/Sombra.show()
		volver_taller()
		actualizar_interfaz()

func volver_taller():
	precision.hide()
	panel.show()
	actualizar_fabricacion()

func actualizar_fabricacion():
	panel.get_node("Materiales").text = texto_materiales()
	for nombre in ["pico", "hacha", "espada"]:
		var boton = panel.get_node(nombre.capitalize())
		boton.disabled = not inventario.puede_fabricar(nombre)
		if nombre in inventario.herramientas:
			boton.text = nombre.capitalize() + " — fabricado"

func picar_roca(objeto):
	if not misiones.fabricar:
		mensaje("Fabrica las tres herramientas primero.")
		return
	if herramienta != "pico":
		mensaje("Presiona 1 para equipar el pico.")
		return
	if tiempo_golpe > 0 or jugador.cargando or misiones.construir:
		return
	if energia < 7:
		mensaje("Descansa con Doña Rosa para recuperar energía.")
		return
	# Cada roca recuerda sus propios golpes. Las dos últimas son más pequeñas.
	tiempo_golpe = 0.45
	energia -= 7
	var meta = objeto.get_meta("meta_golpes", 6)
	var golpes_roca = objeto.get_meta("golpes", 0) + 1
	objeto.set_meta("golpes", golpes_roca)
	golpes += 1
	objeto.get_node("Resistencia").value = 100 - golpes_roca * 100.0 / meta
	objeto.get_node("Sprite2D").modulate = Color(0.8, 0.8, 0.8)
	mensaje("Picando roca: %d/%d golpes" % [golpes_roca, meta])
	if golpes_roca >= meta:
		objeto.get_node("Obstaculo/CollisionShape2D").set_deferred("disabled", true)
		objeto.hide()
		piedras_extraidas += 1
		jugador.cargando = true
		mensaje("¡Piedra extraída! Llévala hasta el atrio.")
	actualizar_interfaz()

func cortar_tronco(objeto):
	if herramienta != "hacha" or not misiones.fabricar:
		mensaje("Fabrica y equipa el hacha con 2.")
		return
	if tiempo_golpe > 0:
		return
	if energia < 5:
		mensaje("Necesitas descansar o comer con 4.")
		return
	tiempo_golpe = 0.45
	energia -= 5
	golpes_tronco += 1
	objeto.get_node("Resistencia").value = 100 - golpes_tronco * 25
	mensaje("Cortando tronco: %d/4" % golpes_tronco)
	if golpes_tronco == 4:
		tronco_cortado = true
		objeto.get_node("Obstaculo/CollisionShape2D").set_deferred("disabled", true)
		objeto.hide()
		mensaje("¡Camino despejado!")
	actualizar_interfaz()

func entrenar(objeto):
	if not misiones.fabricar or herramienta != "espada":
		mensaje("Equipa la espada con 3 para practicar.")
		return
	if tiempo_golpe > 0 or golpes_espada >= 3:
		return
	if energia < 3:
		mensaje("Descansa o come antes de practicar.")
		return
	tiempo_golpe = 0.45
	energia -= 3
	golpes_espada += 1
	objeto.get_node("Resistencia").value = 100 - golpes_espada * 100.0 / 3
	mensaje("Entrenamiento: %d/3 golpes" % golpes_espada)
	if golpes_espada == 3:
		mensaje("¡Espada dominada! Estás listo para defenderte.")
		comida += 1
	actualizar_interfaz()

func colocar_piedra():
	if not jugador.cargando:
		mensaje("Extrae una roca en la cantera al sureste y tráela hasta aquí.")
		return
	if not tronco_cortado:
		mensaje("Despeja el tronco con tu hacha antes de colocarla.")
		return
	if golpes_espada < 3:
		mensaje("Practica tres golpes de espada en el muñeco del taller.")
		return
	modal = true
	jugador.bloqueado = true
	colocacion.get_node("Titulo").text = "PIEDRA %d DE 3" % (piedras_colocadas + 1)
	colocacion.get_node("Detalle").text = "Coloca la piedra en el hueco. Aumentará un 10% la obra."
	var nombres = ["Izquierda", "Centro", "Derecha"]
	for i in range(3):
		var opcion = colocacion.get_node(nombres[i])
		if i == hueco_actual():
			opcion.text = "HUECO"
			opcion.icon = null
		else:
			opcion.text = nombres[i].to_upper()
			opcion.icon = preload("res://nivel_1/assets/objetos/bloque.png")
	colocacion.show()

func hueco_actual():
	# El hueco cambia para cada piedra: centro, izquierda y derecha.
	return [1, 0, 2][mini(piedras_colocadas, 2)]

func elegir_hueco(indice):
	if indice == hueco_actual():
		confirmar_piedra()
	else:
		colocacion.get_node("Detalle").text = "Esa posición está ocupada. Prueba otro espacio."

func cerrar_colocacion():
	colocacion.hide()
	modal = false
	jugador.bloqueado = false

func confirmar_piedra():
	if not jugador.cargando or piedras_colocadas >= 3:
		return
	colocacion.hide()
	jugador.cargando = false
	jugador.get_node("Carga").hide()
	piedras_colocadas += 1
	# Cada piedra equivale a diez puntos del atrio completo (no del nivel).
	construccion = piedras_colocadas * 10
	var nombre_bloque = "BloqueColocado"
	if piedras_colocadas > 1:
		nombre_bloque += str(piedras_colocadas)
	$Mapa.get_node(nombre_bloque).show()
	Progreso.piedras_colocadas = piedras_colocadas
	Progreso.construccion = construccion
	mensaje("¡Piedra colocada! Atrio al %d%%." % construccion)
	if piedras_colocadas < 3:
		modal = false
		jugador.bloqueado = false
		actualizar_interfaz()
		return
	misiones.construir = true
	experiencia += 40
	terminado = true
	Progreso.herramientas = inventario.herramientas.duplicate()
	Progreso.vida = vida
	Progreso.energia = energia
	Progreso.experiencia = experiencia
	Progreso.comida = comida
	actualizar_interfaz()
	mostrar_aviso("¡NIVEL 1 COMPLETADO!", "El atrio ya está al 30%. Doña Rosa se acerca: ‘Has trabajado bien, muchacho. Si alguien te ofrece ayuda entre las sombras, ten cuidado con lo que prometes’. La noche apenas comienza...", "Ir al nivel 2", "final")

func mostrar_aviso(titulo, texto, boton, modo):
	modo_aviso = modo
	modal = true
	jugador.bloqueado = true
	aviso.get_node("Titulo").text = titulo
	aviso.get_node("Texto").text = texto
	letras = 0.0
	aviso.get_node("Texto").visible_characters = 0
	boton_aviso = boton
	aviso.get_node("Continuar").text = "Mostrar texto completo"
	aviso.get_node("Retrato").visible = titulo == "DOÑA ROSA"
	aviso.get_node("Texto").offset_left = 128 if titulo == "DOÑA ROSA" else 28
	aviso.show()

func cerrar_aviso():
	var texto = aviso.get_node("Texto")
	if letras < texto.text.length():
		letras = texto.text.length()
		texto.visible_characters = -1
		aviso.get_node("Continuar").text = boton_aviso
		return
	if modo_aviso == "final":
		get_tree().change_scene_to_file("res://nivel_2/escenas/nivel_2.tscn")
		return
	aviso.hide()
	modal = false
	jugador.bloqueado = false

func mensaje(texto):
	ui.get_node("Mensaje").text = texto
	mensaje_tiempo = 4.0
	ui.get_node("Mensaje").modulate.a = 1.0

func texto_materiales():
	return "Madera: %d   Piedra: %d   Cuerda: %d" % [inventario.materiales["madera"], inventario.materiales["piedra"], inventario.materiales["cuerda"]]

func actualizar_interfaz():
	ui.get_node("Vida").value = vida
	ui.get_node("Energia").value = energia
	ui.get_node("Construccion").value = construccion
	$Mapa/Atrio/Construccion.value = construccion
	ui.get_node("ExperienciaBarra").value = experiencia
	ui.get_node("Experiencia").text = "Experiencia: %d / 100" % experiencia
	ui.get_node("Materiales").text = texto_materiales().replace("   ", "\n") + "\nComida: " + str(comida)
	ui.get_node("Herramientas").text = "Pico: %s\nHacha: %s\nEspada: %s\nEquipada: %s" % [estado_herramienta("pico"), estado_herramienta("hacha"), estado_herramienta("espada"), herramienta]
	var texto = "[b]" + str(misiones.cantidad_completada()) + "/3 completadas[/b]\n"
	texto += misiones.texto_mision("1. Recolectar materiales", misiones.recolectar) + "\n"
	if not misiones.recolectar:
		texto += "   " + misiones.texto_mision("Madera %d/6" % inventario.materiales["madera"], inventario.materiales["madera"] >= 6) + " · " + misiones.texto_mision("Piedra %d/6" % inventario.materiales["piedra"], inventario.materiales["piedra"] >= 6) + "\n"
		texto += "   " + misiones.texto_mision("Flores %d/3" % flores, flores >= 3) + " · " + misiones.texto_mision("Cuerdas %d/2" % inventario.materiales["cuerda"], cuerdas_entregadas) + "\n"
	texto += misiones.texto_mision("2. Fabricar herramientas", misiones.fabricar) + "\n"
	if not misiones.fabricar:
		texto += "   %d/3 herramientas\n" % inventario.herramientas.size()
	texto += misiones.texto_mision("3. Construir el atrio", misiones.construir) + "\n"
	texto += "   " + misiones.texto_mision("Extraer: %d/3" % piedras_extraidas, piedras_extraidas >= 3) + " · " + misiones.texto_mision("Hacha: %d/4" % golpes_tronco, tronco_cortado) + "\n"
	texto += "   " + misiones.texto_mision("Espada: %d/3" % golpes_espada, golpes_espada >= 3) + "\n"
	texto += "   " + misiones.texto_mision("Colocar: %d/3" % piedras_colocadas, piedras_colocadas >= 3) + "\n"
	if jugador.cargando:
		texto += "   Lleva la piedra al atrio\n"
	ui.get_node("Misiones").text = texto

func estado_herramienta(nombre):
	if nombre in inventario.herramientas:
		return "lista"
	return "pendiente"
