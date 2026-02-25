#!/usr/bin/env bash
# Copy renderer external dependencies from root node_modules into target/node_modules.
# Also fix the React 18/19 version conflict for the Blackbox CLI child process.
set -e

RENDERER_DEPS=(
  xterm xterm-addon-fit xterm-addon-web-links xterm-addon-webgl xterm-addon-canvas
  xterm-addon-search xterm-addon-image xterm-addon-unicode11 react-redux redux redux-thunk
  reselect seamless-immutable mousetrap php-escape-shell plist columnify args stylis
  @babel/runtime hoist-non-react-statics use-sync-external-store @types/hoist-non-react-statics wcwidth
)

for pkg in "${RENDERER_DEPS[@]}"; do
  if [ -d "node_modules/$pkg" ] && [ ! -d "target/node_modules/$pkg" ]; then
    mkdir -p "target/node_modules/$(dirname "$pkg")"
    cp -R "node_modules/$pkg" "target/node_modules/$pkg"
    echo "Copied renderer dep: $pkg"
  fi
done

# Fix React version conflict: ink-gradient and ink-link are hoisted to
# target/node_modules/ where they resolve React 18 (Electron renderer).
# The Blackbox CLI uses React 19 via ink. Copy these into the CLI's own
# node_modules so they resolve React 19 instead.
CLI_NM="target/node_modules/@blackbox_ai/blackbox-cli/node_modules"
for pkg in ink-gradient ink-link; do
  if [ -d "target/node_modules/$pkg" ] && [ ! -d "$CLI_NM/$pkg" ]; then
    cp -R "target/node_modules/$pkg" "$CLI_NM/$pkg"
    echo "Nested CLI dep: $pkg"
  fi
done

echo "Done copying dependencies."
