#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"

sdk_version=$(xcrun --sdk iphoneos --show-sdk-version)
[[ "$sdk_version" =~ '^[0-9]+\.[0-9]+(\.[0-9]+)?$' ]] || {
    print -u2 "Unexpected iPhoneOS SDK version: $sdk_version"
    exit 1
}
archive_workspace=$(mktemp -d /tmp/ancestra-archive.XXXXXX)
archive_path=${1:-"$archive_workspace/Ancestra.xcarchive"}

# App playgrounds link through swiftc. Explicitly pass the installed SDK version
# so LC_BUILD_VERSION does not fall back to the minimum supported OS version.
xcodebuild -scheme Ancestra -sdk iphoneos -destination 'generic/platform=iOS' \
    -derivedDataPath "$archive_workspace/Build" -archivePath "$archive_path" \
    -allowProvisioningUpdates \
    "OTHER_LDFLAGS=\$(inherited) -Xlinker -platform_version -Xlinker ios -Xlinker 17.0 -Xlinker $sdk_version" \
    archive

app_path="$archive_path/Products/Applications/Ancestra.app"
build_version=$(xcrun vtool -show-build "$app_path/Ancestra")
recorded_sdk=$(print -r -- "$build_version" | awk '$1 == "sdk" { print $2 }')
recorded_minimum=$(print -r -- "$build_version" | awk '$1 == "minos" { print $2 }')
[[ "$recorded_sdk" == "$sdk_version" && "$recorded_minimum" == "17.0" ]] || {
    print -u2 "Archive SDK/minimum OS verification failed: $build_version"
    exit 1
}
codesign --verify --deep --strict "$app_path"
print -r -- "Verified archive: $archive_path (SDK $recorded_sdk, minimum iOS $recorded_minimum)"
