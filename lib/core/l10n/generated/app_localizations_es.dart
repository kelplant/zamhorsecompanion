// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Zambia Horse Companion';

  @override
  String get mainMenu => 'Menu Principal';

  @override
  String get tests => 'Pruebas';

  @override
  String get dressage => 'Doma';

  @override
  String get eventing => 'Concurso Completo';

  @override
  String get settings => 'Configuracion';

  @override
  String get language => 'Idioma';

  @override
  String get selectLanguage => 'Seleccionar idioma';

  @override
  String get testList => 'Lista de pruebas';

  @override
  String get movement => 'Movimiento';

  @override
  String movementOf(int current, int total) {
    return 'Movimiento $current de $total';
  }

  @override
  String get points => 'Puntos';

  @override
  String maxPoints(int max) {
    return 'Max: $max';
  }

  @override
  String get directives => 'Directivas';

  @override
  String get remarks => 'Observaciones';

  @override
  String get previous => 'Anterior';

  @override
  String get next => 'Siguiente';

  @override
  String get play => 'Reproducir';

  @override
  String get pause => 'Pausa';

  @override
  String get reset => 'Reiniciar';

  @override
  String get trainingLevel => 'Nivel de entrenamiento';

  @override
  String get firstLevel => 'Primer Nivel';

  @override
  String get secondLevel => 'Segundo Nivel';

  @override
  String get thirdLevel => 'Tercer Nivel';

  @override
  String get fourthLevel => 'Cuarto Nivel';

  @override
  String get test => 'Prueba';

  @override
  String get enterWorkingTrot => 'Entrada al trote de trabajo';

  @override
  String get halt => 'Alto';

  @override
  String get salute => 'Saludo';

  @override
  String get proceed => 'Continuar';

  @override
  String get workingTrot => 'Trote de trabajo';

  @override
  String get workingCanter => 'Galope de trabajo';

  @override
  String get freeWalk => 'Paso libre';

  @override
  String get mediumWalk => 'Paso medio';

  @override
  String get arenaLetters => 'Letras de la pista';

  @override
  String get progress => 'Progreso';

  @override
  String get back => 'Volver';

  @override
  String get about => 'Acerca de';

  @override
  String get version => 'Version';

  @override
  String get zanefOfficial => 'Aplicacion oficial de ZANEF';
}
