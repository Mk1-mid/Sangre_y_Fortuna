# Sangre por Fortuna · Expansiones

Para decidir qué entra en el juego base después de los bloques actuales, consulta la [hoja de ruta de Steam 1.0](ROADMAP_STEAM_1_0.md). Aquí conservamos las ideas de expansión sin comprometer fechas.

## Conocimiento de armamento · Idea futura

El Herrero podría aprender familias mediante planos, encargos, eventos diplomáticos y comerciantes extranjeros. Por ejemplo, un intercambio con Tracia podría enseñar la sica y otro con Dacia la falx. Cada campaña delimitaría las técnicas disponibles según su época. Esta idea queda fuera de 3D.5 y no añade requisitos a las compras actuales.

Documento de diseño abierto. Las propuestas siguientes quedan pendientes de implementación y balance. La campaña base sigue centrada en Roma.

## Duelo de honor

Cuando se active la rotura de armas en modos extremos, perder la última arma ofensiva podrá abrir una decisión. El desarme temporal de 3A sigue su curso normal y nunca detiene la pelea para preguntar.

1. Resolver primero el impacto, sus estados y cualquier derrota por HP. Si alguien ya cayó, conservar el resultado. Una incapacitación real impide continuar.
2. Si queda un solo gladiador armado y ambos pueden pelear, detener la simulación antes del siguiente ataque. Comprobar ambas manos, incluida una posible arma de reserva. Una hoja rota entre dos hachas no basta.
3. **Decide quien conserva el arma.** Si es del jugador, mostrar dos botones grandes con sus consecuencias. Si es rival, hacer una sola tirada y anunciar su decisión. Propuesta inicial de 35 % de aceptar el reto, ajustable por personalidad, afinidad y prestigio tras medirlo. El jugador siempre elige cuando le corresponde.
4. **Reclamar victoria** registra el triunfo por desarme y concede la recompensa normal. Si el rival es incapaz de seguir, registrar victoria por incapacitación sin ofrecer el reto.
5. **Continuar por honor** deja a un lado armas y escudos de ambos hasta que termine la pelea. Se conserva el daño, la fatiga del combate, la stamina y el tiempo restante de los estados. Se reanuda a puño limpio. El favorito puede perder. Si ambos pierden su última arma simultáneamente y siguen aptos, continuar desarmados sin conceder una victoria automática.

La decisión se presenta una sola vez. Durante la pausa se congelan IA, contacto, pulsos y recargas. Al reanudar se recupera la velocidad elegida. El arma entregada voluntariamente vuelve intacta. Distinguir siempre arma apartada, desarmada temporalmente y rota.

### Recompensas propuestas

Quien renuncia a la victoria inmediata gana prestigio individual por el gesto, incluso si pierde. Como punto de partida, probar +2 de prestigio y +1 de honra del Ludus. Para quien complete el reto, probar +10 % de XP sobre la base obtenida y +1 de afinidad con el patricio patrocinador si valora el gesto. No inventar un patrocinador si no hay contrato. Mostrar los beneficios antes de elegir.

Una única liquidación por combate, un único avance de día y un único resultado para contratos y misiones. Excluir prácticas, repeticiones de la misma decisión y roturas provocadas fuera de combate. Separar la recompensa deportiva del reconocimiento al gesto.

### Prestigio de cada gladiador

Evaluar una escala de 0 a 100, con 0 para partidas anteriores. Guardar en la ficha personal junto con victorias memorables, rivales vencidos y duelos de honor. La honra pertenece al Ludus, la afinidad a cada relación y el prestigio al luchador. Probar invitaciones, contratos personales, apodos y reacciones del público antes de considerar ventajas de combate.

### Combate desarmado

Partir del perfil desarmado de 3D.1. Explorar golpes contundentes de corto alcance, guardia, empuje, agarre, derribo y contraataque frente a armas largas. Posibles escuelas futuras de pancracio, lucha, pugilato con cestus y artes marciales chinas. Evitar cadenas de control sin oportunidad de respuesta.

## Arsenal y campañas culturales

Cada modelo combina familia, procedencia, material, calidad, empuñadura y ranura. Separar rareza de tier. Reservar la durabilidad para eventos o modos que la activen expresamente. El valor cero indica que la pieza es irrompible. Las expansiones deberán aportar sus propios modelos, arte original, técnicas y pruebas de compatibilidad.

| Campaña propuesta | Modelos para investigar | Identidad jugable |
|---|---|---|
| Roma · Juego base | Gladius, pugio, scutum, tridente y red | Disciplina, presión y guardia |
| Egipto · Las arenas del Nilo | Khopesh, hacha, arco y escudo | Desvío y control |
| Pueblos nórdicos · Hijos de la tormenta | Hacha danesa, seax y escudo redondo | Presión, furia y doble hacha como variante libre |
| China · El mandato del dragón | Jian, dao, qiang, guandao y ballesta | Distancia y combinaciones |
| Japón · El camino del acero | Katana, wakizashi, yari, naginata y kusarigama | Precisión y contraataque |
| India · Los reinos del elefante | Talwar, katar, gada, chakram y urumi | Trayectorias y ritmo |
| Mexicas · El sol de obsidiana | Macuahuitl, tepoztopilli, chimalli y átlatl | Captura, filos insertados y algodón acolchado |
| Estepas · Señores del horizonte | Arco compuesto, sable, lanza y lazo | Hostigamiento y futura movilidad montada |

Validar época, territorio, terminología y contexto de cada colección antes de producirla. La campaña histórica limita los cruces por época. Imperios alternativos permitiría intercambio cultural y Arena eterna ofrecería torneos libres entre épocas.

## Secuencia de trabajo

| Fase | Alcance |
|---|---|
| 3D.1 | Recursos, familias, ocho ranuras, perfil desarmado y durabilidad inactiva |
| 3D.2 | Mano secundaria, doble hacha, empuñadura versátil y ataques con coste propio |
| 3D.3 | Mezcla de daño cortante, perforante y contundente |
| 3D.4 | Protección por material y carga según fuerza |
| 3D.5 | Variantes romanas T1–T4, brazales y grebas |
| 3D.6 | [Cinco reliquias históricas](CATALOGO.md#3d6--reliquias-históricas), tributo legendario y crónica de portadores |
| 3D.7 | Comparador de equipo y sprites por mano y extremidad |
| 3D.8 | Dominio de familias, ambidestreza, planos, personalización y desmontaje |
| 3D.9 | Simulaciones, balance de combinaciones y migración |

Después vendrán daño localizado, lesiones y medicina. El duelo de honor requiere primero combate desarmado operativo y una regla de rotura optativa. Ninguna campaña adicional es requisito para cerrar el juego base.

## Después de la 1.0 · Bestiario y Venationes

Reservar combates por equipos y animales aliados o enemigos. En 2v2 y 3v3, mantener un retrato compacto por participante y ampliar la silueta del individuo elegido mediante toque en el retrato o en el terreno. Permitir fijar la selección e inspeccionar en pausa. En 1v1 se podrán mostrar ambas siluetas.

Cada perfil anatómico definirá zonas, distribución de impactos, funciones y dibujo. Explorar felinos, cánidos, úrsidos, ungulados, équidos y elefantes. Por ejemplo, una lesión trasera podría impedir el salto del león mientras conserva la mordida. El bando cambia el marco de la ficha, nunca la anatomía. Estudiar domadores y cuidados del bestiario después de validar primero la gestión humana.


## Después de la 1.0 · Ligas de Fantasmas

**Primera prueba local.** Compartir una instantánea de un campeón por archivo o código autocontenido. El identificador GLD pertenece a la escuela de origen y por sí solo no permite reconstruir un gladiador. Exportar solo su perfil público de combate, con versión del formato y reglas, arquetipo, aspecto, equipo, maestrías, atributos y selección de habilidades. Excluir datos de la partida, rutas locales y expedientes privados.

El receptor revisa una ficha previa y disputa en su Arena un duelo ceremonial contra la IA local. Validar tamaño, versión, ranuras, valores y objetos contra el catálogo antes de crear una copia temporal. Conservar intactas ambas carreras, inventarios, reliquias, HP y economía. Mantener los resultados amistosos en una sección propia del Atrium, separados de los récords oficiales.

**Si la prueba funciona.** Explorar retos semanales y torneos comunitarios con reglas y semillas publicadas. El intercambio directo entre amigos no requiere un servidor de combate. Una clasificación pública fiable necesitaría validar resultados y moderar contenido. Evaluar esos costes por separado. El PvP en tiempo real queda fuera del alcance de Steam 1.0.
