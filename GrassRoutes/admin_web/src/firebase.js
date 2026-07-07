import { initializeApp } from "firebase/app";
import { getFirestore } from "firebase/firestore";
import { getAuth } from "firebase/auth";

const firebaseConfig = {
  apiKey: "AIzaSyC3gF6TrYGrM0C70icw5_Agz-3cc3_FsM8",
  authDomain: "grassroutes-c72a6.firebaseapp.com",
  projectId: "grassroutes-c72a6",
  storageBucket: "grassroutes-c72a6.firebasestorage.app",
  messagingSenderId: "452820338291",
  appId: "1:452820338291:web:a74f896d4c9ca47a730c06",
  measurementId: "G-7DZG4JVBLV"
};

const app = initializeApp(firebaseConfig);
export const db = getFirestore(app);
export const auth = getAuth(app);
