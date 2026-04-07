/// App-wide constants used across the application.
class AppConstants {
  // Domino tile dimensions
  static const double tileWidth = 48.0;
  static const double tileHeight = 96.0;
  static const double tilePipSize = 8.0;

  // Board
  static const double boardPadding = 16.0;

  // Animation durations
  static const int shortAnimMs = 200;
  static const int mediumAnimMs = 400;
  static const int longAnimMs = 600;

  // Game
  static const int defaultHandSize = 7;
  static const int maxBoneyard = 14;
  static const int ratingChangeWin = 25;
  static const int ratingChangeLoss = -15;
  static const int ratingChangeDraw = 5;

  // Firestore
  static const int pageSize = 20;

  // Invite code length
  static const int inviteCodeLength = 6;

  // Online game timeout (seconds)
  static const int onlineGameTimeoutSeconds = 30;
}
