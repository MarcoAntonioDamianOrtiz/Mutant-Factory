# Fase 3 — prototipo 0.2.2

## Balance reproducible

`BalanceSimulation.luau` ejecuta dos escenarios con las mismas 16 semillas (1–16), 7,200 segundos simulados por escenario. Usa `Market`, `GameState` y `Catalog` reales: un jugador solo, que instala su kit de inmediato, cobra cada 30 s y compra la mejora disponible de mayor ganancia que pueda pagar, sin caminar, sin competir, sin contratos, ni reactor. No es una predicción de retención ni una prueba de economía multijugador. La mediana es el valor central inferior entre quienes adquirieron al menos una pieza de esa rareza dentro de 2 horas.

| Rareza | Precio anterior M | Precio 0.2.2 M | Primera adquisición anterior | Primera adquisición nueva |
| --- | ---: | ---: | ---: | ---: |
| Común | 100–280 | 100–280 | Kit al inicio | Kit al inicio |
| Poco común | 500–1,500 | 500–1,500 | 60 s (16/16) | 60 s (16/16) |
| Rara | 3,000–7,500 | 3,000–7,500 | 360 s (16/16) | 360 s (16/16) |
| Épica | 12,000–30,000 | 12,000–30,000 | 964 s (16/16) | 964 s (16/16) |
| Legendaria | 65,000–140,000 | 52,000–112,000 | 2,308 s (16/16) | 2,130 s (16/16) |
| Mítica | 350,000–800,000 | 227,500–520,000 | 6,000 s (16/16) | 4,800 s (16/16) |
| Secreta | 1,500,000–4,000,000 | 975,000–2,600,000 | No adquirida (0/16) | 7,200 s (4/16) |

Producción media a 30/60/120 min: anterior 142.75/283.125/457.1875 M/s; nueva 142.75/317.5/580.3125 M/s. Producción por pieza, precios iniciales, recompensas y temporizadores no cambian. Rebaja legendaria 20%, mítica y secreta 35%. Los precios y las tasas siguen estrictamente crecientes por índice. Con 40 espacios es posible instalar las 28 definiciones, pero el jugador puede agotar espacio comprando duplicados; ampliaciones de capacidad previstas para una fase posterior.

Promedio de ofertas en 2 h, sin reactor: 1,185 comunes; 836.0625 poco comunes; 358.5625 raras; 206.6875 épicas; 65.3125 legendarias; 6.125 míticas; 2 secretas. Son ofertas normalizadas más garantías, no probabilidades de cada tirada. Para repetir en Play, DataModel Server: `return require(game.ServerScriptService.MutantFactoryServer.BalanceSimulation)()`.

## Reactor comunitario

Puntos por eventos válidos confirmados en servidor: +2 al descubrir Inferno por primera vez y +1 por finalizar un contrato. Mayoría estricta de perfiles activos; voto modificable, sin acumulación de votos de ausentes; se consume el coste una sola vez. x2/12, x3/24, x4/40; efecto 300 s, descanso 600 s. Pesos de rara en adelante multiplicados y renormalizados; el aumento de edad permanece y las garantías no se aceleran. El panel muestra porcentaje combinado actual, estado, tiempo, puntos y votos. Todos pueden participar sin Robux. El estado del reactor es local al servidor, no se guarda por cuenta.

## Guardado

`ProfileCodec` serializa exclusivamente la versión validada (saldo, producción acumulada, unidades pendientes/protegidas/instaladas, criatura, receta, alimentos, descubrimiento y contratos). `ProfileStore` usa `UpdateAsync`, arrendamiento exclusivo de 180 s por cuenta, autoguardado cada 30 s, liberación al salir y cierre con tiempo limitado. Evita sobreescribir registros incompatibles y evita servir un perfil nuevo cuando falla una carga. La desconexión no produce M. Si una escritura falla repetidamente o el servidor se cae, puede perderse progreso desde el último guardado exitoso. Studio siempre usa backend en memoria y no necesita API Services; una nueva sesión Play no conserva la memoria. El acceso real se habilita por código solo al ejecutar fuera de Studio en una experiencia publicada, todavía no verificado. Antes de publicar, probar en un universo de QA separado y simular fallos de red, reingreso rápido, apagado y recuperación. No se modificaron permisos ni publicaciones.

Referencia oficial: [Data stores](https://create.roblox.com/docs/cloud-services/data-stores), consultada en Studio.

## Validación local

- Suite `PrototypeTests`: 11/16 antes de implementar (las cinco pruebas nuevas fallaron por función o módulo ausente), 19/19 tras implementación y ampliación. Incluye reserva de stock en dos tareas concurrentes, restauración de compra pendiente, receta, contrato, bloqueo de sesión, vencimiento y fallo de backend, y mayoría, votos que cambian, duración y enfriamiento del reactor.
- Simulación anterior/nueva repetida en Roblox Studio con resultados de la tabla.
- Partida local: HUD REACTOR visible y muestra odds reales; ensamblaje funcional, tres lanzamientos validados por raycast desbloquearon Inferno (+100 M, +2 puntos); contrato aceptado con E y completado con tres lanzamientos (+60 M, +1 punto). Se repitieron otros nueve contratos usando el prompt y la acción normal del cliente para llegar a 12 puntos y 800 M. Se abrió el reactor por clic y se votó x2 por clic: se consumieron 12 puntos, el HUD mostró x2 activo 04:55 y probabilidad combinada actual 21.98% (varía con los relojes). Captura del panel verificada visualmente. Las llamadas del cliente se usaron como prueba de integración tras posicionar el avatar; no se alteró el perfil directamente.
- Pendiente: servicio real de DataStore, prueba de contención con dos clientes humanos, prueba móvil exhaustiva y ajuste con datos de jugadores. La suite demuestra la atomicidad de la regla de stock, no una medición de red multicliente.

## Siguiente fase

Arte de producción en Blender: referencias originales, módulos 3D optimizados y acoples uniformes, piezas iniciales, base/laboratorio y animaciones. Mantener los modelos provisionales como respaldo hasta validar escala, colisión, rendimiento y importación. Sin servicios de pago. Los cosméticos exclusivos de Robux no afectarán producción ni suerte; las mejoras funcionales conservan ruta por juego.
