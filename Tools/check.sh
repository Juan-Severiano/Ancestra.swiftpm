#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
check_dir=$(mktemp -d /tmp/ancestra-checks.XXXXXX)
trap 'rm -rf "$check_dir"' EXIT
swiftc -parse-as-library Models/FamilyMember.swift Models/MemberDraft.swift Models/FamilyRelationships.swift Utils/TreeLayoutCalculator.swift ViewModels/FamilyTreeViewModel.swift Tests/DomainChecks.swift -o "$check_dir/checks"
"$check_dir/checks" "$PWD/Resources/Fonts/Fraunces.ttf"
plutil -lint Resources/PrivacyInfo.xcprivacy Resources/en.lproj/Localizable.strings Resources/pt-BR.lproj/Localizable.strings
