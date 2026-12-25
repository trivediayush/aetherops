# AetherOps

A responsive, animated Cloud / DevOps platform landing page built with plain HTML, CSS, and JavaScript. It is deliberately **frontend-only** and ships as **one Docker image**.

## Architecture

- Static frontend: `index.html`, `styles.css`, `app.js`
- Web server: Nginx, included in the same final image
- Container: one Dockerfile and one image (`<dockerhub-user>/aetherops:<tag>`)
- Kubernetes: Deployment + ClusterIP Service + optional Ingress
- Health endpoints: `/health` and `/ready`

There is no separate frontend/backend image, database, or build-stage image. The Dockerfile directly assembles the static site into the Nginx image.

## Requirements

- Docker Engine with BuildKit support
- Docker Hub account
- For Kubernetes: a working cluster and `kubectl`
- Optional: an Nginx Ingress controller and DNS record

## Run locally with Docker

```bash
docker build -t aetherops:local .
docker run --rm -p 8080:8080 aetherops:local
```

Open <http://localhost:8080>. Verify health:

```bash
curl -i http://localhost:8080/health
```

Expected response body: `ok`.

## Run with Docker Compose

```bash
docker compose up --build -d
docker compose ps
docker compose logs -f aetherops
```

Open <http://localhost:8080>. Stop:

```bash
docker compose down
```

Compose builds and runs the same single image. It does not start auxiliary containers.

## Build and push to Docker Hub

Set your Docker Hub username and choose an immutable version tag:

```bash
export DOCKERHUB_USERNAME=your-dockerhub-username
export IMAGE_TAG=1.0.0

docker login
docker build -t "$DOCKERHUB_USERNAME/aetherops:$IMAGE_TAG" .
docker push "$DOCKERHUB_USERNAME/aetherops:$IMAGE_TAG"
```

Optionally publish `latest` as a convenience tag:

```bash
docker tag "$DOCKERHUB_USERNAME/aetherops:$IMAGE_TAG" "$DOCKERHUB_USERNAME/aetherops:latest"
docker push "$DOCKERHUB_USERNAME/aetherops:latest"
```

**Use a versioned tag in production** so rollbacks are predictable. The Kubernetes manifest uses `1.0.0` as its example tag.

## Deploy to Kubernetes

1. Edit `k8s/deployment.yaml` and replace `DOCKERHUB_USERNAME` in the image field with your Docker Hub username. Update the tag if needed.
2. If the Docker Hub repository is private, create an image pull secret in the `aetherops` namespace and add `imagePullSecrets` to the Pod spec. Public repositories need no secret.
3. Apply the manifests:

```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/ingress.yaml
```

Or apply the complete directory after editing the image and host:

```bash
kubectl apply -f k8s/
```

Check rollout and pods:

```bash
kubectl -n aetherops rollout status deployment/aetherops
kubectl -n aetherops get pods,svc,ingress
```

Test from your machine without an Ingress:

```bash
kubectl -n aetherops port-forward service/aetherops 8080:80
```

Then open <http://localhost:8080>.

### Ingress and TLS

The sample Ingress assumes an Ingress controller named `nginx`. Replace `aetherops.example.com` with your DNS hostname and point its DNS record to the Ingress controller. For production HTTPS, provision a TLS secret (for example with cert-manager) and uncomment/configure the `tls` section in `k8s/ingress.yaml`.

## Update / rollback

Build and push a new version, update the image tag in `k8s/deployment.yaml`, then:

```bash
kubectl apply -f k8s/deployment.yaml
kubectl -n aetherops rollout status deployment/aetherops
```

Rollback:

```bash
kubectl -n aetherops rollout undo deployment/aetherops
```

## Health probes

- Docker `HEALTHCHECK`: `GET /health`
- Kubernetes startup probe: `GET /health`
- Kubernetes readiness probe: `GET /ready`
- Kubernetes liveness probe: `GET /health`

These endpoints are served directly by Nginx and do not depend on JavaScript execution.

## Production notes

- The Kubernetes Pod runs as a non-root UID and uses a read-only root filesystem.
- Resource requests and limits are defined; tune them to your cluster.
- The Nginx config adds basic browser security headers and cache headers for static assets.
- Fonts are loaded from Google Fonts. For fully offline/air-gapped hosting, download and self-host the font files, or remove the external font imports.
- This is a static frontend demo. The sample dashboard metrics and terminal output are illustrative, not live infrastructure telemetry. To show real cluster data, integrate a secured API/backend or a telemetry provider; do not expose Kubernetes credentials in browser JavaScript.
- Configure TLS, DNS, image scanning, registry access policy, monitoring, and backups according to your organization’s standards.

## Project structure

```text
aether-ops/
├── Dockerfile
├── docker-compose.yml
├── nginx.conf
├── index.html
├── styles.css
├── app.js
├── .dockerignore
├── README.md
└── k8s/
    ├── namespace.yaml
    ├── deployment.yaml
    ├── service.yaml
    └── ingress.yaml
```

## License

Use and adapt this starter project for your own deployment.
