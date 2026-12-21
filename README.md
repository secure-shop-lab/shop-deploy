# shop-deploy

Everything that decides what runs: the local Docker Compose stack today, and the Helm charts, Argo CD applications and cluster policies from phase 7 on. Service repositories only build images; this repository deploys them.

## Local stack (phase 1)

Requirements: Docker with Compose v2, `make`, `openssl`. Clone the service repositories next to this one:

```
shop/
├── shop-api/
├── shop-web/
└── shop-deploy/   ← you are here
```

Then:

```sh
make up        # first run creates .env with random passwords, builds and starts everything
open http://localhost:8080
```

| Command | Effect |
| --- | --- |
| `make up` | Build images and start the stack |
| `make ps` | Service status |
| `make logs` | Follow logs |
| `make down` | Stop, keeping data |
| `make reset` | Stop and delete the database and Redis volumes |

### What runs

| Service | Image | Role |
| --- | --- | --- |
| `gateway` | nginx (unprivileged) | Stands in for the Ingress: `/` to `shop-web`, `/api/` to `shop-api`. Only port published, on `127.0.0.1:8080`. |
| `shop-web` | built from `../shop-web` | Storefront |
| `shop-api` | built from `../shop-api` | Core API |
| `api-migrate` | `migrate` target of `../shop-api` | Applies database migrations, then exits |
| `api-seed` | `shop-api` image | Loads sample products, then exits (safe to repeat) |
| `postgres` | PostgreSQL 18 | One database and owner role per service (`shop` / `shop_api`) |
| `redis` | Redis 8 | Sessions and, later, event streams |

Start-up order is enforced with health checks: databases healthy → migrations complete → API ready → web healthy → gateway.

### Security choices in the stack

- **Two networks.** `backend` is internal (no internet access) and holds the databases. `frontend` holds the gateway, web and API. Only the API joins both. This previews the Kubernetes NetworkPolicies of phase 8.
- **Least-privilege database role.** `shop_api` owns only the `shop` database; it is not a superuser and cannot create databases or roles.
- **Hardened app containers.** Read-only root filesystem, all Linux capabilities dropped, `no-new-privileges`, non-root users.
- **Secrets stay out of Git.** `make env` writes random passwords to `.env` with mode 600; `.env` is git-ignored. Compose refuses to start if a value is missing.
- **Internal API paths are blocked** at the gateway (`/api/internal/*` returns 404).
- **Pinned images.** Every third-party image is pinned by digest.

### Phase 1 result

![Home page served through the gateway](docs/phase1-home.png)

## Coming next

| Phase | Adds here |
| --- | --- |
| 7 | `helm/shop` umbrella chart, `values-local.yaml`, k3d set-up, cluster add-ons |
| 8 | Kyverno policies, Sealed Secrets, NetworkPolicies, Argo CD applications |
