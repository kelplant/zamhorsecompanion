// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Zambia Horse Companion';

  @override
  String get mainMenu => 'Menu Principal';

  @override
  String get tests => 'Reprises';

  @override
  String get dressage => 'Dressage';

  @override
  String get eventing => 'Concours Complet';

  @override
  String get settings => 'Parametres';

  @override
  String get language => 'Langue';

  @override
  String get selectLanguage => 'Choisir la langue';

  @override
  String get testList => 'Liste des reprises';

  @override
  String get movement => 'Mouvement';

  @override
  String movementOf(int current, int total) {
    return 'Mouvement $current sur $total';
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
  String get remarks => 'Remarques';

  @override
  String get previous => 'Precedent';

  @override
  String get next => 'Suivant';

  @override
  String get play => 'Lecture';

  @override
  String get pause => 'Pause';

  @override
  String get reset => 'Reinitialiser';

  @override
  String get trainingLevel => 'Niveau Initiation';

  @override
  String get firstLevel => 'Premier Niveau';

  @override
  String get secondLevel => 'Deuxieme Niveau';

  @override
  String get thirdLevel => 'Troisieme Niveau';

  @override
  String get fourthLevel => 'Quatrieme Niveau';

  @override
  String get test => 'Reprise';

  @override
  String get enterWorkingTrot => 'Entree au trot de travail';

  @override
  String get halt => 'Arret';

  @override
  String get salute => 'Salut';

  @override
  String get proceed => 'Repartir';

  @override
  String get workingTrot => 'Trot de travail';

  @override
  String get workingCanter => 'Galop de travail';

  @override
  String get freeWalk => 'Pas allonge renes longues';

  @override
  String get mediumWalk => 'Pas moyen';

  @override
  String get arenaLetters => 'Lettres de la carriere';

  @override
  String get progress => 'Progression';

  @override
  String get back => 'Retour';

  @override
  String get about => 'A propos';

  @override
  String get version => 'Version';

  @override
  String get zanefOfficial => 'Application officielle ZANEF';
}
