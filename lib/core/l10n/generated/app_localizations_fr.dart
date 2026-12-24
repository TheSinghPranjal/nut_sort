// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get subtitle => 'PUZZLE DE COULEURS';

  @override
  String get play => 'Jouer';

  @override
  String get continueGame => 'Continuer';

  @override
  String get levels => 'Niveaux';

  @override
  String get island => 'Île';

  @override
  String levelNumber(int level) {
    return 'Niveau $level';
  }

  @override
  String completedOf(int done, int total) {
    return '$done sur $total terminés';
  }

  @override
  String get settings => 'Réglages';

  @override
  String get music => 'Musique';

  @override
  String get sound => 'Effets sonores';

  @override
  String get vibration => 'Vibration';

  @override
  String get language => 'Langue';

  @override
  String get systemLanguage => 'Langue de l’appareil';

  @override
  String get appearance => 'Apparence';

  @override
  String get lightMode => 'Mode clair';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get systemTheme => 'Réglage système';

  @override
  String get privacyPolicy => 'Confidentialité';

  @override
  String get privacyBody =>
      'Nut Sort enregistre votre progression, vos récompenses et vos réglages uniquement sur cet appareil. Il n’y a pas de compte et nous ne collectons ni nom, ni contacts, ni position.\n\nLes publicités sont fournies par Google AdMob. Pour les afficher et les mesurer, Google peut traiter l’identifiant publicitaire, l’adresse IP et vos interactions avec les publicités. Lorsque la loi l’exige, votre accord est demandé au préalable et reste modifiable dans les Réglages.\n\nVous pouvez effacer toutes les données avec Réinitialiser ou en désinstallant le jeu.';

  @override
  String get adPrivacy => 'Choix publicitaires';

  @override
  String get resetProgress => 'Réinitialiser';

  @override
  String get resetBody =>
      'Vos niveaux, pièces et île seront supprimés définitivement.';

  @override
  String get reset => 'Effacer';

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get back => 'Retour';

  @override
  String get undo => 'Annuler';

  @override
  String get addBolt => 'Boulon';

  @override
  String get hint => 'Indice';

  @override
  String get restart => 'Recommencer';

  @override
  String get restartBody => 'Recommencer ce niveau depuis le début ?';

  @override
  String get moves => 'Coups';

  @override
  String get movesLeft => 'Restants';

  @override
  String get victoryTitle => 'Bravo !';

  @override
  String get alreadyRewarded => 'Récompense déjà reçue';

  @override
  String get nextLevel => 'Niveau suivant';

  @override
  String get replay => 'Rejouer';

  @override
  String get home => 'Accueil';

  @override
  String get allLevelsDone => 'Vous avez terminé tous les niveaux !';

  @override
  String get stuckTitle => 'Plus aucun coup';

  @override
  String get stuckBody =>
      'Annulez des coups, ajoutez un boulon ou recommencez.';

  @override
  String get limitTitle => 'Limite atteinte';

  @override
  String get limitBody => 'Annulez pour récupérer des coups, ou recommencez.';

  @override
  String get hintDeadEnd =>
      'Ce plateau n’a plus de solution. Annulez quelques coups.';

  @override
  String get hintUnknown =>
      'Aucun indice ici. Essayez d’annuler quelques coups.';

  @override
  String get hintPlay => 'Jouer ce coup';

  @override
  String get nothingToUndo => 'Rien à annuler';

  @override
  String get boltLimit => 'Un seul boulon en plus par niveau';

  @override
  String unlocksAt(int level) {
    return 'Débloqué au niveau $level';
  }

  @override
  String offerUndo(int count) {
    return 'Obtenez $count annulations';
  }

  @override
  String get offerBolt => 'Obtenez un boulon en plus pour ce niveau';

  @override
  String offerHint(int count) {
    return 'Obtenez $count indices';
  }

  @override
  String get watchAd => 'Voir une pub';

  @override
  String get noThanks => 'Non merci';

  @override
  String get notEnoughCoins => 'Pas assez de pièces';

  @override
  String get adNotReady => 'Aucune pub disponible';

  @override
  String get tipSelect => 'Touchez un boulon pour lever l’écrou';

  @override
  String get tipPlace => 'Touchez maintenant ce boulon pour le poser';

  @override
  String get tipMatch => 'Un écrou va sur un boulon vide ou sur sa couleur';

  @override
  String get tipGoal => 'Réunissez chaque couleur sur un boulon';

  @override
  String get tipEmpty => 'Les boulons vides sont votre espace de travail';

  @override
  String get tipUndo => 'Une erreur ? Annulez le coup';

  @override
  String get tipDrag => 'Vous pouvez aussi faire glisser l’écrou';

  @override
  String get tipHint => 'Bloqué ? Un indice montre un bon coup';

  @override
  String get tipPlan => 'Regardez dessous avant de jouer';

  @override
  String get tipStars => 'Moins de coups, plus d’étoiles';

  @override
  String get tipReady => 'Vous connaissez les bases. Amusez-vous !';

  @override
  String get tipExtraBolt => 'Nouveau : ajoutez un boulon si la place manque';

  @override
  String get tipLocked =>
      'Terminez autant de couleurs que l’indique le cadenas';

  @override
  String get tipLimit => 'Défi : réussissez avant la fin des coups';

  @override
  String get tipTall =>
      'Les grands boulons portent plus d’écrous d’une couleur';

  @override
  String get tipMystery => 'Les écrous cachés se dévoilent une fois au sommet';

  @override
  String get tipFrozen =>
      'Terminez les couleurs indiquées pour libérer l’écrou';

  @override
  String get tipReveal => 'Chaque couleur terminée révèle des écrous';

  @override
  String get challenge => 'Défi';

  @override
  String get beginner => 'Débutant';

  @override
  String get easy => 'Facile';

  @override
  String get medium => 'Moyen';

  @override
  String get intermediate => 'Intermédiaire';

  @override
  String get advanced => 'Avancé';

  @override
  String get hard => 'Difficile';

  @override
  String get expert => 'Expert';

  @override
  String get master => 'Maître';

  @override
  String get legend => 'Légende';

  @override
  String get mythic => 'Mythique';

  @override
  String get immortal => 'Immortel';

  @override
  String get levelLocked => 'Terminez d’abord le niveau précédent';

  @override
  String get build => 'Construire';

  @override
  String get built => 'Construit';

  @override
  String needLevels(int count) {
    return 'Terminez $count niveaux';
  }

  @override
  String get needScrews => 'Gagnez des niveaux pour obtenir des vis';

  @override
  String get islandEmpty => 'Construisez votre première décoration';

  @override
  String get itemPalm => 'Palmier';

  @override
  String get itemBeach => 'Plage';

  @override
  String get itemGarden => 'Jardin';

  @override
  String get itemCottage => 'Maisonnette';

  @override
  String get itemBridge => 'Pont';

  @override
  String get itemFountain => 'Fontaine';

  @override
  String get itemPine => 'Sapin';

  @override
  String get itemWindmill => 'Moulin';

  @override
  String get itemStatue => 'Écrou d’or';

  @override
  String get itemLighthouse => 'Phare';

  @override
  String get itemBalloon => 'Montgolfière';

  @override
  String get itemCastle => 'Château';

  @override
  String coinsLabel(int count) {
    return '$count pièces';
  }

  @override
  String screwsLabel(int count) {
    return '$count vis';
  }

  @override
  String starsLabel(int count) {
    return '$count étoiles sur 3';
  }

  @override
  String boltLabel(int number, int count, int capacity) {
    return 'Boulon $number, $count écrous sur $capacity';
  }
}
