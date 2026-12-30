# Sangre por Fortuna · Guía visual

## Vistas de referencia a 1600 × 900

[Villa](capturas/villa_900.png) · [Patio](capturas/patio_900.png) · [Equipo](capturas/equipo_900.png) · [Habilidades](capturas/arbol_900.png) · [Mercado](capturas/mercado_900.png) · [Selección de Arena](capturas/arena_900.png) · [Competencia](capturas/competencia_900.png)

La prueba `test_resolucion.gd` usa los ajustes de pantalla del proyecto y una plantilla temporal. Con `-- --captura` y un controlador gráfico activo, guarda las ocho vistas en `godot/.godot/`, incluida la [tabla de comparación](capturas/tabla_900.png).

## Auras de la Arena

El color indica el efecto principal, tanto para el jugador como para su rival. El rojo representa fuerza o daño, el naranja representa crítico, el gris acero indica defensa y el azul indica agilidad o esquiva. El verde queda reservado para curaciones reales. Aumentar la vida máxima no es una curación. Las habilidades mixtas usan el mayor modificador positivo. La maestría de experiencia conserva el dorado.

Al activarse una habilidad aparece su nombre y un destello. Los aros, las motas y el contorno siguen al gladiador. Cada contador bajo la barra de vida muestra las acciones que quedan. Si coinciden varios efectos, cada uno mantiene su aro y el contorno toma el último color.

El resultado recoge el golpe y los bonos ofensivos activos antes de consumir la acción. El daño mostrado es el total calculado del golpe. Las bonificaciones de crítico solo se mencionan si hubo crítico. Ver [activación simultánea](capturas/arena_auras.png) y [remate](capturas/arena_remate.png).

## Tipografía y controles
[Pixelify Sans](https://github.com/google/fonts/tree/main/ofl/pixelifysans) se aplica con la variación de tema `Cifra` al día, oro, indicadores HP/XP, carga y columnas numéricas del comparador. Se incluye su [licencia SIL OFL 1.1](../godot/assets/fuentes/PixelifySans-OFL.txt). La tabla combina una cabecera de madera, filas de pergamino alternas y diferencias con signo y color.

El tema usa [Cinzel](https://github.com/google/fonts/tree/main/ofl/cinzel) en títulos y navegación principal y [Crimson Pro](https://github.com/google/fonts/tree/main/ofl/crimsonpro) en cifras, descripciones y acciones. Ambas se incluyen con sus licencias SIL OFL en `godot/assets/fuentes/`. Para nuevos encabezados y botones principales se usan las variaciones de tema `Inscripcion` y `Principal`.

Los botones tienen esquinas de 13 px y borde de bronce, con rojo y oro para la selección. Los paneles de papiro y pizarra usan radios de 15–16 px. Las capturas de referencia están en [Inicio](capturas/tema_inicio.png), [Granja](capturas/tema_granja.png) e [Inventario](capturas/tema_inventario.png).

## Gestión
Usar el tema romano de Godot con madera en la navegación, papiro en las fichas y pizarra en la política. Inspiración de gestión y legibilidad táctil de Gladiator Manager. Emblemas propios, encabezados dorados y cifras con etiquetas.

| Material | Base | Borde o realce | Texto o sombra |
|---|---|---|---|
| Carbón cálido | #1E1B18 | | |
| Papiro | #E8D8B5 | #C8B085 | #2B2118 |
| Madera | #3E2A1E | #5C3F2D | #241710 |
| Pizarra | #2B2F33 | #444A50 | #E0DDD5 |

Oro #D9A441, sangre #9E2A2B, honra #4E7A51 y acero #7D858C.

## Interacción
1600 × 900 horizontal con canvas_items y expand. Botones de 56 px como mínimo sin depender del hover. En el formato amplio, separar las acciones 20 px, las filas centrales 16 px y las pestañas inferiores 24 px. Conservar el diseño compacto para lienzos lógicos menores de 1500 × 840. Día, oro, honra, título, liga, misiones y partidas arriba. Ludus, mercado, arena y competencia abajo. Desplazar únicamente el centro.

## Arena 2.0
Pixel art original inspirado en Domina. Filtro Nearest en los sprites, polvo, sangre persistente, animaciones breves, pausa de impacto, zoom y sacudida leves.

Consultar el [estándar de pixel art](ESTANDAR_PIXEL_ART.md) para las escalas y la cámara. La [villa y el patio compartido](ROADMAP_VISUAL_LUDUS.md) son la siguiente etapa de gestión.
