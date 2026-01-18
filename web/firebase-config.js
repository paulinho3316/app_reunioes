// web/firebase-config.js
import { initializeApp } from "https://www.gstatic.com/firebasejs/10.7.1/firebase-app.js";
import { getAuth } from "https://www.gstatic.com/firebasejs/10.7.1/firebase-auth.js";
import { getFirestore } from "https://www.gstatic.com/firebasejs/10.7.1/firebase-firestore.js";
import { getStorage } from "https://www.gstatic.com/firebasejs/10.7.1/firebase-storage.js";

const firebaseConfig = {
  apiKey: "AIzaSyAbh2Ipee_hyNSU33s6kCo1UG6xquK9TUY",
  authDomain: "norte-samambaia.firebaseapp.com",
  projectId: "norte-samambaia",
  storageBucket: "norte-samambaia.appspot.com",
  messagingSenderId: "820615980286",
  appId: "1:820615980286:web:3211765e06acac32b2f1af"
};

// Initialize Firebase
const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const firestore = getFirestore(app);
const storage = getStorage(app);

// Export for use in Flutter
window.firebaseApp = app;
window.firebaseAuth = auth;
window.firebaseFirestore = firestore;
window.firebaseStorage = storage;