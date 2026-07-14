# Contributing

Thanks for taking the time to contribute. This repo aims to stay small, opinionated, and production-grade — contributions should keep it that way.

## Raising issues

- Search existing issues first to avoid duplicates.
- Use a clear title and include: Terraform version, provider versions, the module involved, and the exact error output.
- For feature requests, describe the use case, not just the feature. "I need X so that Y" beats "add X."

## Development setup

You'll need:

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.6
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) (authenticated via `az login`)
- [tflint](https://github.com/terraform-linters/tflint)
- [checkov](https://www.checkov.io/) (`pip install checkov`)
- [terraform-docs](https://terraform-docs.io/) (optional, for regenerating module tables)

```bash
git clone https://github.com/srishti-ahlawat/terraform-azure-ai-foundry.git
cd terraform-azure-ai-foundry
terraform -chdir=examples/dev init -backend=false
```

## Pull request guidelines

1. **Branch** from `main` using a descriptive name: `feat/private-search`, `fix/kv-rbac`.
2. **Format and validate** before pushing:
   ```bash
   terraform fmt -recursive
   terraform -chdir=examples/dev validate
   tflint --recursive
   checkov -d .
   ```
3. **Keep PRs focused.** One logical change per PR.
4. **Commit messages** follow [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `docs:`, `chore:`).
5. **Update docs** — if you add a variable or resource, regenerate the module README and update `CHANGELOG.md`.
6. **No secrets.** Never commit `.tfvars`, state, or credentials.

## Code style

- Use `for_each` and `locals`; no hardcoded resource names or magic strings.
- Comment only where the intent is non-obvious.
- No dead code, no `TODO` left behind — open an issue instead.

CI runs `fmt -check`, `validate`, `tflint`, and `checkov` on every PR. Green checks are required before merge.
