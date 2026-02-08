// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Zambia Horse Companion';

  @override
  String get mainMenu => 'Menu Principal';

  @override
  String get tests => 'Provas';

  @override
  String get dressage => 'Adestramento';

  @override
  String get eventing => 'Concurso Completo';

  @override
  String get settings => 'Configuracoes';

  @override
  String get language => 'Idioma';

  @override
  String get selectLanguage => 'Selecionar idioma';

  @override
  String get testList => 'Lista de provas';

  @override
  String get movement => 'Movimento';

  @override
  String movementOf(int current, int total) {
    return 'Movimento $current de $total';
  }

  @override
  String get points => 'Pontos';

  @override
  String maxPoints(int max) {
    return 'Max: $max';
  }

  @override
  String get directives => 'Diretivas';

  @override
  String get remarks => 'Observacoes';

  @override
  String get previous => 'Anterior';

  @override
  String get next => 'Proximo';

  @override
  String get play => 'Reproduzir';

  @override
  String get pause => 'Pausa';

  @override
  String get reset => 'Reiniciar';

  @override
  String get trainingLevel => 'Nivel de Treino';

  @override
  String get firstLevel => 'Primeiro Nivel';

  @override
  String get secondLevel => 'Segundo Nivel';

  @override
  String get thirdLevel => 'Terceiro Nivel';

  @override
  String get fourthLevel => 'Quarto Nivel';

  @override
  String get test => 'Prova';

  @override
  String get enterWorkingTrot => 'Entrada ao trote de trabalho';

  @override
  String get halt => 'Parada';

  @override
  String get salute => 'Saudacao';

  @override
  String get proceed => 'Prosseguir';

  @override
  String get workingTrot => 'Trote de trabalho';

  @override
  String get workingCanter => 'Galope de trabalho';

  @override
  String get freeWalk => 'Passo livre';

  @override
  String get mediumWalk => 'Passo medio';

  @override
  String get arenaLetters => 'Letras da pista';

  @override
  String get progress => 'Progresso';

  @override
  String get back => 'Voltar';

  @override
  String get about => 'Sobre';

  @override
  String get version => 'Versao';

  @override
  String get zanefOfficial => 'Aplicativo oficial da ZANEF';
}
