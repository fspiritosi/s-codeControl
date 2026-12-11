#!/bin/sh
set -e

# Migraciones al arrancar, como en Nahuel. La baseline (2026-12-11) representa
# el esquema que ya estaba en la base desde el cutover: en las bases existentes
# se marcó aplicada con `prisma migrate resolve --applied` antes de este
# despliegue, así que acá solo corren las migraciones nuevas.
# Invocamos el CLI por su ruta real (no el shim .bin/prisma): así Prisma
# resuelve sus .wasm relativos a prisma/build/ correctamente dentro de la imagen.
PRISMA="node ./node_modules/prisma/build/index.js"

echo "[entrypoint] prisma migrate deploy..."
$PRISMA migrate deploy

echo "[entrypoint] arrancando Next standalone en ${HOSTNAME:-0.0.0.0}:${PORT:-3000}..."
exec node server.js
