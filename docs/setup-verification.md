# Verificación del entorno — Fase 1

Fecha: 2026-12-23. Costo adicional: 0 MXN; no se publicó una experiencia ni se compraron servicios.

- [x] Repositorio Git local `development` con origin de Mutant Factory. Git 2.55.0, identidad exclusiva local con correo GitHub no-reply; configuración global intacta.
- [x] GDD v0.2 copiado a `docs/design/`. Proyecto abierto en VS Code 1.151.1, README y script de prueba visibles.
- [x] Roblox Studio MCP conectado en Edit. Baseplate nuevo guardado como `studio/MutantFactory.rbxl` (local); se verificó el estado de guardado al finalizar.
- [x] Script Sync nativo asociado desde Explorer a `src/server`, `src/shared` y `src/client`. Las carpetas creadas automáticamente son `MutantFactoryServer`, `MutantFactoryShared`, `MutantFactoryClient` respectivamente.
- [x] Studio -> disco: creación en ServerScriptService de SyncSmoke (Script, RunContext Server) produjo `SyncSmoke.server.luau` con `MF_SYNC_STUDIO_TO_DISK_V1`.
- [x] Disco -> Studio: el servidor cambió a `MF_SYNC_DISK_TO_STUDIO_V2`; sendos archivos externos crearon SyncProbe (ModuleScript) y SyncSmoke (LocalScript) con las fuentes esperadas.
- [x] Play local: consola mostró `MF_SYNC_DISK_TO_STUDIO_V2` y `MF_CLIENT_SYNC_OK MF_SHARED_SYNC_OK`. Se detuvo Play y guardó el lugar.
- [x] VS Code -> Studio: tras abrir el script en el editor, se añadió el comentario `MF_VSCODE_EDIT_OK` y se guardó con Ctrl+S. El MCP leyó el comentario en la fuente de Studio y se guardó el lugar de nuevo.
- [x] Blender 5.1.2, Marco 3D Studio 2.0: nuevo puente `bridge/`; inspección real devolvió la escena inicial con 3 objetos. Orden de creación devolvió Cubo; nueva inspección confirmó 4 objetos, cubo mesh dimensiones 1 x 1 x 1, 8 vértices.
- [x] Guardada escena de ensayo `assets/source/BridgeSmoke.blend`; no se sobrescribió un archivo del usuario. Se mantiene local por ser evidencia de prueba del puente, no arte del juego.
- [x] `bridge/`, el lugar `.rbxl`, el registro local de trabajo y la escena de prueba están excluidos de Git. No se incluye identificador de sesión, ruta absoluta ni correo personal en los documentos de proyecto.
- [x] GitHub: las ramas `development` y `main` se publicaron desde VS Code, ambas en el commit validado de Script Sync (`c5c6eda`), con tracking remoto y árbol limpio. `main` configurada como rama predeterminada y `development` como rama activa de trabajo. No se publicó la experiencia de Roblox.

No se instaló Luau Language Server (opcional), no se usó ningún servicio de generación 3D externo ni se implementaron sistemas del juego en esta fase.
