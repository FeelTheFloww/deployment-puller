# deployment-puller

[English](README.md) | **Français**

> 🎓 Projet de groupe — cours DevOps, Télécom Saint-Étienne (IMT Mines-Télécom).

Conteneur qui surveille une image Docker Hub et redémarre automatiquement le serveur dès qu'une nouvelle version est publiée.

**Flux :** `docker pull` toutes les N secondes → si l'image a changé → `docker rm` + `docker run` du conteneur applicatif.

---

## 🚀 Quick Start

**1. Copier et éditer la config :**

```sh
cp .env.example .env
```

Le fichier `.env.example` est déjà configuré pour suivre `parzyval54/monitoring_server:latest` (image publique, aucun login nécessaire).

**2. Lancer le puller :**

```sh
./start.sh
```

C'est tout. Le puller vérifie une nouvelle image toutes les 5 minutes (configurable) et redémarre le serveur si besoin.

---

## ⚙️ Configuration

Chaque service est défini par un groupe de 4 variables numérotées (`SERVICE_1_`, `SERVICE_2_`, etc.). Tu peux en ajouter autant que nécessaire.

| Variable | Rôle | Défaut |
|---|---|---|
| `SERVICE_n_IMAGE` | Image Docker à surveiller | requis |
| `SERVICE_n_NAME` | Nom du conteneur | `service-n` |
| `SERVICE_n_HOST_PORT` | Port exposé sur l'hôte | `800n` |
| `SERVICE_n_CONTAINER_PORT` | Port dans le conteneur | `=HOST_PORT` |
| `PULL_INTERVAL` | Secondes entre deux pulls | `300` |
| `REGISTRY_HOST` | Hôte du registre (si privé) | vide |
| `REGISTRY_USERNAME` | Login registre (si privé) | vide |
| `REGISTRY_PASSWORD` | Token registre (si privé) | vide |

**Services préconfigurés dans `.env.example` :**

| Service | Image | Port |
|---------|-------|------|
| `monitoring-server` | `parzyval54/monitoring_server:latest` | `8000` |

---

## 🛠️ Commandes utiles

```sh
# Arrêter le puller
docker rm -f repo-puller

# Suivre les logs en temps réel
docker logs -f repo-puller
```

---

## ⚠️ Prérequis

Le conteneur doit avoir accès au socket Docker de l'hôte (déjà configuré dans `start.sh`) :

```sh
-v /var/run/docker.sock:/var/run/docker.sock
```

---

## 🔄 CI/CD

Le pipeline GitLab CI exécute automatiquement :

| Stage | Job | Description |
|-------|-----|-------------|
| `lint` | `shellcheck` | Vérifie la syntaxe et les bonnes pratiques des scripts shell |
| `build` | `build_image` | Construit l'image Docker du puller |
| `test` | `test_pull_image` | Vérifie que l'image `parzyval54/monitoring_server:latest` est pullable et que le puller démarre correctement |
