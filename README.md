# AutoSparsebundleScript

Automatically mounts a **sparsebundle** stored on an external disk whenever your Mac starts or the disk is connected — using a native macOS LaunchAgent. The volume appears in Finder with no manual interaction required.

---

## How it works

```
External disk connected
        ↓
LaunchAgent detects /Volumes/<DISK>
        ↓
Script checks if sparsebundle exists
        ↓
hdiutil attach → Volume appears in Finder
```

- **At login:** the LaunchAgent runs immediately when you sign into your account
- **When disk is connected:** `WatchPaths` detects the disk appearing under `/Volumes/` and triggers the script

---

## Step 1 — Create the Sparsebundle on the external disk

Skip this step if your sparsebundle already exists.

### Via Terminal (recommended)

```bash
# Replace the values below with your own:
DISK="MyDrive"       # Exact name of your external disk (as shown in /Volumes/)
BUNDLE="MacData"     # Name you want to give the volume
SIZE="500g"          # Maximum size (e.g. 100g, 500g, 1t)

hdiutil create \
  -size $SIZE \
  -type SPARSEBUNDLE \
  -fs APFS \
  -volname $BUNDLE \
  /Volumes/$DISK/$BUNDLE
```

This creates `MacData.sparsebundle` inside `/Volumes/MyDrive/`.

> **About size:** Sparsebundles are dynamic — the file only occupies the space actually used on disk. `-size` sets the maximum allowed limit.

### Via Disk Utility (GUI)

1. Open **Disk Utility** (`/Applications/Utilities/Disk Utility.app`)
2. Go to **File → New Image → Blank Image...**
3. Fill in:
   - **Save As:** bundle name (e.g. `MacData`)
   - **Where:** select your external disk
   - **Size:** desired maximum size
   - **Format:** `APFS` (or `Mac OS Extended (Journaled)`)
   - **Image Format:** `sparse bundle disk image`
4. Click **Save**

---

## Step 2 — Install

### Requirements

- macOS 12 Monterey or later
- External disk formatted as **exFAT**, **APFS**, or **HFS+**
- Sparsebundle already created on the disk (see Step 1)

### Installation

```bash
# Clone the repository (or download and unzip)
git clone https://github.com/your-username/AutoSparsebundleScript.git
cd AutoSparsebundleScript

# Make scripts executable
chmod +x install.sh uninstall.sh

# Run the installer
./install.sh
```

The installer will ask for:
1. **External disk name** — exactly as shown in `/Volumes/` (e.g. `MyDrive`)
2. **Bundle name** — without the `.sparsebundle` extension (e.g. `MacData`)

It will then automatically:
- Copy the mount script to `~/bin/`
- Generate the plist with your username and settings
- Install the LaunchAgent in `~/Library/LaunchAgents/`
- Activate the agent immediately

---

## Verify it's working

```bash
# Check if the LaunchAgent is active (should show exit code 0)
launchctl list | grep mountsparse

# View mount log
cat /tmp/mount_sparsebundle.log

# View errors (if any)
cat /tmp/mount_sparsebundle_error.log

# Confirm the volume is mounted
ls /Volumes/
```

**Expected output from `launchctl list`:**
```
-    0    com.auto.mountsparse
```
The `0` means the script ran successfully.

---

## Uninstall

```bash
./uninstall.sh
```

Removes the LaunchAgent and mount script. The sparsebundle file itself is **not deleted**.

---

## Repository structure

```
AutoSparsebundleScript/
├── install.sh                   # Interactive installer
├── uninstall.sh                 # Uninstaller
├── mount-sparsebundle.sh        # Mount script (template)
├── com.auto.mountsparse.plist   # LaunchAgent (template)
└── README.md
```

---

## Troubleshooting

### Volume does not appear in Finder after connecting the disk

```bash
# Run the script manually to see what happens
~/bin/mount-sparsebundle.sh

# Check if the disk is present
ls /Volumes/

# Check for errors
cat /tmp/mount_sparsebundle_error.log
```

### LaunchAgent is not active

```bash
# Reload manually
launchctl unload ~/Library/LaunchAgents/com.auto.mountsparse.plist
launchctl load ~/Library/LaunchAgents/com.auto.mountsparse.plist
launchctl list | grep mountsparse
```

### LaunchAgent does not load after reboot (blocked by Background Task Management)

**Symptom:** `launchctl list | grep mountsparse` shows nothing after a reboot, but reloading manually works fine — the plist is valid (`plutil -lint` returns OK) and the agent is not disabled.

**Cause:** macOS's Background Task Management (BTM) marked the agent as **disallowed**. When that happens, launchd silently skips loading it at login. This typically occurs after a macOS update, because the agent is attributed to `zsh` (the shell that ran `install.sh`) rather than to a proper app bundle.

Confirm it in the unified log right after a reboot:

```bash
log show --last boot --predicate 'eventMessage CONTAINS[c] "mountsparse"' --info --style compact
```

If you see a line like the one below, BTM is blocking the agent:

```
disposition=[enabled, disallowed, notified], identifier=8.com.auto.mountsparse
```

**Fix (choose one):**

1. **System Settings → General → Login Items & Extensions → "Allow in the Background"** — enable the entry related to the agent (it may appear as `zsh`).
2. If the toggle is missing or doesn't stick (common for items attributed to a bare shell), reset the BTM database and reboot:

```bash
sudo sfltool resetbtm
```

Then reboot and verify the agent loads at login:

```bash
launchctl list | grep mountsparse
```

### External disk name has spaces

Avoid spaces in disk names. If needed, rename the disk in Finder (double-click the name) or in Terminal:

```bash
# For HFS+/APFS disks
diskutil rename "My Drive" "MyDrive"
```

### I want to change the disk or bundle name after installation

Run `./uninstall.sh` and then `./install.sh` again with the new values.

---

## Technical details

| Key | Value | Effect |
|-----|-------|--------|
| `RunAtLoad` | `true` | Runs the script at login |
| `WatchPaths` | `/Volumes/<DISK>` | Triggers when the disk appears/disappears in `/Volumes/` |
| No `KeepAlive` | — | Script runs once and exits (no loop) |

> **Why does `WatchPaths` point to the disk and not to `/Volumes/`?**
> If `WatchPaths` were set to `/Volumes/`, mounting the sparsebundle itself (which creates a new entry in `/Volumes/`) would trigger the script again in an infinite loop.

---

## Compatibility

| macOS | Support |
|-------|---------|
| Monterey (12) | ✓ |
| Ventura (13) | ✓ |
| Sonoma (14) | ✓ |
| Sequoia (15) | ✓ |
| Earlier versions | not tested |
