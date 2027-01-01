# `just` recipe contract

Version: 0.2.0 (draft)

Every Joulemark repository uses [`just`](https://github.com/casey/just) as its command interface. Pipelines call recipes and contain no language-specific commands.

The pinned `just` version is **1.60.0**, used locally and in CI.

## General rules

- Recipes are non-interactive.
- A failure returns a non-zero exit code.
- Machine-readable output goes to stdout, logs go to stderr.
- Recipe arguments are untrusted input. Check them against the registry before use and never interpolate them into a shell command unchecked.
- `just` stays outside the measured section. `rapl` starts the registered run command directly.

## Recipes in all repositories

| Recipe | Purpose |
|---|---|
| `just install` | Install or check local prerequisites |
| `just lint` | Check formatting and static rules |
| `just test` | Run the repository's tests |
| `just ci` | Run everything that CI runs for a pull request |

## Recipes in `language-<name>` repositories

These repositories extend `install` with an optional variant and add `uninstall`.

| Recipe | Purpose |
|---|---|
| `just install [<variant>]` | Install all pinned toolchains and dependencies, or only those the variant needs |
| `just uninstall [<variant>]` | Remove only what `install` added |
| `just list` | Print all registered combinations as JSON |
| `just build <task> <variant>` | Build one combination |
| `just run <task> <variant> <size>` | Run one combination without measuring it |
| `just validate <task> <variant>` | Compare the output with the expected output from `samples` |
| `just image <variant>` | Optional: build a container image, only for a toolchain that does not run natively |

`install` and `uninstall` are idempotent. Downloads are verified by checksum or signature.

## Variants

A variant is one ID that stands for a complete combination of the factors, such as toolchain version, runtime mode, flags, program form, GC mode, and core count. Recipes take only the ID, so a new factor does not change the contract.

- `joulemark.yaml` is the single source of truth. It defines each ID and its separate factor fields.
- An ID matches `^[a-z0-9][a-z0-9.-]{0,127}$` and is never reused for a different combination.
- Nothing parses factors out of an ID. Consumers read the fields.

## Output of `just list`

A JSON document with one entry per combination of task and variant. The values below are examples.

```json
{
  "contract": "0.2.0",
  "entries": [
    {
      "task": "n-body",
      "variant": "net11.0-jit-release-common-wks-single",
      "factors": {
        "version": "net11.0",
        "mode": "jit",
        "flags": "release",
        "form": "common",
        "gc": "workstation",
        "cores": "single"
      }
    }
  ]
}
```

The factor names are defined by the `joulemark.yaml` schema.

## Versioning

This contract uses semantic versioning. Changing or removing a recipe or an output field is a breaking change.
