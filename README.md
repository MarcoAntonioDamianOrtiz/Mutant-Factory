# Mutant Factory

Juego original de Roblox para PC y móvil. Presupuesto de gasto nuevo: 0 MXN. Diseño aprobado: [GDD v0.2](docs/design/Mutant_Factory_GDD_v0.2.md).

## Flujo de Git
- `development`: rama de trabajo, commits y pruebas. Mantenerla activa para desarrollar.
- `main`: versión estable; promover únicamente cambios verificados. Nunca usar force push.
- El repositorio remoto es público. No guardar credenciales, datos de jugadores, sesiones del puente ni archivos privados.
- Script Sync versiona código, no la escena completa. Respaldar `studio/MutantFactory.rbxl` localmente antes de cambios importantes.

## Abrir el proyecto
1. Abrir esta carpeta en VS Code y el lugar `studio/MutantFactory.rbxl` en Roblox Studio. No publicar todavía.
2. Script Sync nativo está configurado para estas raíces. Studio añade automáticamente el nombre de la carpeta a la ruta seleccionada:

| Roblox Explorer | Ruta de los scripts en disco |
| --- | --- |
| `ServerScriptService/MutantFactoryServer` | `src/server/MutantFactoryServer/` |
| `ReplicatedStorage/MutantFactoryShared` | `src/shared/MutantFactoryShared/` |
| `StarterPlayer/StarterPlayerScripts/MutantFactoryClient` | `src/client/MutantFactoryClient/` |

Si hay un conflicto al reabrir, revisar ambas versiones antes de elegir Studio o disco. Los nombres `nombre.server.luau`, `nombre.luau` y `nombre.local.luau` se convierten en Script (Server), ModuleScript y LocalScript. No usar otro sincronizador sobre estas raíces.

3. Blender 5.1: abrir una escena propia; en Modo Objeto, pulsar N, Marco 3D, Puente con ChatGPT. Seleccionar la carpeta `bridge/` del proyecto y Conectar puente local. Si la ruta se restablece al abrir Blender, volver a indicarla. Guardar fuentes artísticas en `assets/source/` y exportaciones en `assets/export/`.
4. No usar Meshy, Tripo, servicios pagos ni Robux para el desarrollo. Meshy excepcionalmente solo si gratuidad y licencia están confirmadas. Luau LSP y companion son opcionales, no instalados durante esta fase.

## Prueba rápida: prototipo 0.2.2
Abrir `studio/MutantFactory.rbxl` y pulsar **Probar** (F5). Output debe mostrar `MF_PROTOTYPE_SERVER_READY` y `MF_PROTOTYPE_CLIENT_READY`. Los mensajes `MF_SYNC_*` siguen siendo sondas de sincronización de la fase 1.

1. Apareces con 100 Mutacoins, cuatro piezas y un laboratorio asignado. Acércate a ENSAMBLAJE y presiona E (o el prompt táctil). Selecciona las cuatro ranuras; el primer montaje cuesta 0 M y produce 10 M/s.
2. En COBRAR, recoge la producción. En el transportador, compra una oferta visible con M; tendrás una carga reservada. Deposítala en DEPOSITO para poder usarla. Cambiar piezas cuesta 25 M.
3. Abre INDICE para ver las 28 definiciones, tasas, cantidad propia, probabilidades ordinarias y relojes. Por el momento las rarezas superiores tienen modelos provisionales y el balance es experimental.
4. Selecciona Chile, apunta con la cruz al propio mutante y pulsa LANZAR; repite Chile y después Baya para descubrir Inferno. Un fallo no consume el alimento. Cosecha ambos alimentos en el huerto.
5. Acepta el CONTRATO de tu parcela y acierta tres lanzamientos de Practica, que no consumen ingredientes de receta. Cobra 60 M y puedes aceptar otro.
6. Abre REACTOR: cada contrato completado aporta 1 punto y el primer descubrimiento 2. Vota x2 (12 puntos), x3 (24) o x4 (40). La mayoría activa el multiplicador de pesos de rarezas durante 5 minutos; después hay 10 minutos de enfriamiento. Los relojes de garantías permanecen independientes. No requiere Robux.

El mapa está construido reproduciblemente por `World.luau` y se genera de nuevo al iniciar el servidor; la geometría de edición es una vista provisional. No modificarla directamente esperando que las ediciones sobrevivan al Play: sustituir el generador durante la fase de arte. El archivo `.rbxl` local se mantiene fuera de Git; para reconstruir desde Git, crear las tres raíces de Script Sync descritas arriba y sincronizar los scripts antes de Play.

**Suite de reglas:** en una sesión Play abrir la barra de comandos del servidor o ejecutar con MCP en el DataModel Server: `print(game:GetService("HttpService"):JSONEncode(require(game.ServerScriptService.MutantFactoryServer.PrototypeTests)()))`. Debe devolver 19/19, sin errores. Usar una sesión nueva al cambiar módulos porque `require` cachea resultados.

**Limitaciones intencionales:** no hay publicación de Roblox ni tienda real. El guardado usa memoria en Studio; las sesiones Play nuevas reinician los datos. El adaptador DataStore para servidores publicados está preparado, pero aún no ha sido probado contra el servicio real. El archivo Blender `assets/source/BridgeSmoke.blend` es evidencia local del puente, no un recurso final. El balance, capacidad y progresión requieren pruebas de jugadores reales.

Consultar [verificación de fase 1](docs/setup-verification.md), [verificación del prototipo](docs/prototype-verification.md) y [fase 3: balance, reactor y guardado](docs/phase3-verification.md).
