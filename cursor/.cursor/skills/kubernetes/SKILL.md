---
name: kubernetes
description: Reviews, debugs, and updates Kubernetes manifests and cluster workloads. Use when working with Kubernetes, kubectl, pods, deployments, services, ingress, or cluster debugging.
---

# Kubernetes

## When to use

Use this skill for manifests, Helm-rendered objects, kubectl debugging, and workload rollouts.

## Workflow

1. Identify the environment and namespace before changing anything.
2. Read the current manifests and the live object if cluster access is available.
3. Check events, status, and logs before editing.
4. Keep labels, probes, resources, and ServiceAccount settings consistent with the repo.
5. Do not apply to a shared cluster unless Luiz asked for that environment.

## Debug order

```bash
kubectl get pods -n <namespace>
kubectl describe pod <pod> -n <namespace>
kubectl logs <pod> -n <namespace> --previous
kubectl get events -n <namespace> --sort-by=.lastTimestamp
```

## Done when

- The intended object changed, or the failure cause is identified.
- Rollout status and the running spec were checked when a cluster change was requested.
- No unrelated namespaces or clusters were touched.
