#!/usr/bin/env bash
set -euo pipefail

# ─── Configuration ────────────────────────────────────────────────────────────
KEYSTORE_FILE="${KEYSTORE_FILE:-keystore.p12}"
KEYSTORE_PASSWORD="${KEYSTORE_PASSWORD:-changeit}"

ACCESS_TOKEN_SIGNING_KEY_ENTRY="${ACCESS_TOKEN_SIGNING_KEY_ENTRY:-access-token-signing-key}"
ACCESS_TOKEN_SIGNING_KEY_PASSWORD="${ACCESS_TOKEN_SIGNING_KEY_PASSWORD:-changeit}"

ACCESS_TOKEN_SECRET_KEY_ENTRY="${ACCESS_TOKEN_SECRET_KEY_ENTRY:-access-token-secret-key}"
ACCESS_TOKEN_SECRET_KEY_PASSWORD="${ACCESS_TOKEN_SECRET_KEY_PASSWORD:-changeit}"

# Bouncycastle JAR — override via env if needed
BC_JAR="${BC_JAR:-}"

# ─── Resolve BC provider JAR ──────────────────────────────────────────────────
resolve_bc_jar() {
  if [[ -n "$BC_JAR" && -f "$BC_JAR" ]]; then
    echo "$BC_JAR"
    return
  fi

  # Common install locations
  local candidates=(
    /usr/share/java/bcprov*.jar
    /usr/local/lib/bcprov*.jar
    ~/.m2/repository/org/bouncycastle/bcprov-jdk18on/*/bcprov-jdk18on-*.jar
    ~/.m2/repository/org/bouncycastle/bcprov-jdk15on/*/bcprov-jdk15on-*.jar
  )

  for pattern in "${candidates[@]}"; do
    for f in $pattern; do
      [[ -f "$f" ]] && { echo "$f"; return; }
    done
  done

  echo ""
}

BC_JAR="$(resolve_bc_jar)"

if [[ -z "$BC_JAR" ]]; then
  echo "Error: BouncyCastle provider JAR not found."
  echo "  Set BC_JAR=/path/to/bcprov-jdk18on-<version>.jar or install via Maven/apt."
  exit 1
fi

echo "Using BouncyCastle JAR: $BC_JAR"

# ─── Verify Java version ──────────────────────────────────────────────────────
java_version=$(java -version 2>&1 | awk -F '"' '/version/ {print $2}' | cut -d. -f1)
# Java 9+ reports "11", "17", etc. Java 8 reports "1.8" → cut gives "1"
[[ "$java_version" == "1" ]] && java_version=8
if (( java_version < 8 )); then
  echo "Error: Java 8+ required (detected major version: $java_version)."
  exit 1
fi

KEYTOOL_BC_ARGS=(
  -providerclass org.bouncycastle.jce.provider.BouncyCastleProvider
  -providerpath "$BC_JAR"
  -storetype BCFKS
)

# ─── Safety check ─────────────────────────────────────────────────────────────
if [[ -f "$KEYSTORE_FILE" ]]; then
  echo "Warning: $KEYSTORE_FILE already exists."
  read -r -p "Overwrite? [y/N] " confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }
  rm -f "$KEYSTORE_FILE"
fi

# ─── 1. EC P-521 signing key pair (SHA512withECDSA / JWT) ─────────────────────
echo ""
echo "Generating EC P-521 signing key pair..."

keytool -genkeypair \
  -alias "$ACCESS_TOKEN_SIGNING_KEY_ENTRY" \
  -keyalg EC \
  -groupname secp521r1 \
  -sigalg SHA512withECDSA \
  -keystore "$KEYSTORE_FILE" \
  -storepass "$KEYSTORE_PASSWORD" \
  -keypass "$ACCESS_TOKEN_SIGNING_KEY_PASSWORD" \
  -dname "CN=JWT Signing Key, O=App, C=KH" \
  -validity 3650 \
  "${KEYTOOL_BC_ARGS[@]}"

echo "  ✓ Signing key entry created: $ACCESS_TOKEN_SIGNING_KEY_ENTRY"

# ─── 2. AES-128 secret key ────────────────────────────────────────────────────
#
# keytool -genseckey requires the target keystore to already exist (BCFKS),
# which was created in step 1 above.
#
echo ""
echo "Generating AES-128 secret key..."

keytool -genseckey \
  -alias "$ACCESS_TOKEN_SECRET_KEY_ENTRY" \
  -keyalg AES \
  -keysize 128 \
  -keystore "$KEYSTORE_FILE" \
  -storepass "$KEYSTORE_PASSWORD" \
  -keypass "$ACCESS_TOKEN_SECRET_KEY_PASSWORD" \
  "${KEYTOOL_BC_ARGS[@]}"

echo "  ✓ Secret key entry created: $ACCESS_TOKEN_SECRET_KEY_ENTRY"

# ─── 3. Verify ────────────────────────────────────────────────────────────────
echo ""
echo "Keystore contents:"
keytool -list \
  -keystore "$KEYSTORE_FILE" \
  -storepass "$KEYSTORE_PASSWORD" \
  "${KEYTOOL_BC_ARGS[@]}"

echo ""
echo "Done. Keystore written to: $KEYSTORE_FILE"