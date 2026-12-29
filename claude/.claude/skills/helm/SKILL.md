---
name: helm
description: Lints, renders, and reviews Helm charts and releases. Use when working with Helm, charts, values.yaml, templates, or Kubernetes releases.
---

# Helm

## When to use

Use this skill for Helm charts, values files, and release debugging.

## Workflow

1. Read `Chart.yaml`, `values.yaml`, and the templates that own the change.
2. Keep environment-specific settings in values files, not hard-coded templates.
3. Do not put secrets in committed values.
4. Lint and render before suggesting a release:

```bash
helm lint .
helm template <release> . -f values.yaml
```

5. Do not run `helm upgrade` or `helm uninstall` unless Luiz asked for that release and environment.

## Debug order

```bash
helm status <release> -n <namespace>
helm history <release> -n <namespace>
helm get manifest <release> -n <namespace>
```

## Done when

- Lint and template succeed.
- Rendered manifests match the intended Kubernetes change.
- Shared clusters were not changed unless requested.
