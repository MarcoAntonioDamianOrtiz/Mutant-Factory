# Mutant Factory

Juego original de Roblox para PC y móvil. Presupuesto de gasto nuevo: 0 MXN. Diseño aprobado: [GDD v0.2](docs/design/Mutant_Factory_GDD_v0.2.md).

## Flujo de Git
- `development`: rama de trabajo, commits y pruebas. Mantenerla activa para desarrollar.
- `main`: versión estable; promover únicamente cambios verificados. Nunca usar force push.
- El repositorio remoto es público. No guardar credenciales, datos de jugadores, sesiones del puente ni archivos privados.
- Script Sync versiona código, no la escena completa. Respaldar `studio/MutantFactory.rbxl` localmente antes de cambios importantes.

## Abrir el proyecto
1. Abrir esta carpeta en VS Code y la experiencia privada Mutant Factory en Roblox Studio. El lugar local `studio/MutantFactory.precloud.rbxl` conserva la copia anterior a la nube. No habilitar audiencia pública sin aprobación.
2. Script Sync nativo está configurado para estas raíces. Studio añade automáticamente el nombre de la carpeta a la ruta seleccionada:

| Roblox Explorer | Ruta de los scripts en disco |
| --- | --- |
| `ServerScriptService/MutantFactoryServer` | `src/server/MutantFactoryServer/` |
| `ReplicatedStorage/MutantFactoryShared` | `src/shared/MutantFactoryShared/` |
| `StarterPlayer/StarterPlayerScripts/MutantFactoryClient` | `src/client/MutantFactoryClient/` |

Si hay un conflicto al reabrir, revisar ambas versiones antes de elegir Studio o disco. Los nombres `nombre.server.luau`, `nombre.luau` y `nombre.local.luau` se convierten en Script (Server), ModuleScript y LocalScript. No usar otro sincronizador sobre estas raíces.

3. Blender 5.1: abrir una escena propia; en Modo Objeto, pulsar N, Marco 3D, Puente con ChatGPT. Seleccionar la carpeta `bridge/` del proyecto y Conectar puente local. Si la ruta se restablece al abrir Blender, volver a indicarla. Guardar fuentes artísticas en `assets/source/` y exportaciones en `assets/export/`.
4. No usar Meshy, Tripo, servicios pagos ni Robux para el desarrollo. Meshy excepcionalmente solo si gratuidad y licencia están confirmadas. Luau LSP y companion son opcionales, no instalados durante esta fase.

## Versión 0.41.0

[Instalación por secciones, ubicaciones y pruebas en Studio](studio/v041/README.md).

## Prueba rápida: prototipo (base de versionado 0.41.0)
Abrir `studio/MutantFactory.rbxl` y pulsar **Probar** (F5). Output debe mostrar `MF_PROTOTYPE_SERVER_READY` y `MF_PROTOTYPE_CLIENT_READY`. Los mensajes `MF_SYNC_*` siguen siendo sondas de sincronización de la fase 1.

1. Apareces con 100 Mutacoins, cuatro piezas y un laboratorio asignado. Acércate a ENSAMBLAJE y presiona E (o el prompt táctil). Selecciona las cuatro ranuras; el primer montaje cuesta 0 M y produce 10 M/s.
2. En COBRAR, recoge la producción. En el transportador, compra una oferta visible con M; tendrás una carga reservada. Deposítala en DEPOSITO para poder usarla. Cambiar piezas cuesta 25 M.
3. Abre INDICE para hojear el libro de las 28 piezas: cuatro por rareza, siluetas oscuras si no las has encontrado, vista 3D y produccion al descubrirlas. Las piezas iniciales cuentan como encontradas. El transportador y el ensamblaje muestran las 28 piezas con sus siluetas originales. Las mallas originales GLB importadas y verificadas ya se usan en las vistas del libro, transportador y mutantes; el arte nativo se conserva como respaldo. El balance sigue siendo experimental.
4. Selecciona Chile, apunta con la cruz al propio mutante y pulsa LANZAR; repite Chile y después Baya para descubrir Inferno. Un fallo no consume el alimento. Cosecha ambos alimentos en el huerto de tu parcela.
5. Acepta el CONTRATO de tu parcela y acierta tres lanzamientos de Practica, que no consumen ingredientes de receta. Cobra 60 M y puedes aceptar otro.
6. Abre REACTOR por el botón o el reactor físico junto al huerto: cada contrato completado aporta 1 punto y el primer descubrimiento 2. Vota x2 (12 puntos), x3 (24) o x4 (40). La mayoría activa el multiplicador de pesos de rarezas durante 5 minutos; después hay 10 minutos de enfriamiento. Los relojes de garantías permanecen independientes. No requiere Robux.

El mapa está construido reproduciblemente por `World.luau` y se genera de nuevo al iniciar el servidor; la geometría de edición es una vista generada para revisar el diseño. Las máquinas tienen anclas de juego independientes del arte original, definido por WorldArtData y WorldArt. Las plantillas importadas y verificadas pueden sustituir la representación nativa; editar únicamente una copia visual generada no modifica el generador. El archivo `.rbxl` local se mantiene fuera de Git; para reconstruir desde Git, crear las tres raíces de Script Sync descritas arriba y sincronizar los scripts antes de Play.

**Suite de reglas:** en una sesión Play abrir la barra de comandos del servidor o ejecutar con MCP en el DataModel Server: `print(game:GetService("HttpService"):JSONEncode(require(game.ServerScriptService.MutantFactoryServer.PrototypeTests)()))`. Debe devolver 40/40, sin errores. Usar una sesión nueva al cambiar módulos porque `require` cachea resultados.

## Arte modular original

Abrir [MutantFactory_Modular.blend](assets/source/mutants/MutantFactory_Modular.blend) en Blender 5.1: 28 módulos, siete conjuntos ensamblados, materiales y pivotes con idle de 4 s. Los GLB `p01` a `p28` viven en [assets/export/mutants](assets/export/mutants); `Drac_Starter_Idle.glb` es la demostración animada rígida. [Render Blender](assets/preview/Drac_Starter.png) · [Galería de las siete rarezas en Studio](assets/preview/Studio_Rarities.jpg).

La receta reproducible es `tools/creature_design.py`, la generación Blender `tools/build_creature_blender.py` y las comprobaciones offline `python tools/verify_creature_art.py`. Consulta [fase 4, primera entrega](docs/phase4-art-verification.md) antes de importar o modificar el arte.

**Limitaciones intencionales:** existe una experiencia privada en Roblox para pruebas y recursos; la audiencia continúa privada. Se habilitaron tres productos en v0.36.0. El guardado usa memoria en Studio; las sesiones Play nuevas reinician los datos. El adaptador DataStore para servidores publicados está preparado, pero aún no ha sido probado contra el servicio real. El archivo Blender `assets/source/BridgeSmoke.blend` es evidencia local del puente, no un recurso final. El balance, capacidad y progresión requieren pruebas de jugadores reales.

Consultar [verificación de fase 1](docs/setup-verification.md), [verificación del prototipo](docs/prototype-verification.md), [fase 3: balance, reactor y guardado](docs/phase3-verification.md) y [fase 4: arte modular](docs/phase4-art-verification.md).

## Arte industrial y releases

- [Kit editable de Blender](assets/source/world/MutantFactory_WorldKit.blend), [9 GLB](assets/export/world), receta compartida `tools/world_design.py` y comprobación `python tools/verify_world_art.py`.
- Las máquinas, portón del transportador, reactor y cultivos comparten medidas y paleta con el mapa en Studio. Los visuales de respaldo no afectan economía ni colisiones.
- [Flujo de releases](docs/release-workflow.md): Actions publica directamente al actualizar main con una version nueva. Consultar version.txt.

- [IDs oficiales de los 37 modelos importados](assets/roblox-assets.json); [libro abierto](assets/preview/Book_Common.jpg) y [piezas no encontradas](assets/preview/Book_Locked.jpg).
Estilos v0.5.0: Industrial inicial, Bioluminiscente +5% tras 3 contratos, Aurora +15% tras 15 contratos o Dorada +15% con el pase 2132904343 fuera de venta.
- [Entrega v0.3.0: pruebas y restauración de mallas](docs/phase5-verification.md).

## Consola de operaciones v0.4.0

- Menus originales: tienda, indice, mejoras, regalos, inventario, portales, reactor y ranking de la sesion.
- Suministros diarios y mejoras con Mutacoins; recompensa de comunidad pendiente de configurar su ID oficial.
- [Verificacion fase 6](docs/phase6-verification.md).

## Laboratorios v0.5.0

Seis parcelas de 48 x 48. El bono de un solo laboratorio se suma a los puntos porcentuales de eficiencia sobre la tasa base. Solo afecta la produccion. El banco conserva centesimas entre cobros.

Studio: 33/33 pruebas, seis parcelas sin solapamientos con cuatro interacciones cada una, tienda simulada en iPhone 13 horizontal y vertical. Pendientes: multijugador real, persistencia en vivo y prueba del pase. Actualizar la descripcion del pase antes de habilitar ventas.

## Galería de incubación v0.6.0

Compra el piso 2 por 1.200 M en el ascensor. Acércate al disco luminoso de tu parcela para subir o bajar. Las puertas son visuales y el servidor comprueba al propietario del ascensor. La galería exhibe dos especímenes y una hélice, sin modificar ingresos. El desbloqueo usa los contratos ya guardados.

[Escena Blender](assets/source/world/gallery/Gallery.blend) y [exportaciones GLB](assets/export/world/gallery). Regenerar con `python tools/gallery_design.py` y `blender --background --factory-startup --offline-mode --python-exit-code 1 --python tools/build_world_blender.py -- --gallery`. En Roblox se usa GalleryData con geometría nativa y cristal añadido por Gallery. No requiere importar GLB.

## Evolución científica v0.7.0

En v0.7.0 las seis parcelas de 48 x 48 tienen centros separados 120 studs en ambos ejes. La distancia mínima entre bordes es 72 studs. La plataforma mide 184 x 304. Los portales llevan a las estaciones de Biocultivo (rango 1, chile) y Genética (rango 3, baya). Las terminales permiten cultivar hasta tres alimentos cada dos segundos respetando la capacidad.

En Mejoras, abre Evolución y confirma el gasto. Los costes son 2500, 12000, 45000, 160000 y 500000 M. Se requieren 2, 3, 5, 8 y 12 contratos en el rango correspondiente. El ascenso reinicia el contador del rango y conserva contratos históricos, saldo sobrante, banco, mejoras, mutante, índice y laboratorio. Los bonos de rango 10/20/35/50/75% se sustituyen y se suman a la calibración y al laboratorio sobre la base.

Top global muestra los diez máximos por contratos en MFContracts_v1. Solo recibe totales de perfiles guardados y usa caché de 60 s. En Studio se desactiva la conexión real. Validación local de 37 reglas, distancias de las 15 parejas, bloqueo por requisitos, navegación al ranking y portal de Biocultivo. Faltan las pruebas con cuentas simultáneas y almacenamiento real.

## Huertos privados y línea industrial v0.8.0

Ocho parcelas de 48 x 48 en dos filas de cuatro. Centro de cada fila en X ±60, con Z -180, -60, 60 y 180. Los 72 studs entre bordes se conservan. Antes de abrir al público, ajustar la capacidad de la experiencia a ocho jugadores. Studio indicó 30 y el asignador admite ocho parcelas.

El huerto común y las dos estaciones públicas de cosecha de v0.7.0 se sustituyen por chile y baya en cada laboratorio. Solo el propietario puede cosechar. El rango 1 da tres chiles base y el 3 da tres bayas base. Tope de 12 por alimento. Los portales llevan a la parcela, la banda a su altura, el propio huerto, Brote y el reactor.

Brote vende mejoras permanentes por niveles. Las probabilidades x1/x2/x3 son 88/10/2 de inicio, 75/20/5 con regadera (250 M), 58/32/10 con pulverizador (1200 M) y 35/45/20 con lámpara (5000 M). Solo cuenta la última herramienta. El servidor comprueba saldo, distancia al puesto y nivel. La banda recorre Z -216 a 216 y conserva los siete carriles, las garantías y la compra exclusiva de cada oferta.

Pruebas Play: 40/40, compra de regadera por 250 M, cosecha propia, rechazo de cosecha ajena y observación de ofertas en tránsito en ambos extremos. Pendiente probar con ocho cuentas y guardado en vivo.

## Cultivos y avisos v0.9.0

La planta vuelve a crecer en cuatro segundos. La probabilidad de una variante especial es del 10 % y aumenta diez puntos con lluvia y diez con semillas, hasta el 30 %. Las semillas cuestan 350 M por diez cosechas. El dron polinizador cuesta 12 000 M tras la lampara y da rendimientos x1/x2/x3 del 20/50/30 %. El aura es visual.

Para comprobar la interfaz, observa la salida de la cinta desde el frente, acerca el personaje a dos piezas y abre la tienda de Brote tras usar el portal. Verifica que solo hay una oferta activa y que los avisos dejan libre el cierre.

## Animación y entorno v0.10.0

El cliente anima los cuatro módulos cerca de la cámara (90 studs). El servidor marca cada acierto con FedAt. Los efectos son piezas nativas de Roblox sobre los modelos existentes y no requieren comprar recursos. Para comprobarlos, ensambla el mutante, acierta un lanzamiento de práctica y prueba una cosecha especial. Las pruebas 44 y 45 cubren las cuatro órbitas y el equipo de las ocho parcelas.

## Valle de Esporas v0.11.0

La banda presenta cada pieza sobre un soporte de 4.06 studs dentro de su carril de 4.15. El cliente conserva la escala original de cada plantilla al calcular el tamaño de exposición. Las pruebas 46 y 47 verifican las 28 piezas y el aislamiento del paisaje respecto a colisiones y consultas físicas.

## Fachadas v0.12.0

En Tienda, selecciona un estilo y usa las flechas para examinar la entrada. Equipar es una acción separada. El visor usa la geometría de LabThemes y no modifica la parcela. Las pruebas 48 y 49 comprueban el cambio de decoración y la detección de proximidad de las puertas.

## Colección v0.13.0

Tras ensamblar, acierta Chile / Chile / Baya para descubrir Inferno. En Archivo > Mutantes puedes elegir Flora (Baya / Baya / Chile) o Volt (Chile / Baya / Chile). Cambiar el objetivo reinicia solo la receta parcial. Cada ficha conserva el último diseño completado y su nivel. Los contratos siguen disponibles con cualquier forma una vez descubierto Inferno. Las pruebas 50 a 53 cubren migración, validación, recompensas, evolución y cápsulas.

## Huertos e híbridos v0.14.0

En el puesto de Brote, elige Ampliar huerto. Sol vuelve a crecer en 8 segundos y Luna en 12. En Archivo > Mutantes > Híbridos, las pistas se habilitan con la semilla y las dos formas de origen. La receta exacta aparece tras descubrir el híbrido. El bono del nivel activo se suma a los demás porcentajes sobre la producción base.

Los objetivos se reinician a medianoche UTC y los lunes a medianoche UTC. El servidor cuenta cosechas exitosas y recetas terminadas, incluidas las repetidas. Los pagos son automáticos. Las pruebas 54 a 57 cubren el huerto, la progresión híbrida, los cambios de periodo y la migración.

## Eventos de fábrica v0.15.0

Pulsa el reloj junto a las Mutacoins. Cada diez minutos UTC empieza un evento de tres minutos. Durante la pausa de siete minutos se muestran las reglas del siguiente y los resultados del anterior entre los jugadores conectados. La tabla muestra hasta ocho participantes por servidor. Los puntos personales se reinician al cambiar de ronda.

| Evento | Cosecha | Acierto con alimento | Extra por receta | Aspecto |
| --- | ---: | ---: | ---: | --- |
| Erupción mutante | 2 | 1 | 2 | Magma |
| Lluvia de meteoritos | 1 | 2 | 2 | Estelar |
| Sobrecarga del reactor | 1 | 1 | 5 | Plasma |

Los tiros de práctica quedan fuera del marcador. En cada ronda ganas 200 M a los 5 puntos y otros 400 M a los 12. También desbloqueas el aspecto de esa ronda a los 12 puntos. El aspecto equipado se conserva entre sesiones y no afecta a la producción.

Pruebas 58 a 61. En Play, desde el servidor de Studio, asigna al atributo numérico MFEventTestTime de Workspace los valores 1800000010, 1800000610 y 1800001210 en orden. Suma 180 para probar la pausa. Elimina el atributo o reinicia Play para volver al reloj normal. El servidor en producción ignora el atributo.

## Distribución y taller v0.16.0

Acércate a una estación propia y pulsa R, Y en mando o el botón de traslado en pantalla. Camina a una plataforma y repite para colocar o intercambiar. X cancela. También puedes cancelar desde el origen. Hasta confirmar se conserva la distribución anterior. La incubadora, el huerto, las cápsulas y el ascensor son fijos. La distribución inicial usa las bases 1, 4, 3 y 6 para ensamblaje, almacén, cobro y contratos.

Elige alimento con los números de la barra y pulsa Lanzar. En Tienda puedes cambiar por separado suelo, pared y luz. Equipar otro tema devuelve los tres acabados a los colores del tema. En Portal, Visitar otro laboratorio recorre las demás parcelas ocupadas sin transferir permisos.

Pruebas 62 y 63 cubren traslados, intercambio, migración y rechazo de posiciones duplicadas. Para validar visitas, usa dos jugadores y comprueba que el visitante solo puede reorganizar su propia parcela.

Con los menús cerrados, F abre la tienda y T abre los portales. La tienda muestra una ilustración por tema y ofrece una vista 3D giratoria.

## Rendimiento y galería v0.17.0

Ajustes aparece junto al saldo. Auto empieza en Media y mide los FPS en ventanas de tres segundos. Baja un nivel tras dos ventanas por debajo de 32 FPS y sube tras tres por encima de 52 FPS. Los niveles afectan las sombras, nubes, efectos y distancia de detalle del cliente. Se conserva la calidad general que el usuario eligió en Roblox. Desactivar partículas oculta la lluvia, los efectos de eventos y las chispas de rareza sin modificar la economía.

El tutorial se ofrece en perfiles nuevos y se puede repetir desde Ajustes. Las cápsulas de la galería se llenan automáticamente con la última versión de cada forma registrada en el álbum. Tras seis contratos, usa el ascensor en la esquina de tu parcela. Las copias de exhibición no generan ingresos adicionales.

La banda recorre 432 studs en 72 segundos. Probar de pie y con un objeto libre sobre un carril. Los elementos de decoración pequeña y las ofertas visuales no bloquean al jugador. Las pruebas 64 y 65 verifican preferencias, migración y velocidad de las superficies.

## Plaza y lanzamiento v0.18.0

Al entrar, busca una base disponible. Pisa el círculo rojo o usa Reclamar. La reserva dura una sesión y el perfil viaja contigo. Selecciona Chile, pulsa LANZAR dos veces y cambia a Baya para el tercer lanzamiento. El servidor valida la propiedad, el inventario y la cercanía a la incubadora.

Las tablas de la plaza leen hasta ocho posiciones globales cada 65 segundos. Mutacoins refleja el saldo de la última escritura confirmada, sin incluir producción pendiente. En Studio se muestran saldos de la sesión. El registro de Robux solo admite recibos verificados con CurrencySpent y deduplicación por PurchaseId. supportProducts está vacío por defecto. Solo se deben registrar productos de apoyo sin beneficio adicional en ese filtro. El pase dorado no informa del importe exacto por esta vía y sigue fuera de venta. No se imputan gastos históricos ni precios de catálogo.

Las pruebas 66 a 68 comprueban exclusividad de las parcelas, recibos repetidos y estructura de la plaza. La validación entre servidores requiere una experiencia en ejecución con acceso a datos reales.

## Invernadero y contratos v0.19.0

Tras descubrir Inferno, usa el tablero de tu base. Solo puedes aceptar un encargo a la vez. El reloj de cada tarjeta empieza al aceptarla y sigue corriendo durante la desconexión.

| Encargo | Objetivo | Pago | Reposición |
|---|---|---|---|
| Entrenamiento | 3 aciertos de práctica | 60 M | 60 s |
| Botánica | 3 cosechas | 80 M | 90 s |
| Logística | 1 entrega al almacén | 90 M | 120 s |

Lleva una pieza de la banda hasta el almacén. Usa el terminal sin carga para ver las piezas en 3D.
Tras comprar el piso 2, sube a la galería. La mora neón y la baya coral se venden al cosecharlas por 25 y 35 M. En el piso superior, la uva polar y la baya ámbar valen 45 y 55 M. Cada maceta tarda 30 segundos en regenerarse.
El ascensor del piso 2 ofrece la ampliación por 2.500 M. Las ocho vitrinas del tercer piso guardan la forma, el nivel y las piezas de la creación activa. Confirma para sustituir una exhibición. Las copias son decorativas y no multiplican ingresos.

## Galería modular v0.20.0

Usa E o toca Recoger junto a un tanque. Ve al destino y elige Colocar o Intercambiar. Vuelve al origen para cancelar. La posición se guarda al colocar la creación. Salir durante el traslado conserva la distribución anterior. El traslado de una exhibición conserva la producción de la máquina.
Las cinco reservas del álbum y las ocho vitrinas compradas cambian de posición junto con sus contenidos. Al cancelar sobre una vitrina de diseño puedes confirmar una sustitución.
El editor muestra las piezas instaladas y depositadas por parte del cuerpo. Las que aún estén en tránsito deben entregarse en el almacén.
Las ilustraciones del Dr. Brote usan la lámina de seis escenas de Roblox 85884032739509. El tutorial mantiene una alternativa 3D si la textura tarda más de cuatro segundos.

## La fábrica cobra vida v0.21.0

El servidor valida el montaje y aplica su coste antes de la secuencia local de 4,8 segundos. Omitir la presentación conserva el resultado. La rareza corresponde a la pieza de mayor categoría. Se muestra la producción base antes de bonificaciones.
En Archivo > Mutantes, pulsa Seguirme para llevar una copia visual de una forma descubierta o Guardar para ocultarla. La elección se conserva. El acompañante solo es visible para su dueño, sin ingresos ni colisiones.
En la tienda, Volcánico cuesta 3.500 M una sola vez y otorga 8 %. Criogénico requiere 9 contratos y otorga 10 %. Celestial requiere 20 contratos y otorga 15 %. Se mantiene Aurora al completar 15 contratos. Solo se aplica el estilo equipado.
Brote ofrece abono por 120 M durante 180 segundos de la sesión. Reduce a la mitad los tiempos de las cosechas iniciadas mientras esté activo. Salir termina el efecto. Las semillas siguen modificando la probabilidad de variantes de forma independiente.
El recurso 100371667096118 reúne los iconos originales de navegación y laboratorios.

## Marea y eclipse v0.22.0

En **Archivo → Series** puedes ver a Ajolux y Noctiluz en 3D. Compra una pieza en la banda, llévala al almacén y elige su ranura en Ensamblaje. Las cuatro piezas de cada serie se pueden combinar libremente. El progreso cuenta descubrimientos históricos.

El libro ordena por producción y mantiene los identificadores guardados. Las series ocupan las páginas dobles 5 y 7. Las tiradas épicas y legendarias se dividen ahora entre ocho piezas por rareza. Sus relojes siguen en 40 y 120 segundos.

![Noctiluz y Ajolux](assets/preview/Tide_Eclipse.png)

El juego usa geometría nativa generada a partir del mismo diseño que Blender. Para regenerar la expansión desde la raíz del repositorio con Blender 5.1 en PATH, ejecuta en orden

```sh
python tools/creature_design.py
blender --background --factory-startup --python tools/build_creature_blender.py -- --expansion
python tools/verify_creature_art.py
```

## Laboratorio vivo v0.23.0

Reclama una parcela, ensambla una criatura y acércate de frente a menos de 14 studs. La mirada y la animación de los módulos son locales. Las zonas de impacto permanecen fijas. Prueba la cola de Marea y las alas de Eclipse con distintas cabezas.

En los tanques ocupados se ve una línea de suero en calidad baja. Media y alta añaden volumen y 3 o 7 burbujas. El ajuste de partículas las oculta. El sonido de ambiente y las señales de ensamblaje reutilizan efectos incluidos en Roblox. El interruptor de audio dura una sesión.

Pruebas en Studio con 75 casos de servidor y comprobaciones de cliente para calidad, distancia, silencio y ensamblaje. Guardado privado del lugar 25.

## Expansión industrial v0.24.0

Reclama una parcela y usa la consola interior junto a la entrada. Con **Privatizar** la luz cambia a rojo y el servidor devuelve a los visitantes al exterior. Con **Permitir visitas** se restablece el acceso. La parcela vuelve a abrirse cuando cambia de dueño.

Las tres bandejas muestran las adquisiciones más recientes que siguen almacenadas. El inventario completo está en **Archivo**, con filtros de cabeza, torso, locomoción y accesorio. La nueva prensa se mueve junto con la estación de ensamblaje.

Para regenerar los dos modelos, ejecuta desde la raíz con Blender 5.1 instalado en PATH

```sh
blender --background --factory-startup --offline-mode --python-exit-code 1 --python tools/build_world_blender.py -- --industrial
```

La fuente editable está en `assets/source/world/industrial/Industrial.blend`. Los IDs y las medidas de referencia se registran en `assets/roblox-assets.json` y `tools/normalize_blender_templates.luau`. El lugar privado se guardó en la versión 26. Se probaron 77 casos y una partida individual. Falta una sesión con propietario y visitante simultáneos.

## Operación de la fábrica v0.40.0

### Ubicación del código nuevo

| Servicio | Componentes | Uso |
| --- | --- | --- |
| ServerScriptService / MutantFactoryServer | Factory, Diagnostics, FloorService | Registro de comandos, perfiles y acceso a plantas |
| ServerScriptService / MutantFactoryServer | Scene39, Gallery, Combat, WheelService | Vitrinas, puertas, impactos y rotor compartido |
| ReplicatedStorage / MutantFactoryShared | GearCatalog, ReactorWheel | Valores de combate, precios y probabilidades |
| ReplicatedStorage / Sounds | Floor3 | Sound en bucle, volumen 0.5. Brisa del jardín, 89207215129999, 16 segundos. Generador en tools/sky_garden.py |
| StarterPlayer / StarterPlayerScripts / MutantFactoryClient | LabExperience, GearVisual, Client39, CreatureMotion | Animación, entrada, benchmark y sonido por zona |
| StarterPlayer / StarterPlayerScripts / MutantFactoryClient | FactoryHUD, LockerView, WheelView | Pantallas generadas en PlayerGui sin duplicar StarterGui |
| Workspace / MutantFactoryMap | Ruleta / Rotor y Lab1–Lab8 | El servidor construye el mapa durante la sesión |

### Comandos de propietario

- `/testcompras` arma la verificación para el siguiente pase. No inicia una compra. En Roblox comprueba la licencia, guarda el perfil y vuelve a leerlo sin caché. Al reingresar compara la licencia guardada con Roblox. Studio no usa datos reales.
- `/testcombate` crea dos cuerpos de ensayo aislados con el controlador del servidor. Registra las distancias, estados, recuperación, recargas y escudo. No golpea a jugadores reales.
- `/benchmark` mide diez segundos en el cliente del propietario. Debajo de 30 FPS informa sobre luces y emisores. El resultado depende del dispositivo y de la zona.

### Controles y activos

Clic izquierdo o J para atacar, clic derecho con una mano para el salto ofensivo, G o clic derecho con un arma para soltarla. El escudo reduce a la mitad el siguiente efecto dentro de cinco segundos una vez terminada la inmunidad. Se conserva la recarga de diez segundos del cañón. La ruleta solo admite un giro simultáneo por servidor y limita el historial a diez resultados por cuenta.

Las cuatro secuencias se encuentran en ServerStorage / RBX_ASSISTANT_ANIMGEN. Se pueden revisar en el editor de animación. GearVisual mezcla pistas del avatar en R6 y conserva la animación procedural si no están disponibles.

| Acción | R15 | Duración original |
| --- | --- | --- |
| Golpe directo | 84723593036127 | 1.97 s |
| Salto y golpe | 93941245924545 | 3.97 s |
| Disparo | 72122515972779 | 3.97 s |
| Retroceso | 130135428381030 | 4.97 s |

### Revisión antes de hacer pública la versión

Revisar la declaración sobre objetos aleatorios de pago en el panel de Roblox. El juego contiene giros y suerte de pago. PolicyService controla el acceso a las compras aleatorias y la posibilidad de intercambio. El texto del menú no sustituye la declaración. Las dos puertas usan Mutacoins, 1,200 para la galería y 2,500 para el invernadero. Se conservan los pisos ya adquiridos. El servidor privado requiere habilitación efectiva y precio mensual verificado antes de activar GearCatalog.privateEnabled. El botón de regreso se basa en la visita anterior al servidor como propietario y no comprueba la vigencia de la suscripción.

El archivo tools/forge_ambience.py genera un efecto opcional de banco. El juego usa los efectos de audio ya disponibles.

## Vitrinas y arsenal v0.38.0

En **Archivo → Piezas**, pulsa **Exhibir** en una pieza guardada para pasar de exhibición automática a manual. Puedes fijar hasta tres piezas. **Retirar** libera su espacio sin borrar la pieza. El servidor guarda la selección de cada cuenta. Una pieza instalada deja de estar expuesta.

En **Archivo → Premios**, consulta el saldo y los giros, dosis y fichas disponibles. La suerte ganada al girar se activa al instante. Las piezas se guardan en Piezas. Cada giro mueve la ruleta del mapa localmente para quien juega, incluso si cierra el menú durante la animación.

El equipo de combate se fabrica con `tools/forge_equipment.py` en Blender. El script guarda el archivo fuente y exporta `ForgeData.luau`. El cliente reconstruye los siete modelos con primitivas nativas. Los siete efectos originales se generan con `python tools/forge_sfx.py Forge38.wav` y NumPy.

La prueba de integración usa los dos scripts MFCombatCheck de tests en una sesión temporal de Studio con el argumento Forge38. Simula las licencias y la elegibilidad de la incursión para aislar los impactos, la recuperación y el alcance. No ejecuta cobros.

## Catálogo y combate v0.40.0

Precios base en Robux verificados en Roblox. La experiencia continúa privada y sin acceso de pago. Las tres manos en Mutacoins usan los IDs de pases retirados para reconocer a los compradores anteriores. La mano básica es gratuita. Los importes sin unidad se expresan en Robux. Los cinco productos se pueden volver a comprar. Roblox muestra el precio aplicable antes de confirmar.

| Artículo | ID | Precio | Qué entrega | Código |
| --- | --- | ---: | --- | --- |
| Cañón de Gravedad | 2134761222 | 199 | Atrae a un rival. Recarga de 10 segundos. Solo en incursiones voluntarias. | [Locker](src/server/MutantFactoryServer/Locker.luau) y [Combat](src/server/MutantFactoryServer/Combat.luau) |
| Pistola Congeladora | 2134910988 | 149 | Hielo durante 3 segundos. Recarga de 3 segundos. Solo en incursiones voluntarias. | [Locker](src/server/MutantFactoryServer/Locker.luau) y [Combat](src/server/MutantFactoryServer/Combat.luau) |
| Mano Nuclear | 2134509650 | 99 | Empuje de hasta 40 studs, onda visual y derribo de 5 segundos. Solo en incursiones voluntarias. | [Locker](src/server/MutantFactoryServer/Locker.luau) y [Combat](src/server/MutantFactoryServer/Combat.luau) |
| Mano Infernal | 2134655303 | 5000 M | Empuje de hasta 30 studs y llamas visuales durante 4 segundos. Solo en incursiones voluntarias. | [Locker](src/server/MutantFactoryServer/Locker.luau) y [Combat](src/server/MutantFactoryServer/Combat.luau) |
| Mano Eléctrica | 2134322102 | 1500 M | Empuje y parálisis de 2 segundos. Solo en incursiones voluntarias. | [Locker](src/server/MutantFactoryServer/Locker.luau) y [Combat](src/server/MutantFactoryServer/Combat.luau) |
| Mano de Hierro | 2134320145 | 500 M | Empuje de hasta 15 studs y sacudida de cámara. Solo en incursiones voluntarias. | [Locker](src/server/MutantFactoryServer/Locker.luau) y [Combat](src/server/MutantFactoryServer/Combat.luau) |
| Título Infernal | 2134679219 | 249 | Título cosmético permanente Infernal sobre tu avatar. Equípalo en el almacén o con /titulo Infernal. | [Locker](src/server/MutantFactoryServer/Locker.luau) |
| Título Místico | 2134998454 | 199 | Título cosmético permanente Místico sobre tu avatar. Equípalo en el almacén o con /titulo Místico. | [Locker](src/server/MutantFactoryServer/Locker.luau) |
| Título Leyenda | 2134904887 | 149 | Título cosmético permanente Leyenda sobre tu avatar. Equípalo en el almacén o con /titulo Leyenda. | [Locker](src/server/MutantFactoryServer/Locker.luau) |
| Título Rey | 2134655302 | 99 | Título cosmético permanente Rey sobre tu avatar. Equípalo en el almacén o con /titulo Rey. | [Locker](src/server/MutantFactoryServer/Locker.luau) |
| Laboratorio Dorado | 2132904343 | 299 | Laboratorio Dorado exclusivo. +15% de producción al equiparlo. No se acumula con otros laboratorios. | [Factory](src/server/MutantFactoryServer/Factory.server.luau) |
| Título temporal 24 h | 3754993693 | 29 | Elige un título en el almacén para mostrarlo durante 24 horas desde su activación. | [WheelService](src/server/MutantFactoryServer/WheelService.luau) |
| Velocidad x2 de ruleta | 3754993661 | 19 | Activa 10 minutos de giros al doble de velocidad. No incluye giros ni modifica las probabilidades. | [WheelService](src/server/MutantFactoryServer/WheelService.luau) |
| Giro del reactor | 3754976886 | 19 | 1 giro. 100 M 50%, 350 M 20%, otro giro 12%, suerte x2 8%, Cabeza Gel 8%, Alas Doradas 2%. Con suerte: 40%, 20%, 12%, 8%, 16%, 4%. | [WheelService](src/server/MutantFactoryServer/WheelService.luau) |
| Suerte x2 de la ruleta | 3754976855 | 29 | Durante 180 s, Cabeza Gel pasa de 8% a 16% y Alas Doradas de 2% a 4%. 100 M: 50% a 40%. 350 M: 20%, otro giro: 12%, suerte: 8%. No incluye giros. | [WheelService](src/server/MutantFactoryServer/WheelService.luau) |
| Reserva de 1000 Mutacoins | 3754976810 | 39 | Recibe 1000 M para tu laboratorio. | [WheelService](src/server/MutantFactoryServer/WheelService.luau) |
| Mano Básica | Incluida | 0 | Derriba 3 s. Siempre disponible. | [Combat](src/server/MutantFactoryServer/Combat.luau) |
| Servidor privado | Pendiente | 100/mes | La experiencia debe ser pública. Los servidores existentes se abren desde Roblox. | [LabExperience](src/client/MutantFactoryClient/LabExperience.luau) |

- En **Almacén** filtra las piezas y confirma el borrado en cuatro segundos. Las iniciales, instaladas y en tránsito están protegidas. La vitrina muestra una selección del inventario.
- En **Combate** elige un artículo. Activa Incursiones para participar. Ataca con J, clic o el botón táctil. G o clic derecho vuelve a la mano básica. El servidor valida la distancia, la dirección, los obstáculos, el equipo y los tiempos de espera.
- En **Títulos** elige el título o escribe `/titulo Rey`. Usa `/titulo quitar` para ocultarlo. El alquiler empieza al canjearlo. La velocidad se activa en Ruleta y M y solo cambia la duración del giro.
- [GearCatalog](src/shared/MutantFactoryShared/GearCatalog.luau) relaciona licencias y efectos. [ProfileCodec](src/server/MutantFactoryServer/ProfileCodec.luau) conserva el equipo, los consumibles y sus vencimientos. Las licencias se vuelven a verificar con Roblox. El registro de recibos evita conceder dos veces la misma compra.
- Busca interruptores de color cerca de los bordes de cada piso. Las ampliaciones se pagan en M. El tercer piso usa una mezcla ambiental de la pista existente.
- Antes de la beta, validar recibos entre sesiones, restricciones sobre premios de pago y combate entre cuentas. Configurar el precio mensual en Roblox y activar privateEnabled solo tras la apertura pública.

## Ruleta y ampliaciones v0.36.0

La plaza y Tienda → Ruleta y M abren el mismo panel tras reclamar una base. Cada giro gratuito inicia una espera de tres horas. Primero se consume el gratuito, después los de premio y finalmente los comprados. Hace falta un espacio en el almacén. Las piezas obtenidas son personales. Las M compradas y los premios de la ruleta se excluyen del pago de semillas de suerte y herramientas de probabilidad.

| Premio | Normal | Suerte x2 |
|---|---:|---:|
| 100 M | 50% | 40% |
| 350 M | 20% | 20% |
| Giro adicional | 12% | 12% |
| Suerte x2 por 180 segundos | 8% | 8% |
| Cabeza Gel | 8% | 16% |
| Alas Doradas | 2% | 4% |

La dosis comprada se activa manualmente. El premio de suerte se aplica al instante. El tiempo corre incluso sin conexión. Los productos tienen precios base de 39 Robux por 1.000 M, 29 por dosis y 19 por giro. Roblox proporciona el precio mostrado. El servidor valida restricciones por jugador y guarda el identificador de recibo con el beneficio antes de confirmar. Las pruebas de Studio usan perfiles en memoria.

El ascensor vende el piso 2 por 1.200 M y el 3 por 2.500 M. Los perfiles anteriores con seis contratos conservan la galería. Los contratos siguen dando M. La ruta siguiente describe el comportamiento histórico.

## Equilibrado de beta privada v0.35.0

Entrenamiento reaparece a los 40 segundos mientras se abre la galería. A partir del sexto contrato completado, los nuevos entrenamientos usan 60 segundos. Dejar un encargo exige confirmar en el tablero, descarta el avance y mantiene el tiempo de espera. Logística permite entregar una pieza en tránsito aunque ocupe la última plaza.

Ruta simulada sin bonificaciones, compras ni otros premios. Ensamblaje en el segundo 10, cobro en el 15, Chile, Chile y Baya en 20, 22 y 24. Primer contrato en el 30 y tres lanzamientos separados por dos segundos. Seis entrenamientos con intervalos de 60 y 40 segundos permiten abrir la galería a los 336 y 236 segundos respectivamente. Al cobrar y comprar el piso 3 por 2.500 M quedan 1.320 y 320 M. Son tiempos programados, sin medir desplazamientos de jugadores.

En Studio se verificaron 118 pruebas y el tablero con el perfil Galaxy A06 horizontal. El simulador no reproduce el rendimiento de un teléfono físico.

## Seguridad y multijugador v0.34.0

Cada carga de perfil obtiene un identificador distinto. Una sesión anterior no puede sobrescribir la actual. El servidor revisa las cuatro piezas del ensamblaje, el estado de cada pieza ofrecida y la posición del jugador al impactar el alimento. Una incursión resuelta no puede cambiar de resultado.

En una copia de Studio, colocar temporalmente `tests/MFSessionCheck.server.luau` como Script en ServerScriptService y `tests/MFClientCheck.client.luau` como LocalScript en StarterPlayerScripts. Ejecutar en edición `print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2,"MF034"))`. El escenario usa dos clientes, un canal de prueba, perfiles en memoria y posiciones simuladas. Retirar ambos scripts antes de guardar. Comprobar por separado la persistencia con cuentas de prueba privadas.

## Iluminación y rendimiento v0.33.0

Cada laboratorio tiene su número en la pared interior. En calidad media y alta, dos luces por laboratorio se atenúan al alejar la cámara. En baja se desactivan las sombras y esas luces. Los ajustes de partículas se aplican a los emisores registrados sin recorrer el mapa entero.

En teléfonos, Consola y Ajustes aparecen debajo del saldo. El simulador de iPhone 17 Pro en horizontal permitió verificar ambos controles, Tienda y los cambios de calidad. Falta medir batería y memoria en dispositivos físicos.

En dos muestras de 100 fotogramas en Studio con calidad alta, antes de reclamar parcela, el recuento de piezas del mapa con CastShadow pasó de 4.797 a 1.953. La mediana pasó de 16,65 a 16,56 ms y el percentil 95 de 18,22 a 18,38 ms. Stats:GetTotalMemoryUsageMb() indicó 1.899 y 2.193 MB en sesiones distintas. Los eventos y las ofertas varían. Estas mediciones no demuestran una mejora de FPS ni de memoria total.

## Perfil, títulos y clasificaciones v0.32.0

En Top abre Mi perfil para ver tus estadísticas. Medallas muestra los objetivos y permite reclamar una vez cada premio. El número del icono Top indica cuántos están listos. Pulsa Equipar título para mostrarlo sobre el avatar u Ocultar título para quitarlo. El progreso anterior también cuenta.

| Medalla | Objetivo | Premio |
| --- | --- | --- |
| Primer sueldo | Cobrar producción | 100 M |
| Explorador | Encontrar 8 piezas distintas | 250 M |
| Contratista | Terminar 3 contratos | 400 M |
| Naturalista | Registrar 3 formas | 600 M |
| Genetista | Crear un híbrido | 800 M |
| Fénix | Renacer | 1.000 M |

Servidor ordena por producción y permite abrir el intercambio. Mundial muestra hasta diez perfiles por contratos, saldo guardado y medallas reclamadas. Los resultados se guardan en caché durante un minuto. Las clasificaciones se actualizan después de guardar el perfil. Studio usa memoria local y no consulta las tablas de producción.

## Audio de la fábrica v0.31.0

En Ajustes, pulsa un segmento o usa los botones de cada canal para ajustar el volumen de 0 a 100 %. El botón 0 % silencia solo ese canal. Los valores iniciales son 40 % para música y 80 % para efectos. Se guardan por perfil.

Invernadero (106120450563255) es una composición instrumental de 40 segundos. Rodillos (75009428762679) es un bucle de 8 segundos que se atenúa al alejarse de la banda. Ambos se generaron con Sound para este proyecto. Los efectos cortos usan sonidos integrados de Roblox. Antes de la beta, confirmar la aprobación de los dos audios y reproducirlos con una cuenta de prueba en la experiencia privada.

## Tienda y drones v0.30.0

Abre Tienda con F. Gira la fachada con las flechas y selecciona una de las seis opciones de juego o el pase dorado. Los acabados modifican el laboratorio equipado. Aurora alcanza el mismo bono del 15 % tras 15 contratos.

En Paquetes, reclama a Pip y 100 M gratis. Nimbo incluye tres bayas por 750 M y Centinela cuatro chiles por 2.000 M. Confirma el gasto con un segundo toque. Cada paquete se recibe una vez por perfil. Usa Equipar o Guardar en la tarjeta del dron. Solo un acompañante puede seguirte a la vez.

El pase sigue desactivado en el cliente. No habilitar ventas sin autorización.

## Renacimiento y expediciones v0.29.0

En Mejoras → Renacer puedes avanzar por los cinco rangos científicos. Se conserva el rango previo. El primer ascenso cuesta 2500 M y dos contratos. Se descuenta el coste y vuelve a cero el contador de contratos para el siguiente rango. El banco, las creaciones, el almacén, las mejoras y el historial se conservan.

Desde Portal, viaja al Jardín Prisma a partir del rango 1 o al Observatorio Solar a partir del rango 3. Deposita primero la carga y termina cualquier traslado o incursión. Analiza las tres muestras de cada isla en cualquier orden. El progreso se guarda por cuenta. La primera isla otorga 1500 M y la estela Boreal. La segunda otorga 12000 M y Corona solar. Cada premio se concede una vez. Usa Portal para cambiar de estela o quitarla. Ajustes → Partículas controla su visibilidad local.

Los monumentos comparten la geometría definida en `tools/sky_design.py`. Para reconstruir los archivos de Blender y GLB en una escena independiente usa `blender --background --factory-startup --offline-mode --python-exit-code 1 --python tools/build_world_blender.py -- --sky`. Roblox dibuja las formas nativas de SkyIsles con los mismos parámetros. Al editar la geometría, actualiza el JSON de SkyIsles con la salida de `python tools/sky_design.py`.

## Intercambio de piezas v0.28.0

En Top → Intercambiar, invita a otra persona de tu servidor. Ambos deben tener una parcela, estar fuera de incursiones y tener una pieza comprada y guardada. La invitación dura 30 segundos. Si el destinatario tiene otro menú abierto, se cancela para evitar interrupciones.

Cada persona ofrece una pieza distinta. Las cuatro iniciales, las instaladas y las que sigan en tránsito quedan excluidas. Revisa la imagen, la rareza y la producción. Ambos deben pulsar Revisar ofertas y después Confirmar intercambio. Cambiar la pieza reinicia las dos confirmaciones. La mesa caduca a los dos minutos.

El servidor guarda una preparación por perfil y registra una decisión única por operación. Al volver a entrar, una preparación sin decisión se cancela, y una operación confirmada se aplica al perfil pendiente. Cada almacén conserva el número de espacios ocupados. No se intercambian Robux, pases ni mutantes.

## Eventos globales v0.27.0

Abre el reloj en el panel de saldo. Cada diez minutos comienza una ronda de tres minutos. Los servidores calculan la misma rotación a partir de la hora UTC. La tabla de puntos muestra únicamente a los jugadores de tu servidor.

| Evento | Cosecha | Acierto | Extra por receta | Aspecto | Acompañante |
| --- | --- | --- | --- | --- | --- |
| Erupción volcánica | 2 | 1 | 2 | Magma | Brasa |
| Lluvia de meteoritos | 1 | 2 | 2 | Estelar | Órbita |
| Tormenta eléctrica | 1 | 1 | 5 | Plasma | Fulminante |

En una ronda obtienes 200 M a los 5 puntos, otros 400 M y el aspecto a los 12, y el acompañante permanente a los 20. Los premios son automáticos. Puedes equipar el aspecto y el acompañante por separado. Los efectos ambientales se desactivan en Ajustes > Partículas.

## Incursiones v0.26.0

Usa el pedestal rojo frente a tu laboratorio. Para activar el modo voluntario necesitas una mutación, tres contratos completados, acceso abierto y las manos libres. El radar muestra las ocho bases. Actualízalo para ver quién participa. Tras 10 segundos de preparación hay 120 segundos para empezar un desafío.

En el pedestal de otro participante toma su réplica y regresa al tuyo en 50 segundos. La entrega es automática a 7 studs. Tras dos segundos de ventaja, el dueño puede interceptar al portador a 5 studs. Cada mejora añade un stud y dos segundos de ralentización inicial. Los niveles cuestan 500, 1250 y 2500 M. Al resolver la ronda hay 60 segundos de protección en la sesión.

Se guarda el número de capturas y el último trofeo de exhibición. No produce ingresos ni desbloquea piezas. Si alguien se desconecta, muere o vence el plazo, se cancela el traslado. El original nunca cambia de cuenta.

## Evolución genética v0.25.0

[Hoja de ruta](ROADMAP.md) · [Historial](CHANGELOG.md)

Usa la doble hélice junto a la entrada de tu base. Cada cruce toma la cabeza y la locomoción del primer descubrimiento, el torso y el accesorio del segundo. El resultado conserva las piezas del momento de la fusión aunque actualices tu álbum. El acompañante es visual y se puede guardar o equipar desde la cámara.

| Híbrido | Variante | Descubrimientos | Coste único |
| --- | --- | --- | --- |
| Prismal | Cristal | Flora + Volt | 1,200 M |
| Caldera | Magma | Inferno + Flora | 1,800 M |
| Centella | Electricidad | Volt + Inferno | 2,400 M |

La banda conserva la probabilidad y el reloj de la rareza secreta. Cada pieza comparte esa probabilidad con otras siete. Quetzal ocupa los puestos 37 a 40. Para regenerar sus mallas, ejecuta el generador de criaturas, Blender con la opción `-- --genetics` y el verificador de arte indicados en la sección 0.22.0.

![Quetzal](assets/preview/Quetzal.png)
