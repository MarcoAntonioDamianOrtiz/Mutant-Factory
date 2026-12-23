# Mutant Factory — prototipo local 0.2.1

Fecha: 2026-12-23. Sin compra de servicios, Robux ni publicación. Rama de trabajo: `development`.

## Implementación
Economía de servidor, 6 parcelas, 28 definiciones (7 rarezas), exposición de 24 s y tirada ordinaria cada 4 s, relojes independientes, compra de unidad visible y carga protegida, inventario de 40 unidades, ensamblaje de cuatro ranuras con vista previa 3D y precio, máquina de ingresos por índice con acumulación limitada a 600 segundos, dos cultivos, raycast de lanzamiento, Inferno y contrato repetible. El cliente solo envía intención; distancia, propiedad, saldo, disponibilidad, alimento, receta, recompensa y tiempo se validan en servidor. Materiales, piezas y criaturas construidos con primitivas originales de Studio como placeholders. No se utilizó Blender para arte definitivo en esta fase.

## Pruebas reales
- RED inicial: 0/10; faltaban módulos de reglas. GREEN: 10/10 en Studio. Se encontró una selección manipulada con clave `extra` cuyo ingreso era 14 en lugar de 10. La corrección copia las cuatro unidades verificadas; RED 14, GREEN 10, suite final 11/11 en DataModel Server de Play nuevo.
- Se iniciaron cliente y servidor con las marcas `MF_PROTOTYPE_SERVER_READY`, `MF_PROTOTYPE_CLIENT_READY`. No hubo errores de script en el último Output; las sondas de sincronización de fase 1 siguen funcionando.
- Sesión solo: 100 M y 4 unidades iniciales; se abrió el prompt de ensamblaje, vista previa 10 M/s y precio 0 M. Confirmación creó el mutante; producción visible 10 M/s.
- Cobro por prompt: 130 M acumulados → 230 M en cartera. Compra real de oferta #2 por 160 M → 70 M, 5/40, carga 1. Depósito → carga 0 sin pérdida de la pieza. En la sesión final, compra #1 por 100 M → 0 M y carga física visible, depósito retiró la carga física manteniendo 5/40.
- Lanzamientos mediante botón y puntería alineada en Play: Chile, Chile, Baya → Inferno visual y +100 M (70 → 170). Contrato aceptado y tres lanzamientos de práctica: +60 M (170 → 230). Huerto aumentó Chile de 0 a 1.
- Índice real: 28 filas de piezas, 7 categorías, probabilidades y cuenta regresiva de Secreta observada (59:49). Se corrigió el panel de montaje que inicialmente quedaba tapado por la barra de alimentos, y la ubicación del botón de índice que se solapaba con la lista de jugadores.
- Dos clientes locales abiertos en una sesión Studio de servidor y clientes, ambos con 100 M y 4 piezas; HUDs LAB 1 y LAB 2, lista de jugadores con Player1 y Player2. Sesión finalizada sin cerrar editor principal.
- Seguridad: petición remota con IDs falsos y un vector NaN no creó criatura ni modificó los 100 M iniciales. El test lógico de stock único confirma que dos perfiles intentan comprar la misma oferta y solo el primero paga; no se sincronizaron dos pulsaciones reales simultáneas en la sesión multi-cliente.
- Las pruebas de reloj acelerado abarcan las 6 garantías no comunes a t=3600 sin esperar una hora real; probabilidades normalizadas, reloj independiente. Precio, ingresos y cadencia todavía deben calibrarse.
- Lugar local guardado `studio/MutantFactory.rbxl`. Copia de fase 1 local `studio/MutantFactory.phase1.rbxl` preservada. Los .rbxl y datos de puente no se suben al repo público; el código reproduce el mapa en Play.

## Decisiones y trabajo pendiente
- El lugar no está publicado (`GameId=0`). Perfil en memoria, esquema 1, recuperación de compra pendiente y reconexión dentro del mismo servidor. Al cerrar el servidor el progreso se pierde: guardado permanente con DataStore, cierre/reintentos y prueba entre servidores pendientes; no se habilitaron permisos ni publicación.
- Códigos y textos de catálogo iniciales en español, sin traducción inglesa. PC probado con teclado, ratón y botones; móvil/control táctil y emulación deben validarse. Prueba con dos jugadores solo acredita parcelas, no simultaneidad de compra ni seis clientes.
- El reactor comunitario gratis, ajustes de balance, desbloqueo de segunda máquina, temas y tienda de Robux quedan para etapas posteriores. No hay azar de pago ni moneda vendida; el RNG de rarezas usa Mutacoins obtenidos jugando para comprar ofertas visibles.
- Autorrevisión de código: se corrigió el payload extra de ensamblaje; no se usaron agentes por preferencia del creador. Las piezas se representan por geometría provisional; modelado, rig, animaciones finales e importación desde Blender no realizados.
