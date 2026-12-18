# SPDX-FileCopyrightText: 2025 Digg - Agency for Digital Government
#
# SPDX-License-Identifier: CC0-1.0

# Quality checks and automation for Wallet App iOS
# Run 'just' to see available commands

# Color variables
CYAN_BOLD := "\\033[1;36m"
GREEN := "\\033[1;32m"
BLUE := "\\033[1;34m"
NC := "\\033[0m"

# ==================================================================================== #
# DEFAULT - Show available recipes
# ==================================================================================== #

# Display available recipes
default:
    @printf "{{ CYAN_BOLD }} Wallet App iOS{{ NC }}\n\n"
    @printf "Quick start: {{ GREEN }}just setup-devtools{{ NC }} | {{ BLUE }}just verify{{ NC }}\n\n"
    @just --list --unsorted

# ==================================================================================== #
# SETUP - Development environment setup
# ==================================================================================== #

# ▪ Install devtools, tools, git hooks, and configuration
[group('setup')]
install: tools-install install-hooks setup-configuration

# ▪ Install the pinned development tools
[group('setup')]
setup-devtools:
    @mise install

# Check required tools are installed
[group('setup')]
check-tools:
    @mise exec -- nanolinter check-tools --required-for-plan

# Install tools via mise
[group('setup')]
tools-install:
    @mise install

# ▪ Install git hooks (post-merge, post-checkout, pre-push)
[group('setup')]
install-hooks:
    @./scripts/install-hooks.sh

# Copy config files from .example templates (skips existing files)
[group('setup')]
setup-configuration:
    @./scripts/setup-configuration.sh

# ▪ Fetch the latest Wallet Client Gateway OpenAPI spec
[group('setup')]
update-openapi-spec:
    @./scripts/update-openapi-spec.sh

# ▪ Scaffold a local Swift package and wire it into project.yml (see --help)
[group('setup')]
new-package *ARGS:
    @swift run --package-path scripts/swift/NewPackage --quiet new-package {{ARGS}}

# ==================================================================================== #
# BUILD - Application builds
# ==================================================================================== #

# Xcode workspace and scheme
xcode_workspace := "Wallet.xcworkspace"
xcode_scheme := "Wallet Demo"

# ▪ Generate the Xcode project from project.yml, then open the workspace
[group('setup')]
generate:
    xcodegen generate
    @printf "==> Open Wallet.xcworkspace — not Wallet.xcodeproj\n"

# ▪ Open the workspace in Xcode
[group('setup')]
open:
    open {{ xcode_workspace }}

# Build debug (simulator)
[group('build')]
build:
    xcodebuild -workspace {{ xcode_workspace }} -scheme "{{ xcode_scheme }}" -configuration Debug -destination 'platform=iOS Simulator,name=iPhone 15' build

# Build release
[group('build')]
build-release:
    xcodebuild -workspace {{ xcode_workspace }} -scheme "{{ xcode_scheme }}" -configuration Release build

# Build for testing
[group('build')]
build-for-testing:
    xcodebuild -workspace {{ xcode_workspace }} -scheme "{{ xcode_scheme }}" -destination 'platform=iOS Simulator,name=iPhone 15' build-for-testing

# Clean build artifacts
[group('build')]
build-clean:
    xcodebuild -workspace {{ xcode_workspace }} -scheme "{{ xcode_scheme }}" clean

# Run unit tests
[group('build')]
test:
    xcodebuild -workspace {{ xcode_workspace }} -scheme "{{ xcode_scheme }}" -destination 'platform=iOS Simulator,name=iPhone 15' test

# Run Swift package unit tests
[group('build')]
test-packages:
    xcodebuild -workspace {{ xcode_workspace }} -scheme PackageTests -destination 'platform=iOS Simulator,name=iPhone 15' test

# Run snapshot tests
[group('build')]
test-snapshots:
    xcodebuild -workspace {{ xcode_workspace }} -scheme WalletSnapshotTests -destination 'platform=iOS Simulator,name=iPhone 15' test

# Run the new-package tool's tests (macOS, no simulator)
[group('build')]
test-new-package:
    swift test --package-path scripts/swift/NewPackage

# Run UI tests
[group('build')]
test-ui:
    xcodebuild -workspace {{ xcode_workspace }} -scheme "{{ xcode_scheme }}" -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:WalletUITests test

# ==================================================================================== #
# SCHEMA - SwiftData schema versions and migrations
# ==================================================================================== #

# Scaffold the next SwiftData schema version and migration stage
migrate *ARGS:
    @swift run --package-path Scripts/swift/SwiftDataMigrate --quiet swiftdata-migrate new {{ ARGS }}

# ==================================================================================== #
# VERIFY - Quality assurance
# ==================================================================================== #

# Run all checks (linters)
[group('verify')]
verify: check-tools
    @mise exec -- nanolinter verify

# ==================================================================================== #
# LINT - Code quality checks
# ==================================================================================== #

# ▪ Run all linters with summary
[group('lint')]
lint-all:
    @mise exec -- nanolinter verify

# Validate version control
[group('lint')]
lint-version-control:
    @mise exec -- nanolinter lint version-control

# Validate commit messages
[group('lint')]
lint-commits:
    @mise exec -- nanolinter lint commits

# Scan for secrets
[group('lint')]
lint-secrets:
    @mise exec -- nanolinter lint secrets

# Lint YAML files
[group('lint')]
lint-yaml:
    @mise exec -- nanolinter lint yaml

# Lint markdown files
[group('lint')]
lint-markdown:
    @mise exec -- nanolinter lint markdown

# Lint shell scripts
[group('lint')]
lint-shell:
    @mise exec -- nanolinter lint shell

# Check shell formatting
[group('lint')]
lint-shell-fmt:
    @mise exec -- nanolinter lint shell-format

# Lint GitHub Actions
[group('lint')]
lint-actions:
    @mise exec -- nanolinter lint actions

# Check license compliance
[group('lint')]
lint-license:
    @mise exec -- nanolinter lint license

# ▪ Lint Swift code (swift-format + SwiftLint)
[group('lint')]
lint: lint-swift-format lint-swift

# Lint Swift files with SwiftLint
[group('lint')]
lint-swift:
    @./scripts/swiftlint.sh

# Check Swift formatting with swift-format
[group('lint')]
lint-swift-format:
    @./scripts/swift-format-lint.sh

# Lint XML files (no-op for this project)
[group('lint')]
lint-xml:
    @mise exec -- nanolinter lint xml

# Lint containers (no-op for this project)
[group('lint')]
lint-container:
    @mise exec -- nanolinter lint container

# ==================================================================================== #
# LINT-FIX - Auto-fix code issues
# ==================================================================================== #

# ▪ Fix all auto-fixable issues
[group('lint-fix')]
lint-fix: lint-yaml-fix lint-markdown-fix lint-shell-fmt-fix lint-swift-format-fix
    #!/usr/bin/env bash
    set -euo pipefail
    printf '%s\n' "All auto-fixes completed"

# Fix YAML formatting
[group('lint-fix')]
lint-yaml-fix:
    @mise exec -- nanolinter lint yaml --fix

# Fix markdown formatting
[group('lint-fix')]
lint-markdown-fix:
    @mise exec -- nanolinter lint markdown --fix

# Fix shell formatting
[group('lint-fix')]
lint-shell-fmt-fix:
    @mise exec -- nanolinter lint shell-format --fix

# ▪ Fix Swift code (swift-format + SwiftLint)
[group('lint-fix')]
fix: lint-swift-format-fix lint-swift-fix

# Fix Swift formatting with swift-format
[group('lint-fix')]
lint-swift-format-fix:
    @./scripts/format.sh

# Fix auto-correctable SwiftLint violations
[group('lint-fix')]
lint-swift-fix:
    @swiftlint --fix --quiet

# ==================================================================================== #
# INTERNAL
# ==================================================================================== #
