# Sangre por Fortuna — Ludus vivo y finca evolutiva

**Estado** · Fases 1, 2 y 3 implementadas con arte provisional. Ver [villa inicial](capturas/villa_1280.png) y [villa con instalaciones](capturas/villa_1600.png). Barracas abre el patio compartido. Ver [16:9](capturas/patio_1280.png) y [pantalla alargada](capturas/patio_1600.png). La Enfermería muestra salud y acceso a pociones. El Herrero conecta mejoras y Mercado. Comprobar la navegación con `godot/tests/test_villa.gd`.

**Objetivo** · Al entrar en LUDUS, el jugador reconoce su finca, distingue lo que ha construido y ve dónde entrenan sus gladiadores. La villa muestra el crecimiento de la propiedad. El patio muestra la vida de quienes la habitan.

## 1. Villa romana · `godot/scenes/ui/ludus_villa.tscn`

Abrir la pestaña LUDUS en una vista ilustrada de la finca desde una perspectiva elevada de tres cuartos. Usar el área central de `main_hub.gd`. Mantener arriba Día, Oro, Honra/Título, Liga, Misiones y Partidas, y abajo LUDUS, MERCADO, ARENA y COMPETENCIA. Conservar accesos a Eventos y Descansar / Pasar día.

| Lugar | Evolución visual | Acción al tocar |
| --- | --- | --- |
| Barracas | De refugio de madera a edificio de piedra y complejo de mármol, según literas y capacidad | Entrar al patio compartido |
| Herrero y Forja | Fragua encendida, yunques, estantes y armas según nivel | Abrir servicios de herrero y forja |
| Médico / Enfermería | Camilla, cubierta y hierbas según el nivel disponible | Consultar cuidados |
| Cantera | Frente de roca, herramientas y carros | Consultar construcción, mejora y asignación |
| Granja | Parcelas, cultivos y granero | Consultar construcción, mejora y asignación |
| Aserradero | Troncos, caballetes y taller | Consultar construcción, mejora y asignación |
| Muro | Delimita la finca y enmarca la entrada | Elemento ambiental mientras carezca de mejora propia |

### Datos que gobiernan el dibujo

- Consultar `godot/scripts/core/jornada.gd` para niveles, costes y requisitos. El Herrero comienza en nivel 1. Cantera, Granja y Aserradero requieren Herrero de nivel 2. En nivel 0 se ve el terreno libre. Una vez construidos, mostrar cinco etapas distintas. El Herrero también llega al nivel 5.
- Leer `Equipo.literas` y `Equipo.espacios_totales` para Barracas y `facilities.medico_nivel` para Enfermería. Definir las variantes gráficas según los valores que admita el juego. La mejora actual de Jornada solo cubre Herrero y las tres instalaciones de recursos. Evitar inventar compras, niveles o costes para los demás edificios.
- Al cargar una partida, mejorar un edificio o volver de la Arena, reconstruir la vista desde el estado real. Evitar guardar un segundo nivel visual.

## 2. Patio compartido · `godot/scenes/ui/ludus_barracas.tscn`

Entrar desde Barracas o Entreno. Sustituir las miniaturas encerradas en tarjetas por **un único escenario amplio**. Conservar un camino de vuelta a la villa.

- Distribuir los palus (postes de práctica) en el patio de arena, reservar el centro para duelos de práctica y situar bancos junto a la Enfermería.
- Los sanos disponibles y quienes estén entrenando avanzan, golpean, cubren, retroceden y descansan a ritmos distintos. Usar el arma equipada o la base del arquetipo. Con un solo luchador siempre debe haber una práctica posible.
- Los heridos descansan sentados cerca de Enfermería. Quienes trabajan en Cantera, Granja o Aserradero figuran con su destino en la lista compacta y quedan fuera del patio. Excluir a los fallecidos.
- Tocar al gladiador o elegirlo en la lista abre una ficha de pergamino lateral o inferior con estado, HP, XP, Equipo, Habilidades, Maestrías y Talentos. Reutilizar las acciones existentes.
- La práctica ambiental es visual. Nunca debe otorgar XP, gastar stamina, causar heridas, activar recompensas ni avanzar el día. Distinguir las tareas asignadas de la práctica libre con un indicador de actividad real.
- El patio usa las poses de `godot/scenes/arena/legionario.gd` y una pose sentada. Con dos alumnos se alternan 10 segundos de sparring y 10 segundos de práctica en postes. Con más alumnos, la primera pareja ocupa el centro y los demás usan postes. Ejecutar `godot/tests/test_patio.gd` para comprobar selección, estados e integridad de la partida.

## 3. Mejoras propuestas

1. **Una finca fácil de recordar.** Mantener cada edificio en la misma parcela al mejorar. Un camino desde la puerta conduce a Barracas. Repetir su estandarte en el patio para dar continuidad al entrar.
2. **Construcción comprensible.** Tocar un solar abre una ficha con su futuro uso, requisito pendiente y coste real. Separar la consulta de la confirmación de compra. Tras mejorar, resaltar brevemente la parte nueva.
3. **Actividad visible desde la villa.** Mostrar humo en la forja, polvo en el patio y carros junto a las instalaciones con trabajadores. Combinar icono y texto para indicar quién está ocupado o herido.
4. **Práctica creíble.** Reservar cada poste o pareja antes de iniciar una secuencia. Alternar turnos de ataque y defensa en el entrenamiento, dejar espacio entre parejas y evitar que dos personajes ocupen el mismo sitio.
5. **Selección cómoda.** Marcar al elegido con un aro bajo los pies. Mantenerlo seleccionado al volver de Equipo o Talentos. Si el patio está vacío, explicar dónde están los gladiadores y ofrecer acceso a Mercado si falta reclutar.

## 4. Reglas técnicas

- Godot 4.8 y GDScript tipado. Mantener intactos modelos, combate, talentos, forja, patricios, eventos, instalaciones, guardados y ciclo del día. Respetar `_referencia_python/` como solo lectura.
- Seguir [el estándar de pixel art](ESTANDAR_PIXEL_ART.md). Sprites de 48 × 48 a escala ×2, filtro Nearest y contornos #241710. Reutilizar `theme_romano.tres` con pergamino #E8D8B5, madera #3E2A1E, pizarra #2B2F33 y oro #D9A441.
- Diseñar para 1280 × 720 adaptable. Objetivos táctiles de al menos 52 px, preferiblemente 60 px. Permitir tocar el edificio completo. Evitar depender del cursor. Detener animaciones de escenas ocultas.

## 5. Orden de implementación y comprobaciones

1. **Villa navegable.** Crear `ludus_villa.tscn`, conectarla a LUDUS y enlazar los menús actuales con edificios provisionales. Hasta completar el patio, Barracas abre la gestión existente. Probar una partida nueva y otra avanzada, comprobar los solares bloqueados y volver desde cada edificio.
2. **Patio vivo.** Crear `ludus_barracas.tscn` y sustituir los recuadros por el espacio común. Probar la plantilla vacía, un luchador, varios, heridos y trabajadores. Verificar que observar el patio no modifica la partida.
3. **Evolución y ambiente.** La forja anima humo y luz. Las fachadas añaden refuerzos, piedra, mármol y estandartes según su nivel. Cada parcela con personal muestra un carro y el número de trabajadores asignados. En el patio, los pasos y golpes levantan polvo de 1–2 px y los postes vibran y sueltan chispas durante 0,2 s. Verificar que las mejoras persisten tras guardar y cargar. Revisar el encuadre en pantalla panorámica y el rendimiento en Android.
4. **Pulido de la versión 1.0.** Incorporar música original por contexto, revisar el balance con partidas de prueba y documentar cualquier ajuste antes de modificar fórmulas. Exportar una APK e instalarla en un dispositivo Android. Comprobar controles táctiles, fluidez, pausa y reanudación, guardado y carga. Recorrer en PC y Android el ciclo de preparación, combate, recompensa, avance de un único día y regreso a la villa.

En cada entrega ejecutar `./probar.ps1` sin modificarlo y las pruebas visuales de `godot/tests/test_pixel.gd`. Añadir pruebas específicas de navegación y estados del patio. Revisar capturas de villa y patio.

### Mercado y Equipo · implementado

[Catálogo completo de 38 objetos y cobertura por clase](CATALOGO.md). Los siete objetos nuevos completan los cuatro tiers de cascos y escudos y el tridente T3.

El [Mercado](capturas/mercado.png) y el [Inventario](capturas/inventario.png) muestran iconos, clases compatibles y niveles de Herrero. El filtro por clase permite comparar piezas. La restricción se aplica al equipar en ambos accesos. Se puede comprar para otro gladiador.

| Arquetipo | Armas | Escudo |
| --- | --- | --- |
| Murmillo y Secutor | Daga, espada corta y larga, gladius, martillo y ambas hachas | Sí, salvo con Hacha Doble |
| Retiarius | Daga y tridente | No |
| Thraex | Daga, espada corta, gladius y Hacha de Pompeya | Sí |
| Hoplomachus | Daga, espada corta, gladius y lanza | Sí |

- El Hacha Doble (8) ocupa dos manos. Devuelve el escudo al inventario conservando la pieza serializada en reservas. Para volver a usar escudo hay que cambiar o quitar el arma. El Hacha de Pompeya (13) ocupa una mano.
- La [ficha de equipo](capturas/equipo.png) usa cuatro ranuras. La clave histórica `armor` conserva el torso. En partidas antiguas, el Escudo Imperial (19) pasa a `escudo` y la antigua Armadura Espartana (22) a `casco` con el nombre Casco corintio. Las demás armaduras permanecen en el torso. Las piezas conocidas incompatibles vuelven al inventario al cargar. Los objetos externos quedan protegidos.
- Frente a la referencia Python, defensa, peso y HP adicionales suman las tres piezas antes de aplicar las fórmulas existentes. Los precios y atributos individuales se conservan. Los indicadores T1–T4 usan el tier original de armas. En [armaduras](capturas/armaduras.png) son categorías explícitas de cada pieza, alineadas con el requisito de Herrero.
- La [Arena](capturas/arena_equipo.png) muestra el equipo del gladiador del jugador. Los rivales generados por arquetipo conservan su aspecto base. Ejecutar `godot/tests/test_ranuras.gd` para comprobar migración, reservas, filtros y capas visuales.

### Pulido de la 1.0

- El Hacha de Pompeya cuesta 800 de oro antes de aplicar la honra. Todas las protecciones requieren el nivel del tier al comprar. La venta y el uso de piezas previas siguen disponibles.
- Barracas muestra dos plazas por litera a partir de la capacidad guardada. Para capacidades impares muestra directamente las plazas.
- Música de villa y arena y efectos de golpe, bloqueo, chispas, compra y cambio de día conectados. Volumen y silencio en el menú de inicio y en Partidas.
- [Preset y guía Android](ANDROID.md). APK de depuración ARM64 generada y firma verificada. Queda pendiente la validación en dispositivo físico.

### Alcance de la versión 1.0

Mantener los sprites de 48 × 48 a escala ×2 con Nearest hasta evaluar la villa y el patio en funcionamiento. Después, corregir solo problemas concretos de legibilidad o rendimiento. Evitar un rediseño general a 64 × 64.

Después de la 1.0 se podrán evaluar las cinco armas históricas y sus efectos únicos, los combates 2v2 y 3v3, la historia de diez capítulos, nuevos edificios y DLC. Preservar desde ahora los campos `es_historica` y `efecto_especial` de las partidas existentes. Su presencia en el modelo no acredita que los efectos funcionen en combate.

## 6. Referencias de dirección artística

- Vídeo local `1000134589.mp4`, hacia 0:37 y 0:45–1:00. Vista elevada, recursos arriba, accesos abajo y gestión de edificios mediante ilustración y ficha.
- [Clases de gladiadores · 7:15](https://www.youtube.com/watch?v=2M5bVzJA6sA&t=435s). Tomar la lectura rápida de clase y estado para la lista secundaria.
- [Gladiator Manager · 12:11](https://www.youtube.com/watch?v=PYsp9qmF3NI&t=731s) y [21:58](https://www.youtube.com/watch?v=PYsp9qmF3NI&t=1318s). Jerarquía entre resumen de plantilla y ficha individual con lesiones y disponibilidad.
- [Referencia de Domina](https://www.youtube.com/watch?v=_fpANeGCXhg). Tomar como dirección la cámara elevada, el píxel granular y el movimiento autónomo. Crear una composición, arquitectura, emblemas y personajes propios.

