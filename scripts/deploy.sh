
#!/bin/bash
set -e

# Install Flutter in a writable directory
FLUTTER_DIR="$HOME/flutter"

if [ ! -d "$FLUTTER_DIR" ]; then
  git clone https://github.com/flutter/flutter.git \
    --depth 1 \
    -b stable \
    "$FLUTTER_DIR"
fi

# Add Flutter to PATH
export PATH="$FLUTTER_DIR/bin:$PATH"

# Enable Flutter Web
flutter config --enable-web

# Verify installation
flutter --version

# Install dependencies
flutter pub get

# Build Flutter Web
flutter build web --release

# Deploy to Cloudflare Workers
npx wrangler deploy
