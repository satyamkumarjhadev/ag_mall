const admin = require("firebase-admin");
const {
  onDocumentCreated,
  onDocumentUpdated,
} = require("firebase-functions/v2/firestore");

admin.initializeApp();

// ── Sure Wholesaler project functions ──────────────────────
Object.assign(exports, require("./eco_index"));

const db = admin.firestore();
 