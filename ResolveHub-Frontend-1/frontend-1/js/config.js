const isLocal = ["localhost", "127.0.0.1"].includes(
  window.location.hostname
);

window.RESOLVEHUB_CONFIG = {
  // Local backend during development, deployed backend in production
  API_BASE_URL: isLocal
    ? "http://localhost:5000"
    : "https://your-deployed-backend.com",

  FIREBASE_CONFIG: {
    apiKey: "AIzaSyBOVW5q48JzCEZ6IRWYBoCg_eSe7SArpCc",
    authDomain: "resolvehub-cfc48.firebaseapp.com",
    projectId: "resolvehub-cfc48",
    storageBucket: "resolvehub-cfc48.firebasestorage.app",
    messagingSenderId: "441934048251",
    appId: "1:441934048251:web:91ed2e1e12bc6006f9795e",
  }
};

// Warn if Firebase configuration is incomplete
Object.entries(window.RESOLVEHUB_CONFIG.FIREBASE_CONFIG).forEach(
  ([key, value]) => {
    if (!value || String(value).startsWith("YOUR_ACTUAL_")) {
      console.warn(`RESOLVEHUB_CONFIG: Firebase "${key}" is not set.`);
    }
  }
);
