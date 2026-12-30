# Mutant Factory 0.41.0 · Instalación en Studio

El lugar de desarrollo ya contiene los cambios. Estos comandos permiten actualizar una copia de la versión 0.40.0. En una copia sincronizada con la rama actual, los comandos omiten los scripts que ya coinciden.

1. Guarda una copia del lugar y detén la prueba. Abre la barra de comandos de Roblox Studio en modo edición.
2. Abre los cinco archivos en orden. Copia el contenido completo de cada uno con el botón **Copy raw file** de GitHub. Pega un archivo por vez en la barra y pulsa Intro. Comprueba en Salida que cada sección termine antes de continuar. Ejecuta las cinco antes de jugar.
3. Si Studio indica que hay una versión distinta, revisa el script indicado antes de continuar. Los comandos solo sirven para esta estructura de Mutant Factory. Los archivos completos están en [src](../../src).
4. Pulsa F5 y comprueba el mirador, el laboratorio y el inventario. En el servidor de prueba ejecuta `print(require(game.ServerScriptService.MutantFactoryServer.PrototypeTests)())`. Se esperan 136 casos correctos.

| Sección | Archivos y comportamiento |
| --- | --- |
| [1 · Bases](1_Bases.luau) | Showroom genera los remates y las rampas. World copia las plantas para la tienda. Gallery abre las entradas. FactoryHUD monta el modelo en Preview. |
| [2 · Eventos](2_Eventos.luau) | Progression y Factory comparten reloj. Weather modifica Lighting y las nubes. AtmosphereFX, GardenMotion y CreatureMotion controlan efectos locales y sonido. FactoryHUD muestra el nombre del clima. |
| [3 · Límites](3_Limites.luau) | Bounds, Factory y World generan el mirador, el techo y el rescate. La transición negra se instala con el módulo de interfaz de la sección 4. |
| [4 · Equipo](4_Equipo.luau) | GearCatalog, ProfileCodec, Combat, EquipmentBar, LabExperience y LockerView guardan una clave estable, migran índices y muestran el tiempo de recarga del servidor. |
| [5 · Inventario](5_Inventario.luau) | GameState y ProfileCodec guardan cantidades. Factory publica el estado tras cada cambio. FactoryHUD actualiza los accesos y GardenMotion gestiona la proximidad. CreatureMotion anima el balón. PrototypeTests añade cuatro pruebas. |

## Ubicación en Explorer

- **ReplicatedStorage / MutantFactoryShared** contiene Showroom, GearCatalog y Progression. World genera MFShowcaseFloors como plantilla de la tienda en ReplicatedStorage.
- **ServerScriptService / MutantFactoryServer** contiene Factory, World, Gallery, Weather, Bounds, Combat, GameState, ProfileCodec y PrototypeTests.
- **StarterPlayer / StarterPlayerScripts / MutantFactoryClient** contiene FactoryHUD, CreatureMotion, GardenMotion, AtmosphereFX, LabExperience, EquipmentBar y LockerView.
- **StarterGui** no requiere objetos manuales. FactoryHUD crea MutantFactoryHUD en PlayerGui y EquipmentBar monta Equipment dentro de Foods. Rescate es una interfaz independiente.
- **Workspace / MutantFactoryMap** contiene Lab1 a Lab8, SporeValley y Mirador. La plataforma está a 24 studs, el techo empieza a 100 y Void está a −200. El servidor reconoce la caída por altura aunque se atraviese el sensor entre fotogramas. MFWeather se genera en Workspace para cada cliente.

## Comprobaciones

- En Studio, cambia el atributo de prueba del servidor con `workspace:SetAttribute("MFEventTestTime",1800)`. Usa 0 para Erupción, 600 para Meteoritos, 1200 para Tormenta, 1800 para Aurora, 2400 para Bucle y 200 para descanso. Restaura el reloj con `workspace:SetAttribute("MFEventTestTime",nil)`. La rotación real mantiene ventanas de 180 segundos cada diez minutos. Aurora comparte premios con Erupción y Bucle con Meteoritos. Las partículas se renuevan durante la ventana porque el motor limita la vida individual a 20 segundos.
- En **Archivo → Combate**, equipa un objeto adquirido y usa **Desequipar** o **✕**. La mano básica vuelve a estar disponible. La recarga comienza con un ataque validado en una incursión.
- Recoge el balón blanco en la planta baja. El contrato de entrenamiento garantiza tres balones al inicio. Los lanzamientos libres gastan uno y no otorgan recompensas. Para arrojar comida o un balón necesitas un mutante ensamblado. Al quedarse sin unidades desaparece la tarjeta y las teclas se renumeran.
- Los sonidos aprobados pertenecen al proyecto. Cumbre y Boreal son mezclas de Invernadero. Caldera, Trueno y Vacío son efectos originales. En una experiencia distinta hay que comprobar permisos de audio.

Los comandos están generados con [package41.py](../../tools/package41.py) y no se ejecutan durante la partida.
