# Releasing the Android app

## 0. Flutter version

Google Play requires Play Billing Library 8+, which needs `in_app_purchase_android` 0.5.0 and so
**Flutter 3.38+**. Ajiriwa builds with a separate SDK so other projects on this Mac keep theirs:

```
~/development/flutter-3.38/bin/flutter build appbundle --release --dart-define=DISTRIBUTION=store
```

(`~/development/flutter` stays on 3.35 for the other apps.) Raise the build number in
`pubspec.yaml` (`version: x.y.z+N`) for every upload: Play refuses a number it has already seen.

## 1. Create the upload key (once)

In your own terminal:

```
cd android
./create_upload_keystore.sh
```

It asks for a password, creates `~/ajiriwa-keys/ajiriwa-upload.jks` and `android/key.properties`
(both ignored by git), and prints the key's **SHA-1** and SHA-256 fingerprints (public).

**Back up the `.jks` file and its password** (a password manager, plus an offline copy). Nobody can
recreate them. If they are lost, Google Play can reset the upload key, but it takes days.

A release build refuses to run without `android/key.properties`, so a debug-signed app can never be
built for the store by accident.

## 2. Build and upload

Each upload needs a higher build number: bump the part after `+` in `pubspec.yaml`
(`version: 1.0.0+2`).

```
flutter build appbundle --release      # build/app/outputs/bundle/release/app-release.aab
```

Upload the `.aab` in Play Console. Keep **Play App Signing** on (the default): Google holds the key
that signs what people download; your key above only proves the upload is yours.

## 3. Tell Google Sign-In about each signing key

Google Sign-In checks the app's signing certificate. Add one **Android OAuth client** for
`net.ajiriwa.app` per SHA-1, in Google Cloud Console → Credentials (project `ajiriwa-push-notifications`):

| Key | SHA-1 from | Used by |
|---|---|---|
| Debug | `2E:43:77:01:04:4E:EA:85:8D:87:25:2D:01:B1:19:55:D1:92:E7:0C` (already added) | builds from your machine in debug |
| Upload | the script's output | release APKs you install yourself |
| Play app signing | Play Console → Test and release → App integrity → App signing | what people install from the store |

No code or server change is needed for any of them. Missing the Play app signing SHA-1 is the usual
reason Google Sign-In works in testing and fails in the store.

Also publish the OAuth consent screen ("In production"), or only listed test users can sign in.

## Which build is which (this decides whether people can pay in the app)

The app asks the server how people may pay (`GET /api/v1/app-config`), but a **release build is a
"store build" by default and never sells anything**: no prices, no purchase buttons, no links. Google
Play and the App Store do not allow selling digital features by outside payment methods, so this is
the safe default; a locked feature then only shows "isn't switched on for your account".

| You are building | Command | Payments in the app |
|---|---|---|
| For Google Play (the bundle you upload) | `flutter build appbundle --release` | Never (store build) |
| An APK you hand out yourself, to test M-Pesa/card payments or to install directly | `flutter build apk --release --dart-define=DISTRIBUTION=direct` | Whatever the server's payment mode says |
| Debug builds from your machine | `flutter run` / `flutter build apk --debug` | Same as direct |

If a phone shows "isn't switched on for your account" where it used to offer "pay once or get a plan",
it has a store build: install a direct one.

## 4. Check a release build before uploading

```
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

and try Google sign-in. Check the certificate with
`apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk`: its SHA-1 must be
the upload key's, not the debug key's.
