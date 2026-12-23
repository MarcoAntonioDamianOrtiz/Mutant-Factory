# Mutant Factory

Juego original de Roblox para PC y móvil. Desarrollo con presupuesto de gasto nuevo 0 MXN. Diseño aprobado: [GDD v0.2](docs/design/Mutant_Factory_GDD_v0.2.md).

## Ramas de Git
- development: trabajo y pruebas.
- main: únicamente versión validada. No subir un cambio no comprobado. El repositorio remoto es público: jamás guardar credenciales, datos personales, sesiones del puente o archivos privados.
- El lugar .rbxl se conserva localmente, separado de Git; respaldarlo antes de cambios importantes.

## Abrir el proyecto
1. Abrir esta carpeta en VS Code.
2. Abrir el lugar local studio/MutantFactory.rbxl en Roblox Studio, una vez guardado; habilitar MCP en Assistant si corresponde.
3. Script Sync: ServerScriptService/MutantFactoryServer → src/server; ReplicatedStorage/MutantFactoryShared → src/shared; StarterPlayer/StarterPlayerScripts/MutantFactoryClient → src/client. Las pruebas deben mostrar conexión real bidireccional. Resolver conflictos antes de editar.
4. Blender 5.1: abrir una escena propia; en Modo Objeto, pulsar N → Marco 3D → Puente con ChatGPT. Seleccionar la carpeta bridge del proyecto y Conectar puente local. Si la ruta se restablece al abrir Blender, volver a indicarla. Guardar fuentes en assets/source y exportaciones en assets/export.
5. No usar Meshy, Tripo, servicios externos, pagos ni Robux para el desarrollo. Meshy excepcionalmente solo si la gratuidad y licencia están confirmadas.

## Estado
La carpeta y Git están preparados; consultar [verificación](docs/setup-verification.md) para el estado observado de Studio, Script Sync y Blender. La Fase 2 comienza al terminar la configuración.
