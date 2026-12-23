# MUTANT FACTORY
## Documento de diseño del juego (GDD) — v0.2 | 22 de diciembre de 2026

**Estado:** propuesta revisada con las indicaciones de Marco sobre transportador, rarezas, ingresos, suerte y cosméticos exclusivos; pendiente de aprobación, no implementada.
**Proyecto:** Roblox, en español e inglés desde el diseño. **Presupuesto de desarrollo:** 0 MXN de gasto nuevo.
**Género:** colección creativa, construcción de criaturas modulares, acción social y progresión de laboratorio.
**Plataformas objetivo:** computadora y móvil. **Modo:** multijugador, con progreso personal guardado.

## 1. Identidad y objetivos
Cada jugador dirige un laboratorio que recupera piezas de la fábrica, fabrica criaturas, experimenta lanzándoles alimentos y desbloquea mutaciones mediante recetas. Las criaturas se instalan en máquinas personales que producen Mutacoins según el índice de sus piezas; además permiten completar encargos, mutar y mejorar el laboratorio. El transportador común ofrece piezas visibles por un precio en Mutacoins con escasez creciente según rareza.
La gracia es que los componentes deciden la forma y los alimentos deciden la mutación; dos jugadores pueden crear combinaciones propias, mostrarlas en sus laboratorios y compartir descubrimientos. No se reutilizarán personajes, mapas, interfaces, modelos, audio ni niveles de otros juegos.

- Objetivo del jugador: descubrir recetas, formar su colección, mejorar su laboratorio y competir por materiales neutrales.
- Objetivo del desarrollo: primer prototipo rápido y divertido, después arte original y sistemas ampliables.
- No objetivos de v0.2: combate con daño, robo permanente de mascotas, intercambio entre jugadores, fusiones aleatorias, mundos infinitos, anuncios pagados, tienda premium antes de validar.
- Antimetas: pagar para ganar, perder progreso comprado, presión para pagar, dependencias de servicios 3D de pago o infraestructura externa imprescindible.

## 2. Enfoques considerados
| Enfoque | Ventaja | Desventaja | Decisión |
|---|---|---|---|
| Fabricación modular sin alimentación | Variedad de criaturas con pocos modelos | Interacción repetitiva si solo se seleccionan piezas | No elegido solo |
| Alimentación y evolución de un monstruo fijo | Fácil de aprender, lanzamiento entretenido | Menor expresión creativa y variedad | No elegido solo |
| Fabricación modular + lanzamiento de alimentos + recetas | Variedad, puntería y descubrimiento; ambos sistemas progresan juntos | Requiere estandarizar un rig y sockets | **Elegido por Marco: Mutant Factory** |

Decisiones propuestas por el asistente: mapa compacto de seis laboratorios, competición por materiales sin pérdida de criaturas, moneda ganada exclusivamente jugando, mejoras funcionales iguales por ambas rutas, cosméticos exclusivos de Robux sin ventaja y sistema de suerte gratuito; variante de suministro de pago determinista propuesta para evitar azar pagado en el transportador común. Se revisarán con Marco antes de implementar.

## 3. Ciclo de juego y primeros minutos
1. Comprar con Mutacoins las piezas visibles que aparecen en el transportador común; cosechar alimentos gratis del huerto.
2. Recoger la pieza comprada y llevarla al laboratorio para depositarla; una compra confirmada queda asignada al comprador y no puede robarse.
3. Ensamblar un mutante en la máquina (vista previa y coste exacto); asignarlo a una máquina de producción para ganar Mutacoins por segundo según las piezas instaladas.
4. Apuntar y lanzar el alimento adecuado para llenar el medidor de receta de la criatura.
5. Completar la combinación de alimentos en el orden mostrado por las pistas o experimentar con una nueva.
6. Desbloquear una mutación, ver su cambio visual y registrar el descubrimiento.
7. Recoger la producción de las máquinas, completar contratos por objetivos, cobrar Mutacoins, comprar mejoras o decorar la base.
8. Volver al patio común para conseguir piezas, probar otra receta o participar en eventos.

Tutorial sin compras de Robux; kit de cuatro módulos comunes y saldo inicial gratis: 0–30 s asignación de base y kit inicial; 30–90 s montar una criatura; 90–150 s lanzar un primer alimento y ver su reacción; 150–240 s completar una receta y recibir la recompensa del primer contrato. Objetivo de diseño: primera criatura y primera mutación en unos 4 minutos, por validar.
Si un lanzamiento falla, el alimento se recoge o reaparece en el laboratorio; no se pierde por una desconexión. Las recetas son deterministas y la mutación solo se aplica al confirmar el resultado completado. No se destruye la criatura al experimentar.

## 4. Mapa y laboratorios
Un mapa cuadrado compacto, estilo fábrica tecnológica de juguete, iluminación alegre. Servidor objetivo de seis jugadores; seis parcelas personales, tres a cada lado de la zona central. Entrada y zona de tutorial en un vestíbulo seguro.

- Centro: mercado de piezas sobre transportador común, cartel de precios e índice, contador de rarezas, panel de suerte del servidor y patio de competencia.
- Oeste: huerto y cocina de alimentos. Se habilitan cultivos con progreso.
- Este: centro de investigación, enciclopedia de recetas y contratos.
- Seis parcelas: mesa de ensamblaje, túnel de mutación, mostrador/escaparate, depósito seguro, generador personal de Mutacoins (una máquina inicial) y panel de decoración.
- Arena opcional de Carga Fugitiva: recurso neutral que debe transportarse a un depósito; se añade tras probar el bucle básico. Sin daño; solo quienes acepten el evento pueden marcar desafíos. Si una carga neutral se suelta vuelve a quedar disputable. Ninguna criatura, objeto comprado o material ya guardado puede robarse.
- Jugador puede visitar las bases de otros cuando estén abiertas, sin permiso de editar o retirar nada.
- Si el servidor está lleno, el sistema de acceso de Roblox lo gestiona; cada jugador en el servidor recibe una parcela única. Al salir, la parcela se libera y el progreso queda guardado; al volver puede recibir otra parcela equivalente.

## 5. Sistema de criaturas modulares
Cada mutante tiene identificador persistente y cuatro tipos de componentes: cabeza, torso, locomoción y accesorio (cola/alas/antena). Cada componente utiliza acoples estandarizados y materiales compartidos para rendimiento. Cada pieza es una unidad individual con identificador: comprar una pieza fija con Mutacoins añade una sola unidad al inventario, no desbloquea un suministro ilimitado ni una licencia de fabricación. Las piezas permanecen en el inventario al desmontar; ensamblar tiene coste de trabajo y no duplica piezas. Una pieza registrada y asignada no puede estar activa en dos criaturas a la vez; su índice de catálogo y producción son inmutables aunque esté mutada o tenga acabado cosmético. Se permite cambiar componentes conservando el identificador, las mutaciones y el historial de la misma criatura; al retirar definitivamente esa criatura, se recuperan sus piezas y se conserva el registro global de descubrimientos, pero no se transfiere su mutación a otra criatura.

MVP: dos versiones por ranura (8 módulos comunes/poco comunes), hasta 16 combinaciones base teóricas, 2 alimentos y una mutación jugable al principio. Las siete rarezas se programan en datos y se prueban con placeholders; beta objetivo: 28 piezas (4 por rareza, una por cada ranura), 3 alimentos y 3 mutaciones. No todas las combinaciones se considerarán especies únicas; se validarán sockets y animación.

| Ranura | Ejemplo A | Ejemplo B |
|---|---|---|
| Cabeza | Cabeza Drac | Cabeza Chispa |
| Torso | Núcleo Redondo | Núcleo Mecánico |
| Locomoción | Patas Elásticas | Ruedas Dobles |
| Accesorio | Cola Bobina | Alas de Cristal |

Familias visuales para beta: Drak (dragones), Chisp (criaturas eléctricas), Gel (gelatinosas), Planti (vegetales) y Mec (máquinas). Incorporación gradual, reutilizando acoples. No serán necesarios modelos independientes para cada combinación. Los tamaños se mantienen dentro de rangos compatibles con el rig.

**Comportamiento:** animaciones de espera, caminar/rodar, comer, reacción de acierto, mutación festiva y celebración. Cada variante conserva su perfil modular y recibe acabado o elementos visuales de mutación; la criatura no ataca jugadores. Las ventajas de mutación mejoran contratos o visuales, no otorgan prioridad en el patio competitivo.

### 5.1 Transportador público de piezas de rareza

La máquina central pertenece al servidor y genera ofertas visibles. Cada oferta muestra nombre de pieza concreta, posición en el índice, rareza, precio en Mutacoins, producción M/s y disponibilidad. No se exige nivel para comprar una pieza de cualquier rareza visible: bastan saldo, espacio y disponibilidad; los rangos abren otras funciones. El jugador elige una pieza visible y paga el precio íntegro (moneda ganada solamente jugando); nunca compra una caja ni paga antes de que se conozca el resultado. Solo el primer comprador válido de una oferta de stock único gana la pieza. Aceptar es atómico en el servidor: validar saldo, inventario, distancia, identidad y disponibilidad, reservar, cobrar y asignar. Ningún perdedor paga nada. El comprador lleva la pieza a su laboratorio; si abandona el servidor, una compra confirmada pendiente de depósito aparece en recuperación al volver, sin duplicar. Las ofertas sin vender salen tras un tiempo de exposición objetivo de 24 segundos, ajustable en prueba. Una compra confirmada no puede ser robada; el evento de Carga Fugitiva separado disputa recursos aún neutrales sin afectar propiedad ni saldo.

**Cadencia y probabilidad base.** Tirada ordinaria cada 4 segundos; además, un plazo máximo por rareza garantiza al menos una oferta de ese nivel si no apareció antes. Son eventos por servidor, no un obsequio individual. Al aparecer una pieza de una rareza, incluso por tirada ordinaria, se reinicia solo su reloj. Si varios vencen a la vez se colocan en salidas separadas de la cola sin descartar ninguna garantía; la interfaz indica “en cola” hasta la salida real. La rareza superior no cancela la garantía de otra categoría. Relojes de servidor iniciados al abrir una instancia; no cuentan tiempo desconectado, ni hay insinuaciones de última oportunidad ficticias.

| Rareza | Probabilidad ordinaria base | Tiempo máximo propuesto sin oferta |
|---|---:|---|
| Común | 70% | Frecuente (tirada cada 4 s), sin garantía aparte |
| Poco común | 20% | 12 s |
| Rara | 7% | 25 s |
| Épica | 2.4% | 40 s |
| Legendaria | 0.55% | 2 min |
| Mítica | 0.045% | 20 min |
| Secreta | 0.005% | 60 min |
| **Total tirada base** | **100%** | |

**Suerte por tiempo:** cada rareza no común tiene peso base multiplicado por 1 al inicio de su reloj, 1.5 cuando transcurre el 50% y 2 desde el 80% hasta su garantía. Común mantiene peso 1. En cada tirada se normalizan todos los pesos: P_i = peso_i / suma de pesos. Las garantías van por separado y son independientes de la tirada y del bono. Mostrar cuenta regresiva real y probabilidades ordinarias vigentes de cada rareza y pieza concreta (selección uniforme entre las cuatro piezas disponibles de cada familia en beta). Si el catálogo cambia, recalcular cifras; nunca afirmar que el multiplicador de peso multiplica exactamente la probabilidad final. Los números son de diseño: probar, medir oferta y demanda, ajustar con jugadores.

**Suerte global ganada jugando:** el Reactor Comunitario acumula 1 punto por contrato válido completado, 2 por primer descubrimiento de receta por cuenta; no se venden puntos ni Mutacoins por Robux. Con 12/24/40 puntos, los jugadores pueden votar por activar x2/x3/x4 durante 5 minutos para toda la máquina de ese servidor. Mayoría de votos de jugadores presentes (uno basta si está solo), consumo único de los puntos indicados, enfriamiento 10 min tras el fin, sin apilar bonos. El bono multiplica los pesos de rara a secreta antes de normalizarlos, no velocidad de garantías; los temporizadores siguen iguales. Se indicará claramente “Suerte del servidor: xN peso de rarezas” y el tiempo restante. A tiempo inicial de todos los relojes, probabilidad combinada rara o superior sin bono 10%; x2 18.18%, x3 25%, x4 30.77% (solo tiradas ordinarias). Al avanzar los relojes cambia; el panel se actualiza.

**Robux y suerte:** la solicitud original de Marco incluía pagar Robux por x2/x3/x4 de suerte común. Roblox considera las mejoras de suerte un posible artículo aleatorio de pago; la participación común dificulta respetar las restricciones por usuario. Decisión de diseño propuesta: NO activar con Robux el generador aleatorio de la máquina pública en lanzamiento. Mantener x2/x3/x4 de suerte ganable por el Reactor. Monetización equivalente: “Suministro comunitario x2/x3/x4”, en carril separado con lotes de ofertas deterministas (no cambia ningún peso ni reloj aleatorio). Antes de una activación, todos ven exactamente el ID de pieza de catálogo elegida y su coste en M, cantidad y horarios de las 2/3/4 tandas, una unidad por jugador presente en cada tanda. Solo piezas comunes, poco comunes, raras y épicas, sin míticas/secretas compradas ni garantizadas por Robux. El patrocinador no gana derecho preferente ni recibe una pieza directa. Cada usuario compra su oferta fija con M ganados si quiere. Podrá activarse con puntos del Reactor o producto de desarrollador de Robux, sin azar y con las mismas tandas, si las pruebas de cumplimiento y economía lo permiten. Precios tentativos 39/69/99 R$; no se configuran ni gastan Robux en desarrollo.

La versión de suerte REAL de pago queda como idea futura y no debe implementarse sin revisión oficial específica: si Roblox permite la implementación, necesitaría mostrar resultados y porcentajes numéricos exactos individuales antes y durante la mejora, PolicyService para bloquear compra/participación de usuarios restringidos y un diseño separado de la máquina común que impida acceso no elegible. Si no es viable, se mantiene el suministro fijo. No hay cajas, giros, huevos o monedas comprables con Robux para pagar resultados aleatorios.

### 5.2 Índice de piezas y producción

El índice es un catálogo global ordenado (no una clasificación de riqueza de jugadores). Cada definición tiene ID, nombre, ranura, rareza, posición, precio y M/s fijos, que se ven antes de comprar. Cada pieza de posición superior produce estrictamente más que la anterior. Propuesta de lanzamiento: 28 piezas, 4 por rareza, una pieza por ranura y posiciones 1–28. Dentro de cada fila, los cuatro precios y cuatro ingresos corresponden en orden a las cuatro posiciones listadas.

| Rareza | Índices | Precio en M por pieza (4 valores) | Producción M/s por pieza (4 valores) |
|---|---|---|---|
| Común | 1–4 | 100 / 160 / 220 / 280 | 1 / 2 / 3 / 4 |
| Poco común | 5–8 | 500 / 750 / 1,000 / 1,500 | 5 / 6 / 8 / 10 |
| Rara | 9–12 | 3,000 / 4,000 / 5,500 / 7,500 | 12 / 15 / 18 / 22 |
| Épica | 13–16 | 12,000 / 16,000 / 22,000 / 30,000 | 26 / 32 / 40 / 50 |
| Legendaria | 17–20 | 65,000 / 85,000 / 110,000 / 140,000 | 65 / 75 / 90 / 100 |
| Mítica | 21–24 | 350,000 / 450,000 / 600,000 / 800,000 | 130 / 165 / 205 / 250 |
| Secreta | 25–28 | 1,500,000 / 2,000,000 / 3,000,000 / 4,000,000 | 325 / 400 / 500 / 600 |

Las cuatro ranuras se repiten en el orden cabeza, torso, locomoción, accesorio. Los nuevos modelos se agregan al final del índice (sin romper identidades ni progresión) o se versiona explícitamente el orden si se introduce una categoría intermedia; la tasa por índice debe permanecer coherente. Precio, distribución y tasas son hipótesis para simular, no configuración aprobada. Colores e iconos accesibles distinguen rarezas. La enciclopedia revela silueta/descripción de las piezas conocidas y registra las descubiertas, la colección y las cuatro combinaciones de slots.

## 6. Alimentos y experimentación
El lanzamiento funciona con ratón/teclado y controles táctiles. Una trayectoria orientativa y un blanco de buen tamaño hacen posible acertar con móvil. Los alimentos son recursos localizados y recolectables, no comprables indirectamente con Robux. El servidor valida lanzamiento, distancia, enfriamiento, alimento disponible y que el objetivo sea una criatura del propio laboratorio. El cliente solo muestra puntería y efectos.

| Alimento | Tema | Obtención inicial |
|---|---|---|
| Chile Boom | Calor | Huerto y misiones |
| Baya Chispa | Electricidad | Huerto y contratos |
| Frutihielo | Hielo | Huerto y contratos |

Recetas beta (propuestas de balance): tres aciertos en orden. Rojo-rojo-amarillo = Inferno (efecto de fuego amigable); azul-azul-amarillo = Glacial (cristales de hielo); amarillo-amarillo-rojo = Volt (rayos decorativos). El laboratorio muestra progreso, pistas, ingrediente restante y recompensa exacta cuando se conoce. Si no coincide con una receta, se puede reiniciar el experimento sin borrar el mutante. El primer resultado conocido obtiene ficha de enciclopedia y recompensa de investigación una sola vez.

Mutaciones adicionales pueden abrir contratos específicos con una recompensa indicada y tiempo objetivo comparable entre variantes; sin modificar las tasas M/s fijas por índice ni dar prioridad en la zona competitiva. Las mutaciones dan contratos nuevos, bonus de primer descubrimiento y efectos visuales; se considerará otra recompensa determinista ganable si el balance necesita más incentivo. Una mutación activa por criatura. Cada mutante debe completar su propia receta para desbloquearla: la enciclopedia registra recetas a nivel de cuenta y conserva sus pistas, pero no concede gratis la mutación a otros mutantes. Las mutaciones ya logradas por una criatura se pueden reequipar en ella sin consumir otra receta. La recompensa de primer descubrimiento solo corresponde a la primera vez por cuenta.

## 7. Economía, máquinas y progresión: no es necesario gastar Robux

Moneda normal: **Mutacoins (M)**, moneda virtual interna sin valor monetario real y no convertible a Robux. Solo se gana jugando. No se venden Mutacoins con Robux. Materiales, alimentos y puntos de Reactor son recursos separados. XP de investigación aumenta el nivel y no se gasta.

**Producción de máquinas.** Cada laboratorio empieza con una máquina de producción y puede fabricar y asignar un mutante completo. Los cuatro módulos instalados aportan su tasa de índice, de forma sumatoria. Ejemplo: mutante con cuatro piezas comunes (1 + 2 + 3 + 4) = 10 M/s = 600 M/min; si sustituye la cabeza #1 de 1 M/s por #9 de 12 M/s obtiene 21 M/s = 1,260 M/min. La pieza retirada vuelve al inventario, no produce mientras esté almacenada ni en dos criaturas. Indicador de M/s y saldo acumulado en cada máquina. Al cobrar en el panel se transfiere al saldo de Mutacoins de forma validada por servidor; cálculo en función del tiempo online real y tasa vigente, evitando reclamar dos veces. Cada máquina acumula máximo equivalente a 10 minutos de producción; progreso guardado al salir y recuperación ante fallos, sin generar dinero durante desconexión. Al cambiar piezas se liquida la producción anterior antes de actualizar la tasa. La segunda máquina de producción (máximo inicial 2) se desbloquea mediante objetivo de Inventor y 30,000 M; no se compra con Robux. Las vitrinas no producen. Las mutaciones y cosméticos no alteran las tasas ni las probabilidades de compra por índice.

**Juego activo:** tutorial, objetivos de evento y descubrimiento de receta por primera vez también dan M. Los contratos dan M e investigación, además de puntos de Reactor. El contrato básico de demostración solicita una mutación descubierta de criatura propia; se acepta en el panel, se coloca la criatura en una estación (sin interrumpir su producción) y se aciertan tres lanzamientos de alimento de práctica suministrado. El servidor confirma los tres aciertos y concede recompensa una sola vez por ejecución. Para repetir hace falta nueva aceptación y demostración; no se entregan ni consumen mutante, pieza ni mutación, y el alimento de práctica no permite desbloquear recetas. Otras pruebas solicitan un patrón o mutación diferente con dificultad/recompensa expresas.

**Gastos:** comprar unidades fijas visibles en el transportador, ensamblar, desbloquear segunda máquina por juego, ampliar capacidad y temas. Tras tutorial se regalan cuatro módulos comunes iniciales y 100 M para poder empezar. Coste de montaje posterior: 25 M; primera construcción gratis; primer contrato +60 M; primer descubrimiento +100 M una vez. Son valores iniciales, probar contra las tasas de compra y tiempos de recuperación, adquisición de rarezas, inflación, causa de abandono y efectos del reactor. No pagar por recuperar progreso; sin compra de moneda, ni conversión, ni premio de apuestas.

| Rango | Acceso propuesto |
|---|---|
| Aprendiz | Kit, patio, primer mutante, primera mutación y primera máquina |
| Técnico | Nuevas recetas, contratos y decoración básica |
| Inventor | Mayor capacidad, contratos avanzados, segunda máquina desbloqueable jugando |
| Científico | Recetas especiales y estética avanzada |
| Maestro Mutante | Colección avanzada y trofeos de logros |

## 8. Tienda y monetización justa con Robux

La entrada, fabricación, mutaciones, adquisición de todas las rarezas, reactor de suerte, producción y progreso estarán disponibles gratis. Cada mejora funcional de pago tiene exactamente la misma alternativa obtenible con Mutacoins/objetivos; jamás amplía el límite final por encima de la ruta gratuita. Por petición de Marco, algunos temas cosméticos son exclusivos del catálogo de Robux: se distinguen claramente, sin estadísticas ni ventajas; otros temas se pueden desbloquear jugando. No se venden monedas, criaturas, componentes aleatorios, ingredientes de recetas ni resultados de mutaciones con Robux. Sin cofres, giros, huevos o suerte aleatoria pagada en la máquina común en el lanzamiento.

| Artículo | Efecto | Ruta jugando | Ruta opcional Robux |
|---|---|---|---|
| Laboratorio Neón | Apariencia de piso/paredes/luces | 1,200 M | 49 R$ |
| Fábrica Dorada | Tema visual exclusivo | — (solo Robux) | 99 R$ |
| Laboratorio Galáctico | Tema visual exclusivo | — (solo Robux) | 149 R$ |
| Laboratorio Holográfico | Tema visual exclusivo | — (solo Robux) | 129 R$ |
| Laboratorio Industrial | Alternativa visual gratis | 2,500 M | — |
| Efecto Galaxy | Aura cosmética, sin estadísticas | 800 M | 39 R$ |
| Almacenamiento ampliado | 40 a 80 espacios de piezas; no otorga doble producción | 1,200 M + objetivo de Técnico | 49 R$ |
| Vitrina ampliada | 2 a 4 criaturas visibles; no produce M ni da más contratos activos | 1,500 M + objetivo de Inventor | 79 R$ |
| Acabado de criatura cromado | Apariencia, no mutación funcional | Logro de colección | 59 R$ |
| Apariencia de máquina | Solo diseño visual de máquina de mutación | 1,800 M | 59 R$ |
| Suministro comunitario fijo x2/x3/x4 (posterior a beta) | 2/3/4 tandas de la misma pieza conocida, stock igual para todos, precios M fijos, sin repercutir en el RNG | Puntos del Reactor 12/24/40 | 39/69/99 R$ si aprobado |

Precios son hipótesis de diseño, no compras ni precios configurados. La segunda máquina productora es logro de juego (no de Robux). No hay temas exclusivos que den multiplicadores, cap superior, más opciones de compra, rarezas exclusivas, mejor suerte, ingresos o acceso a eventos. La tienda muestra moneda, precio, vista previa, condiciones del desbloqueo gratis cuando exista y alcance exacto. Comprobar propiedad antes de comprar y evitar duplicados. Las rutas dobles generan el mismo derecho permanente/cap; requisitos de progreso de piezas y contratos se mantienen. La interfaz de pagos no aparece dentro del tutorial, no contiene avisos intrusivos, falsos relojes de urgencia ni presión por fallar una compra.

Roblox ofrece pases de pago único para derechos permanentes y productos de desarrollador para compras repetibles (como suministro fijo si se aprueba). En prototipo la monetización está desactivada. Para productos temporales se necesitan recibos idempotentes y verificación servidor; no grants por señal de compra del cliente. Antes de publicar el suministro común pagado se volverán a verificar políticas oficiales; si un producto pudiera afectar resultados aleatorios indirectamente, no se activa sin cumplir restricciones y política por usuario. La propuesta más segura de lanzar primero es suerte gratuita y cosméticos/beneficios fijos, activar suministro de pago solo tras comprobarlo.

## 9. Interfaz y controles
HUD mínimo: Mutacoins, total M/s, saldo acumulado, capacidad, objetivo y alimento seleccionado; acceso a inventario/recetas/tienda. En el transportador: tarjetas visibles con rareza, índice, M/s, precio, stock, temporizadores reales, suerte activa y próxima garantía; panel de índice y Reactor. Pantallas: mapa de base, ensamblaje con vista previa, investigación con pistas, catálogo de personalización y tienda directa con rutas equivalentes. Sin depender solo de color; icono/texto para categorías. Texto bilingüe español e inglés mediante claves localizables; primera versión jugable puede probar español primero con textos separados del código. Botones táctiles amplios y acceso fácil sin tapar blanco de lanzamiento.

## 10. Dirección artística y recursos sin gasto
Estilo low-poly colorido, piezas redondeadas y reconocibles, siluetas claras. Paleta propuesta turquesa, lima, naranja, morado; metal neutro cálido. Crear modelos originales en Blender 5.1 con una plantilla de escala, pivotes, acoples, nombres, pesos, materiales reutilizables y animaciones. Exportar FBX compatible y revisar en Studio (glTF si conviene a un recurso estático). Controlar mallas, colisiones, texturas, rig y LOD. Guardar fuente .blend y exportación.

Herramientas:
- Roblox Studio: mapa, integración, pruebas y publicación. En este momento no hay una instancia conectada.
- VS Code, Luau, Script Sync nativo y Git local: programación, sincronización y versiones, sin adquirir licencias. Verificar Luau Language Server y una prueba bidireccional. No activar dos sincronizadores sobre las mismas carpetas.
- Blender y Marco Blender: producción principal de personajes, estructuras, alimentos y animaciones; verificar puente local en ubicación autorizada antes de usarlo. El puente conocido no garantiza control arbitrario: se usarán sus acciones admitidas o trabajo local revisable.
- Superpowers: especificación, plan, pruebas, revisión y depuración. GitHub opcional si hay repositorio autorizado; Git local basta.
- Game Development Studio: opción de inspección/optimización solo si el CLI local está disponible y la operación es autorizada; no depende de proveedores de pago.
- Meshy: EXCLUIDO como requisito. Solo referencias o modelo excepcionalmente complejo si la modalidad disponible es realmente gratuita, permite exportación y uso comercial compatible, no exige créditos comprados ni renovación automática. Comprobar antes. Si no cumple, modelar en Blender. Si cumple, retopología, reparación, materiales, rig y animación en Blender; verificar licencia y origen.
- Tripo: excluido de producción. Generación de imágenes de referencia solo si ya disponible sin costo incremental, sin compras. No usar servicios de voz/audio de pago: audio propio o recursos con licencia verificable y sin costo.
- No pagar por publicidad, marketplace, plugins, servidores externos, proveedores o créditos de IA. No iniciar pruebas gratis que requieran tarjeta ni activar facturación.

## 11. Arquitectura técnica (propuesta, pendiente de comprobación en Studio)
Separar responsabilidades: catálogo compartido, cliente (HUD, controles y visuales), servidor (inventario, parcelas, calendario y RNG de transportador, ofertas y compra atómica, índice, producción, reactor, recetas, economía, contratos, guardado, compras). Mantener reglas y costes en config/versiones; el servidor verifica identidad, propiedad, precios, saldo, distancia, cadencia, datos de payload e inventario, con límites de frecuencia. No confiar en recompensas ni confirmaciones del cliente. Toda adquisición y gasto válido debe ser coherente, sin duplicados por mensajes reintentados ni saldo negativo. El reloj, RNG, garantías, votos, acumulación de ingresos y límites se resuelven en servidor; clientes ven estado sincronizado. Las ofertas reservadas/consumidas y cobros tienen identidad única; persistir compras, carga asignada, saldo y producción pendiente para que reconectar no cree ni destruya valor. Limitar frecuencia de compras y recolecciones; pruebas de concurrencia con dos clientes para el mismo stock. Los módulos deben tener pruebas unitarias de recetas, permisos y transacciones. Unique ID por mutante, definiciones por ID, perfiles por usuario, evolución de esquema de guardado y recuperación de fallos. Guardar de forma segura y probar al reconectar y en dos clientes; usar cuenta y lugar de prueba, no datos de producción.

Carpetas propuestas para el código local sincronizado selectivamente: src/server, src/client, src/shared; documentación, assets/source, assets/export, pruebas. Solo carpetas con scripts sincronizados; modelos y mapas permanecen administrados en Studio, fuentes artísticas en los archivos locales. Git no debe almacenar claves, contraseñas o datos de jugadores. Código y fuentes se respaldan; publicación en nube es independiente.

## 12. Alcance y fases del desarrollo sin gasto real

| Fase | Entregable verificable |
|---|---|
| 0 — Diseño y planificación | GDD v0.2 aprobado, mapa, ciclo, tabla del transportador, relojes, 7 rarezas, índice, producción, precios, luck gratuito, catálogo Robux y cosméticos exclusivos; presupuesto y políticas verificados. Simular tasas y plazos con datos de ejemplo. |
| 1 — Conexión y sincronización | Baseplate abierto en Studio + MCP, carpeta local y VS Code con Script Sync, cambios de prueba en ambas direcciones; Blender y puente comprobados, Git inicializado. |
| 2 — Prototipo sin pagos | Parcela, transportador con compra visible y stock, 8 módulos básicos, una máquina que produce M según piezas, primer mutante, dos alimentos (Chile Boom y Baya Chispa), receta Inferno, contrato e HUD. Verificar compra/cobro/producción y guardado inicial. |
| 3 — Rarezas y balance | 7 tiers con datos y placeholders; índice completo, probabilidades normalizadas, garantías y relojes, producción creciente, inventario y economía; pruebas aceleradas (hora de secreta) y concurrencia. Ajustar precios y retorno. |
| 4 — Arte original | Modelar en Blender 28 piezas de beta reutilizando módulos, acoples, materiales y rig; mapa, máquinas, huerto y animaciones; importar y comprobar licencia, colisiones, pesos y rendimiento. |
| 5 — Sistemas sociales y progresión | Seis parcelas, 3 alimentos/recetas, misiones, enciclopedia, Reactor x2/x3/x4 ganable, segunda máquina gratis, evento neutral y guardado; pruebas multijugador. |
| 6 — Personalización y tienda de prueba | Temas gratuitos y exclusivos visuales, mejoras duales sin ventaja permanente, tienda de pases; simular adquisiciones sin Robux. Evaluar suministro fijo de servidor (separado del RNG) sin activarlo hasta revisar políticas y balance. |
| 7 — Beta y pruebas | Dos clientes a la vez y después seis; pruebas de competencia por misma oferta, reconexión, rarezas, límites de producción, voto, sin doble cobro, PC/móvil, tutorial, accesibilidad y rendimiento; medir economía. |
| 8 — Publicación y mantenimiento | Verificar requisitos de audiencia, moderación y cuenta; publicar gratis a audiencia disponible si procede. No pagar tasas ni suscripción. Añadir piezas/recetas con datos versionados y calibrar eventos; nueva monetización solo con aprobación. |

No estimar fecha cerrada antes de validar fase 1. Orden de prioridad: bucle divertido de comprar, fabricar, producir y mutar > seguridad/guardado > rarezas y balance > arte > competición > monetización. Los hitos deben poder probarse antes de ampliar alcance. La suerte paga real no es requisito para prototipo/beta; el suministro fijo se revisa aparte.

## 13. Criterios mínimos para aprobar prototipo y beta
Prototipo: nuevo jugador consigue kit y M, compra una pieza visible sin Robux, la asigna a su única criatura de cuatro componentes, comprueba producción por índice, cobra M, recibe dos tipos de alimento inicial, acierta tres lanzamientos, muta según receta, cobra contrato y puede repetir; cero pagos de prueba y sin errores bloqueantes.
Beta: todas las acciones de economía son validadas; una misma pieza no se usa dos veces; solo un cliente compra una oferta de stock único, el otro no paga; todas las probabilidades base suman 100%, los pesos se normalizan y las garantías realmente aparecen dentro del plazo más cola; el reloj, saldo M/s e índice son coherentes; el bono gratuito no se apila y no acelera garantías, los eventos de suministro fijo no alteran RNG; no hay doble cobro ni producción offline; cambiar de servidor conserva perfil; nuevos jugadores no comparten parcela; nadie puede retirar objetos de otra base; empate/abandono del evento neutral no destruyen propiedad; cada mejora funcional tiene ruta gratis demostrada en pruebas; tienda identifica precios, cosméticos exclusivos y previene duplicación; cosméticos de pago no alteran producción, acceso ni suerte; sin azar de pago en máquina común; probar sin marca de agua ni archivos sin licencia. Jugabilidad en PC/móvil y medición de rendimiento en hardware de referencia; objetivos concretos de FPS y memoria se fijan tras establecer entorno de prueba.
Indicadores: tasa de avance del tutorial, tiempo de primera compra/mutación, ingresos M/s por nivel, tiempo de compra de cada rareza, frecuencia real de aparición y venta, stock no vendido, inflación y acumulación, tiempo entre mejoras, variedad de recetas descubiertas, errores de guardado, estabilidad y opiniones de jugadores. Usar pruebas reales, no inventar métricas. Evitar optimizar métricas a costa de jugadores.

## 14. Publicación: límite de presupuesto
La creación y pruebas se harán sin nuevo gasto. Según la documentación de Roblox consultada el 22/12/2026, liberar para 16+ y Trusted Friends requiere cuenta en buen estado de al menos 2 días, verificación de edad y cuestionario adecuado. Para ampliar a todas las edades, incluidos Kids y Select, además hay requisitos de verificación, 2FA, evaluación y una de dos condiciones: suscripción Roblox Plus/Premium activa durante dos meses o tasa reembolsable (la normal es 1,000 Robux; devolución sujeta a condiciones).
No se presupone que Marco cumpla ningún requisito de publicación ni que tenga Robux. No se pagará ninguna tasa ni se comprará ningún plan; verificar en Creator Hub justo antes de lanzar y limitar audiencia o realizar pruebas privadas si nos falta algún requisito. No se garantiza que la apertura a todas las edades salga gratis. El diseño apunta a un público amplio y amigable, sin contenido violento, pero esto no equivale a aprobación de audiencia o de moderación.

## 15. Fuentes oficiales consultadas
- Roblox Script Sync: https://create.roblox.com/docs/scripting/sync
- Pases: https://create.roblox.com/docs/production/monetization/passes
- Productos de desarrollador: https://create.roblox.com/docs/production/monetization/developer-products
- Política de artículos aleatorios de pago: https://create.roblox.com/docs/production/monetization/paid-random-items
- Publicación y requisitos de audiencia: https://create.roblox.com/docs/production/publishing/publish-games-and-places

**Próxima decisión:** Marco revisa y aprueba el GDD; después se elabora el plan técnico detallado y solo entonces se prepara el entorno. No se ha creado un juego ni comprado nada con este documento.