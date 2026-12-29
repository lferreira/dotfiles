# Helm

- Treat the chart as the source of truth for Kubernetes objects it owns.
- Keep default `values.yaml` safe for local or review use. Put environment overrides in separate values files.
- Do not commit secrets in values files.
- Use named templates for labels, names, and repeated snippets.
- Bump chart version when the chart changes, and appVersion when the shipped application changes.
- Render with `helm template` or `helm lint` before suggesting an install or upgrade.
- Do not run `helm upgrade` or `helm uninstall` against a shared cluster unless Luiz asked for that release and environment.
- When debugging a release, inspect `helm status`, `helm history`, and the rendered manifests before changing the chart.
