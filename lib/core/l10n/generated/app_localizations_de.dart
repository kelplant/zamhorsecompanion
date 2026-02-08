// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Zambia Horse Companion';

  @override
  String get mainMenu => 'Hauptmenu';

  @override
  String get tests => 'Prufungen';

  @override
  String get dressage => 'Dressur';

  @override
  String get eventing => 'Vielseitigkeit';

  @override
  String get settings => 'Einstellungen';

  @override
  String get language => 'Sprache';

  @override
  String get selectLanguage => 'Sprache wahlen';

  @override
  String get testList => 'Prufungsliste';

  @override
  String get movement => 'Bewegung';

  @override
  String movementOf(int current, int total) {
    return 'Bewegung $current von $total';
  }

  @override
  String get points => 'Punkte';

  @override
  String maxPoints(int max) {
    return 'Max: $max';
  }

  @override
  String get directives => 'Anweisungen';

  @override
  String get remarks => 'Bemerkungen';

  @override
  String get previous => 'Zuruck';

  @override
  String get next => 'Weiter';

  @override
  String get play => 'Abspielen';

  @override
  String get pause => 'Pause';

  @override
  String get reset => 'Zurucksetzen';

  @override
  String get trainingLevel => 'Einstiegsniveau';

  @override
  String get firstLevel => 'Erste Stufe';

  @override
  String get secondLevel => 'Zweite Stufe';

  @override
  String get thirdLevel => 'Dritte Stufe';

  @override
  String get fourthLevel => 'Vierte Stufe';

  @override
  String get test => 'Prufung';

  @override
  String get enterWorkingTrot => 'Einreiten im Arbeitstrab';

  @override
  String get halt => 'Halten';

  @override
  String get salute => 'Grussen';

  @override
  String get proceed => 'Anreiten';

  @override
  String get workingTrot => 'Arbeitstrab';

  @override
  String get workingCanter => 'Arbeitsgalopp';

  @override
  String get freeWalk => 'Freier Schritt';

  @override
  String get mediumWalk => 'Mittelschritt';

  @override
  String get arenaLetters => 'Bahnpunkte';

  @override
  String get progress => 'Fortschritt';

  @override
  String get back => 'Zuruck';

  @override
  String get about => 'Uber';

  @override
  String get version => 'Version';

  @override
  String get zanefOfficial => 'Offizielle ZANEF App';
}
