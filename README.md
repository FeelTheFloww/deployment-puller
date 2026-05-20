# Pull & Build automatique

Ce dossier contient un seul container qui boucle en continu :
`git pull` → si le repo change → `docker build`.

## Le plus simple

1. Copier la config :
```sh
cp .env.example .env
```

2. Éditer `.env` avec l'URL GitLab et, si besoin, le dossier du projet à builder.

3. Lancer :
```sh
./start.sh
```

## Arrêter

```sh
docker rm -f repo-puller
```

## Logs

```sh
docker logs -f repo-puller
```

## Variables

| Variable | Rôle | Défaut |
|---|---|---|
| `GIT_REPO_URL` | URL du repo GitLab | requis |
| `GIT_BRANCH` | Branche à suivre | `main` |
| `PULL_INTERVAL` | Temps entre deux pulls | `300` |
| `IMAGE_NAME` | Nom de l'image construite | `monitoring-server` |
| `APP_DIR` | Dossier du projet dans le repo | `monitoring_server` |
| `BUILD_CONTEXT` | Chemin de build Docker | `/repo/$APP_DIR` |
| `DOCKERFILE_PATH` | Dockerfile à utiliser | `/repo/$APP_DIR/Dockerfile` |

## Important

Le container a besoin de Docker du serveur :
```sh
-v /var/run/docker.sock:/var/run/docker.sock
```

Si le repo est privé, ajoute aussi ta clé SSH :
```sh
-v ~/.ssh:/root/.ssh:ro
```
