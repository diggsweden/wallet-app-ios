#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
#
# SPDX-License-Identifier: EUPL-1.2

# Prints an xcodebuild -destination for an iPhone simulator on the iOS runtime
# matching the selected Xcode's iOS SDK, falling back to the newest installed runtime.
# Prefers the device named by SIMULATOR_DEVICE (default "iPhone 17"), otherwise the
# alphabetically first iPhone, so the choice never depends on simctl's listing order.

set -euo pipefail

sdk_version=$(xcrun --sdk iphonesimulator --show-sdk-version)
preferred_device=${SIMULATOR_DEVICE:-iPhone 17}

device=$(
  jq -r --arg sdk "$sdk_version" --arg preferred "$preferred_device" --slurp '
    (.[0].runtimes | map(select(.platform == "iOS"))) as $runtimes
    | .[1].devices as $devices
    | [$runtimes[]
        | ([($devices[.identifier] // [])[] | select(.name | startswith("iPhone"))]) as $iphones
        | {
            sdkMatch: (.version == $sdk),
            version: (.version | split(".") | map(tonumber)),
            runtime: .version,
            device: (($iphones | map(select(.name == $preferred)) | first) // ($iphones | sort_by(.name) | first))
          }
        | select(.device != null)]
    | sort_by(.sdkMatch, .version)
    | last // empty
    | "\(.device.udid)\t\(.device.name)\t\(.runtime)"
  ' <(xcrun simctl list runtimes available -j) <(xcrun simctl list devices available -j)
)

if [[ -z "$device" ]]; then
  printf "error: no available iPhone simulator found for iOS %s\n" "$sdk_version" >&2
  exit 1
fi

IFS=$'\t' read -r udid name runtime <<<"$device"
printf "Using %s (iOS %s) for SDK %s\n" "$name" "$runtime" "$sdk_version" >&2
printf "platform=iOS Simulator,id=%s\n" "$udid"
