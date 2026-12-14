
import { initializeApp } from "https://www.gstatic.com/firebasejs/12.6.0/firebase-app.js";

import {
  getAuth,
  signInWithEmailAndPassword
} from "https://www.gstatic.com/firebasejs/12.6.0/firebase-auth.js";

const firebaseConfig = window.RESOLVEHUB_CONFIG.FIREBASE_CONFIG;

const app = initializeApp(firebaseConfig);

export const auth = getAuth(app);

window.resolveHubFirebaseReady = true;

console.log("ResolveHub Firebase initialized successfully");

export async function testFirebaseLogin(email, password) {
  const result = await signInWithEmailAndPassword(
    auth,
    email,
    password
  );

  const token = await result.user.getIdToken();

  console.log("Firebase sign-in successful!");
  console.log("User UID:", result.user.uid);
  console.log("ID token generated:", Boolean(token));

  return result.user;
}
