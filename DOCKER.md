# Docker — ComptaGeWeb

Trois services : `db` (PostgreSQL 16), `server` (Django + gunicorn, port 8000), `client` (React build servi par nginx, port 5173).

## Démarrage

```bash
cp .env.example .env          # optionnel : les valeurs par défaut fonctionnent
docker compose up --build -d
```

Au premier démarrage, charger les données initiales :

```bash
RUN_SEED=1 docker compose up -d --force-recreate server
# ou à la main :
docker compose exec server python manage.py create_provinces
docker compose exec server python manage.py seed_referentiel
docker compose exec server python manage.py seed_plan_comptable
docker compose exec server python manage.py seed_produits_postaux
docker compose exec server python manage.py create_test_users   # comptes de test (mot de passe 12345)
```

- Client : http://localhost:5173
- API : http://localhost:8000/api/v1/health/
- Admin Django : http://localhost:8000/admin/ (créer un super-utilisateur : `docker compose exec server python manage.py createsuperuser`)

## Commandes utiles

```bash
docker compose logs -f server
docker compose exec server python manage.py migrate
docker compose down            # garde les données
docker compose down -v         # supprime aussi le volume PostgreSQL
```

## Points d'attention

- `VITE_API_BASE_URL` est intégrée au bundle **au build** : si l'URL de l'API change, relancer `docker compose build client`. Elle doit être l'adresse de l'API vue depuis le navigateur.
- Le client est exposé sur le port 5173 pour rester compatible avec `CORS_ALLOWED_ORIGINS`. Si tu changes ce port ou le domaine, mets à jour `CORS_ALLOWED_ORIGINS`.
- En production : changer `SECRET_KEY` et `POSTGRES_PASSWORD`, et adapter `ALLOWED_HOSTS`.
- Le conteneur serveur utilise `config.settings.prod` (`DEBUG=False`).
