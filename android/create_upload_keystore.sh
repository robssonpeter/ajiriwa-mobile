#!/usr/bin/env bash
# Creates the Ajiriwa upload keystore and android/key.properties. Run it yourself, in your own
# terminal, once. The passwords are typed here and go to nobody else: not into the repo, not
# into a chat, not onto a command line.
#
#   cd android && ./create_upload_keystore.sh
#
# Afterwards BACK THE KEYSTORE AND BOTH PASSWORDS UP (a password manager, plus an offline copy).
# If the keystore is lost you can ask Google Play to reset the upload key, but it takes days.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STORE="${AJIRIWA_KEYSTORE:-$HOME/ajiriwa-keys/ajiriwa-upload.jks}"
PROPS="${AJIRIWA_KEY_PROPERTIES:-$HERE/key.properties}"
ALIAS="upload"

if [ -e "$STORE" ]; then
  echo "A keystore already exists at $STORE. Not touching it." >&2
  exit 1
fi
if [ -e "$PROPS" ]; then
  echo "$PROPS already exists. Not touching it." >&2
  exit 1
fi
command -v keytool >/dev/null || { echo "keytool (part of the JDK) was not found." >&2; exit 1; }

if [ -n "${AJIRIWA_STORE_PASSWORD:-}" ]; then
  STORE_PW="$AJIRIWA_STORE_PASSWORD"            # non-interactive use (tests, CI)
else
  read -r -s -p "Choose a keystore password (8+ characters): " STORE_PW; echo
  read -r -s -p "Type it again: " STORE_PW2; echo
  [ "$STORE_PW" = "$STORE_PW2" ] || { echo "The passwords differ." >&2; exit 1; }
fi
[ "${#STORE_PW}" -ge 8 ] || { echo "Use at least 8 characters." >&2; exit 1; }
KEY_PW="$STORE_PW"   # one password for both; PKCS12 keystores use the same one anyway

mkdir -p "$(dirname "$STORE")"
chmod 700 "$(dirname "$STORE")"

export AJIRIWA_STOREPASS="$STORE_PW" AJIRIWA_KEYPASS="$KEY_PW"
keytool -genkeypair -v \
  -keystore "$STORE" -storetype PKCS12 \
  -alias "$ALIAS" -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=Ajiriwa, O=Ajiriwa, C=TZ" \
  -storepass:env AJIRIWA_STOREPASS -keypass:env AJIRIWA_KEYPASS >/dev/null
chmod 600 "$STORE"

umask 077
cat > "$PROPS" <<PROPS_EOF
storePassword=$STORE_PW
keyPassword=$KEY_PW
keyAlias=$ALIAS
storeFile=$STORE
PROPS_EOF

echo
echo "Created:"
echo "  keystore        $STORE"
echo "  key.properties  $PROPS   (ignored by git)"
echo
echo "Certificate fingerprints (public, safe to share). Add the SHA-1 to Google Cloud as an Android"
echo "OAuth client for net.ajiriwa.app:"
keytool -list -v -keystore "$STORE" -alias "$ALIAS" -storepass:env AJIRIWA_STOREPASS 2>/dev/null | grep -E "SHA1|SHA256"
echo
echo "Now back up $STORE and the password."
