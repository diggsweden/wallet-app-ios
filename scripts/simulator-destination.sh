#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
#
# SPDX-License-Identifier: EUPL-1.2

# Prints an xcodebuild -destination for an iPhone simulator on the iOS runtime
# matching the selected Xcode's iOS SDK, falling back to the newest installed runtime.

set -euo pipefail

sdk_version=$(xcrun --sdk iphonesimulator --show-sdk-version)

udid=$(
  jq -r --arg sdk "$sdk_version" --slurp '
    (.[0].runtimes | map(select(.platform == "iOS" and .isAvailable))) as $runtimes
    | .[1].devices as $devices
    | [$runtimes[]
        | {
            sdkMatch: (.version == $sdk),
            version: (.version | split(".") | map(tonumber)),
            udid: ([($devices[.identifier] // [])[] | select(.name | startswith("iPhone"))][0].udid)
          }
        | select(.udid != null)]
    | sort_by(.sdkMatch, .version)
    | last.udid // empty
  ' <(xcrun simctl list runtimes available -j) <(xcrun simctl list devices available -j)
)

if [[ -z "$udid" ]]; then
  printf "error: no available iPhone simulator found for iOS %s\n" "$sdk_version" >&2
  exit 1
fi

printf "platform=iOS Simulator,id=%s\n" "$udid"
