const functions = require('firebase-functions');
const admin = require('firebase-admin');
const sgMail = require('@sendgrid/mail');

admin.initializeApp();

// Read SendGrid config from functions config: `firebase functions:config:set sendgrid.key="..." sendgrid.from="noreply@tudominio.com"`
const SENDGRID_KEY = functions.config().sendgrid && functions.config().sendgrid.key;
const FROM_EMAIL = (functions.config().sendgrid && functions.config().sendgrid.from) || 'noreply@example.com';
if (SENDGRID_KEY) {
  sgMail.setApiKey(SENDGRID_KEY);
} else {
  console.warn('SendGrid API key not configured. Set it with `firebase functions:config:set sendgrid.key="..."`');
}

// Callable function to generate an email verification link for the authenticated user.
// Security: must be called by an authenticated user; we verify the caller uid matches the
// email requested and that the email domain is allowed (inacapmail/inacap).
exports.generateEmailVerificationLink = functions.https.onCall(async (data, context) => {
  const email = data && data.email;
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated to request a verification link.');
  }

  if (!email || typeof email !== 'string') {
    throw new functions.https.HttpsError('invalid-argument', 'Email must be provided.');
  }

  const uid = context.auth.uid;
  let userRecord;
  try {
    userRecord = await admin.auth().getUser(uid);
  } catch (err) {
    throw new functions.https.HttpsError('internal', 'Unable to fetch user record: ' + err.message);
  }

  if (!userRecord.email || userRecord.email.toLowerCase() !== email.toLowerCase()) {
    throw new functions.https.HttpsError('permission-denied', 'Requested email does not match authenticated user.');
  }

  // Allow generating/sending verification links for any domain. The client
  // still must be authenticated and the requested email must match the
  // authenticated user's email to prevent abuse.

  // Action code settings - redirect back to Firebase handler (web) which will complete verification.
  // Adjust url if you use a custom domain or mobile deep link.
  // NOTE: For in-app handling (Dynamic Links) set the `url` to your dynamic link
  // domain (e.g. https://yourproject.page.link/verify). You can also set the
  // DYNAMIC_LINK_URL environment variable in Functions config. The link must
  // be configured in Firebase Dynamic Links to open your app and include the
  // oobCode query param.
  const dynamicLinkUrl = process.env.DYNAMIC_LINK_URL || 'https://dishbudget.page.link/verify';
  const actionCodeSettings = {
    url: dynamicLinkUrl,
    // We want the email action to be handled in the app when possible
    handleCodeInApp: true,
  };

  try {
    const link = await admin.auth().generateEmailVerificationLink(email, actionCodeSettings);

    // If SendGrid is configured, send the email. Otherwise return the link
    // in the response for manual testing (not recommended for production).
    if (SENDGRID_KEY) {
      const msg = {
        to: email,
        from: FROM_EMAIL,
        subject: 'Verifica tu correo en DishBudget',
        html: `
          <p>Hola,</p>
          <p>Haz clic en el siguiente enlace para verificar tu correo en la app:</p>
          <p><a href="${link}">Verificar cuenta</a></p>
          <p>Si no solicitaste esto, ignora este correo.</p>
        `,
      };
      await sgMail.send(msg);
      return { ok: true, message: 'Correo de verificación enviado.' };
    }

    return { ok: true, message: 'Link generado (debug mode)', link };
  } catch (err) {
    throw new functions.https.HttpsError('internal', 'Error generating verification link: ' + err.message);
  }
});

// HTTP endpoint to send a numeric verification code to the user's email.
// Expects Authorization: Bearer <ID_TOKEN> header and JSON body { uid, email }
exports.sendVerificationCode = functions.https.onRequest(async (req, res) => {
  const cors = require('cors')({ origin: true });
  return cors(req, res, async () => {
    try {
      if (req.method !== 'POST') return res.status(405).send({ error: 'Method not allowed' });

      const authHeader = req.get('Authorization') || '';
      const match = authHeader.match(/^Bearer (.+)$/);
      if (!match) return res.status(401).send({ error: 'Missing or invalid Authorization header' });
      const idToken = match[1];

      const decoded = await admin.auth().verifyIdToken(idToken);
      const uid = decoded.uid;

      const { email } = req.body || {};
      if (!email || typeof email !== 'string') return res.status(400).send({ error: 'Email required' });

      // Only allow requesting a code for the authenticated user's email
      const user = await admin.auth().getUser(uid);
      if (!user.email || user.email.toLowerCase() !== email.toLowerCase()) {
        return res.status(403).send({ error: 'Email does not match authenticated user' });
      }

      // Generate 6-digit code
      const code = Math.floor(100000 + Math.random() * 900000).toString();

      // Store in Firestore with 15 minute expiry
      const expiresAt = admin.firestore.Timestamp.fromDate(new Date(Date.now() + 15 * 60 * 1000));
      await admin.firestore().collection('email_verifications').doc(uid).set({ code, email: email.toLowerCase(), expiresAt });

      // Send email via SendGrid if configured, otherwise return code for debug
      if (SENDGRID_KEY) {
        const msg = {
          to: email,
          from: FROM_EMAIL,
          subject: 'Código de verificación — DishBudget',
          html: `<p>Tu código de verificación es: <b>${code}</b></p><p>Caduca en 15 minutos.</p>`,
        };
        await sgMail.send(msg);
        return res.json({ ok: true, message: 'Código enviado por email' });
      }

      // Debug fallback — do not use in production
      return res.json({ ok: true, debugCode: code, message: 'SendGrid no está configurado — este es solo modo debug' });
    } catch (err) {
      console.error('sendVerificationCode error', err);
      return res.status(500).send({ error: err.message });
    }
  });
});

// HTTP endpoint to verify the numeric code. Expects Authorization header and JSON { uid, code }
exports.verifyCode = functions.https.onRequest(async (req, res) => {
  const cors = require('cors')({ origin: true });
  return cors(req, res, async () => {
    try {
      if (req.method !== 'POST') return res.status(405).send({ error: 'Method not allowed' });

      const authHeader = req.get('Authorization') || '';
      const match = authHeader.match(/^Bearer (.+)$/);
      if (!match) return res.status(401).send({ error: 'Missing or invalid Authorization header' });
      const idToken = match[1];

      const decoded = await admin.auth().verifyIdToken(idToken);
      const uid = decoded.uid;

      const { code } = req.body || {};
      if (!code || typeof code !== 'string') return res.status(400).send({ error: 'Code required' });

      const docRef = admin.firestore().collection('email_verifications').doc(uid);
      const snap = await docRef.get();
      if (!snap.exists) return res.status(400).send({ error: 'No code found' });
      const data = snap.data();
      if (!data) return res.status(400).send({ error: 'No data' });

      const now = admin.firestore.Timestamp.now();
      if (data.expiresAt && data.expiresAt.toMillis && data.expiresAt.toMillis() < now.toMillis()) {
        await docRef.delete();
        return res.status(400).send({ error: 'Code expired' });
      }

      if (data.code !== code) return res.status(400).send({ error: 'Invalid code' });

      // Mark user emailVerified = true
      await admin.auth().updateUser(uid, { emailVerified: true });
      await docRef.delete();
      return res.json({ ok: true, message: 'Email verificado' });
    } catch (err) {
      console.error('verifyCode error', err);
      return res.status(500).send({ error: err.message });
    }
  });
});
