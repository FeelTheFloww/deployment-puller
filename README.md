# deployment-puller

**English** | [Français](README.fr.md)

![Shell](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnubash&logoColor=white) ![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white) ![GitLab CI](https://img.shields.io/badge/GitLab_CI-FC6D26?logo=gitlab&logoColor=white)

> 🎓 Team project — DevOps course, Télécom Saint-Étienne (IMT Mines-Télécom). Mirrored from the school's GitLab.

A lightweight, watchtower-style container that watches a Docker Hub image and automatically redeploys the application whenever a new version is published.

**Flow:** `docker pull` every N seconds → if the image changed → `docker rm` + `docker run` of the application container.

## 🚀 Quick start

```sh
cp .env.example .env   # already configured to track parzyval54/monitoring_server:latest
./start.sh
```

That's it. The puller checks for a new image every 5 minutes (configurable) and restarts the server when needed.

## ⚙️ Configuration

Each service is defined by a numbered group of variables (`SERVICE_1_`, `SERVICE_2_`, …). Add as many as you need.

| Variable | Role | Default |
|---|---|---|
| `SERVICE_n_IMAGE` | Docker image to watch | required |
| `SERVICE_n_NAME` | Container name | `service-n` |
| `SERVICE_n_HOST_PORT` | Port exposed on the host | `800n` |
| `SERVICE_n_CONTAINER_PORT` | Port inside the container | `=HOST_PORT` |
| `PULL_INTERVAL` | Seconds between pulls | `300` |
| `REGISTRY_HOST` | Registry host (if private) | empty |
| `REGISTRY_USERNAME` | Registry login (if private) | empty |
| `REGISTRY_PASSWORD` | Registry token (if private) | empty |

## 🛠️ Useful commands

```sh
docker rm -f repo-puller      # stop the puller
docker logs -f repo-puller    # follow logs
```

## ⚠️ Requirements

The container needs access to the host's Docker socket (already set up in `start.sh`):

```sh
-v /var/run/docker.sock:/var/run/docker.sock
```

## 🔄 CI

The GitLab CI pipeline runs `shellcheck` linting, builds the puller image, and verifies the watched image is pullable and the puller starts correctly.

---

## 🗺️ Possible improvements

- [ ] Digest-based change detection instead of pull-and-compare
- [ ] Automatic rollback on failed health check
- [ ] Multi-registry support (GHCR, GitLab registry)
- [ ] Notification hooks on redeploy
