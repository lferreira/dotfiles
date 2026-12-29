# Terraform and OpenTofu

- Use the tool the repo already uses: Terraform or OpenTofu. Do not switch without asking.
- Keep state remote and locked when the project already has a backend. Do not invent a new backend.
- Never commit state files, `.tfvars` with secrets, or cloud credentials.
- Prefer small modules with clear inputs and outputs. Do not wrap a single resource in a module without a reason.
- Pin provider and module versions.
- Run `fmt` and `validate` before plan. Read the full plan before apply.
- Do not apply, destroy, or taint unless Luiz asked for that action on that workspace.
- Name resources for the domain, not the ticket or the date.
- Keep environment differences in variables or separate workspaces/directories, not copy-pasted modules with silent drift.
- If a plan shows unexpected destroy or replace, stop and explain it before continuing.
