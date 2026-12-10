#!/bin/bash

# Copyright (C) 2026, The Valkey contributors
# All rights reserved.
# SPDX-License-Identifier: BSD-3-Clause

# Temporary freeze of the pages that moved to valkey-io/valkey.
#
# The command and topic pages of the core server have moved to docs/ in
# valkey-io/valkey. This fails if a change touches any of them. The pages of
# the modules (valkey-bloom, valkey-json, valkey-search, valkey-ldap,
# valkey-large-object and valkey-bundle) haven't moved yet and can still be
# changed. So can topics/modules-api-ref.md, which is generated.
#
# Remove this script and its workflow when the module pages have moved.
#
# Usage: utils/check-freeze.sh <base-ref> [<head-ref>]

base=${1:?"Usage: $0 <base-ref> [<head-ref>]"}
head=${2:-HEAD}

# The pages that haven't moved.
module_pages='^(commands/(bf|blob|ft|json)\.|topics/(bloomfilters|large-object|ldap|modules-api-ref|search|valkey-bundle|valkey-json)(-[^/]*)?\.md$)'

# Renames are listed as a deletion and an addition, so both paths are checked.
changed=$(git diff --name-only --no-renames "$base"..."$head" -- commands topics) || exit 2

moved=$(grep -Ev "$module_pages" <<< "$changed")
if [ -n "$moved" ]; then
    echo "The documentation of the core commands and topics has moved to"
    echo "https://github.com/valkey-io/valkey/tree/unstable/docs"
    echo "Please open the pull request there. These files can't be changed here:"
    echo
    sed 's/^/  /' <<< "$moved"
    exit 1
fi
