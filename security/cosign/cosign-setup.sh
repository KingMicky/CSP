#!/bin/bash

set -euo pipefail

echo "Setting up Cosign for container signing..."

COSIGN_VERSION="v2.2.3"
COSIGN_BINARY="cosign-linux-amd64"

if ! command -v cosign &> /dev/null; then
    echo "Installing Cosign..."
    curl -O -L "https://github.com/sigstore/cosign/releases/download/${COSIGN_VERSION}/${COSIGN_BINARY}"
    sudo mv ${COSIGN_BINARY} /usr/local/bin/cosign
    sudo chmod +x /usr/local/bin/cosign
else
    echo "Cosign is already installed"
fi

echo "Initializing Cosign..."
cosign version

echo "Generating key pair for signing..."
if [ ! -f cosign.key ] && [ ! -f cosign.pub ]; then
    cosign generate-key-pair
    echo "Key pair generated. Please securely store cosign.key"
else
    echo "Key pair already exists"
fi

echo "Setting up AWS KMS integration..."
if [ -n "${AWS_REGION:-}" ] && [ -n "${AWS_KMS_KEY_ARN:-}" ]; then
    echo "Configuring AWS KMS for key management..."
    export COSIGN_EXPERIMENTAL=1
else
    echo "AWS KMS not configured. Using local keys."
fi

echo "Cosign setup complete!"
echo ""
echo "Usage examples:"
echo "  Sign an image: cosign sign <image>"
echo "  Verify signature: cosign verify <image>"
echo "  Generate key pair: cosign generate-key-pair"
echo "  List signatures: cosign triangulate <image>"
