# Canary releases (api)

The api is an Argo Rollouts `Rollout`. Every pod-template change (new image or config) is released as a canary.

## Steps
1. `setWeight: 50`: 1 canary pod + 1 stable pod (split by pod count, no traffic router).
2. `pause: 60s`: real traffic reaches the canary.
3. `analysis`: AnalysisTemplate `api-error-rate` queries Prometheus every 30s, 4 times:
   canary 5xx rate = 5xx req/s ÷ all req/s, for pods `api-<canary-hash>-*`.
   Pass if <= 2%. More than 1 failed measurement aborts the release.
4. `setWeight: 100`: promoted to stable.

## Watch a release
    kubectl argo rollouts get rollout api -n tasks --watch
    kubectl get analysisrun -n tasks

## When a canary aborts
- Users are already back on the stable version; no action is needed to stop the impact.
- `tasks-dev` shows Synced / Degraded: Git still asks for the bad version.
- Fix: revert the change in Git (PR). The Rollout returns to Healthy without a new canary.
- After fixing only the AnalysisTemplate (no pod change): `kubectl argo rollouts retry rollout api -n tasks`.

## Verified (2026-12-28)
- Good change (`FAULT_ERROR_RATE=0`): 4/4 measurements passed, promoted.
- Bad change (`FAULT_ERROR_RATE=0.5`): failed 2 > failureLimit 1, aborted automatically; reverted via Git.

## Lessons
- A healthy service has no 5xx series, so `sum(...5xx...)` returns empty, not 0. Use `or vector(0)`.
- `rate()` needs 2+ samples: use a window >= 4x the scrape interval (2m for 30s scrapes).
