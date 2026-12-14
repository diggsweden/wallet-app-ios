# NewPackage

Scaffolds a local Swift package under `Packages/` and wires it into the app.

## Usage

```bash
just new-package Credentials
just new-package Credentials --depends-on Jose CredentialInterfaces
just new-package --help
```

## What it does

1. Creates `Packages/<Name>` with `Package.swift`, `.gitignore`, a library target and a Swift Testing target.
2. Adds `.package(path:)` and `.product` entries for each `--depends-on` package, found under `Packages/`.
3. Registers the package in `project.yml`: `packages`, the `WalletDemo` dependencies and the `PackageTests` scheme.
4. Runs `just generate`. If that fails, the package and `project.yml` changes are kept, so you can fix the problem and run `just generate` again.

All inputs are validated before anything is written. If writing fails, the new package directory is removed and `project.yml` is left untouched.
