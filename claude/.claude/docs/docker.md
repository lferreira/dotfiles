# Docker

- Prefer small, explicit images. Use multi-stage builds for compiled languages.
- Pin base image versions. Do not use `latest` in production Dockerfiles.
- Run as a non-root user unless the image has a documented reason not to.
- Copy dependency files first so rebuilds can use layer cache.
- Do not bake secrets, kubeconfigs, or cloud credentials into images.
- Use `.dockerignore` to keep build context small.
- One process per container unless a sidecar pattern is explicit.
- Healthchecks should test the process that actually serves traffic.
- For local stacks, keep Compose files readable and environment-specific values out of committed secrets.
- When debugging, inspect the running container, logs, and image history before rewriting the Dockerfile.
