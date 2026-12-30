# Sangre por Fortuna · Hoja de ruta hacia Steam 1.0

**Estado** · Fase 1 completada en Godot 4.8. Fase 2 en validación de la candidata 0.2.9 con tutorial, controles y demo de diez días. La prueba externa y la fecha de lanzamiento siguen pendientes.

**Promesa al jugador** · Dirige una escuela de gladiadores, prepara cada duelo y vive con las consecuencias. «La gloria es eterna. Tus gladiadores no».

**Prueba de identidad** · Al terminar una sesión, ¿puede el jugador contar la historia de uno de sus luchadores y explicar por qué quiere jugar un día más?

Imaginemos a Marcus. Costó 300 de oro, sobrevivió a 23 combates, perdió un ojo y ganó tres campeonatos. Con la final a un día de distancia, el jugador debe decidir si lo arriesga o manda a su aprendiz. Esa decisión guía el diseño. Las cifras y la lesión son ilustrativas.

## 1. Orden de trabajo

| Orden | Prioridad | Entrega | Condición para avanzar |
|---|---|---|---|
| 0 | Completada | Base mecánica 3A–3G | Reglas, migraciones y balance validados |
| 1 | Completada | [Campaña completa y memoria del Ludus](CATALOGO.md#fase1-cierre) | Una partida deja una historia propia y llega a un desenlace |
| 2 | P0 | Primeros 30 minutos y experiencia de PC | Un jugador nuevo prepara un duelo y entiende sus consecuencias sin ayuda |
| 3 | P0 | Demo y prueba con público externo | Hay evidencia de interés y una lista de problemas reproducibles |
| 4 | P0 | Candidata de lanzamiento y tienda | Se supera la lista de salida en Windows |
| 5 | P1 | Mejoras de alto impacto | Entran según las pruebas y el tiempo disponible |
| 6 | Futuro | Expansiones | Se evalúan tras estabilizar la 1.0 |

P0 bloquea la salida según esta propuesta interna. P1 puede esperar. Preparar la parte administrativa de Steam en paralelo desde que se decida publicar. Si falta tiempo, recortar primero P1 y preservar la campaña, los guardados y la claridad del combate.

### Punto de partida

Conservar el [catálogo y las reglas actuales](CATALOGO.md), la [villa y el patio](ROADMAP_VISUAL_LUDUS.md) y el [estándar de pixel art](ESTANDAR_PIXEL_ART.md). Ya hay cinco arquetipos, 80 habilidades, 100 objetos y ocho ranuras. La prioridad es hacer visibles las decisiones que permiten.

- [x] 3D.6–3D.9 · Armas históricas, presentación del equipo, dominio y personalización, simulaciones y migración. Ver [catálogo](CATALOGO.md).
- [x] 3E–3G · Daño localizado, lesiones, medicina y progresión. La protección localizada sustituyó el 25 % provisional de DEF. Ver [catálogo](CATALOGO.md).
- [ ] Repetir los enfrentamientos de 3D.5E en condiciones de campaña. Cassius ganó 95 de 120 y Titus 14 de 120 en sus configuraciones de referencia. Comparar también a igual presupuesto y con equipo alternativo antes de retocar una clase. Registrar duración, derrotas por daño mínimo y coste de recuperación.

## 2. Fase 1 completada · Una escuela con memoria

**Cierre F1.1–F1.10.** La carrera y el expediente alimentan la crónica. Un veterano puede solicitar la libertad por servicio, gloria o desgaste. Los retirados que se convierten en Doctores mantienen su identidad y su linaje. La final permite elegir continuidad libre, sucesión o una nueva escuela.

- [x] [Carrera, cicatrices y apodos](CATALOGO.md) y [decisiones de libertad](../godot/tests/test_rudis.gd).
- [x] [Atrium y linaje](../godot/tests/test_memorial.gd), [archivo de 501 retirados](../godot/tests/test_archivo_largo.gd) y [cierre de campaña](../godot/tests/test_campana.gd).
- [x] [Controles de 100, 365 y 730 días](CATALOGO.md#fase1-cierre). El balance tardío y el ritmo de retiro de las plantillas amplias quedan como observaciones para las pruebas de jugadores.

| Entrega mínima | Cómo comprobarla |
|---|---|
| Ficha de carrera con fecha de ingreso, coste, combates, victorias, derrotas, títulos, lesiones y último rival | Desde Barracas se reconstruye la carrera después de guardar y cargar |
| Apodos ganados por hazañas y cicatrices vinculadas a heridas reales | La ficha explica el origen de cada marca y conserva la identidad al cambiar equipo |
| Crónica breve de hitos, récords, memorial de caídos y salón de la fama | Un fallecido deja su historial sin ocupar litera. Un homónimo conserva su propia historia |
| Relación médico–paciente | Recordar lesiones y tratamientos compartidos para contextualizar cicatrices, apodos y la decisión de retiro. Sin efectos jugables en 3F.1–2 |
| Retirada voluntaria con confirmación y resumen de carrera | Se entiende qué se pierde, qué ocurre con el equipo y qué queda registrado |
| Final de campaña, derrota y nueva partida | Definir el objetivo de la liga máxima, celebrar el desenlace y permitir empezar de nuevo sin sobrescribir por accidente |

Usar identificadores estables y registrar hitos al resolver el resultado una sola vez. Para partidas antiguas conservar lo conocido y mostrar «Sin registro» donde falten datos. No inventar victorias ni heridas previas.

**Prueba de campaña** · Jugar desde cero con una plantilla barata, otra centrada en un campeón y otra rotativa. Revisar economía, raciones, recuperación, reclutamiento de emergencia, contratos y crisis. Distinguir una derrota definitiva de una mala semana recuperable. Comprobar que guardar y cargar antes y después de una final no duplica días, recompensas ni títulos.

## 3. Fase 2 · Primeros 30 minutos en PC

[F2.1 · Auditoría visual y dirección artística](AUDITORIA_VISUAL_F2_1.md) · Dirección aprobada. F2.2 aborda navegación y componentes comunes, F2.3 personajes y arquitectura, F2.4 legibilidad del combate, F2.5 sonido, F2.6 tutorial, F2.7 controles y accesibilidad y F2.8 la preparación de la demo.

| Momento orientativo | Acción del jugador | Señal de comprensión |
|---|---|---|
| 0–5 min | Entrar en la villa, conocer a dos luchadores y elegir uno | Identifica salud, fatiga y coste de arriesgarlo |
| 5–15 min | Comparar equipo y preparar el primer duelo | Entiende alcance, carga, ventaja y riesgo |
| 15–20 min | Ver el combate, pausar y cambiar velocidad | Puede explicar un golpe decisivo por su efecto y etiqueta |
| 20–30 min | Leer el cierre de día y curar, entrenar o reclutar | Elige su siguiente objetivo sin buscar instrucciones externas |

- [ ] Guía integrada, breve, omitible y consultable de nuevo. Introducir las opciones cuando se necesitan.
- [ ] Probar ratón, rueda, teclado, atajos de pausa y velocidad, Escape para volver, foco visible y ayudas al señalar o tocar. Conservar controles táctiles de al menos 56 px y el acceso sin cursor.
- [ ] Revisar 1280×720, 1920×1080 y formato ultrapanorámico. Garantizar texto legible, comparación de objetos sin cortes, escalado, ventana y pantalla completa.
- [ ] Pulir los impactos por familia de arma, bloqueos, esquivas, estados y golpe final. Combinar sonido, silueta, texto y color. Evitar que los efectos tapen el resultado.
- [ ] Afinar ambiente de villa, público, victoria y derrota. Separar música y efectos. Ofrecer ajustes persistentes de sangre, destellos, sacudida y movimiento de cámara.
- [ ] Completar español e inglés en interfaz, tutorial, objetos, eventos, desenlaces y tienda. Validar textos largos, plurales, fuentes y nombres propios.

### F2.8 · Candidata interna 0.2.9

- [x] Separar campaña completa y demo de diez días. Al regresar de la última jornada se muestra el cierre y la invitación a la lista de deseados. Guardados separados.
- [x] Verificar la curación del ingreso tras recargar, el reposo al 4 % y 8 %, las escoltas y los tres modificadores de campaña.
- [x] Comparar seis campañas de 365 y 450 días. Ver [métricas y método](CATALOGO.md#campañas-de-estrés). El oro sigue creciendo incluso con muertes y sustituciones. En diez plazas el primer rudis se resolvió el día 165 con actividad diaria y el 358 con tres duelos semanales.
- [ ] Validar en Ally física el recorrido de un fundador, gatillos en tablas y menús, ventanas emergentes, audio y reanudación de la demo.
- [ ] Preparar depósito de Steam con la característica demo, enlazar la ficha de tienda al recibir AppID y verificar el paquete externo.

#### Balance pendiente tras la prueba interna

Contrastar con los [resultados de F1.10](CATALOGO.md#fase1-cierre). No anticipar cambios de precios ni requisitos hasta comparar estrategias.

- [ ] **Excedente tardío.** Revisar los 156.936–179.609 de oro al día 730. Medir ingresos netos por fuente, días sin gasto útil, compras avanzadas y gasto médico. Comparar el juego actual con posibles gastos voluntarios de prestigio o costes de liga alta, preservando la recuperación de emergencia.
- [ ] **Ritmo del rudis.** En diez plazas la primera petición se atendió el día 369. Separar el día de elegibilidad, la petición y su resolución. Comparar concentración de duelos y rotación, y contar carreras y placas a 100, 365 y 730 días antes de decidir si cambia el requisito de servicio.
- [ ] **Ampliación de campañas agresivas.** Tras las pruebas en campaña Difícil y duelo Normal, repetir con las mismas semillas y topes de 2, 4 y 10 plazas. Contrastar Novato con Experto y Legendaria frecuentes. Medir muertes, heridas, sustituciones, gasto, hambre, deuda, pausas sin combatiente, retiros y tiempo hasta el campeonato. Investigar cualquier bloqueo inevitable y verificar que triaje y reclutamiento sigan siendo accesibles.

## 4. P0 · Demo y validación externa

**Corte propuesto** · Hasta 30 días de juego o el cierre del primer torneo, lo que ocurra antes. Incluir primera liga, varios arquetipos, mercado, equipo, mejoras de villa y consecuencias reales. Ajustar el calendario si impide llegar al torneo. Cerrar con la crónica de la escuela y acceso a la lista de deseados.

- [ ] Distribuir primero una compilación de prueba privada, por ejemplo en itch.io. Usar guardados separados y probar la importación a la versión completa sobre una copia antes de ofrecer continuidad.
- [ ] Invitar a 20 personas ajenas al desarrollo, combinando aficionados a la gestión y jugadores nuevos. Observar sin explicar. Registrar dónde dudan, cuándo abandonan, a quién recuerdan y qué harían mañana.
- [ ] Usar como metas internas iniciales que 16 de 20 completen el primer combate sin ayuda, 14 expliquen una consecuencia, 12 recuerden a un gladiador por una hazaña y 12 quieran continuar. Anotar razones y repetir con gente nueva tras los cambios. Esta muestra orienta el diseño y no predice ventas.
- [ ] Corregir primero pérdidas de partidas, bloqueos, confusión repetida y estrategias dominantes. Si nadie recuerda a sus gladiadores, revisar la crónica y la presentación de consecuencias antes de ampliar el arsenal.

## 5. P0 · Publicación en Steam

### Tienda y visibilidad

- [ ] Confirmar el nombre comercial, disponibilidad y riesgo de confusión. Evaluar *Blood & Fortune* como título internacional y un subtítulo descriptivo propio. Mantener *Sangre por Fortuna* mientras se decide.
- [ ] Preparar identidad, datos bancarios y fiscales. Reservar el margen de [Steam Direct](https://partner.steamgames.com/steamdirect) para los primeros lanzamientos, con 30 días desde el pago y al menos dos semanas de página pública «Próximamente». Verificar condiciones y [tarifa por producto](https://partner.steamgames.com/doc/gettingstarted/appfee) antes de fijar fecha.
- [ ] Publicar la página cuando el juego sea representativo. Usar cápsulas legibles en miniatura, capturas reales y un tráiler que abra con una decisión difícil, muestre el duelo y cierre con sus consecuencias. Indicar con precisión idiomas, requisitos, violencia y funciones disponibles.
- [ ] Compartir clips en YouTube Shorts, TikTok, comunidades de estrategia e independientes y con creadores afines. Probar historias como «Del recluta más barato al campeonato», «Sobrevivió a 47 duelos» o seis meses de evolución visual, siempre con material real. Medir visitas, listas de deseados y pruebas de la demo antes de pagar publicidad.
- [ ] Revisar [Steam Next Fest](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest) si hay una edición compatible y la demo está estable. Reservar margen para la [revisión de la tienda y la compilación](https://partner.steamgames.com/doc/store/releasing).

### Lista de salida de Windows

- [ ] Crear y versionar el preset de Windows en Godot 4.8. El preset Android existente cubre otra plataforma. Excluir secretos, pruebas, partidas y la referencia Python del paquete distribuido.
- [ ] Ejecutar `probar.ps1`, repetir las simulaciones y probar la compilación exportada en un PC limpio desde Steam, con y sin conexión. Registrar versión, hardware, rendimiento, tiempos de carga y estabilidad en sesiones largas.
- [ ] Probar instalación, actualización, migración de partidas antiguas, recuperación ante archivo dañado, cierre inesperado, rutas con tildes y reinicio. Mantener copia recuperable antes de migrar.
- [ ] Revisar licencias y créditos de fuentes, música, efectos, arte y demás recursos. Comprobar que cada función anunciada funciona en el paquete publicado.
- [ ] Llegar a cero fallos conocidos que borren progreso, impidan completar la campaña o bloqueen el arranque. Preparar una compilación de respaldo, canal de soporte y procedimiento para publicar correcciones.

## 6. P1 · Mejoras que merecen una prueba

1. **Personalidad y rivalidades.** Dar rasgos reconocibles fuera del combate, recordar revanchas y permitir que un veterano retirado opte al puesto de Doctore mediante el sistema de personal existente.
2. **Espectáculo.** Variar caras, equipo, público y celebraciones. Acercar la cámara en momentos decisivos y devolver enseguida la vista táctica. Dar más vida a la villa según los hitos de la escuela.
3. **Steam Cloud y logros.** Priorizar la continuidad entre equipos. Probar conflictos, partidas sin conexión y dos usuarios en el mismo PC. Diseñar logros por hazañas memorables. Si se anuncian, pasan a la lista obligatoria de salida.
4. **Idiomas y plataformas.** Evaluar portugués de Brasil, alemán y chino simplificado según demanda. Mantener [Android](ANDROID.md) compatible y planificar su lanzamiento tras validar PC.

## 7. Modelo comercial y seguimiento

Propuesta de compra única sin anuncios ni microtransacciones. Evaluar **7,99 € en PC** dentro de un intervalo de 4,99–9,99 € según alcance, duración, recepción de la demo y juegos comparables. Para Android, estudiar 3,99–4,99 €. Son hipótesis pendientes de validación.

Como referencias personales del texto original, menos de 25 copias invitarían a revisar visibilidad y conversión, 100 serían una primera señal, 500 un resultado satisfactorio, 1.000 un éxito y 5.000 una oportunidad de ampliar el proyecto. Fijar un periodo de medición y calcular costes e ingresos netos antes de interpretar esas cifras. No equivalen a previsiones ni a umbrales de rentabilidad.

**Primera semana** · Atender fallos de arranque, pérdida de progreso y bloqueos. Publicar notas de cambios y problemas conocidos.

**Primer mes** · Revisar reseñas, motivos de devolución disponibles, dificultad, duración y solicitudes recurrentes. Decidir qué mejora gratuita merece el siguiente ciclo. Mantener campañas culturales, batallas multitudinarias, nuevos estilos y DLC en [Expansiones](EXPANSIONES.md).

### Referencias de diseño para las revisiones

| Referencia | Pregunta para Sangre por Fortuna |
|---|---|
| Gladiator Guild Manager | ¿Se entiende cómo la preparación cambió el combate automático? |
| Domina | ¿Se siente el impacto sin perder la lectura táctica? |
| Gladiator Manager | ¿Se reconoce de un vistazo qué necesita la escuela? |
| Battle Brothers y Football Manager | ¿Qué recuerdas de un veterano al perderlo? |
| Punch Club | ¿El pixel art comunica el progreso del personaje? |

**Primera tarea al cerrar 3G** · Grabar una partida nueva de 30 minutos sin intervenir, anotar las decisiones que el jugador no entiende y diseñar la ficha de carrera con los datos que ya produce el juego. Actualizar esta hoja tras cada ronda de pruebas.
