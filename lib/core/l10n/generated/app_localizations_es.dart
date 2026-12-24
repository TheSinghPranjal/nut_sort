// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get subtitle => 'PUZLE DE COLORES';

  @override
  String get play => 'Jugar';

  @override
  String get continueGame => 'Continuar';

  @override
  String get levels => 'Niveles';

  @override
  String get island => 'Isla';

  @override
  String levelNumber(int level) {
    return 'Nivel $level';
  }

  @override
  String completedOf(int done, int total) {
    return '$done de $total completados';
  }

  @override
  String get settings => 'Ajustes';

  @override
  String get music => 'Música';

  @override
  String get sound => 'Efectos de sonido';

  @override
  String get vibration => 'Vibración';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del dispositivo';

  @override
  String get appearance => 'Apariencia';

  @override
  String get lightMode => 'Modo claro';

  @override
  String get darkMode => 'Modo oscuro';

  @override
  String get systemTheme => 'Predeterminado del sistema';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyBody =>
      'Nut Sort guarda tu progreso, recompensas y ajustes solo en este dispositivo. No hay cuenta y no recopilamos tu nombre, contactos ni ubicación.\n\nLos anuncios los ofrece Google AdMob. Para mostrarlos y medirlos, Google puede tratar el ID de publicidad, la dirección IP e información sobre tu interacción con los anuncios. Cuando la ley lo exige, primero se te pide consentimiento y puedes cambiarlo después en Ajustes.\n\nPuedes borrar todos los datos con Borrar progreso o desinstalando el juego.';

  @override
  String get adPrivacy => 'Opciones de anuncios';

  @override
  String get resetProgress => 'Borrar progreso';

  @override
  String get resetBody =>
      'Se borrarán para siempre tus niveles, monedas e isla. No se puede deshacer.';

  @override
  String get reset => 'Borrar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

  @override
  String get back => 'Atrás';

  @override
  String get undo => 'Deshacer';

  @override
  String get addBolt => 'Tornillo';

  @override
  String get hint => 'Pista';

  @override
  String get restart => 'Reiniciar';

  @override
  String get restartBody => '¿Empezar este nivel desde el principio?';

  @override
  String get moves => 'Movimientos';

  @override
  String get movesLeft => 'Restantes';

  @override
  String get victoryTitle => '¡Muy bien!';

  @override
  String get alreadyRewarded => 'Recompensa ya recogida';

  @override
  String get nextLevel => 'Siguiente nivel';

  @override
  String get replay => 'Repetir';

  @override
  String get home => 'Inicio';

  @override
  String get allLevelsDone => '¡Completaste todos los niveles!';

  @override
  String get stuckTitle => 'Sin movimientos';

  @override
  String get stuckBody => 'Deshaz movimientos, añade un tornillo o reinicia.';

  @override
  String get limitTitle => 'Límite alcanzado';

  @override
  String get limitBody => 'Deshaz para recuperar movimientos o reinicia.';

  @override
  String get hintDeadEnd =>
      'Este tablero ya no tiene solución. Deshaz algunos movimientos.';

  @override
  String get hintUnknown => 'No hay pista aquí. Prueba a deshacer movimientos.';

  @override
  String get hintPlay => 'Hacer este movimiento';

  @override
  String get nothingToUndo => 'Nada que deshacer';

  @override
  String get boltLimit => 'Solo un tornillo extra por nivel';

  @override
  String unlocksAt(int level) {
    return 'Se desbloquea en el nivel $level';
  }

  @override
  String offerUndo(int count) {
    return 'Consigue $count más';
  }

  @override
  String get offerBolt => 'Consigue un tornillo extra para este nivel';

  @override
  String offerHint(int count) {
    return 'Consigue $count pistas más';
  }

  @override
  String get watchAd => 'Ver anuncio';

  @override
  String get noThanks => 'No, gracias';

  @override
  String get notEnoughCoins => 'Monedas insuficientes';

  @override
  String get adNotReady => 'No hay anuncios ahora';

  @override
  String get tipSelect => 'Toca un tornillo para levantar la tuerca';

  @override
  String get tipPlace => 'Ahora toca este tornillo para soltarla';

  @override
  String get tipMatch => 'Una tuerca va en un tornillo vacío o sobre su color';

  @override
  String get tipGoal => 'Reúne cada color en un tornillo para ganar';

  @override
  String get tipEmpty => 'Los tornillos vacíos son tu espacio de trabajo';

  @override
  String get tipUndo => '¿Te equivocaste? Usa Deshacer';

  @override
  String get tipDrag => 'También puedes arrastrar la tuerca';

  @override
  String get tipHint => '¿Atascado? Una pista te ayuda';

  @override
  String get tipPlan => 'Mira qué hay debajo antes de mover';

  @override
  String get tipStars => 'Menos movimientos dan más estrellas';

  @override
  String get tipReady => 'Ya sabes lo básico. ¡Diviértete!';

  @override
  String get tipExtraBolt => 'Nuevo: añade un tornillo si falta espacio';

  @override
  String get tipLocked =>
      'Completa los colores que indica el candado para abrirlo';

  @override
  String get tipLimit =>
      'Desafío: resuélvelo antes de quedarte sin movimientos';

  @override
  String get tipTall => 'Los tornillos altos guardan más tuercas de un color';

  @override
  String get tipMystery =>
      'Las tuercas ocultas muestran su color al quedar arriba';

  @override
  String get tipFrozen =>
      'Completa los colores del candado para liberar la tuerca';

  @override
  String get tipReveal => 'Cada color completado revela más tuercas';

  @override
  String get challenge => 'Desafío';

  @override
  String get beginner => 'Principiante';

  @override
  String get easy => 'Fácil';

  @override
  String get medium => 'Medio';

  @override
  String get intermediate => 'Intermedio';

  @override
  String get advanced => 'Avanzado';

  @override
  String get hard => 'Difícil';

  @override
  String get expert => 'Experto';

  @override
  String get master => 'Maestro';

  @override
  String get legend => 'Leyenda';

  @override
  String get mythic => 'Mítico';

  @override
  String get immortal => 'Inmortal';

  @override
  String get levelLocked => 'Completa antes el nivel anterior';

  @override
  String get build => 'Construir';

  @override
  String get built => 'Construido';

  @override
  String needLevels(int count) {
    return 'Completa $count niveles';
  }

  @override
  String get needScrews => 'Gana niveles para conseguir tornillos';

  @override
  String get islandEmpty => 'Construye tu primera decoración';

  @override
  String get itemPalm => 'Palmera';

  @override
  String get itemBeach => 'Playa';

  @override
  String get itemGarden => 'Jardín';

  @override
  String get itemCottage => 'Cabaña';

  @override
  String get itemBridge => 'Puente';

  @override
  String get itemFountain => 'Fuente';

  @override
  String get itemPine => 'Pino';

  @override
  String get itemWindmill => 'Molino';

  @override
  String get itemStatue => 'Tuerca dorada';

  @override
  String get itemLighthouse => 'Faro';

  @override
  String get itemBalloon => 'Globo';

  @override
  String get itemCastle => 'Castillo';

  @override
  String coinsLabel(int count) {
    return '$count monedas';
  }

  @override
  String screwsLabel(int count) {
    return '$count tornillos';
  }

  @override
  String starsLabel(int count) {
    return '$count de 3 estrellas';
  }

  @override
  String boltLabel(int number, int count, int capacity) {
    return 'Tornillo $number, $count de $capacity tuercas';
  }
}
