# Building Blackbox CLI Installers

Step-by-step instructions for building Blackbox CLI installers on macOS, Linux, and Windows.

---

## Prerequisites (All Platforms)

- **Node.js** v16 or v18 (v18 recommended; avoid v20+ due to native module compatibility)
- **Yarn** v1.x (`npm install -g yarn`)
- **Python** 3.x (required by `node-gyp` for native modules)
- **Git**

---

## 1. Clone and Install Dependencies

```bash
git clone <repo-url> blackbox-cli
cd blackbox-cli

# Install root dependencies (dev tools, webpack, electron, etc.)
yarn install --ignore-engines

# Install app runtime dependencies (includes @blackbox_ai/blackbox-cli)
cd app
yarn install --ignore-engines --ignore-scripts
cd ..
```

> **Note:** `--ignore-scripts` is used for the app directory because `node-pty`
> must be compiled against Electron's Node headers (not the system Node).
> This is handled automatically by `electron-builder install-app-deps` during packaging.

---

## 2. Build the Production Bundle

```bash
# Webpack (compiles 3 bundles: main process, renderer, CLI)
NODE_ENV=production npx webpack

# TypeScript compilation
npx tsc -b -v

# Minify renderer bundle
BABEL_ENV=production npx babel target/renderer/bundle.js \
  --out-file target/renderer/bundle.js --no-comments --minified
```

Or use the single build command (combines all three steps):

```bash
yarn run build
```

---

## 3. Copy App Dependencies to Target

The `target/` directory is what electron-builder packages. It needs `node_modules/`:

```bash
# Remove stale target node_modules if they exist
rm -rf target/node_modules

# Copy app dependencies (includes @blackbox_ai/blackbox-cli and all its deps)
cp -R app/node_modules target/node_modules

# Copy renderer external dependencies from root node_modules
for pkg in xterm xterm-addon-fit xterm-addon-web-links xterm-addon-webgl xterm-addon-canvas \
  xterm-addon-search xterm-addon-image xterm-addon-unicode11 react-redux redux redux-thunk \
  reselect seamless-immutable mousetrap php-escape-shell plist columnify args stylis \
  @babel/runtime hoist-non-react-statics use-sync-external-store @types/hoist-non-react-statics wcwidth; do
  if [ -d "node_modules/$pkg" ] && [ ! -d "target/node_modules/$pkg" ]; then
    mkdir -p "target/node_modules/$(dirname $pkg)"
    cp -R "node_modules/$pkg" "target/node_modules/$pkg"
  fi
done

# Fix React version conflict: ink-gradient and ink-link must resolve React 19
# from the CLI's node_modules, not the hoisted React 18 used by the Electron renderer
CLI_NM=target/node_modules/@blackbox_ai/blackbox-cli/node_modules
for pkg in ink-gradient ink-link; do
  if [ -d "target/node_modules/$pkg" ] && [ ! -d "$CLI_NM/$pkg" ]; then
    cp -R "target/node_modules/$pkg" "$CLI_NM/$pkg"
  fi
done
```

---

## 4. Rebuild Native Modules for Electron

```bash
npx electron-rebuild -f -o node-pty -m target
```

This recompiles `node-pty` against Electron 22's Node headers so it works inside the packaged app.

---

## 5. Skip Code Signing (Optional)

If you don't have code signing certificates, disable auto-discovery:

```bash
export CSC_IDENTITY_AUTO_DISCOVERY=false
```

---

## macOS Installer (.dmg)

### Requirements

- macOS 10.15+ (building must happen on a Mac)
- Xcode Command Line Tools (`xcode-select --install`)

### Build

```bash
export CSC_IDENTITY_AUTO_DISCOVERY=false
npx electron-builder --mac --config electron-builder.json
```

### Output

```
dist/Blackbox CLI-<version>-mac-arm64.dmg    # Apple Silicon
dist/Blackbox CLI-<version>-mac-x64.dmg      # Intel
dist/Blackbox CLI-<version>-mac-arm64.zip    # Apple Silicon (zip)
dist/Blackbox CLI-<version>-mac-x64.zip      # Intel (zip)
```

### Single Architecture Build

To build only for the current machine's architecture (faster):

```bash
# Apple Silicon only
npx electron-builder --mac --arm64 --config electron-builder.json

# Intel only
npx electron-builder --mac --x64 --config electron-builder.json
```

### Installing the DMG

1. Open the `.dmg` file
2. Drag **Blackbox CLI** to the **Applications** folder
3. On first launch, macOS may block unsigned apps. Fix with:
   ```bash
   xattr -cr "/Applications/Blackbox CLI.app"
   ```
   Or right-click the app and select **Open**.

### Code Signing and Notarization (Production)

For production distribution, set these environment variables before building:

```bash
export CSC_LINK=/path/to/certificate.p12
export CSC_KEY_PASSWORD=your-certificate-password
export APPLE_ID=your@apple.id
export APPLE_PASSWORD=your-app-specific-password
```

The `bin/notarize.js` script will automatically notarize the app after signing.

---

## Linux Installer (.deb, .AppImage, .rpm, .snap, .pacman)

### Requirements

- Ubuntu 18.04+ or equivalent (for building `.deb`)
- `dpkg`, `fakeroot` (for `.deb` — usually pre-installed on Debian/Ubuntu)
- `rpm-build` (for `.rpm` — `sudo apt install rpm` or `sudo dnf install rpm-build`)
- `snapcraft` (for `.snap` — `sudo snap install snapcraft --classic`)

### Build All Linux Formats

```bash
export CSC_IDENTITY_AUTO_DISCOVERY=false
npx electron-builder --linux --config electron-builder.json
```

### Build Specific Formats

```bash
# .deb only (Debian/Ubuntu)
npx electron-builder --linux deb --config electron-builder.json

# AppImage only (universal Linux)
npx electron-builder --linux AppImage --config electron-builder.json

# .rpm only (Fedora/RHEL)
npx electron-builder --linux rpm --config electron-builder.json

# .snap only (Snap Store)
npx electron-builder --linux snap --config electron-builder.json

# .pacman only (Arch Linux)
npx electron-builder --linux pacman --config electron-builder.json
```

### Output

```
dist/Blackbox CLI-<version>-amd64.deb
dist/Blackbox CLI-<version>.AppImage
dist/Blackbox CLI-<version>.x86_64.rpm
dist/Blackbox CLI-<version>-amd64.snap
dist/Blackbox CLI-<version>.pacman
```

### Installing

```bash
# Debian/Ubuntu (.deb)
sudo dpkg -i "dist/Blackbox CLI-<version>-amd64.deb"
sudo apt-get install -f   # fix any missing dependencies

# Fedora/RHEL (.rpm)
sudo rpm -i "dist/Blackbox CLI-<version>.x86_64.rpm"

# AppImage (no install needed)
chmod +x "dist/Blackbox CLI-<version>.AppImage"
./"dist/Blackbox CLI-<version>.AppImage"

# Snap
sudo snap install "dist/Blackbox CLI-<version>-amd64.snap" --classic --dangerous

# Arch Linux (.pacman)
sudo pacman -U "dist/Blackbox CLI-<version>.pacman"
```

---

## Windows Installer (.exe via NSIS)

### Requirements

- Windows 10+ (or cross-compile from macOS/Linux using Wine — not recommended)
- Visual Studio Build Tools with "Desktop development with C++" workload
  ```powershell
  # Or install via npm
  npm install -g windows-build-tools
  ```

### Build

```powershell
set CSC_IDENTITY_AUTO_DISCOVERY=false
npx electron-builder --win --config electron-builder.json
```

### Build Specific Architecture

```powershell
# x64 only
npx electron-builder --win --x64 --config electron-builder.json

# ARM64 only
npx electron-builder --win --arm64 --config electron-builder.json
```

### Output

```
dist/Blackbox CLI-<version>-x64.exe      # 64-bit installer
dist/Blackbox CLI-<version>-arm64.exe    # ARM64 installer
```

### Installer Behavior

The NSIS installer:
- Installs per-user (no admin required by default)
- Allows the user to choose the installation directory
- Adds "Open Blackbox CLI here" to the Windows Explorer context menu
- Registers the app in the system PATH

### Code Signing (Production)

For production distribution on Windows:

```powershell
set CSC_LINK=path\to\certificate.pfx
set CSC_KEY_PASSWORD=your-certificate-password
```

---

## Quick Reference: One-Command Builds

These combine steps 2-5 assuming dependencies are already installed. Use the `scripts/copy-deps.sh` helper or run manually:

```bash
# macOS (both architectures)
yarn run build && rm -rf target/node_modules && cp -R app/node_modules target/node_modules && bash scripts/copy-deps.sh && npx electron-rebuild -f -o node-pty -m target && CSC_IDENTITY_AUTO_DISCOVERY=false npx electron-builder --mac --config electron-builder.json

# Linux (all formats)
yarn run build && rm -rf target/node_modules && cp -R app/node_modules target/node_modules && bash scripts/copy-deps.sh && npx electron-rebuild -f -o node-pty -m target && CSC_IDENTITY_AUTO_DISCOVERY=false npx electron-builder --linux --config electron-builder.json

# Windows
yarn run build && rmdir /s /q target\node_modules && xcopy /E /I app\node_modules target\node_modules && bash scripts/copy-deps.sh && npx electron-rebuild -f -o node-pty -m target && set CSC_IDENTITY_AUTO_DISCOVERY=false && npx electron-builder --win --config electron-builder.json
```

---

## Troubleshooting

### `node-pty` fails to compile

- Ensure you have Python 3.x and C++ build tools installed
- On macOS: `xcode-select --install`
- On Linux: `sudo apt install build-essential python3`
- On Windows: Install Visual Studio Build Tools with C++ workload
- Make sure `electron-rebuild` runs after copying node_modules to target

### DMG is blocked on macOS ("app is damaged")

The app is not code-signed. Remove the quarantine attribute:

```bash
xattr -cr "/Applications/Blackbox CLI.app"
```

### AppImage won't launch on Linux

Make it executable first:

```bash
chmod +x "Blackbox CLI-<version>.AppImage"
```

If FUSE is not available, extract and run:

```bash
./"Blackbox CLI-<version>.AppImage" --appimage-extract
./squashfs-root/AppRun
```

### Windows SmartScreen warning

The installer is not code-signed. Click "More info" then "Run anyway".

### Build hangs or runs out of memory

Limit to a single architecture to reduce memory usage:

```bash
npx electron-builder --mac --arm64 --config electron-builder.json
```

### `@blackbox_ai/blackbox-cli` not found at runtime

Ensure `target/node_modules/@blackbox_ai/blackbox-cli/dist/index.js` exists.
If not, re-run the copy step:

```bash
rm -rf target/node_modules
cp -R app/node_modules target/node_modules
```
