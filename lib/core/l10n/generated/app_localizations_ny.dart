// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nyanja Chewa Chichewa (`ny`).
class AppLocalizationsNy extends AppLocalizations {
  AppLocalizationsNy([String locale = 'ny']) : super(locale);

  @override
  String get appTitle => 'Zambia Horse Companion';

  @override
  String get mainMenu => 'Menu Yaikulu';

  @override
  String get tests => 'Mayeso';

  @override
  String get dressage => 'Kuphunzitsa';

  @override
  String get eventing => 'Mpikisano Wonse';

  @override
  String get settings => 'Zosintha';

  @override
  String get language => 'Chilankhulo';

  @override
  String get selectLanguage => 'Sankhani chilankhulo';

  @override
  String get testList => 'Mndandanda wa mayeso';

  @override
  String get movement => 'Kuyenda';

  @override
  String movementOf(int current, int total) {
    return 'Kuyenda $current mwa $total';
  }

  @override
  String get points => 'Mfundo';

  @override
  String maxPoints(int max) {
    return 'Max: $max';
  }

  @override
  String get directives => 'Malangizo';

  @override
  String get remarks => 'Mawu';

  @override
  String get previous => 'Yapitayi';

  @override
  String get next => 'Yotsatira';

  @override
  String get play => 'Sewera';

  @override
  String get pause => 'Imitsani';

  @override
  String get reset => 'Bwezerani';

  @override
  String get trainingLevel => 'Mlingo wophunzira';

  @override
  String get firstLevel => 'Mlingo Woyamba';

  @override
  String get secondLevel => 'Mlingo Wachiwiri';

  @override
  String get thirdLevel => 'Mlingo Wachitatu';

  @override
  String get fourthLevel => 'Mlingo Wachinayi';

  @override
  String get test => 'Mayeso';

  @override
  String get enterWorkingTrot => 'Lowani mu kuthamanga pang\'ono';

  @override
  String get halt => 'Imani';

  @override
  String get salute => 'Perekani ulemu';

  @override
  String get proceed => 'Pitirizani';

  @override
  String get workingTrot => 'Kuthamanga kwa ntchito';

  @override
  String get workingCanter => 'Kuthamanga kwakukulu kwa ntchito';

  @override
  String get freeWalk => 'Kuyenda mwamasuka';

  @override
  String get mediumWalk => 'Kuyenda pakati';

  @override
  String get arenaLetters => 'Zilembo za bwalo';

  @override
  String get progress => 'Kupita patsogolo';

  @override
  String get back => 'Bwerera';

  @override
  String get about => 'Za';

  @override
  String get version => 'Mtundu';

  @override
  String get zanefOfficial => 'App yodziwa ya ZANEF';
}
