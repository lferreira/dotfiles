---
name: docker
description: Builds, reviews, and debugs Dockerfiles, images, and Compose stacks. Use when working with Docker, containers, images, Compose, or container builds.
---

# Docker

## When to use

Use this skill for Dockerfiles, image builds, Compose files, and container debugging.

## Workflow

1. Read the existing Dockerfile, `.dockerignore`, and Compose files.
2. Keep the current base image family unless there is a clear reason to change it.
3. Use multi-stage builds for compiled services.
4. Do not add secrets to the image or Compose file.
5. Build and verify:

```bash
docker build -t local/app:dev .
docker image inspect local/app:dev
```

If Compose is in use:

```bash
docker compose config
docker compose ps
```

## Debug order

1. Build output
2. Container logs
3. `docker inspect`
4. Process, user, ports, and mounted files

## Done when

- The image builds.
- The container starts as the intended user and command.
- No credentials were added to the image or committed files.
