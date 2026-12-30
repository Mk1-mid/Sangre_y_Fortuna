# Sangre por Fortuna · Pixel art

- Lienzo lógico 1600 × 900, canvas_items y expand. Texturas Nearest sin mipmaps. Ajustar solo las posiciones de dibujo a píxeles enteros. La física conserva decimales.
- Villa de 1200 × 400 y Patio de 840 × 400. El dibujo fino de tejas, columnas, vetas y suelo usa media unidad del plano original. Se conservan los puntos de interacción y el tamaño base de los gladiadores.
- Patrón lógico de 48 × 48, ancla de pies (24, 46), escala local ×2 en Arena. La textura del cuerpo se genera a 96 × 96 y se dibuja a media escala antes de aplicar la escala del actor. Cada unidad lógica admite cuatro píxeles de detalle. Los realces del metal, broches, remaches y pliegues se generan una vez por textura y se reutilizan. Los retratos recortan el torso del idle original.
- Capas independientes en orden de profundidad, cuerpo, arma en la mano y defensa del brazo. El Retiarius lleva protección de hombro y brazo. El arma puede salir del lienzo del cuerpo. El extremo visual durante el impacto sigue al alcance físico.
- Estados idle, run, attack_light, attack_heavy, block/hurt y death. El pesado es una variante visual, sin multiplicador de daño. Las poses siguen al estado de la simulación.
- Paleta Romano en theme_romano.tres, arena #D8B888, oro #D9A441, acero #7D858C, cuero #5C3F2D, sangre #9E2A2B y sombra #1E1B18. Usar luces marfil, sombras tostadas y azul petróleo para el rival.
- El arte se compone en Godot y se guarda en caché. Usar azar visual separado y mantener independientes los tiempos, áreas de impacto y recompensas.

## Arena 2.0

- Vista elevada con pista ovalada. Cada dos unidades de simulación equivalen a una de dibujo antes del zoom. Proyectar pies, alcance, sangre y efectos con la misma transformación.
- Camera2D sigue el punto medio con suavizado. Zoom de 0,91 a 1,06 según distancia y 1,27 en el remate. El HUD queda fijo en CanvasLayer.
- Gradas con pasillos, público en tres poses y tribuna central. Sangre persistente y polvo de 1 a 3 píxeles lógicos. El público reacciona a críticos y al desenlace.

## Referencia para el menú

En el vídeo 1000134589.mp4, alrededor de 0:37, el Ludus se recorre desde una vista elevada con recursos arriba y cuatro accesos ilustrados abajo. Entre 0:45 y 1:00, la vista de edificio combina ilustración a la izquierda y gestión a la derecha. Para una futura revisión del menú, conservar esos principios de navegación con edificios, emblemas y dibujos propios. Mantener los retratos de Barracas.
