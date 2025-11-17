Cloud Function: send/generate email verification link

This folder contains a Firebase Cloud Function that generates an email verification link using the Firebase Admin SDK and (optionally) sends it via SendGrid for improved deliverability.

Files
- index.js: callable function `generateEmailVerificationLink` that returns the link or sends the email via SendGrid.
- package.json: function dependencies.

Setup
1. Install dependencies and test locally (optional):
   - In the `functions/` folder run:
     npm install

2. Configure SendGrid (optional but recommended for production delivery):
   - Create a SendGrid API key.
   - Set functions config values with the Firebase CLI (in project root):
     firebase functions:config:set sendgrid.key="YOUR_SENDGRID_API_KEY" sendgrid.from="noreply@yourdomain.com"

   - Alternatively you can set environment variables in your CI/CD.

3. Deploy the function:
   firebase deploy --only functions

Security & usage
- The callable function verifies that the caller is authenticated and that the caller's email matches the requested email. This avoids allowing anonymous callers to send arbitrary emails.

Client-side (Flutter) example
- Add the Flutter functions package to your `pubspec.yaml` (re-add if removed):
  dependencies:
    firebase_core: ^2.0.0
    firebase_auth: ^4.0.0
    firebase_functions: ^4.0.0

- Call the function from Dart:

```dart
import 'package:firebase_functions/firebase_functions.dart';

Future<void> sendServerVerification(String email, {String? continueUrl}) async {
  final functions = FirebaseFunctions.instance;
  final callable = functions.httpsCallable('generateEmailVerificationLink');
  final res = await callable.call({
    'email': email,
    'continueUrl': continueUrl ?? 'https://yourapp.example.com/',
  });
  // res.data may contain { ok: true, message } or { link } when SendGrid not configured.
  print('send verification result: ${res.data}');
}
```

Notes
- For best deliverability to institutional domains, configure a sending domain with proper SPF/DKIM for SendGrid and use that as the `from` address.
- If you want the verification link to open the mobile app (deep linking), configure Firebase Dynamic Links and use a dynamic link URL as the `actionCodeSettings.url` when generating the link.
 
Dynamic Links (open the app when the user taps the verification link)
- Create a Dynamic Links domain in the Firebase Console (for example: `https://yourproject.page.link`).
- In the Cloud Function set `actionCodeSettings.url` to the Dynamic Link URL you configured. Example: `https://yourproject.page.link/verify`.
- Configure the Dynamic Link so that it redirects to your app (set the Android/iOS behavior). For mobile apps you can enable "Open the app" and set the package/bundle IDs.
- In the Flutter app you must handle the incoming dynamic link and extract the `oobCode` (the action code) and then call `FirebaseAuth.instance.applyActionCode(oobCode)` to complete the verification. Alternatively, allow the link to open a web handler that finishes the action.

Notes about implementing the client handler:
- Add `firebase_dynamic_links` to `pubspec.yaml` and follow the native setup (AndroidManifest and Info.plist) described in the package docs.
- When the dynamic link opens the app, parse the URL and extract the `oobCode` param and call `FirebaseAuth.instance.applyActionCode(oobCode)`.
- After applying the action code, call `FirebaseAuth.instance.currentUser?.reload()` and check `currentUser?.emailVerified` to confirm verification.
