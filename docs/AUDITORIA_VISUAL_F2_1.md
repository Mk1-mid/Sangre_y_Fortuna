# Sangre por Fortuna · F2.1 · Auditoría visual y dirección artística

**Borrador para aprobación.** Alcance visual de F2.2–F2.4. Ningún cambio de escenas, lógica, balance, fuentes o recursos en esta entrega.

**Dirección propuesta · La escuela deja huella.** Usar el mismo signo del Ludus en tres momentos de la carrera de Ferox. Primero, el estandarte de las Barracas al entrenar. Después, esa insignia sobre la puerta del Coliseo cuando entra a pelear. Al final, el mismo emblema en bronce gastado junto a su nombre en el Atrium. Alguien que vea solo estas tres imágenes debería reconocer al gladiador y entender qué se juega.

## Qué se revisó

Lectura de [proyecto](../godot/project.godot), [tema](../godot/assets/theme_romano.tres), [navegación](../godot/scenes/ui/main_hub.gd), vistas especializadas y [Arena](../godot/scenes/arena/arena.gd). Inspección de las capturas existentes de docs y de la caché local godot/.godot, incluidas las de apodos, rudis, Atrium y victoria. Los nombres de archivos locales se indican cuando no existe una copia publicada en docs. Algunas imágenes son de etapas anteriores y el código actual prevalece para botones y rutas. Talentos y Maestrías se auditaron por estructura de código. Esta revisión estática no mide legibilidad en un teléfono físico, fluidez ni percepción del impacto en movimiento.

**Hallazgo de escala.** Godot parte de 1600×900, canvas_items, expand y Nearest. Varias pruebas, entre ellas [vestidor](../godot/tests/test_vestidor.gd), [Atrium](../godot/tests/test_memorial.gd) y [campeonato](../godot/tests/test_campana.gd), cambian tanto la ventana como content_scale_size. Esto prueba la distribución a 1280 lógicos. En una ventana real de 1280×720 con base 1600×900 el factor es 0,8. Un botón de 56 llega a unos 45 px y una etiqueta de 16 a 13 px. Cada entrega debe comprobar las dos condiciones por separado. Recomiendo conservar el lienzo y los sprites de 96×96 hasta hacer esa prueba.

## 1 · Auditoría por pantalla

**A** afecta la decisión o lectura inmediata. **B** refuerza identidad y jerarquía. Las acciones y criterios son propuestas, no resultados de pruebas.

| Vista y referencia | Qué conservar y qué dificulta la lectura | Cambio prioritario y criterio para aceptarlo |
|---|---|---|
| B · [Inicio](capturas/tema_inicio.png) | El casco se reconoce. Las cuatro acciones comparten casi todo su peso visual y el fondo tiene menos detalle que el juego. | Mantener el casco. Resaltar Continuar con el nombre y día del perfil, o Nueva partida en el primer arranque. Una acción primaria visible. |
| A · [Villa](capturas/villa_900.png) y apodos1280_0.png | Buena silueta de tejas y cipreses. Las tres parcelas vacías repiten el signo +. El aviso de apodo encima de la Villa desplaza las placas inferiores fuera del primer vistazo. La referencia antigua tampoco incluye el botón Atrium actual. | Una franja de avisos de altura acotada y una sola fila de utilidades. Distinguir cantera por roca, granja por surcos y aserradero por troncos aun bloqueados. Comprobar las seis placas, Atrium y Pasar día con apodo y emergencia simultáneos. |
| A · [Barracas y Patio](capturas/3d7_patio_modular1600.png) | El sparring y el aro funcionan. El resumen lateral compite con una segunda hilera de acciones y la lista crece hasta diez. | Fijar retrato, nombre y estado del seleccionado. Desplazar solo la lista de compañeros. Un mismo emblema vincula la selección lateral con el aro. Probar dos homónimos, un trabajador y un ingresado. |
| A · [Equipo](capturas/3d7_equipo1280.png) | El cuerpo centrado entre ocho ranuras explica dónde va cada pieza. Las ranuras parecen ocho botones equivalentes a Comprar. El detalle de arma queda al borde inferior. | Convertir las ranuras en cavidades de cuero, identificar libre, bloqueada y elegida por icono y texto. Nombre, carga prevista y cambio de mano deben verse juntos sin desplazar el personaje. |
| A · Talentos | La ruta positiva de main_hub sale de la navegación común. Cada botón de rombos gasta puntos y los cinco efectos aparecen concatenados debajo. | Compartir las siete secciones de la ficha. Por rama, mostrar nivel, siguiente beneficio y coste. Separar inspección de gasto. Leer una rama no consume un punto. |
| A · [Habilidades](capturas/arbol_900.png) | El árbol y sus ramas se distinguen por forma y color. Las conexiones son finas y hay mucho espacio libre entre descripción y llamada al Doctore. | Iluminar el camino elegido, usar candado y requisito escrito, mantener visibles las siete ranuras. En 720, detalle plegable sin tapar el nodo que se compara. |
| B · Maestrías y [dominio de armas](capturas/dominio_3d8.png) | Maestrías presenta filas de nombre, efecto y nivel, con un mínimo fijo de 420 en el efecto. El dominio de familia es otro sistema con nombres parecidos. | Llamar a la sección «Maestrías de talento» y al panel de Equipo «Dominio de armas». Reutilizar los cuatro emblemas de rama, indicar 4/5 o Activa, permitir dos líneas antes de cortar un efecto. |
| A · [Salud](capturas/3e6_salud1600.png) y [expediente](capturas/3f7_expediente1280.png) | La silueta y las barras cuentan la lesión. Grado actual y diagnóstico que mantiene la baja pueden discrepar y aparecen distantes. | Cabecera «Baja · brazo derecho · vuelve en 4 d con reposo». Rotular «Ahora» y «Causa de baja» por separado. Mantener el acceso a Marcas e Historial aunque no haya lesiones. |
| B · Carrera y apodos1280_13.png | El registro tiene datos útiles, pero las filas de estadísticas pesan tanto como el nombre. Los identificadores largos compiten con el apodo. | Destacar retrato, apodo, prestigio y mejor hazaña registrada. Mantener el ID secundario, visible para homónimos. Agrupar Actas, Medicina y Crónica con la misma pauta que el Atrium. |
| A · [Enfermería](capturas/3f6_hospital1280.png) y [pronóstico](capturas/3f6_comparar1600.png) | Las camillas y los ventanales forman una escena reconocible. El préstamo domina debajo de las camas. El pronóstico contiene 15 columnas y abreviaturas de lados. | Marcar la cama elegida con un paño bordado. Priorizar coste, alta, fin de baja y regreso. Desplegar las seis zonas por fila en vista compacta. Mostrar auxilio según necesidad. Verificar una baja que continúa tras el alta. |
| A · [Mercado](capturas/3d7_mercado1280.png), [Inventario](capturas/3d7_inventario1280.png) y [Forja](capturas/forja_3d8.png) | El registro comparativo ya es una buena base. En filas de reliquias el relato estira las acciones y se pierde la relación entre tabla y pieza. | Mantener objeto y gladiador elegidos en cabecera. Alinear cifras por unidad. Hacer Comprar primaria, Comparar secundaria y Vender contextual. Plegar la crónica. Probar arma dual, escudo incompatible y reliquia protegida. |
| B · [Competencia](capturas/competencia_900.png) | Los patricios son texto pequeño sobre pizarra. Hay nombres y números separados por grandes huecos. | Una fila con sello familiar, nombre, afinidad con signo y estado Hostil, Neutral o Aliado. Destacar un contrato vigente sin transformar toda la lista en tarjetas grandes. |
| B · Atrium, atrio1280.png | El muro seleccionable y el pergamino funcionan. Los bustos repiten la misma cara y el selector lateral queda vacío debajo de los botones. | Grabar la silueta real del casco o un perfil del homenajeado. Añadir laurel y fecha a la placa elegida. Reutilizar la columna para retrato y discípulo. Mantener una única ficha detallada incluso con 501 inscripciones. |
| A · [Selección de Arena](capturas/arena_900.png) | HP y riesgo están presentes, pero la táctica y la carga van en líneas aparte. La selección actual incorpora también el campeonato. | Agrupar aptitud, riesgo y Combatir. Mostrar progreso de Roma en una banda breve. Un impedimento debe decir qué hacer. Conservar la diferencia entre desbloquear la final y ganarla. |
| A · [Arena](capturas/3e5_lesion1600.png) y [desenlace](capturas/3e5_tecnica1280.png) | El óvalo sitúa bien el duelo. Las gradas tienen más contraste local que algunas armas. Avisos, auras y daño pueden competir sobre dos cuerpos juntos. La derrota técnica se lee en un rótulo pequeño. | Oscurecer masas de público, conservar puntos de luz y recortar la sombra bajo pies y armas caídas. Agrupar avisos por luchador. Mostrar causa del final y HP restante, sin esconder la transferencia ni el arma en el suelo. |
| A · Rudis, rudis1280_16.png | Cinco elecciones iguales con explicaciones largas y una repetición al confirmar. El retrato es pequeño para una despedida. | Una espada de madera y retrato a la izquierda, decisiones a la derecha y consecuencias de la elegida junto a Confirmar. Marcar contrato irreversible y rechazo con palabra e icono. |
| B · Apodo, apodos1280_0.png y apodos1280_15.png | Se explica la hazaña, pero la lista de 30 repite «Por conseguir» y el aviso desplaza la Villa. | Mostrar primero los ganados y el apodo en uso. Sello de cera con el motivo real. Mantener Adoptar y Conservar sin tapar edificios. |
| B · Victoria, roma1600.png | La corona y el acta funcionan. La galería reproduce el salón imperial aun si el Atrium es modesto. Ganador y titular del récord pueden ser distintos. | Separar el podio de Roma del edificio del jugador. Retrato del vencedor junto al rival y, debajo, récords de toda la escuela. Mostrar la sucesión en una firma y conservar las tres rutas y su confirmación. |

## 2 · Biblia visual propuesta

### Material, color y contraste

La madera enmarca decisiones, el pergamino explica consecuencias, la pizarra reúne sistemas tácticos y la piedra conserva nombres. En cada pantalla domina un solo material de lectura. El icono del casco del menú, una rama de laurel y una costura de tres puntadas son los motivos comunes. Reservar el laurel completo para una distinción conseguida.

| Uso | Fondo | Texto o acento | Contraste de texto |
|---|---|---|---:|
| Fondo general y título | #1E1B18 | #D9A441 oro | 7,62:1 |
| Madera con realce #5C3F2D y sombra #241710 | #3E2A1E | #E8D8B5 marfil | 9,60:1 |
| Papiro con borde #C8B085 | #E8D8B5 | #2B2118 tinta | 11,19:1 |
| Subtítulo sobre papiro | #E8D8B5 | #783722 terracota | 6,30:1 |
| Pizarra con canto #444A50 | #2B2F33 | #E0DDD5 cal | 9,94:1 |
| Acción seleccionada | #9E2A2B | #E8D8B5 marfil | 5,29:1 |
| Beneficio, pérdida e información en papiro | #E8D8B5 | #355B38, #913323, #244F72 | 5,52 / 5,52 / 6,12:1 |
| Avisos de combate con placa opaca | #241710 | #FFE5AF | 14,17:1 |

Ratios calculados por luminancia relativa sRGB para colores planos. Objetivo propio de lectura de 4,5:1 como mínimo para texto corriente y 3:1 para iconos funcionales grandes y foco. Verificar de nuevo tras aplicar grano, transparencias y luces. El verde #4E7A51 sobre papiro da 3,53:1 y el oro #D9A441 da 1,60:1. Reservarlos ahí para relleno o adorno. En el comparador combinar signo, dirección y color favorable según la métrica. Subir peso no equivale a mejorar.

**Coliseo.** Arena #D8B888, sombras #765139, borde del personaje #241710, acero #7D858C. Auras con forma propia sobre el borde oscuro. Daño #D94A42 en tajos, crítico #FFB43B en estrella, guardia #CBDAE6 en arco, agilidad #60BDF2 en estela, curación #68C783 en pulsos ascendentes. Estos colores son para efectos, con texto marfil sobre placa. Conservar los cinco grados de lesión, acompañados de su nombre en la inspección. Distinguir la selección con una muesca y la amenaza con un triángulo.

### Marcos y composición

- Sustituir gradualmente el radio uniforme de 13 del tema por esquinas cortadas de 4 px y filete de 2 px. Marco exterior de madera con remaches en las esquinas. Papiro con margen rojo izquierdo y líneas finas interiores. Piedra con sombra inferior de un escalón. Diseñar un atlas de nueve cortes para reutilizar bordes sin deformarlos.
- Un solo borde ornamental por grupo. Acciones secundarias con filete, pestaña activa con fondo lacre y muesca, foco de teclado con doble línea marfil, bloqueo con candado y razón. Confirmar y rechazar nunca se diferencian solo por el color rojo.
- Retícula de 8 px. A 1600 usar margen exterior 24, calle 16, relleno 16 y separación entre acciones 12. A 1280 usar 16, 12, 12 y 8 respectivamente. Reservar 56 px efectivos de alto como mínimo para controles principales, 64 para confirmar y navegación. Si se mantiene escala 0,8, hacen falta 70 y 80 unidades lógicas respectivamente. Probar el área interactiva real.
- Integrar día, oro, raciones, honra y liga en la cabecera. Dejar el nombre del perfil en Partidas excepto cuando identifique al sucesor. Primera fila de contexto para título y acción principal. En Villa, objetivo de al menos 60 % de alto para el escenario aun con un aviso. En Barracas, mantener fija la navegación del gladiador y desplazar solo el cuerpo. En Arena, reservar el centro para los luchadores y mantener controles en el borde.
- Respetar proporciones en ventanas alargadas. Extender paisaje, limitar el ancho de texto y evitar escalar los ejes por separado. En la Villa revisar la proyección del lienzo de 600×200 y alinear zonas de toque con el mismo transformado que los edificios.

### Tipografía

Conservar las tres familias instaladas. El aspecto pixelado aparecerá en cifras destacadas, marcadores e ilustración. La lectura larga mantiene el carácter de un registro romano.

| Función | Familia y peso propuesto | 1600×900 | 1280×720 |
|---|---|---:|---:|
| Ceremonia | Cinzel 680 | 36 | 30 |
| Título de vista | Cinzel 680 | 28 | 24 |
| Sección y nombre | Crimson Pro 650 | 24 | 21 |
| Acción | Crimson Pro 650 | 22 | 20 |
| Cuerpo | Crimson Pro 520 | 20 | 18 |
| Tabla y nota secundaria | Crimson Pro 520 | 18 | 16 |
| Día, oro y cifras aisladas | Pixelify Sans 520 | 22 | 20 |
| Alerta de Arena | Crimson Pro 650 | 22 | 20 |

Tamaños efectivos objetivo en pantalla. Interlineado de cuerpo de 1,25 a 1,35. Evitar las mayúsculas en párrafos. Prueba de cifras con «8 0 5 2», «−0,08», «+12,50 %», «179.609 oro», «GLD-000502» y «Día 730». Si Pixelify confunde cifras pequeñas, usar Crimson Pro para tablas, alinear la coma decimal y conservar Pixelify en marcadores grandes. Probar Ñ, tildes y signos. No reducir la fuente para salvar una fila demasiado ancha.

## 3 · Los diez segundos de Steam

Propuesta de montaje con material original del juego. El orden de rodaje puede variar. Para continuidad usar al mismo luchador y su equipo real. Los saltos temporales se presentan como montaje de carrera.

| Tiempo | Mejora de mayor impacto | Lectura buscada |
|---|---|---|
| 0–2 s | Coliseo a vista alta. Apagar contraste en gradas y encender reflejo de una sola hoja antes de un bloqueo. | «Mis gladiadores luchan solos». |
| 2–4 s | El escudo cae, el arma cambia de mano y se ilumina la zona lesionada. Ordenar destellos y número de daño alrededor de ese gesto. | «Ese golpe cambió la pelea». |
| 4–6 s | Corte a la Villa con humo y carros. Acercamiento editorial al mismo estandarte de Barracas y al Patio. | «Dirijo esta escuela». |
| 6–8 s | Hospital junto al ciprés, camilla seleccionada y detalle del brazo de ese gladiador. | «Las heridas vuelven conmigo». |
| 8–10 s | Tras un salto en el tiempo, retrato grabado en el Atrium, apodo y una frase breve. | «La gloria es eterna. Tus gladiadores no». |

**Cápsula.** Una composición aparte. Perfil del casco con una muesca reconocible, mitad iluminado por la arena y mitad tallado en piedra. Laurel incompleto y título sobre carbón. Ensayar una miniatura a 320 px de ancho. Si el casco y el título se confunden con el público, eliminar primero el público. No prometer escenas o decisiones que aún no existan.

## 4 · Secuencia de producción para aprobar

| Orden | Entregable | Criterio antes de seguir |
|---|---|---|
| F2.2a | Hoja de componentes del tema con marcos, siete niveles de letra, símbolos de estado, barra común, pestañas, tabla y diálogo. Prototipos de Villa con aviso y comparador con reliquia. | Ver simultáneamente seis edificios, la selección de objeto y las diferencias numéricas en sus respectivas vistas. Sin escalado desigual ni solape de acciones. |
| F2.2b | Aplicar primero a Patio y las seis fichas. Después Hospital, Mercado, Inventario y Forja. Cerrar con Competencia, Atrium, ceremonias e inicio. | Ir de gladiador a compra, comparación y regreso sin perder selección. Inspección y confirmación separadas. Repetir con ratón, teclado y toque. |
| F2.3a | Crear una lámina de poses del mismo gladiador a 96×96 con capas, mano izquierda, equipo caído, cicatriz y retrato. Derivar un busto y un sello desde esa identidad. | Reconocer a Ferox en Patio, cama, duelo, rudis y placa. Un objeto oculto o caído no aparece en dos manos. |
| F2.3b | Kit de teja, mármol, bronce, telas, hierbas y estandartes. Villa → Patio → Hospital → Atrium → podio de Roma. | Diferenciar edificio bloqueado, operativo y mejorado sin leer la etiqueta. Revisar a tamaño de juego y como miniatura. |
| F2.4a | Arena con masas de público, luz direccional, polvo y sombra de contacto. Ensayar el encuadre existente de 0,91–1,06 y cierre a 1,27 antes de retocar zoom. | Leer punta de lanza, doble arma y arma caída en extremos y en cuerpo a cuerpo. Ningún rótulo sobre el rostro. |
| F2.4b | Orden visual de derrota técnica, cambio de mano, habilidad, crítico y daño ordinario. Coordinar pausa de impacto, cámara y destello. Dejar puntos de sincronía para audio en F2.5. | Repetir una misma pelea a ×1 y ×2, con movimiento reducido y con efectos normales. Misma resolución de daño, stamina y tiempos de simulación. |

**Prueba transversal.** Guardar pares de capturas con los mismos datos a 1600×900 y 1280×720, tanto con la base del proyecto como con distribución compacta. Añadir 1920×720 para los bordes. Incluir nombres largos, diez gladiadores, cinco camillas, siete ranuras de habilidad, una reliquia y 501 placas. Evitar el desplazamiento horizontal. En cada vista comprobar que se puede identificar al sujeto, la decisión y su consecuencia antes de abrir detalles.

**Límite de esta entrega.** Quedan pendientes la implementación, las pruebas de entrada y movimiento y el ensayo de comprensión con jugadores. Los tres riesgos económicos se revisan en el control de F2.8 de la [hoja de ruta](ROADMAP_STEAM_1_0.md).
