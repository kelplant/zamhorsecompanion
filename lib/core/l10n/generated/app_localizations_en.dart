// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Zambia Horse Companion';

  @override
  String get mainMenu => 'Main Menu';

  @override
  String get tests => 'Tests';

  @override
  String get dressage => 'Dressage';

  @override
  String get eventing => 'Eventing';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get testList => 'Test List';

  @override
  String get movement => 'Movement';

  @override
  String movementOf(int current, int total) {
    return 'Movement $current of $total';
  }

  @override
  String get points => 'Points';

  @override
  String maxPoints(int max) {
    return 'Max: $max';
  }

  @override
  String get directives => 'Directives';

  @override
  String get remarks => 'Remarks';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get reset => 'Reset';

  @override
  String get trainingLevel => 'Training Level';

  @override
  String get firstLevel => 'First Level';

  @override
  String get secondLevel => 'Second Level';

  @override
  String get thirdLevel => 'Third Level';

  @override
  String get fourthLevel => 'Fourth Level';

  @override
  String get test => 'Test';

  @override
  String get enterWorkingTrot => 'Enter working trot';

  @override
  String get halt => 'Halt';

  @override
  String get salute => 'Salute';

  @override
  String get proceed => 'Proceed';

  @override
  String get workingTrot => 'Working trot';

  @override
  String get workingCanter => 'Working canter';

  @override
  String get freeWalk => 'Free walk';

  @override
  String get mediumWalk => 'Medium walk';

  @override
  String get arenaLetters => 'Arena Letters';

  @override
  String get progress => 'Progress';

  @override
  String get back => 'Back';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get zanefOfficial => 'Official ZANEF App';
}
