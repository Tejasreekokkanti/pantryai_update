/// Base URL of the PantryAI backend (no trailing slash).
///
/// Override at run time:
///   flutter run --dart-define=API_BASE_URL=https://your-backend.example.com
///
/// Android emulator reaching a backend on your computer: http://10.0.2.2:3000
const String kApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://pantryai-update.vercel.app',
);
