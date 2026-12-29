# Kubernetes

- Treat manifests, Helm charts, and Kustomize overlays as the source of truth.
- Set resource requests and limits. Do not ship workloads without them unless the repo already has a documented exception.
- Use readiness and liveness probes that match real service health.
- Keep secrets out of plain manifests. Use the project's existing secret mechanism.
- Prefer least-privilege ServiceAccounts, Roles, and NetworkPolicies.
- Label workloads consistently so services, dashboards, and alerts can select them.
- Debug in this order: events, pod status, logs, describe, then exec. Do not restart first and investigate later.
- Do not apply changes to a shared cluster unless Luiz asked for that environment.
- For local work, prefer the project's existing tool: kind, minikube, Colima, or Docker Desktop.
- After a change, verify rollout status and the actual running spec, not just that `kubectl apply` succeeded.
