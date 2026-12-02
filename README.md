# pa-fix

## Quick fix (one line)

    curl -fsSL https://raw.githubusercontent.com/ewood-hms/pa-fix/main/pa-fix.sh -o ~/Downloads/pa-fix.sh && sudo bash ~/Downloads/pa-fix.sh apply && sudo bash ~/Downloads/pa-fix.sh server

Downloads the script, backs up the GlobalProtect plist, sets `RunAtLoad` and `KeepAlive` to `false`, and pre-fills the GlobalProtect portal as `vpn.hms.harvard.edu`.

## About

A small macOS helper that disables auto-start for the GlobalProtect (Palo Alto)
`pangpa` launch agent by setting `RunAtLoad` and `KeepAlive` to `false` in:

    /Library/LaunchAgents/com.paloaltonetworks.gp.pangpa.plist

> **Use on test systems only.** GlobalProtect upgrades may overwrite the plist.
> If your VPN is managed by IT, check policy before changing it.

## Requirements
- macOS with GlobalProtect installed
- Admin account (the script uses `sudo`)
- `git` (comes with Xcode Command Line Tools: `xcode-select --install`)

## Step-by-step

### 1. Download the script
Using git:

    cd ~/Downloads
    git clone https://github.com/ewood-hms/pa-fix.git
    cd pa-fix

No git? Download just the script:

    cd ~/Downloads
    curl -LO https://raw.githubusercontent.com/ewood-hms/pa-fix/main/pa-fix.sh && chmod +x pa-fix.sh

### 2. Make it executable

    chmod +x pa-fix.sh

If macOS blocks it, clear the quarantine flag:

    xattr -d com.apple.quarantine pa-fix.sh

### 3. Check the current settings

    sudo ./pa-fix.sh status

Look for `RunAtLoad` and `KeepAlive` set to `true`.

### 4. Apply the fix

    sudo ./pa-fix.sh apply

This will:
1. Back up the original plist to `com.paloaltonetworks.gp.pangpa.plist.bak`
2. Stop the running agent
3. Set `RunAtLoad` and `KeepAlive` to `false`
4. Validate the file with `plutil -lint`

### 5. Verify

    sudo ./pa-fix.sh status

Both keys should now show `false`. Log out and back in (or reboot) to confirm
the agent no longer launches on its own.

### 6. Undo (if needed)

    sudo ./pa-fix.sh restore

This puts the backed-up original plist back in place.

## Commands

| Command                    | What it does                              |
|----------------------------|-------------------------------------------|
| `sudo ./pa-fix.sh status`  | Show the current plist                    |
| `sudo ./pa-fix.sh apply`   | Back up, stop agent, set keys to `false`  |
| `sudo ./pa-fix.sh restore` | Restore the original plist from backup    |
| `sudo ./pa-fix.sh server`  | Pre-fill the portal (`vpn.hms.harvard.edu`) |
| `sudo ./pa-fix.sh server other.example.edu` | Pre-fill a different portal |

## Manual one-liner (no script)

    sudo sed -i '' 's|<true/>|<false/>|g' /Library/LaunchAgents/com.paloaltonetworks.gp.pangpa.plist

Note this flips every `<true/>` in the file, so back it up first.
