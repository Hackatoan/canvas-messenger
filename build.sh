#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# Load environment variables from .env.local or .env
if [[ -f .env.local ]]; then
    set -a
    source .env.local
    set +a
elif [[ -f .env ]]; then
    set -a
    source .env
    set +a
fi

SRC_FILES=(
    background.js
    content.js
    token-setup.js
    call.html
    call.js
    styles/messenger.js
    styles/messenger.css
    popup/popup.html
    popup/popup.js
    options/options.html
    options/options.js
)

build() {
    local BROWSER=$1
    local MANIFEST=$2
    local OUT="dist/$BROWSER"

    echo "Building $BROWSER…"
    rm -rf "$OUT"
    mkdir -p "$OUT/styles" "$OUT/popup" "$OUT/options"

    for f in "${SRC_FILES[@]}"; do
        if [[ "$f" == "background.js" ]]; then
            # Replace environment variable placeholders
            sed "s|__FIREBASE_API_KEY__|${FIREBASE_API_KEY:-}|g; s|__GOOGLE_CLIENT_ID__|${GOOGLE_CLIENT_ID:-}|g" "$f" > "$OUT/$f"
        else
            cp "$f" "$OUT/$f"
        fi
    done

    cp "$MANIFEST" "$OUT/manifest.json"

    # Zip
    (cd dist && zip -qr "canvas-messenger-$BROWSER.zip" "$BROWSER/")
    echo "  → dist/canvas-messenger-$BROWSER.zip"
}

mkdir -p dist
build firefox manifest.json
build chrome  manifest-chrome.json

echo ""
echo "Done. Zips in dist/"
ls -lh dist/*.zip
