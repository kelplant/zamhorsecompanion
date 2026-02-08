// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bemba (`bem`).
class AppLocalizationsBem extends AppLocalizations {
  AppLocalizationsBem([String locale = 'bem']) : super(locale);

  @override
  String get appTitle => 'Zambia Horse Companion';

  @override
  String get mainMenu => 'Menu Inkalamba';

  @override
  String get tests => 'Amashindano';

  @override
  String get dressage => 'Ukusambilisha';

  @override
  String get eventing => 'Amashindano Yonse';

  @override
  String get settings => 'Ukupanga';

  @override
  String get language => 'Ululimi';

  @override
  String get selectLanguage => 'Saleni ululimi';

  @override
  String get testList => 'Ulundululo lwa mashindano';

  @override
  String get movement => 'Ukwenda';

  @override
  String movementOf(int current, int total) {
    return 'Ukwenda $current ukufuma mu $total';
  }

  @override
  String get points => 'Amapoints';

  @override
  String maxPoints(int max) {
    return 'Max: $max';
  }

  @override
  String get directives => 'Amafunde';

  @override
  String get remarks => 'Amashiwi';

  @override
  String get previous => 'Icilile';

  @override
  String get next => 'Icilondela';

  @override
  String get play => 'Tambisha';

  @override
  String get pause => 'Imisha';

  @override
  String get reset => 'Bweshako';

  @override
  String get trainingLevel => 'Amalevel ya kusambilila';

  @override
  String get firstLevel => 'Level Yantanshi';

  @override
  String get secondLevel => 'Level Yabubili';

  @override
  String get thirdLevel => 'Level Yabusatu';

  @override
  String get fourthLevel => 'Level Yabune';

  @override
  String get test => 'Ishindano';

  @override
  String get enterWorkingTrot => 'Ingila mu butototo';

  @override
  String get halt => 'Imina';

  @override
  String get salute => 'Posheni';

  @override
  String get proceed => 'Pitilisheni';

  @override
  String get workingTrot => 'Ukutotola kwa ncito';

  @override
  String get workingCanter => 'Ukulubuka kwa ncito';

  @override
  String get freeWalk => 'Ukwenda ukwa buntungwa';

  @override
  String get mediumWalk => 'Ukwenda ukwa pakati';

  @override
  String get arenaLetters => 'Amaletala ya arena';

  @override
  String get progress => 'Ukuya pantanshi';

  @override
  String get back => 'Bwela';

  @override
  String get about => 'Pa';

  @override
  String get version => 'Iveshoni';

  @override
  String get zanefOfficial => 'App ya ZANEF iyo official';
}
