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

## Prueba rápida
Abrir el lugar en Studio y pulsar Play. En Output deben aparecer `MF_SYNC_DISK_TO_STUDIO_V2` y `MF_CLIENT_SYNC_OK MF_SHARED_SYNC_OK`. Estos son scripts de prueba, no sistemas del juego. El archivo Blender `assets/source/BridgeSmoke.blend` es una evidencia local de la conexión y no un recurso final.

Consultar [verificación](docs/setup-verification.md) para la evidencia de Fase 1. Fase 2: prototipo jugable, con plan separado.
