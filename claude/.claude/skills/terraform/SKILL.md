---
name: terraform
description: Plans, reviews, and updates Terraform or OpenTofu infrastructure. Use when working with Terraform, OpenTofu, .tf files, providers, modules, state, or infrastructure plans.
---

# Terraform and OpenTofu

## When to use

Use this skill for `.tf` files, modules, providers, state, and infrastructure plans.

## Workflow

1. Confirm whether the repo uses Terraform or OpenTofu, and use that CLI.
2. Read the backend, providers, and the module or root that owns the change.
3. Make the smallest change that matches existing style.
4. Format and validate:

```bash
terraform fmt -recursive
terraform validate
terraform plan
```

Use `tofu` instead of `terraform` when the repo is on OpenTofu.

5. Read the full plan. If it destroys or replaces resources, stop and explain it.
6. Do not apply, destroy, or taint unless Luiz asked for that workspace.

## Defaults

- Pin provider and module versions.
- Keep secrets out of git.
- Do not invent a new backend or workspace layout.

## Done when

- Format and validate succeed.
- The plan is understood and summarized.
- Apply happened only if it was explicitly requested.
