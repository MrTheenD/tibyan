#!/bin/sh
# Adds the iOS-type OAuth client of Google (for Google Drive sync on Apple)
# to ios/Runner/Info.plist and macos/Runner/Info.plist as the reversed
# client-id URL scheme Google's sign-in sheet returns to:
#   com.googleusercontent.apps.<id without .apps.googleusercontent.com>
# The client id itself is passed to GoogleSignIn in Dart
# (TIBYAN_GOOGLE_IOS_CLIENT_ID), so only the URL scheme lives in the plists.
#
#   tools/apple/set_google_client.sh 1234567890-abcdef.apps.googleusercontent.com
#
# Client IDs are public identifiers, not secrets. Re-running replaces the
# old value.
set -e
id="$1"
[ -n "$id" ] || { echo "usage: $0 <iOS OAuth client id>" >&2; exit 2; }
case "$id" in
  *.apps.googleusercontent.com)
    rev="com.googleusercontent.apps.${id%.apps.googleusercontent.com}" ;;
  *) echo "not a Google OAuth client id: $id" >&2; exit 2 ;;
esac
root="$(cd "$(dirname "$0")/../.." && pwd)"
pb=/usr/libexec/PlistBuddy
for plist in "$root/ios/Runner/Info.plist" "$root/macos/Runner/Info.plist"; do
  "$pb" -c "Delete :GIDClientID" "$plist" 2>/dev/null || true
  "$pb" -c "Add :GIDClientID string $id" "$plist"
  # Remove any earlier Google scheme dict, keeping the app's own (tibyan).
  i=0
  while true; do
    s="$("$pb" -c "Print :CFBundleURLTypes:$i:CFBundleURLSchemes:0" "$plist" 2>/dev/null || true)"
    [ -n "$s" ] || break
    case "$s" in
      com.googleusercontent.apps.*)
        "$pb" -c "Delete :CFBundleURLTypes:$i" "$plist" ;;
      *) i=$((i + 1)) ;;
    esac
  done
  n="$("$pb" -c "Print :CFBundleURLTypes" "$plist" 2>/dev/null | grep -c 'Dict' || true)"
  "$pb" -c "Add :CFBundleURLTypes:$n dict" "$plist"
  "$pb" -c "Add :CFBundleURLTypes:$n:CFBundleTypeRole string Editor" "$plist"
  "$pb" -c "Add :CFBundleURLTypes:$n:CFBundleURLSchemes array" "$plist"
  "$pb" -c "Add :CFBundleURLTypes:$n:CFBundleURLSchemes:0 string $rev" "$plist"
  echo "updated $plist: $id ($rev)"
done
