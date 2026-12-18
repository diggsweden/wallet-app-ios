# NewPackage

Scaffolds a local Swift package under `Packages/` and wires it into the app.

## Usage

```bash
just new-package Credentials --group core
just new-package Credentials --group core --depends-on Jose CredentialInterfaces
just new-package Onboarding --group features
just new-package ErrorReporting --group core --layout ui-domain
just new-package --help
```

## Groups and layouts

`--group` is required and picks the folder under `Packages/`: `features`, `core`, `design` or `interfaces`.

`--layout` picks how the sources are organised:

- `plain`: `Sources/<Name>/<Name>.swift`.
- `ui-domain`: `Sources/<Name>/UI/<Name>View.swift` and `Sources/<Name>/Domain/<Name>ViewModel.swift` as placeholders. Views go under `UI/`; view models, models and business logic go under `Domain/`, which must not import SwiftUI.

| Group        | Layouts              | Default     |
| ------------ | -------------------- | ----------- |
| `features`   | `ui-domain`          | `ui-domain` |
| `core`       | `plain`, `ui-domain` | `plain`     |
| `design`     | `plain`              | `plain`     |
| `interfaces` | `plain`              | `plain`     |

## What it does

1. Creates `Packages/<Group>/<Name>` with `Package.swift`, `.gitignore`, a library target and a Swift Testing target.
2. Adds `.package(path:)` and `.product` entries for each `--depends-on` package, found in any group under `Packages/`.
3. Registers the package in `project.yml`: `packages` (with its group), the `WalletDemo` dependencies and the `PackageTests` scheme.
4. Runs `just generate`. If that fails, the package and `project.yml` changes are kept, so you can fix the problem and run `just generate` again.

All inputs are validated before anything is written. If writing fails, the new package directory is removed and `project.yml` is left untouched.

## Tests

```bash
just test-new-package
```

The tests run on macOS with `swift test` and need no simulator. They are not part of CI.
