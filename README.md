<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/joulemark/.github/main/assets/logo/lockup-horizontal-on-dark.svg">
  <img src="https://raw.githubusercontent.com/joulemark/.github/main/assets/logo/lockup-horizontal-on-light.svg" alt="Joulemark" width="280">
</picture>

Reusable workflows, planner, and measurement machine setup for Joulemark.

## Contains

- [`just` recipe contract](docs/just-contract.md) (draft)
- [Measurement machine setup](docs/machine/setup.md) (draft)
- [Machine check](machine/check-values.sh)
- [Reusable CI workflow for language repositories](.github/workflows/language-ci.yml)
- [Reusable workflow that updates the license year](.github/workflows/update-license.yml)
- [Reusable Conventional Commits check](.github/workflows/commit-lint.yml) and its [rules](docs/commits.md)

## Does not contain

- Language implementations: `language-<name>` repositories
- Measurement logic: [`rapl`](https://github.com/joulemark/rapl)

## Usage

- `just check-machine` checks, without changing anything, that every required value can be read. It uses `sudo`.

## Status

The measurement workflows and the planner are not implemented yet.

## License

MIT, see [LICENSE](https://github.com/joulemark/pipelines/blob/main/LICENSE).

The Joulemark name and logo are all rights reserved, see [NOTICE](https://github.com/joulemark/.github/blob/main/NOTICE.md).
