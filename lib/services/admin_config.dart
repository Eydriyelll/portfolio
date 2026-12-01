// Public configuration only. Never place a password or private key here.
// Copy your administrator's UID from Firebase Authentication > Users.
// The UID must also match the administrator UID in deployed Firestore rules.
const adminUid = String.fromEnvironment(
  'PORTFOLIO_ADMIN_UID',
  defaultValue:
      'ixCjOSHtJYazTrU9EKGnmwTWLuD3', // Paste the Firebase administrator UID between these quotes.
);

// This address is intentionally prefilled on the public admin login screen.
const adminEmail = 'araos.adriel06@gmail.com';
