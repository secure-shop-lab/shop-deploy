# shop-deploy

Everything that decides what runs: the local Docker Compose stack today, and the Helm charts, Argo CD applications and cluster policies from phase 7 on. Service repositories only build images; this repository deploys them.

## Local stack

Requirements: Docker with Compose v2, `make`, `openssl`. Clone the service repositories next to this one:

```
shop/
├── shop-api/
├── shop-web/
└── shop-deploy/   ← you are here
```

Then:

```sh
make up        # first run creates .env with random secrets, builds and starts everything
open http://localhost:8080   # the shop
open http://localhost:8025   # Mailpit: every email the shop sends lands here
make admin     # optional: create an admin account (asks for email and password)
```

Already have a `.env` from phase 1? `make up` runs `make env` first, which adds the new secrets (`PASSWORD_PEPPER`, `TOTP_ENC_KEY`) and leaves existing values alone.

Use `http://localhost:8080` exactly (not `127.0.0.1`): the API checks the `Origin` header against it, and browsers accept the `__Host-` session cookie over plain HTTP only on `localhost`.

| Command | Effect |
| --- | --- |
| `make up` | Build images and start the stack |
| `make ps` | Service status |
| `make logs` | Follow logs |
| `make down` | Stop, keeping data |
| `make reset` | Stop and delete the database and Redis volumes |
| `make admin` | Create or promote an admin account; it must set up two-step verification at first sign-in |

### What runs

| Service | Image | Role |
| --- | --- | --- |
| `gateway` | nginx (unprivileged) | Stands in for the Ingress: `/` to `shop-web`, `/api/` to `shop-api`. Only port published, on `127.0.0.1:8080`. |
| `shop-web` | built from `../shop-web` | Storefront |
| `shop-api` | built from `../shop-api` | Core API |
| `api-migrate` | `migrate` target of `../shop-api` | Applies database migrations, then exits |
| `api-seed` | `shop-api` image | Loads sample products, then exits (safe to repeat) |
| `postgres` | PostgreSQL 18 | One database and owner role per service (`shop` / `shop_api`) |
| `redis` | Redis 8 | Sessions, rate limits and, later, event streams |
| `mailpit` | Mailpit | Catches outgoing email (sign-up, password reset). UI on `127.0.0.1:8025` |

Start-up order is enforced with health checks: databases healthy → migrations complete → API ready → web healthy → gateway.

### Security choices in the stack

- **Two networks.** `backend` is internal (no internet access) and holds the databases. `frontend` holds the gateway, web and API. Only the API joins both. This previews the Kubernetes NetworkPolicies of phase 8.
- **Least-privilege database role.** `shop_api` owns only the `shop` database; it is not a superuser and cannot create databases or roles.
- **Hardened app containers.** Read-only root filesystem, all Linux capabilities dropped, `no-new-privileges`, non-root users.
- **Email cannot leave the machine.** The API reaches Mailpit's SMTP port only over the internal `backend` network.
- **Secrets stay out of Git.** `make env` writes random passwords, the password pepper and the 2FA encryption key to `.env` with mode 600; `.env` is git-ignored. Compose refuses to start if a value is missing.
- **Internal API paths are blocked** at the gateway (`/api/internal/*` returns 404).
- **Pinned images.** Every third-party image is pinned by digest.

### Phase 1 result

![Home page served through the gateway](docs/phase1-home.png)

## Coming next

| Phase | Adds here |
| --- | --- |
| 7 | `helm/shop` umbrella chart, `values-local.yaml`, k3d set-up, cluster add-ons |
| 8 | Kyverno policies, Sealed Secrets, NetworkPolicies, Argo CD applications |
