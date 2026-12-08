#!/bin/sh
set -e

# Attend que PostgreSQL accepte les connexions
echo "[entrypoint] Attente de la base de données..."
python - <<'PY'
import os, sys, time
import psycopg

url = os.environ["DATABASE_URL"]
for attempt in range(1, 31):
    try:
        psycopg.connect(url, connect_timeout=3).close()
        print("[entrypoint] Base de données prête.")
        sys.exit(0)
    except Exception as exc:
        print(f"[entrypoint] Tentative {attempt}/30 : {exc}")
        time.sleep(2)
print("[entrypoint] Base de données injoignable.")
sys.exit(1)
PY

if [ "${RUN_MIGRATIONS:-1}" = "1" ]; then
    echo "[entrypoint] Migrations..."
    python manage.py migrate --noinput
fi

if [ "${RUN_COLLECTSTATIC:-1}" = "1" ]; then
    echo "[entrypoint] Collecte des fichiers statiques..."
    python manage.py collectstatic --noinput
fi

# Données initiales (idempotence : voir les commandes seed_*). Désactivé par défaut.
if [ "${RUN_SEED:-0}" = "1" ]; then
    echo "[entrypoint] Chargement des données initiales..."
    python manage.py create_provinces
    python manage.py seed_referentiel
    python manage.py seed_plan_comptable
    python manage.py seed_produits_postaux
fi

exec "$@"
