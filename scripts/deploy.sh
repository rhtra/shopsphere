
#!/bin/bash
set -e

# Install Flutter SDK
git clone https://github.com/flutter/flutter.git \
  --depth 1 \
  -b stable \
  /opt/flutter

export PATH="/opt/flutter/bin:$PATH"

# Verify Flutter
flutter --version

# Build application
flutter pub get
flutter build web --release

# Deploy to Cloudflare Workers
npx wrangler deploy
