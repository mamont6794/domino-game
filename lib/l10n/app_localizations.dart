import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

import 'app_localizations_en.dart';
import 'app_localizations_uk.dart';

/// App localization class providing access to translated strings.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = locale;

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = [
    Locale('uk'),
    Locale('en'),
  ];

  // Game
  String get appTitle;
  String get newGame;
  String get singlePlayer;
  String get multiplayer;
  String get profile;
  String get leaderboard;
  String get settings;
  String get myGames;

  // Auth
  String get signIn;
  String get signUp;
  String get signOut;
  String get email;
  String get password;
  String get confirmPassword;
  String get displayName;
  String get forgotPassword;
  String get signInWithGoogle;
  String get noAccount;
  String get alreadyHaveAccount;
  String get register;
  String get sendResetEmail;

  // Game screen
  String get yourTurn;
  String get yourTiles;
  String get boneyard;
  String get drawTile;
  String get passTurn;
  String get placeTileAtStart;
  String get placeTileAtEnd;
  String get whereToPlace;
  String get exitGame;
  String get exitGameConfirm;
  String get stay;
  String get exit;

  // Results
  String get victory;
  String get defeat;
  String get winner;
  String get results;
  String get gameStats;
  String get moves;
  String get duration;
  String get round;
  String get shareResult;
  String get home;
  String get playAgain;

  // Profile
  String get statistics;
  String get achievements;
  String get friends;
  String get totalGames;
  String get wins;
  String get losses;
  String get winRate;
  String get averageScore;
  String get bestStreak;
  String get rating;
  String get addFriend;
  String get removeFriend;
  String get editProfile;
  String get save;
  String get cancel;

  // Settings
  String get sound;
  String get notifications;
  String get vibration;
  String get language;
  String get account;
  String get changePassword;
  String get deleteAccount;
  String get about;
  String get version;
  String get privacyPolicy;

  // Difficulty
  String get easy;
  String get medium;
  String get hard;
  String get aiDifficulty;
  String get aiCount;

  // Multiplayer
  String get createGame;
  String get joinGame;
  String get waitingForOpponent;
  String get inviteCode;
  String get joinByCode;

  // Errors
  String get errorGeneral;
  String get errorNetwork;
  String get errorInvalidEmail;
  String get errorWeakPassword;
  String get errorWrongPassword;
  String get errorUserNotFound;
  String get errorEmailInUse;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(
      lookupAppLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      ['uk', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'uk':
      return AppLocalizationsUk();
    case 'en':
      return AppLocalizationsEn();
    default:
      return AppLocalizationsUk();
  }
}
