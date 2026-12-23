# Entrega 5 — v0.3.0

## Importación
El propietario autorizó exclusivamente assets/export como carpeta de subida y los assets originales de su cuenta. Se crearon 37 modelos estáticos — 28 módulos y 9 del kit industrial — con expectedPrice=0 y todos terminaron Approved. Los IDs y resultados están en assets/roblox-assets.json. El demo idle de Blender no se subió como animación Roblox (no es un rig compatible).
Las importaciones venían grises, a un metro por stud y orientadas 180 grados: se comprobó cada primitiva por nombre, tamaño y centro contra los datos GLB; se corrigieron colores sRGB, escala 1/0.28, giro, anclaje y ausencia de colisiones, toque y query. La vista previa de Drac y la vista del laboratorio confirmaron visualmente la corrección.
Las plantillas verificadas viven en ReplicatedStorage/MFPartModels (28) y MFWorldModels (9). La carpeta MFImportedStaging quedó vacía; la regeneración de mapa en Edit produjo 365 MeshParts. Studio guardó la experiencia privada en la versión de lugar 4. No se publicó a audiencia pública.
La API insertó paquetes; los ajustes se hicieron en las copias de Studio y no sobre la versión del asset remoto. No actualizar los paquetes automáticamente: al reinsertarlos, aplicar de nuevo las correcciones y verificar. Para restaurarlos en otra copia, insertar los IDs de assets/roblox-assets.json en ReplicatedStorage/MFImportedStaging con nombre MF_<name>_import, crear las carpetas destino y usar tools/normalize_blender_templates.luau en Edit; revisar el resultado, la apariencia y luego guardar. No subir duplicados. La fuente editable Blender y GLB permanece en Git.

## Libro
7 pliegos y 14 páginas, cuatro objetos por rareza. Vista 3D y producción en M/s para objetos encontrados; no encontrados tienen silueta negra, nombre y tasa ocultos. Los cuatro módulos iniciales gratuitos cuentan como encontrados. El servidor guarda un vector booleano de 28 posiciones; perfiles v1 sin campo se migran desde el inventario. Solo una compra exitosa desbloquea una pieza nueva, incluso si sigue pendiente de depósito. La revelación persiste aunque una pieza se retire del inventario en el futuro.
Evidencia de Play: assets/preview/Book_Common.jpg y Book_Locked.jpg. Tras unos segundos de carga, las vistas 3D se mostraron correctamente. Se comprobó navegación real y siluetas. Test de escritorio; no certifica móvil ni un benchmark de FPS.

## Cosméticos
Industrial por defecto; Bioluminiscente requiere 3 contratos completados; Dorada aparece como próxima, sin compra ni equipamiento posible. El servidor controla el desbloqueo y persiste el tema, aplicando únicamente colores de suelo, paredes y luces. No se ha creado ni cobrado ningún pase. 

## Verificación
26/26 pruebas en Play sin errores; Script Sync confirmó los scripts de cliente y servidor, módulo LabThemes y cambios de libro. Consola MF_PROTOTYPE_SERVER_READY y MF_PROTOTYPE_CLIENT_READY. No se probó DataStore real ni multijugador remoto. Versionado mediante release.yml con version.txt y CHANGELOG; no debe crear ramas de release ni publicar Roblox automáticamente.
