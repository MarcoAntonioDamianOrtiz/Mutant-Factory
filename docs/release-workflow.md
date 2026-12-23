# Versionado de Mutant Factory

1. Trabajar en `development`. Usar commits convencionales: `feat:`, `fix:`, `docs:`, `chore:`.
2. Probar en Roblox Studio y verificar los archivos Blender y GLB antes de promover los cambios a `main`.
3. En cada push a `main`, la acción **Release Please** prepara o actualiza una PR de release. No crea releases en `development`.
4. Revisar el número SemVer y `CHANGELOG.md` en la PR. Al fusionarla en `main`, la acción crea la etiqueta `vX.Y.Z` y la release de GitHub. No publica Roblox ni vende productos.
5. Antes de seguir programando, incorporar la PR de release a `development` (fast-forward si es posible) sin sobrescribir cambios de trabajo. `version.txt` y `.release-please-manifest.json` se mantienen por Release Please.

El punto de arranque es 0.2.3 y no se fabrican etiquetas anteriores. Por defecto se usa el `GITHUB_TOKEN` de Actions, no un PAT. El job requiere permisos `contents: write`, `pull-requests: write`, `issues: write` y la opción del repositorio para que Actions pueda crear PR (si está deshabilitada, el propietario debe autorizárselo). El hecho de que exista la configuración no implica que haya una release publicada. Los `.rbxl` locales y credenciales no se incluyen en las releases.

Referencias: https://github.com/googleapis/release-please-action y https://github.com/googleapis/release-please/blob/main/docs/manifest-releaser.md
