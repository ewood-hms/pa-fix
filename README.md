# pa-fix

Small macOS helper that sets `RunAtLoad` and `KeepAlive` to `false` in the
GlobalProtect launch agent (`/Library/LaunchAgents/com.paloaltonetworks.gp.pangpa.plist`).

`com.paloaltonetworks.gp.pangpa.plist` in this repo is the original reference copy.

## Usage

    sudo ./pa-fix.sh status    # show current plist
    sudo ./pa-fix.sh apply     # back up, stop agent, set keys to false, lint
    sudo ./pa-fix.sh restore   # put the original back

## Notes
- Test systems only. GlobalProtect upgrades may overwrite the plist.
- If the VPN is managed by IT, check policy before changing it.
