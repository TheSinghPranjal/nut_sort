// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get subtitle => 'QUEBRA-CABEÇA DE CORES';

  @override
  String get play => 'Jogar';

  @override
  String get continueGame => 'Continuar';

  @override
  String get levels => 'Níveis';

  @override
  String get island => 'Ilha';

  @override
  String levelNumber(int level) {
    return 'Nível $level';
  }

  @override
  String completedOf(int done, int total) {
    return '$done de $total concluídos';
  }

  @override
  String get settings => 'Ajustes';

  @override
  String get music => 'Música';

  @override
  String get sound => 'Efeitos sonoros';

  @override
  String get vibration => 'Vibração';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma do aparelho';

  @override
  String get appearance => 'Aparência';

  @override
  String get lightMode => 'Modo claro';

  @override
  String get darkMode => 'Modo escuro';

  @override
  String get systemTheme => 'Padrão do sistema';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get privacyBody =>
      'O Nut Sort guarda seu progresso, recompensas e ajustes apenas neste aparelho. Não há conta e não coletamos nome, contatos nem localização.\n\nOs anúncios são fornecidos pelo Google AdMob. Para exibi-los e medi-los, o Google pode tratar o ID de publicidade, o endereço IP e informações sobre sua interação com os anúncios. Quando a lei exige, seu consentimento é pedido antes e pode ser alterado depois em Ajustes.\n\nVocê pode apagar todos os dados com Apagar progresso ou desinstalando o jogo.';

  @override
  String get adPrivacy => 'Opções de anúncios';

  @override
  String get resetProgress => 'Apagar progresso';

  @override
  String get resetBody =>
      'Seus níveis, moedas e ilha serão apagados para sempre.';

  @override
  String get reset => 'Apagar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Fechar';

  @override
  String get back => 'Voltar';

  @override
  String get undo => 'Desfazer';

  @override
  String get addBolt => 'Parafuso';

  @override
  String get hint => 'Dica';

  @override
  String get restart => 'Reiniciar';

  @override
  String get restartBody => 'Começar este nível do início?';

  @override
  String get moves => 'Jogadas';

  @override
  String get movesLeft => 'Restantes';

  @override
  String get victoryTitle => 'Muito bem!';

  @override
  String get alreadyRewarded => 'Recompensa já recebida';

  @override
  String get nextLevel => 'Próximo nível';

  @override
  String get replay => 'Repetir';

  @override
  String get home => 'Início';

  @override
  String get allLevelsDone => 'Você concluiu todos os níveis!';

  @override
  String get stuckTitle => 'Sem jogadas';

  @override
  String get stuckBody => 'Desfaça jogadas, adicione um parafuso ou reinicie.';

  @override
  String get limitTitle => 'Limite atingido';

  @override
  String get limitBody => 'Desfaça para recuperar jogadas ou reinicie.';

  @override
  String get hintDeadEnd =>
      'Este tabuleiro não tem mais solução. Desfaça jogadas.';

  @override
  String get hintUnknown => 'Nenhuma dica aqui. Tente desfazer jogadas.';

  @override
  String get hintPlay => 'Fazer esta jogada';

  @override
  String get nothingToUndo => 'Nada para desfazer';

  @override
  String get boltLimit => 'Só um parafuso extra por nível';

  @override
  String unlocksAt(int level) {
    return 'Desbloqueia no nível $level';
  }

  @override
  String offerUndo(int count) {
    return 'Ganhe mais $count';
  }

  @override
  String get offerBolt => 'Ganhe um parafuso extra neste nível';

  @override
  String offerHint(int count) {
    return 'Ganhe mais $count dicas';
  }

  @override
  String get watchAd => 'Ver anúncio';

  @override
  String get noThanks => 'Não, obrigado';

  @override
  String get notEnoughCoins => 'Moedas insuficientes';

  @override
  String get adNotReady => 'Nenhum anúncio agora';

  @override
  String get tipSelect => 'Toque num parafuso para erguer a porca';

  @override
  String get tipPlace => 'Agora toque neste parafuso para soltar';

  @override
  String get tipMatch => 'A porca cabe num parafuso vazio ou sobre sua cor';

  @override
  String get tipGoal => 'Junte cada cor em um parafuso para vencer';

  @override
  String get tipEmpty => 'Parafusos vazios são seu espaço de trabalho';

  @override
  String get tipUndo => 'Errou? Use Desfazer';

  @override
  String get tipDrag => 'Você também pode arrastar a porca';

  @override
  String get tipHint => 'Travou? Uma dica mostra a próxima jogada';

  @override
  String get tipPlan => 'Veja o que há embaixo antes de mover';

  @override
  String get tipStars => 'Menos jogadas, mais estrelas';

  @override
  String get tipReady => 'Você já sabe o básico. Divirta-se!';

  @override
  String get tipExtraBolt => 'Novo: adicione um parafuso se faltar espaço';

  @override
  String get tipLocked => 'Complete as cores indicadas no cadeado para abrir';

  @override
  String get tipLimit => 'Desafio: resolva antes que as jogadas acabem';

  @override
  String get tipTall => 'Parafusos altos guardam mais porcas de uma cor';

  @override
  String get tipMystery => 'Porcas ocultas mostram a cor quando ficam no topo';

  @override
  String get tipFrozen => 'Complete as cores indicadas para soltar a porca';

  @override
  String get tipReveal => 'Cada cor concluída revela mais porcas';

  @override
  String get challenge => 'Desafio';

  @override
  String get beginner => 'Iniciante';

  @override
  String get easy => 'Fácil';

  @override
  String get medium => 'Médio';

  @override
  String get intermediate => 'Intermediário';

  @override
  String get advanced => 'Avançado';

  @override
  String get hard => 'Difícil';

  @override
  String get expert => 'Especialista';

  @override
  String get master => 'Mestre';

  @override
  String get legend => 'Lenda';

  @override
  String get mythic => 'Mítico';

  @override
  String get immortal => 'Imortal';

  @override
  String get levelLocked => 'Conclua o nível anterior primeiro';

  @override
  String get build => 'Construir';

  @override
  String get built => 'Construído';

  @override
  String needLevels(int count) {
    return 'Conclua $count níveis';
  }

  @override
  String get needScrews => 'Vença níveis para ganhar parafusos';

  @override
  String get islandEmpty => 'Construa sua primeira decoração';

  @override
  String get itemPalm => 'Palmeira';

  @override
  String get itemBeach => 'Praia';

  @override
  String get itemGarden => 'Jardim';

  @override
  String get itemCottage => 'Chalé';

  @override
  String get itemBridge => 'Ponte';

  @override
  String get itemFountain => 'Fonte';

  @override
  String get itemPine => 'Pinheiro';

  @override
  String get itemWindmill => 'Moinho';

  @override
  String get itemStatue => 'Porca dourada';

  @override
  String get itemLighthouse => 'Farol';

  @override
  String get itemBalloon => 'Balão';

  @override
  String get itemCastle => 'Castelo';

  @override
  String coinsLabel(int count) {
    return '$count moedas';
  }

  @override
  String screwsLabel(int count) {
    return '$count parafusos';
  }

  @override
  String starsLabel(int count) {
    return '$count de 3 estrelas';
  }

  @override
  String boltLabel(int number, int count, int capacity) {
    return 'Parafuso $number, $count de $capacity porcas';
  }
}
