// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation

enum NewPackageError: Error, CustomStringConvertible {
  case repoRootNotFound
  case packageDirectoryExists(path: String)
  case packageAlreadyRegistered(name: String)
  case unknownDependency(name: String)
  case sectionNotFound(String)
  case generateFailed(status: Int32)

  var description: String {
    switch self {
      case .repoRootNotFound:
        "Could not find repo root (no project.yml found walking upward from cwd)."

      case let .packageDirectoryExists(path):
        "Package directory already exists: \(path)"

      case let .packageAlreadyRegistered(name):
        "A package named '\(name)' is already listed in project.yml."

      case let .unknownDependency(name):
        "No local package named '\(name)' under Packages/ or its group folders."

      case let .sectionNotFound(section):
        "Could not find the \(section) list in project.yml."

      case let .generateFailed(status):
        """
        'just generate' exited with status \(status). The package was created and project.yml \
        was updated; fix the error above and run 'just generate' again.
        """
    }
  }
}
