
importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: "BOJEi9sHOzUaoVALfHw1OYB_i3S0RzpdhzUYhCZEZvDcky7ph82GLoUb4wSt3SGNFlvsPJrLMdpYFi1D6NLesD0",
  authDomain: "library-project-de6a2.firebaseapp.com",
  projectId: "library-project-de6a2",
  storageBucket: "library-project-de6a2.firebasestorage.app",
  messagingSenderId: "33597068302",
  appId: "1:33597068302:web:2bb0fa5008e573135e185f"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage(() => {
  // Keep FCM events in-app only; the foreground Flutter app refreshes via onMessage.
});
