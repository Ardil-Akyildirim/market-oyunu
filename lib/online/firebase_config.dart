/// Firebase project values (see FIREBASE_SETUP.md).
/// Firebase Console -> Project settings -> General:
///   projectId  = "Project ID"
///   apiKey     = "Web API Key"
class FirebaseConfig {
  static const String apiKey = 'AIzaSyCrZ3E4e4jxaiaMKK7Zdb1wkbZqgeYPDSw';
  static const String projectId = 'village-market-11439';
  static bool get isConfigured => !apiKey.startsWith('PASTE') && !projectId.startsWith('PASTE');
}
