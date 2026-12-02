# Cantuña: El pacto de medianoche — Nivel 1 final

Proyecto para Godot 4.7.x estándar (GDScript, renderizador Compatibility). Nivel 2: solo transición. Nivel 3 pendiente.

## Abrir
1. Extrae el ZIP con Windows en una carpeta local, por ejemplo `C:\Juegos\Cantuna_Ampliado`.
2. Abre Godot, Importar, selecciona directamente `project.godot`, F5.
3. Conserva una copia del proyecto anterior. El ZIP contiene directorios explícitos y project.godot en la raíz.

## Controles
WASD/flechas: caminar. E: interactuar. Espacio: herramienta o precisión. 1: pico; 2: hacha; 3: espada; 4: comer. Esc: salir del taller/minijuego. Ratón: elegir opciones. Enter o botón: mostrar texto completo/continuar.

## Ruta de prueba
1. Habla con Rosa en el mercado. Recoge 3 flores y devuélveselas: recibes 2 cuerdas y 2 alimentos. Recoge 6 maderas y 6 piedras del norte (3 montones de cada una, 2 unidades por montón).
2. En la mesa fabrica pico (3 aciertos), hacha (4), espada (5). El indicador rebota; pulsa cuando esté en verde. Los fallos no consumen materiales. Cancela para volver al taller.
3. Equipa 1 y pica las tres rocas de la cantera (6, 4 y 4 golpes, respectivamente). Solo se puede cargar una piedra a la vez. Equipa 2 y golpea 4 veces el tronco. Equipa 3 y golpea 3 veces el muñeco. Puedes completar estos pasos en cualquier orden después de fabricar. La piedra viaja con Cantuña a menor velocidad. Si te falta energía, come con 4 o habla con Rosa.
4. Ve al atrio con cada piedra y elige el hueco: 10%, 20%, 30%. Tras la tercera termina el nivel. Los cofres son opcionales. Busca una sombra cuando completes la segunda misión.
5. Comprueba que el nivel 2 muestra herramientas, experiencia, construcción al 30% y alimentos guardados en Progreso.

## Editar
- `nivel_1/scripts/juego.gd`: lógica, tareas y diálogos (funciones en español).
- `nivel_1/scripts/inventario.gd`: recetas.
- `nivel_1/scripts/misiones.gd`: estados y tachado.
- `nivel_1/scripts/cantuna.gd`: velocidad y sprites.
- `nivel_1/mapa/mapa_nivel_1.tscn`: objetos, colisiones y posiciones.
- `nivel_1/escenas/nivel_1.tscn`: interfaz, tema, botones y paneles. En Inspector se pueden ajustar tamaños, colores y fuentes. Los títulos son letras pixeladas originales dibujadas desde un atlas PNG (rotulo_pixel.gd y assets/ui/letras_pixel.png); el cuerpo usa la fuente interna de Godot. No se incluye ninguna fuente externa.

## Límites
No se ejecutó Godot en el entorno de creación. Las pruebas fueron estáticas (referencias, ZIP, recetas y nodos). No se ha medido la duración. El minijuego de colocación es sencillo; el tronco es un objetivo obligatorio, no un bloqueo de toda la ruta. Las animaciones específicas de golpes, audio y niveles 2/3 siguen pendientes. Revisen las directrices de IA y licencias del concurso antes de publicar.

## Cambios finales del nivel 1
- Mapa de 1440 × 960 unidades, con Camera2D de seguimiento y tres áreas separadas: bosque, mercado y cantera. La resolución de pantalla sigue siendo 1152 × 648.
- Tres piedras suman 10 puntos cada una. El atrio muestra una barra dentro del mundo y otra en la interfaz. `Progreso.construccion` guarda 30 al pasar al siguiente nivel.
- Vida, energía, experiencia y construcción tienen barras e iconos. Los títulos pixelados se dibujan con el atlas original.
- Las dos rocas pequeñas tienen 4 golpes cada una. Si falta energía, comer o hablar con Rosa es suficiente para seguir.
- Controles y escenas existentes se conservan.
