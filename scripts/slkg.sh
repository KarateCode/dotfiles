#!/bin/bash

# macOS Ghostty can't be launched as `ghostty -e`; a new instance has to go
# through `open -na`, which passes everything after --args to Ghostty.
if [[ "$(uname)" == "Darwin" ]]; then
    exec open -na Ghostty.app --args --background-opacity=0.45 --background-opacity-cells=true -e slk
fi

exec setsid -f uwsm-app -- ghostty --background-opacity-cells=true -e slk >/dev/null 2>&1
