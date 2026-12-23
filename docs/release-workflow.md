# Versionado de Mutant Factory

- Trabajar en development, probar y promocionar a main solo cambios verificados.
- En una entrega editar version.txt (SemVer X.Y.Z) y agregar su seccion ## X.Y.Z en CHANGELOG.md.
- El unico workflow de versionado es .github/workflows/release.yml. Se ejecuta al hacer push a main o manualmente en main. Lee ambos archivos del commit exacto, valida version, crea etiqueta vX.Y.Z y publica en Releases con GITHUB_TOKEN.
- Una version existente se conserva sin cambios: subir una nueva entrega requiere incrementar version.txt. No hay ramas de release, PR automatica, PAT ni permiso para crear PR. No publica Roblox ni activa productos.
- Incremento major para cambios incompatibles, minor para novedades y patch para correcciones. Reutilizar una version no mueve su etiqueta.
- GitHub Releases incluye los archivos del repositorio para esa etiqueta automaticamente, no los secretos ni el .rbxl local ignorado.
