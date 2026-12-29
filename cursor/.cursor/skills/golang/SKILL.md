---
name: golang
description: Implements, tests, and reviews Go services and libraries. Use when working with Go, go.mod, goroutines, gRPC, HTTP services, or Go tests.
---

# Go

## When to use

Use this skill for Go application code, modules, tests, and service wiring.

## Workflow

1. Read `go.mod`, the package layout, and nearby tests before editing.
2. Keep changes inside the existing architecture. Do not introduce a new framework unless asked.
3. Handle errors with context. Pass `context.Context` through request paths.
4. Add or update table-driven tests for the behavior you changed.
5. Run:

```bash
gofmt -w .
goimports -w .
go test ./...
```

## Defaults

- Prefer the standard library.
- Prefer `internal/` for private application packages.
- Use constructor injection instead of package-level clients.
- Set timeouts on outbound HTTP, gRPC, and database calls.

## Done when

- Code builds and tests pass.
- New exported behavior has tests.
- No unrelated packages were rewritten.
