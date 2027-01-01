<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/joulemark/.github/main/assets/logo/lockup-horizontal-on-dark.svg">
  <img src="https://raw.githubusercontent.com/joulemark/.github/main/assets/logo/lockup-horizontal-on-light.svg" alt="Joulemark" width="280">
</picture>

# pipelines

Reusable workflows, planner, and measurement machine setup for Joulemark.

## Contains

- [`just` recipe contract](docs/just-contract.md) (draft)
- [Measurement machine setup](docs/machine/setup.md) (draft)
- [Machine check](machine/check-values.sh)

## Does not contain

- Language implementations: `language-<name>` repositories
- Measurement logic: [`rapl`](https://github.com/joulemark/rapl)

## Usage

- `just check-machine` checks, without changing anything, that every required value can be read. It uses `sudo`.

## Status

Workflows and planner are not implemented yet.

## License

MIT, see [LICENSE](https://github.com/joulemark/pipelines/blob/main/LICENSE).

The Joulemark name and logo are all rights reserved, see [NOTICE](https://github.com/joulemark/.github/blob/main/NOTICE.md).
