#!/usr/bin/env bash
set -euo pipefail
ARTIFACTS=${ARTIFACTS_DIR:-/artifacts}
mkdir -p "$ARTIFACTS/frontend" "$ARTIFACTS/e2e" "$ARTIFACTS/backend-verifier"

echo "== Esperando stack =="
until curl -sSf "http://frontend:${FRONTEND_INTERNAL_PORT}/" >/dev/null; do sleep 2; done
until curl -sSf "http://backend:${BACKEND_INTERNAL_PORT}/health" >/dev/null 2>&1 \
  || curl -sSf "http://backend:${BACKEND_INTERNAL_PORT}/" >/dev/null 2>&1; do sleep 2; done

echo "== FRONTEND: Vitest =="
pushd /workspace/frontend >/dev/null
npm ci
npx vitest run --coverage || FRONTEND_FAIL=$?
[ -d coverage ] && cp -r coverage "$ARTIFACTS/frontend/coverage" || true
popd >/dev/null

echo "== C# VERIFIER =="
pushd /test/csharp-verifier >/dev/null
dotnet restore
dotnet test --logger "trx;LogFileName=$ARTIFACTS/backend-verifier/test_results.trx" || CS_FAIL=$?
popd >/dev/null

echo "== E2E: Playwright =="
pushd /workspace/test/e2e >/dev/null
npm ci
npx playwright install-deps
npx playwright test --reporter=list || E2E_FAIL=$?
[ -d playwright-report ] && cp -r playwright-report "$ARTIFACTS/e2e/playwright-report" || true
popd >/dev/null

EXIT=0
[ -n "${FRONTEND_FAIL:-}" ] && echo "Frontend (Vitest) falló" && EXIT=1 || echo "Frontend OK"
[ -n "${CS_FAIL:-}" ] && echo "C# Verifier falló" && EXIT=1 || echo "C# Verifier OK"
[ -n "${E2E_FAIL:-}" ] && echo "E2E (Playwright) falló" && EXIT=1 || echo "E2E OK"
exit $EXIT
