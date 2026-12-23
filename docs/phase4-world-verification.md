# Fase 4 - kit industrial, experiencia privada y versionado

## Arte original

Nueve modelos Blender: `ConveyorGate`, `AssemblyBench`, `StorageVault`, `IncubatorStage`, `Reactor`, `Collector`, `ContractTerminal`, `ChilePlant`, `BerryPlant`. Fuente editable `assets/source/world/MutantFactory_WorldKit.blend`, exportaciones `assets/export/world/*.glb`, paleta y geometría reproducible en `tools/world_design.py`. Se generó una escena nueva con Blender 5.1.2 en modo sin red; no se modificó el archivo abierto del usuario. Blender guardó el .blend y 9 GLB; hubo un aviso de escritura de miniatura fuera del proyecto, sin fallo de guardado del modelo.

`python tools/verify_world_art.py`: 9/9 GLB válidos, 85 objetos de malla, 12,352 triángulos totales; ninguna malla supera 20,000 triángulos, 0 aristas no manifold según el análisis de Blender; sin imágenes externas. `python tools/verify_creature_art.py`: 28 GLB estáticos, 60,612 triángulos y demo idle de 4 segundos. No se utilizaron servicios pagados. No es una prueba de FPS ni una certificación de mallas Boolean-union únicas.

Mapa: seis laboratorios con máquinas nuevas, paso central con portal industrial, luces de navegación, plantas diferenciadas y reactor. `WorldArt.place` dibuja geometría local a partir de la receta o clona únicamente una plantilla verificada en `ReplicatedStorage/MFWorldModels`. Las anclas invisibles originales siguen siendo las únicas usadas por el juego para colisiones, proximidad e interacciones. No se cambió el balance. Se acortó el alcance de los carteles tras comprobar visualmente superposición en la primera prueba. Captura real de edición `assets/preview/WorldKit_Studio.jpg`.

## Roblox Studio

Con autorización se creó la experiencia **Mutant Factory**, universo `10793646570`, lugar `134279673994656`. El cuadro Gestionar audiencia confirmó que solo está disponible para el propietario y colaboradores; no se activó lanzamiento público, no se invitó a personas ni se activó la creación en equipo. Se desactivó el intercambio de datos para entrenamiento en el diálogo de creación. Se conservó una copia local del proyecto previo en `studio/MutantFactory.precloud.rbxl` (ignorada por Git).

La sincronización nativa de scripts siguió funcionando después de publicar. Dos sesiones nuevas Play ejecutaron `PrototypeTests` con 24/24 y cero errores; consola final `MF_PROTOTYPE_SERVER_READY`, `MF_SYNC_DISK_TO_STUDIO_V2`, `MF_CLIENT_SYNC_OK MF_SHARED_SYNC_OK` y `MF_PROTOTYPE_CLIENT_READY`. El mapa contiene seis laboratorios y 771 descendientes en edición. Guardado en Roblox: versión de lugar 3. El modo Studio simula almacenamiento en memoria; no se probó el DataStore remoto.

La importación por Open Cloud requiere `asset:read`, `asset:write` y una carpeta local compartida con Assistant. Los dos scopes están concedidos; `get_permissions` mostró `upload_directories: []`. La solicitud de autorizar únicamente `assets/export` está pendiente. No hay IDs de activos importados todavía. No se intentó eludir esta puerta de acceso ni se gastaron Robux. El código actual conserva la representación nativa de las piezas y máquinas hasta verificar escala, pivotes, colores, orientación, geometría y moderación de las mallas subidas.

## Versionado

Release Please se configura para `main`, con estrategia `simple`, manifiesto inicial `0.2.3` y Conventional Commits. Se crea una PR de release, se revisa y al fusionarla se etiqueta la versión; no publica en Roblox automáticamente. Ver `docs/release-workflow.md`. `version.txt` y el manifiesto coinciden. La ejecución en GitHub se comprueba por separado del análisis estático.
