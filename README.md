# Los Robles (Monorepo)

## Carpetas
- `frontend/` – app web (Vite/React/...).
- `backend/` – API/servicio (...).
- `tests-e2e/` – pruebas end-to-end (Playwright/Cypress).

## Requisitos
- Node >= XX, pnpm >= XX
- Oracle 18c XE (local)
- Docker (opcional para despliegues)

## Comandos comunes
```bash
pnpm -C frontend install && pnpm -C frontend dev
pnpm -C backend install && pnpm -C backend start
pnpm -C tests-e2e test
