const functions = require("firebase-functions");
const admin = require("firebase-admin");
const stripe = require("stripe")(process.env.STRIPE_SECRET_KEY);

admin.initializeApp();
const db = admin.firestore();

// Secret from the Stripe Dashboard for webhook verification
const endpointSecret = process.env.STRIPE_WEBHOOK_SECRET;

exports.stripeWebhook = functions.https.onRequest(async (req, res) => {
  const sig = req.headers["stripe-signature"];
  let event;

  try {
    // Verify the webhook signature to ensure it actually came from Stripe
    event = stripe.webhooks.constructEvent(req.rawBody, sig, endpointSecret);
  } catch (err) {
    console.error(`Webhook Error: ${err.message}`);
    return res.status(400).send(`Webhook Error: ${err.message}`);
  }

  // Handle the event
  switch (event.type) {
    case "identity.verification_session.verified":
      const verifiedSession = event.data.object;
      const uid = verifiedSession.metadata.firebase_uid;

      if (uid) {
        // Pull the verified legal name out of the Identity session's
        // extracted document data (requires `expand: ["verified_outputs"]`
        // when the app creates the VerificationSession, or a follow-up
        // stripe.identity.verificationSessions.retrieve() call here).
        const verifiedOutputs = verifiedSession.verified_outputs || {};
        const fullName = [verifiedOutputs.first_name, verifiedOutputs.last_name]
          .filter(Boolean)
          .join(" ");

        // Universal KYC: Update the PUBLIC user doc.
        // This instantly unlocks posting/messaging via our Security Rules.
        await db.collection("users").doc(uid).update({
          kycVerified: true,
          kycVerifiedAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        // Write the real legal name into the PROTECTED subdocument.
        // This is never public — firestore.rules only lets it be read by
        // the owner, or by someone who has an active chat with this uid.
        if (fullName) {
          await db.collection("users").doc(uid)
            .collection("private").doc("profile")
            .set({ legalName: fullName }, { merge: true });
        }

        console.log(`Successfully verified KYC for UID: ${uid}`);
      }
      break;

    case "checkout.session.completed":
      const checkoutSession = event.data.object;
      const businessUid = checkoutSession.metadata.firebase_uid;
      const postCreditsPurchased = parseInt(checkoutSession.metadata.credits || "0", 10);
      
      if (businessUid && postCreditsPurchased > 0) {
        // Microtransaction: Add extra posts to their allowance
        await db.collection("users").doc(businessUid).update({
          extraPostsRemaining: admin.firestore.FieldValue.increment(postCreditsPurchased),
        });
        console.log(`Added ${postCreditsPurchased} posts to Business UID: ${businessUid}`);
      }
      break;
      
    default:
      console.log(`Unhandled event type ${event.type}`);
  }

  // Return a 200 response to acknowledge receipt of the event
  res.send();
});

exports.createPaymentIntent = functions.https.onCall(async (data, context) => {
  // Check if user is authenticated
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "User must be authenticated to create a payment intent."
    );
  }

  const { amount, currency } = data;

  if (!amount || typeof amount !== "number") {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Amount must be provided and must be a number."
    );
  }

  try {
    const paymentIntent = await stripe.paymentIntents.create({
      amount: amount,
      currency: currency || "usd",
      metadata: {
        firebase_uid: context.auth.uid,
      },
    });

    return {
      clientSecret: paymentIntent.client_secret,
    };
  } catch (error) {
    console.error("Error creating payment intent:", error);
    throw new functions.https.HttpsError(
      "internal",
      "Unable to create payment intent.",
      error.message
    );
  }
});
