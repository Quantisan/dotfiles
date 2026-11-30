#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

LAUNCH_AGENTS_DIR=~/Library/LaunchAgents
REPO_LAUNCH_AGENTS_DIR="$(pwd)/launch-agents"

function doIt() {
        local uid plist_path plist_name label target_plist found=0
        uid="$(id -u)"

        echo "Setting up LaunchAgents..."
        mkdir -p "${LAUNCH_AGENTS_DIR}"

        for plist_path in "${REPO_LAUNCH_AGENTS_DIR}"/*.plist; do
                [ -e "${plist_path}" ] || continue
                found=1
                plist_name="$(basename "${plist_path}")"
                # IMPORTANT: plist filename must match the <key>Label</key> value inside the plist
                label="${plist_name%.plist}"
                target_plist="${LAUNCH_AGENTS_DIR}/${plist_name}"

                launchctl bootout "gui/${uid}/${label}" 2>/dev/null || true
                rm -f "${target_plist}"
                ln -s "${plist_path}" "${target_plist}"
                echo "✓ Symlinked ${plist_name} to ${LAUNCH_AGENTS_DIR}"

                launchctl bootstrap "gui/${uid}" "${target_plist}"

                if launchctl print "gui/${uid}/${label}" &>/dev/null; then
                        echo "✓ Successfully loaded ${plist_name}"
                else
                        echo "✗ Failed to load ${plist_name}" >&2
                        exit 1
                fi
        done

        if [ "${found}" -eq 0 ]; then
                echo "No plist files found in ${REPO_LAUNCH_AGENTS_DIR}" >&2
                exit 1
        fi
}

if [ "${1:-}" == "--force" ] || [ "${1:-}" == "-f" ]; then
        doIt
else
        read -p "This will set up LaunchAgents in ~/Library/LaunchAgents. Continue? (y/n) " -n 1
        echo ""
        if [[ $REPLY =~ ^[Yy]$ ]]; then
                doIt
        fi
fi
unset -f doIt
