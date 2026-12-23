# Fase 4 — primera entrega de arte original, prototipo 0.2.3

## Dirección y producción

Estilo juguete bio-mecánico de Mutant Factory: siluetas amables, ojos grandes, cápsulas luminosas, colores turquesa/lima/naranja y diferenciación por familia. Cada rareza tiene cuatro piezas originales, no meros recolores. No se reutilizaron personajes, modelos, texturas, marcas ni niveles ajenos. Sin Meshy, Tripo ni servicios de pago. Se comprobó por `inspect` la sesión Marco Blender del proyecto, pero se construyó una escena nueva mediante el ejecutable local de Blender 5.1.2 y código Python revisable para no modificar el archivo BridgeSmoke abierto.

| Rareza | Cabeza | Torso | Locomoción | Accesorio |
|---|---|---|---|---|
| Común | Drac | Redondo | Elásticas | Bobina |
| Poco común | Chispa | Mecánico | Ruedas Dobles | Cristal |
| Rara | Gel | Reactor | Turbo | Prisma |
| Épica | Planti | Nova | Titán | Cometa |
| Legendaria | Solar | Fénix | Gravitón | Doradas |
| Mítica | Eclipse | Pulsar | Quantum | Nebulosa |
| Secreta | Paradoja | Infinito | Dimensionales | Vacío |

## Entregables versionados

- `assets/source/mutants/MutantFactory_Modular.blend`: colección con los siete conjuntos y 28 colecciones de módulo; 318 elementos de malla editables, pivotes, materiales, luces y cámaras. Archivo guardado por Blender antes del render. La fuente Python es original, sin dependencias pagadas.
- `assets/export/mutants/p01.glb` a `p28.glb`: 28 mallas estáticas con materiales incluidos; cada archivo tiene una malla agrupada por materiales, origen en el acople correspondiente. `Drac_Starter_Idle.glb`: demo de cuatro pistas de transformación rígida, sincronizadas en concepto, de cuatro segundos. No constituye un esqueleto R15 ni una animación publicada de Roblox; para una futura importación de animación FBX debe consolidarse el clip o animarse el modelo dentro de Studio.
- `assets/source/mutants/design.json` y `mesh_report.json`: definición de formas, medidas, paleta, triángulos, mallas y tamaños; `CreatureArtData.luau` generado desde la misma receta.
- `assets/preview/Drac_Starter.png`: render de Blender con otros prototipos de fondo. `Studio_Rarities.jpg`: captura real del DataModel Client, galería temporal con las siete combinaciones de rareza (secreta, mítica, legendaria, épica, rara, poco común, común de izquierda a derecha). La galería es solo de QA y desaparece al detener Play.

### Validación del archivo

La comprobación `python tools/verify_creature_art.py` verificó los encabezados GLB v2, longitud, malla, normales, materiales, recuento de índices/triángulos y cuatro pistas de 4 s. 60,612 triángulos en los 28 módulos; máximo por módulo 4,256, mínimo 852, por debajo del límite de 20,000 por malla [especificaciones Roblox](https://create.roblox.com/docs/art/modeling/specifications). Los 318 componentes tienen 0 aristas no manifold según el análisis de Blender. Son cascarones cerrados que se superponen para formar el diseño; no es una certificación de una única malla unida ni de impresión 3D. Los 29 GLB ocupan en conjunto 3,009,596 bytes. El archivo .blend contiene 502,648 bytes, guardado por Blender, y se validaron sus exportaciones; no se reabrió el archivo posteriormente. La captura del segundo render de Blender se interrumpió por un control de seguridad de ejecución relacionado con posible telemetría externa no autorizada; no se reintentó esa operación. La galería de las siete rarezas se comprobó en Roblox Studio en su lugar.

## Contrato de acoples

Roblox: Y arriba, -Z frente, studs. Blender: Z arriba, +Y frente, 0.28 m por stud. Coordenadas compartidas del origen de criatura:

| Ranura | Socket (x,y,z) en studs |
|---|---|
| Cabeza | (0, 2.75, -0.40) |
| Torso | (0, 1.75, 0.24) |
| Locomoción | (0, 0.80, 0.25) |
| Accesorio | (0, 1.70, 1.50) |

Cada GLB se exporta relativo a su socket; no aplicar un segundo desplazamiento a un archivo ya posicionado. `CreatureVisual` reconstruye modelos nativos con los mismos sockets; las versiones GLB tienen biseles y malla de mayor fidelidad, NO son las mallas que actualmente se ven en Roblox. El lugar sigue sin publicar: `get_permissions` devolvió `PLACE_NOT_PUBLISHED`; no se solicitaron permisos, no se crearon activos permanentes ni se publicaron mallas. La subida requiere autorización del creador y verificación de gratuidad, importación de escala/materiales/orientación. No se utilizó una ruta alternativa para saltarse permisos.

## Integración jugable en Studio

- Modelo modular nativo en máquina y ViewportFrame del ensamblaje. Mezcla cualquier pieza de cada ranura; no cambia costes, tasas, ID de pieza, mutación ni inventario.
- El cliente dibuja las siluetas de oferta ancladas, y sigue la raíz de oferta replicada por el servidor. La primera implementación con soldaduras no siguió el Tween en Play; se corrigió y se midieron 56 muestras, con un error máximo de 0.103 studs respecto a raíz. El precio, disponibilidad y reserva siguen validados exclusivamente en servidor.
- Animación idle de cabeza/torso/locomoción/accesorio a 15 Hz solo cerca de cámara, sin mover los hitboxes de servidor. Visual de oferta a 24 Hz y hasta 130 studs, sin duplicar geometría de red. Medición directa del giro del módulo y cero movimiento de hitbox. La prueba de Inferno desencadenó efecto luminoso, recompensa y puntos del reactor.
- Mejoras de arte nativo de la base, transportador y terminales, y reactor físico junto al huerto. Son primera iteración del escenario, no mallas Blender de las estructuras. Se conservaron posiciones de prompts y objetos de juego.
- Suite `PrototypeTests`: 22/22, incluyendo las 19 reglas anteriores, los 28 acoples y límites, combinación de rarezas con Inferno y escalado/seguimiento de la oferta. Startup sin errores en consola. Partida: E abrió ensamblaje, vista previa mostró Drac, confirmación instaló cuatro módulos y 10 M/s; tres lanzamientos válidos desbloquearon Inferno, 200 M y 2 puntos; compra validada con prompt real de #2 (160 M), saldo 40 M, cinco piezas y una carga, oferta retirada. En otra sesión limpia, E abrió el reactor comunitario desde la estructura física. Se posicionó el avatar para pruebas (no se alteró el perfil ni la economía).

## Trabajo restante antes del beta

No confundir presupuesto triangular con prueba de FPS; medir el juego con varios jugadores y dispositivo móvil, incluidas condiciones de streaming. La ruta de exportación no se probó con mallas MeshPart reales en Roblox publicado. Resta ejecutar esa importación cuando se autorice y verificar color/escala, optimizar cantidad de instancias y producir los modelos Blender de laboratorio/máquinas/huerto, animaciones de reacción y temas cosméticos dorado/galáctico/holográfico. No cambiar las estadísticas por arte o cosméticos. No se publicará ni se gastarán Robux para completar la fase artística.
