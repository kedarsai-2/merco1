# Way2News — OpenCLI Site Memory

Local frontend smoke adapters for Admin Dashboard and Editor CMS.

## Apps

| Adapter | Default URL | Route |
|---------|-------------|-------|
| `way2news admin-dashboard` | http://localhost:4173 | `/dashboard` |
| `way2news editor-cms` | http://localhost:4174 | `/pending` |

## Prerequisites

1. Install OpenCLI: `npm install -g @jackwener/opencli`
2. Install Browser Bridge extension (see `opencli doctor`)
3. Build apps: `npm run build:frontend`
4. Install adapters: `npm run install:opencli-adapters`

## Smoke test

```bash
npm run smoke:opencli
```

## Manual verify

```bash
opencli doctor
opencli way2news admin-dashboard http://localhost:4173
opencli way2news editor-cms http://localhost:4174
opencli browser way2news verify admin-dashboard --seed-args '["http://localhost:4173"]'
```
