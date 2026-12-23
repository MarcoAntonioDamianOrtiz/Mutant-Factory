# Mutant Factory — Implementation Plan: Fase 1, entorno y sincronización

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Preparar un proyecto local y gratuito de Mutant Factory, conectado mediante Roblox Studio MCP, Script Sync bidireccional con VS Code, Git local y Marco Blender 2.0, y demostrar cada conexión con pruebas reproducibles.

**Architecture:** Roblox Studio administra la escena y un lugar local de prueba. VS Code y Git administran únicamente scripts sincronizados, documentación y fuentes artísticas; Blender produce los modelos y el puente local intercambia órdenes admitidas en una carpeta de este proyecto. No se implementará aún el prototipo ni los sistemas de economía/rareza: serán sus propios planes después de superar esta fase.

**Tech Stack:** Roblox Studio oficial, Luau, Script Sync, VS Code, Git for Windows, Blender 5.1, Marco 3D Studio 2.0 (puente local), Superpowers. No Rojo, Meshy, Tripo ni servicios pagos requeridos.

**Spec:** GDD aprobado v0.2, versión actual de la Library, `outputs/Mutant_Factory_Diseno_v0.1.md` (título interno v0.2, tamaño 36,054 bytes al revisar). El archivo original conserva su nombre. Esta fase ejecuta exclusivamente la Fase 1 del GDD, no sus ocho fases restantes.

## Global Constraints

- Presupuesto de desarrollo: 0 MXN de gasto nuevo. No pagar licencias, créditos, publicidad, plugins, servidores externos, tasas ni suscripciones.
- Roblox Studio y Luau; computadora y móvil. Autoridad del servidor para economía y eventos en fases posteriores.
- No copiar personajes, mapas, interfaces, modelos, audio ni niveles de otros juegos.
- No abrir ni editar otro juego del usuario. Crear un lugar nuevo Baseplate y confirmar su identidad antes de modificar. No cerrar Studio o Blender con trabajo sin guardar.
- No publicar públicamente, activar tienda, crear productos de Robux, comprar nada ni usar cuentas/datos reales de producción. No configurar credenciales ni leer contraseñas.
- Solo sincronizar carpetas dedicadas exclusivamente a scripts, sin atributos, etiquetas ni instancias no gestionadas. No usar dos sincronizadores sobre las mismas carpetas.
- No cambiar configuraciones globales de Studio ni habilitar servicios cloud, APIs o tarjeta. El usuario inicia sesión y habilita el MCP desde Studio.
- La ruta antigua del puente Blender está fuera del ámbito escribible. Usar el campo **Carpeta del puente** de Marco 3D Studio en una ruta nueva dentro del proyecto, NO editar ni borrar el puente antiguo ni simular conexión.
- Meshy es opcional exclusivamente si es realmente gratis, exportable y con uso permitido; Tripo excluido. No se necesitan generadores 3D remotos para esta fase.
- Git local vinculado al remoto público de Mutant Factory, sin subir cambios no comprobados; no incluir claves, contraseñas, logs, datos de jugadores o estados del puente. No modificar configuración global de Git.
- Cualquier instalación futura de Luau Language Server/companion será opcional, gratuita, desde origen oficial/reputado y con aprobación antes de instalar. Script Sync funciona sin ella.

## Diagnóstico real previo

- Roblox Studio MCP respondía inicialmente con estado "Place is not open". Marco confirmó haber iniciado sesión y abrió un Baseplate nuevo. La segunda consulta devolvió Place3, Edit, persistedToCloud=false; list_roblox_skills funciona y search_game_tree verificó Workspace.Baseplate, SpawnLocation, Terrain y Camera. Conexión de lectura al lugar comprobada; no se han modificado instancias ni guardado/publicado el lugar. Falta guardarlo localmente en la carpeta de proyecto.
- VS Code detectado en `<instalación-local-de-VS-Code>\bin\code.cmd`; extensión Codex/OpenAI y GitLens presentes. Luau LSP no detectado.
- Git for Windows 2.55.0, configuración global de identidad presente (no leída ni divulgada).
- Blender 5.1 instalado en `C:\Program Files\Blender Foundation\Blender 5.1\blender.exe`; no se detectó proceso ejecutándose.
- Archivo de sesión del puente Marco Blender anterior existe, pero es de una sesión previa; no prueba que esté conectado. El código del complemento tiene el campo editable Carpeta del puente, con SKIP_SAVE: se debe volver a indicar la ruta si al abrir Blender regresa al valor anterior.
- No se detectó Rojo ni game-dev en PATH; no bloquean Fase 1.

## Review Focus

1. El lugar abierto pertenece a otro proyecto: detener y pedir confirmar el lugar nuevo; **Tarea 2**.
2. Script Sync encuentra un conflicto o carpeta local con contenido no esperado: detener, comparar, no resolver automáticamente ni borrar; **Tarea 3**.
3. El puente viejo dice active=true o un comando pendiente existe: comprobar sesión nueva y respuesta de inspect con ID correspondiente, sin sobrescribir comandos; **Tarea 4**.
4. Cierre de Studio o Blender sin haber guardado, o fallo de sincronización parcial: conservar ambos archivos, reabrir solo después de confirmación y guardar resultados; **Tarea 3 y 4**.
5. El sistema propone un upload, publicación, instalación de pago, cambio de credencial o gasto: detener y mantener entorno local; **Tarea 4 y 5**.

---

## Mapa de archivos

Ruta propuesta del proyecto (dentro de la raíz autorizada):
`<raíz-del-proyecto>`

| Ruta relativa | Responsabilidad |
|---|---|
| README.md | Entrada al proyecto, flujo de apertura y guardado, convenciones |
| .gitignore | Excluir estados del puente, temporales, respaldos locales y datos privados |
| docs/design/Mutant_Factory_GDD_v0.2.md | Copia del diseño aprobado, sin editar su contenido |
| docs/superpowers/plans/2026-12-22-mutant-factory-entorno.md | Copia de este plan |
| docs/setup-verification.md | Registro de pruebas observadas: conexión, sincronización, Git y Blender |
| src/server/ | Solo scripts, vinculado a ServerScriptService/MutantFactoryServer |
| src/shared/ | Solo scripts, vinculado a ReplicatedStorage/MutantFactoryShared |
| src/client/ | Solo scripts, vinculado a StarterPlayer/StarterPlayerScripts/MutantFactoryClient |
| src/server/SyncSmoke.server.luau | Script temporal/inocuo de verificación servidor, código exacto de Tarea 3 |
| src/shared/SyncProbe.luau | ModuleScript inocuo de verificación, código exacto de Tarea 3 |
| src/client/SyncSmoke.local.luau | LocalScript inocuo de verificación cliente, código exacto de Tarea 3 |
| studio/MutantFactory.rbxl | Lugar local del usuario; guardar en Studio |
| assets/source/ | Modelos fuente .blend y referencias propias, no sobrescribir originales |
| assets/export/ | Exportaciones FBX/glTF revisadas, sin comprar ni publicar |
| assets/source/BridgeSmoke.blend | Archivo de prueba nuevo, nunca una escena existente |
| bridge/ | Puente de Marco Blender para este proyecto, no versionado |

## Tarea 1: Carpeta local, VS Code y Git

**Files:** Create README.md, .gitignore, docs/design/Mutant_Factory_GDD_v0.2.md, docs/superpowers/plans/2026-12-22-mutant-factory-entorno.md, docs/setup-verification.md, src/{server,shared,client}, studio, assets/{source,export}, bridge.

**Interfaces:** Produce raíz absoluta `MutantFactory`, tres directorios de scripts vacíos y carpeta de puente; las tareas posteriores consumen estas rutas exactas. No copiar un archivo de identidad Library dentro de un repo con xattrs; copia de texto para código/documentación.

- [ ] **Paso 1:** Comprobar que `MutantFactory` no existe o está vacío. Si existe contenido, detener y preguntar; no sobreescribir.
- [ ] **Paso 2:** Crear la raíz y las carpetas del mapa anterior dentro del espacio autorizado.
- [ ] **Paso 3:** Copiar el GDD v0.2 aprobado y este plan a las rutas previstas, verificando texto/versiones. No alterar GDD en Library.
- [ ] **Paso 4:** Crear README con rutas de trabajo, apertura de Studio, VS Code, Blender y regla cero gastos; crear docs/setup-verification.md inicialmente con las cinco tareas pendientes.
- [ ] **Paso 5:** Crear .gitignore con líneas exactas:
  ```
  /bridge/
  /studio/*.rbxl
  /studio/*.rbxlx
  /studio/*.rbxl.lock
  *.blend1
  *.blend2
  *.tmp
  *.log
  .env
  .env.*
  ```
  Las fuentes .blend del juego y los scripts sí se pueden guardar en Git. Las copias del lugar Studio se guardan localmente y se respaldan separadamente cuando se acuerde; no se suben a Git por defecto.
- [ ] **Paso 6:** Abrir la carpeta en VS Code con `code <ruta-absoluta-MutantFactory>`. Comprobar que muestra el README.
- [ ] **Paso 7:** Probar `git -C <ruta> rev-parse --is-inside-work-tree`: todavía no debe haber repo nuevo; si pertenece a otro repo fuera del proyecto, detener para no cambiarlo.
- [ ] **Paso 8:** Ejecutar `git -C <ruta> init -b development` y después `git -C <ruta> rev-parse --show-toplevel`. Debe ser exactamente la raíz del proyecto.
- [ ] **Paso 9:** Verificar con `git -C <ruta> check-ignore bridge/session.json studio/MutantFactory.rbxl .env`: los tres deben figurar. Verificar que `src/server/SyncSmoke.server.luau` no está ignorado.
- [ ] **Paso 10:** `git -C <ruta> add README.md .gitignore docs`, luego comprobar el conjunto con `git -C <ruta> diff --cached --name-only` antes de ejecutar `git -C <ruta> commit -m "docs: initialize Mutant Factory workspace"`. Vincular origin al repositorio de Marco; no hacer push hasta verificar.

**Aceptación:** VS Code muestra proyecto, Git local en development con documentación inicial, código/arte/carpeta puente disponibles, cero compras y no configuración global modificada.

## Tarea 2: Abrir Baseplate nuevo y conexión oficial de Roblox Studio

**Files:** Create studio/MutantFactory.rbxl (a través de Studio); update docs/setup-verification.md.

**Interfaces:** Produce studio_id en modo Edit y lugar nuevo confirmado; el lugar se guarda localmente si Studio lo permite. Consume la raíz de Tarea 1.

- [ ] **Paso 1:** Marco abre Roblox Studio (desde acceso de Inicio si está cerrado), ya confirmó haber iniciado sesión, selecciona New → Baseplate. No usar proyectos existentes ni pedir su contraseña.
- [ ] **Paso 2:** Ejecutar list_roblox_studios y comprobar que la instancia aparece en Edit, con nombre de lugar. Si hay múltiples instancias o un lugar existente, preguntar y no modificar ninguno hasta confirmar.
- [ ] **Paso 3:** Si no responde el lugar, abrir Assistant → menú … → Manage MCP Servers y activar Enable Studio as MCP server si no estaba encendido. Marco realiza cambios de ajustes necesarios. Reintentar list_roblox_studios. Si falla, seguir diagnóstico oficial, sin instalar MCP de terceros.
- [ ] **Paso 4:** Validar acceso de lectura a la jerarquía del Baseplate, registrar solo nombre/estado e identificación local de la instancia. Llamar list_roblox_skills al lugar y cargar skills apropiados antes de editar o probar.
- [ ] **Paso 5:** Guardar el lugar localmente como `MutantFactory/studio/MutantFactory.rbxl` mediante File → Save to File / Save to File As, sin publicación a nube. Si Studio exige nube o nombre duplicado, detener y consultar. Verificar archivo existe y no es vacío.
- [ ] **Paso 6:** Registrar en docs/setup-verification.md resultado de lectura y guardado, sin capturar datos personales de la cuenta.

**Aceptación:** Baseplate nuevo en modo Edit y accesible mediante MCP, guardado local verificado. No publicado ni se modificó otro lugar.

## Tarea 3: Script Sync nativo bidireccional y prueba Luau

**Files:** Create src/server/SyncSmoke.server.luau, src/shared/SyncProbe.luau, src/client/SyncSmoke.local.luau; modify studio/MutantFactory.rbxl, docs/setup-verification.md.

**Interfaces:** Consume studio_id confirmado de Tarea 2, directorios vacíos de Tarea 1. Produce tres raíces de Script Sync (sin instancias mixtas) y trazas de prueba servidor/cliente.

- [ ] **Paso 1:** En Studio Edit, crear Folder `MutantFactoryServer` dentro de ServerScriptService, `MutantFactoryShared` dentro de ReplicatedStorage, `MutantFactoryClient` dentro de StarterPlayer/StarterPlayerScripts. No crear objetos con tags o atributos dentro de estas carpetas. Validar que cada una se ubica en la ruta indicada.
- [ ] **Paso 2:** Clic derecho en cada Folder → Script Sync → Sync with Directory… y seleccionar el directorio vacío correspondiente: src/server, src/shared y src/client. Si aparece conflicto entre disco y Studio, detener, inspeccionar archivos sin perder datos y pedir decisión. Evitar cualquier otro sincronizador. Confirmar que cada raíz está activa.
- [ ] **Paso 3:** Crear inicialmente en Studio el Script servidor `SyncSmoke`, RunContext Server, con fuente exacta:
  ```lua
  print("MF_SYNC_STUDIO_TO_DISK_V1")
  ```
  Esperado en disco: src/server/SyncSmoke.server.luau con esa cadena exacta (no inventar nombre si Studio lo exporta diferente por configuración; verificar y usar su extensión real).
- [ ] **Paso 4:** Desde VS Code/disco modificar solo esa fuente a:
  ```lua
  print("MF_SYNC_DISK_TO_STUDIO_V2")
  ```
  Verificar vía lectura MCP o editor de Studio que la fuente contiene la cadena V2 y V1 ya no aparece.
- [ ] **Paso 5:** Desde disco crear `src/shared/SyncProbe.luau` como ModuleScript:
  ```lua
  return { marker = "MF_SHARED_SYNC_OK" }
  ```
  Verificar Studio crea ModuleScript SyncProbe en ReplicatedStorage/MutantFactoryShared y no un Script.
- [ ] **Paso 6:** Desde disco crear `src/client/SyncSmoke.local.luau` como LocalScript:
  ```lua
  print("MF_CLIENT_SYNC_OK")
  ```
  Verificar LocalScript SyncSmoke en StarterPlayer/StarterPlayerScripts/MutantFactoryClient.
- [ ] **Paso 7:** En Studio Play (prueba local) corroborar Output servidor contiene MF_SYNC_DISK_TO_STUDIO_V2 y cliente contiene MF_CLIENT_SYNC_OK. Leer el ModuleScript y verificar marker. Parar prueba solo si fue iniciada por esta tarea. No habilitar API cloud.
- [ ] **Paso 8:** Guardar el lugar local. Verificar que los tres archivos escritos existen y sus tipos son los esperados. No borrar raíces sincronizadas. Registrar resultados y, si Marco autoriza reinstanciar luego, verificar auto-resume al reabrir el lugar guardado sin cerrar ventanas con trabajo pendiente.
- [ ] **Paso 9:** `git -C <ruta> add src docs/setup-verification.md`, verificar archivos incluidos y ejecutar `git -C <ruta> commit -m "test: verify Studio Script Sync roundtrip"`. No incluir el binario local ni material privado.
- [ ] **Paso 10:** Luau Language Server opcional: si Marco lo aprueba, revisar procedencia y gratuidad del VS Code Luau Language Server y plugin Roblox Luau Language Server Companion documentados oficialmente, sin configurar credenciales. Si no, marcar "opcional no instalado" y continuar; no bloquea Script Sync.

**Aceptación:** dos direcciones verificadas con código V1/V2, los tres tipos de script correctos y ejecución en Play con salida observada. Las tres raíces permanecen sincronizadas; no confundir un archivo guardado con prueba de conexión real.

## Tarea 4: Blender y puente Marco 3D Studio (solo sesión nueva)

**Files:** Create bridge/session.json y otros archivos producidos por el complemento, assets/source/BridgeSmoke.blend, optional assets/export/BridgeSmoke.fbx; modify docs/setup-verification.md.

**Interfaces:** Consume `MutantFactory/bridge` y `assets/source` de Tarea 1. Produce respuesta de inspección `ok=true` con sesión e ID correctos y escena nueva (no escena anterior). Mantener puente fuera de Git.

- [ ] **Paso 1:** Abrir Blender 5.1 instalado desde su acceso o ejecutable en ventana interactiva, nueva escena General. Si hay otra escena, preguntar antes de cambiarla y no cerrar ni guardar sobre ella.
- [ ] **Paso 2:** En Modo Objeto, tecla N → Marco 3D → Puente con ChatGPT. Comprobar complemento Marco 3D Studio 2.0 activo. En **Carpeta del puente**, indicar exactamente `<raíz-del-proyecto>\bridge` y crear la sesión mediante Conectar puente local. El complemento actual marca esta preferencia como SKIP_SAVE; si se restaura la ruta vieja tras reiniciar, repetir selección.
- [ ] **Paso 3:** Comprobar en la carpeta nueva session.json con active=true y sin command.json ni processing.json; no imprimir ni copiar identificadores de sesión al registro público. No usar el estado de la carpeta anterior.
- [ ] **Paso 4:** Usar el script oficial local bridge.ps1 del complemento previamente preparado con -Folder apuntando a la carpeta nueva y -Mode inspect. Si el tool no está disponible, leer solo los archivos de la sesión y usar el protocolo de acción inspect admitido con ID nuevo y escritura atómica; no ejecutar Python arbitrario.
- [ ] **Paso 5:** Esperar result.json a juego con el ID y sesión nuevos, ok=true; verificar que describe escena General. Si hay cola pendiente o timeout, detener, no sobreescribir comandos ni reintentar mutaciones duplicadas. Un simple active=true sin respuesta no pasa la prueba.
- [ ] **Paso 6:** Solo en escena de prueba nueva confirmada, enviar una acción shape tipo CUBE, size=1, count=1, spacing=2.5, bevel=0.04 y verificar respuesta, inspección de objeto y dimensiones. No reemplazar modelos de usuario.
- [ ] **Paso 7:** Guardar la escena nueva como assets/source/BridgeSmoke.blend sin sobrescribir; comprobar existe. Si útil, exportar manualmente FBX local a assets/export/BridgeSmoke.fbx, comprobar existe y revisar únicamente vista previa del Importer de Studio. No confirmar ningún upload automáticamente; si requiere subir un activo, pedir permiso o dejar la prueba de importación para Fase 2. No usar Meshy, Tripo o servicios de pago.
- [ ] **Paso 8:** Registrar prueba y archivo local. Guardar la fuente y metadatos artísticos sin añadir puente ni archivos temporales: `git -C <ruta> status --short`; si se crea BridgeSmoke.blend, añadir ese archivo explícitamente y docs/setup-verification.md, luego commit `test: verify local Blender bridge`.

**Aceptación:** escena nueva y editable, sesión activa dentro de la carpeta autorizada, inspección de ida y vuelta y creación de cubo verificada, archivos de prueba sin sobrescribir nada. Si el usuario no puede configurar el puente, reportarlo como bloqueado y dejar Blender listo para modelado manual gratuito; no fingir prueba positiva.

## Tarea 5: Cierre de Fase 1 y handoff al prototipo

**Files:** modify docs/setup-verification.md and README.md.

**Interfaces:** consume los resultados observados de Tareas 1–4; produce estado de fase y lista de bloqueos.

- [ ] **Paso 1:** Revisar checklist: Git, lugar nuevo, las tres raíces de Script Sync en ambas direcciones, Play Output y Blender inspect/cube. Cada uno se marca como probado, pendiente de acción de Marco o fallido; no declarar fase completa si algo esencial falla.
- [ ] **Paso 2:** Confirmar con `git -C <ruta> status --short` qué archivos quedan fuera de control, y `git -C <ruta> remote -v` sin remotos. Comprobar que bridge y el .rbxl están excluidos.
- [ ] **Paso 3:** Confirmar que no se activaron pagos, servicios externos, API cloud o publicaciones públicas. Si se pidió alguno, documentar el bloqueo sin comprar.
- [ ] **Paso 4:** Dejar README con instrucciones para abrir proyecto en VS Code, Studio local y configurar puente Blender (volver a seleccionar ruta puente si se reinicia). Confirmar scripts y arte fuente son localizables.
- [ ] **Paso 5:** Añadir solo README.md y docs/setup-verification.md con Git y commit `docs: record environment verification`. Verificar git log --oneline y archivos de verificación.
- [ ] **Paso 6:** Esperar aprobación del prototipo. Plan separado de Fase 2: compra de pieza visible, ensamblaje cuatro slots, motor de producción, contrato, dos alimentos y primera receta. Luego planes de rarezas, arte, eventos y tienda. No mezclar monetización con este entorno.

**Aceptación:** entorno de tecnología gratuito, funcionamiento real demostrado o bloqueos explícitos; ubicación documentada, sin publicaciones ni gastos. Próximo paso solo con Marco.

## Fuentes oficiales para ejecutar

- https://create.roblox.com/docs/studio/mcp
- https://create.roblox.com/docs/scripting/sync
- https://create.roblox.com/docs/studio/importer
- GDD v0.2 aprobado y skill Marco Blender; bridge.ps1 preexistente y su protocolo admitido.

## Autorrevisión del plan

- Cubre la parte de preparación del GDD: conexión nativa, lugar nuevo, carpetas, versión, prueba bidireccional y Blender; no implementa el MVP sin plan separado.
- Cada tarea produce evidencia específica y las rutas de consumo coinciden. Los cinco riesgos Review Focus tienen pasos de detención o pruebas asociados.
- Sin dependencias de pago ni habilitación cloud; herramientas opcionales no bloquean. Se requiere decisión y revisión del plan antes de ejecutar cambios.