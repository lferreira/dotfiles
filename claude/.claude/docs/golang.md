# Go

- Write idiomatic Go. Prefer the standard library unless a dependency clearly pays for itself.
- Use Go modules. Keep `go.mod` and `go.sum` tidy.
- Handle every error. Wrap with context: `fmt.Errorf("load config: %w", err)`.
- Pass `context.Context` as the first argument on request-scoped work.
- Do not use global mutable state. Inject dependencies through constructors.
- Keep packages small and named for what they provide, not how they are implemented.
- Prefer `internal/` for application code that should not be imported by other modules.
- Use table-driven tests. Run `gofmt`, `goimports`, and `go test ./...` before considering Go work done.
- For services, follow the Go microservices guidance: handlers, services, repositories, explicit interfaces, OpenTelemetry, timeouts, and retries.
