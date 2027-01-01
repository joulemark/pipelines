# Commit messages and pull request titles

All Joulemark repositories use [Conventional Commits](https://www.conventionalcommits.org/). Pull requests are squash merged and keep their title.

```text
<type>(<optional scope>)<optional !>: <subject>
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.

The rule lives in [`commit-lint.sh`](https://github.com/joulemark/.github/blob/main/templates/scripts/commit-lint.sh).

- CI: the [`commit-lint.yml`](../.github/workflows/commit-lint.yml) workflow, or the language CI.
- Locally, in a language repository: `just commit-lint`.
