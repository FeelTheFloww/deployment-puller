# Pull d'image automatique

Ce dossier contient un seul container qui boucle en continu :
`docker pull` → si l'image change → redémarrage du conteneur applicatif.

## Le plus simple

1. Copier la config :
```sh
cp .env.example .env
```

2. Éditer `.env` avec l'image Docker à suivre et, si besoin, les identifiants du registre.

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
| `IMAGE_REF` | Image Docker à suivre | requis |
| `CONTAINER_NAME` | Nom du conteneur applicatif | `monitoring-server` |
| `HOST_PORT` | Port exposé sur l'hôte | `8000` |
| `CONTAINER_PORT` | Port exposé dans le conteneur | `8000` |
| `PULL_INTERVAL` | Temps entre deux pulls | `300` |
| `REGISTRY_HOST` | Hôte du registre Docker | vide |
| `REGISTRY_USERNAME` | Utilisateur du registre | vide |
| `REGISTRY_PASSWORD` | Mot de passe du registre | vide |

## Important

Le container a besoin de Docker du serveur :
```sh
-v /var/run/docker.sock:/var/run/docker.sock
```

Si l'image est privée, renseigne aussi les variables `REGISTRY_*`.

Exemple pour GitLab Container Registry :

```env
IMAGE_REF=registry.gitlab.com/yourgroup/yourproject/app:latest
REGISTRY_HOST=registry.gitlab.com
REGISTRY_USERNAME=your-username
REGISTRY_PASSWORD=your-token
```
