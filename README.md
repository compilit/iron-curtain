# PoW Challenge Demo

Proof of Work DDoS mitigation using OpenResty (Nginx + Lua) as a challenge gate
in front of a Node.js backend. A single-file HTML client demonstrates the full flow.

## Structure

```
pow-demo/
├── docker-compose.yml
├── nginx/
│   ├── conf.d/
│   │   └── default.conf        # Nginx config with challenge settings
│   └── lua/
│       ├── util.lua             # Shared HMAC + PoW helpers
│       ├── issue_challenge.lua  # GET /challenge — issues signed nonce
│       └── challenge.lua        # access_by_lua guard for /api/*
├── backend/
│   ├── Dockerfile
│   ├── package.json
│   └── server.js               # Dumb echo server
└── client/
    └── index.html              # Single-file client with inline Web Worker
```

## Running

```bash
docker compose up --build
```

Then open http://localhost:8080 in your browser.

- **Client UI**: http://localhost:8080
- **Challenge endpoint**: http://localhost:8080/challenge
- **API (guarded)**: http://localhost:8080/api/*
- **Backend direct** (bypasses challenge, internal only): http://backend:3000

## Tuning difficulty

Edit `$challenge_difficulty` in `nginx/conf.d/default.conf`:

| Bits | ~Iterations | ~Solve time (modern CPU) |
|------|-------------|--------------------------|
| 16   | 65K         | ~5ms                     |
| 20   | 1M          | ~100ms  ← default        |
| 22   | 4M          | ~400ms                   |
| 24   | 16M         | ~1-2s                    |

After changing config, restart OpenResty:
```bash
docker compose restart openresty
```

Note: Lua files are cached on load. A full restart (not reload) is required
to pick up changes to .lua files.

## Installing Lua dependencies

The openresty:alpine image includes resty.sha256 and resty.string.
For resty.hmac, it is bundled via opm in the image or can be added:

```dockerfile
# If you need to build a custom OpenResty image:
FROM openresty/openresty:alpine
RUN opm get spacewander/lua-resty-hmac
```

If resty.hmac is not available in the base image, add a custom Dockerfile
for the openresty service and install it via opm.
