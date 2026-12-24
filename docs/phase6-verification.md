# Entrega 6 - Consola de operaciones (v0.4.0)

Fecha: 2026-12-23. Presupuesto de desarrollo: 0 MXN / 0 Robux.

## Cambios

- Consola de ocho accesos con pictogramas originales construidos en Roblox: libro, tienda, mejoras, regalos, archivo, portal, reactor y top. Menu compacto para pantallas estrechas.
- Libro de 28 piezas con imagen 3D y silueta negra para objetos no encontrados. Precio, rareza, produccion y cantidad al descubrirlos; conserva los hallazgos al consumir piezas.
- Ranking de jugadores de la sesion: Mutacoins, produccion, hallazgos y rango de la pieza mas rara. No es un ranking global.
- Portal gratuito a las tres zonas conocidas, validado y limitado por el servidor. No transporta carga pendiente.
- Mejoras por Mutacoins, tres niveles por categoria: eficiencia +10% por nivel (400/1800/7000 M), banco +5 minutos por nivel (300/1200/4500 M), almacen +4 espacios por nivel (350/1500/6000 M).
- Suministros: 150, 250, 350, 500, 700, 1000 y 1500 M, una reclamacion por dia UTC, sin perder los dias acumulados por ausencia. Se reinicia el ciclo al completar siete recompensas. Reclamacion y saldo comparten el snapshot persistente.
- Comunidad: 500 M una vez por cuenta, con comprobacion de pertenencia en el servidor. El grupo oficial aun no existe; `Progression.groupId=0` mantiene el reclamo inhabilitado. No crear un grupo con coste sin autorizacion.
- Tienda de apariencias: Industrial (inicial), Bioluminiscente (tres contratos), Dorada (pase cosmetico oficial 2132904343). Open Cloud verifico que el pase existe y esta fuera de venta. Precio no configurado. No se realizaron compras ni se habilitaron ventas. Dorada no altera produccion ni suerte. Se comprueba el derecho a equipar en el servidor, no en datos guardados o el cliente.
- Reactor comunitario x2/x3/x4 sigue siendo gratuito mediante aportaciones y votacion. No se habilitan pagos aleatorios, venta de moneda ni suerte de pago en esta version; una futura implementacion requiere revision de las reglas de Roblox y de la economia.

## Verificacion

- Script Sync: confirmados modulo Progression y codigo del servidor en DataModel Edit. Prueba Play fresca tras cambios: 31/31 reglas, sin errores en Output; marcadores MF_PROTOTYPE_SERVER_READY/MF_PROTOTYPE_CLIENT_READY.
- Interfaz: botones de consola, libro con precio y paginacion, tienda con Dorada fuera de venta, mejoras con coste y bloqueo por saldo insuficiente, calendario. Reclamacion del primer dia: saldo de 100 a 250 M, estado Recibida/RECLAMADA HOY; no permite reclamarlo nuevamente.
- Studio permanecia minimizado y las capturas del cliente mostraban solo la UI sobre fondo blanco; no se pudo confirmar visualmente la escena 3D de esta entrega. Se conservaron sin cambios los 37 modelos originales de las entregas previas. Falta probar pantalla movil, sesiones multijugador, DataStore en servidores reales y flujo de compra real (venta desactivada).
- Experiencia privada: universo 10793646570, lugar 134279673994656. Lugar guardado en nube, version 5; guardar no equivale a publicar. No se cambio la audiencia.

## Pendientes de la siguiente entrega

1. Verificacion movil y multijugador, pulir jerarquia visual y completar iconos/ilustraciones originales.
2. Ranking global con datos persistentes, controles de errores y limites de solicitudes.
3. Configurar la comunidad al existir y verificar el reclamo real. Revisar economia y politica de monetizacion antes de activar productos; avanzar en variantes cosmeticas y recompensas de eventos ganables jugando.
