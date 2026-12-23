/// Every bundled asset path, so typos fail in one place.
abstract final class AppAssets {
  static const _icons = 'assets/icons';

  static const coin = '$_icons/coin.svg';
  static const screw = '$_icons/screw.svg';
  static const undo = '$_icons/undo.svg';
  static const addBolt = '$_icons/add_bolt.svg';
  static const hint = '$_icons/hint.svg';
  static const restart = '$_icons/restart.svg';
  static const settings = '$_icons/settings.svg';
  static const home = '$_icons/home.svg';
  static const back = '$_icons/back.svg';
  static const close = '$_icons/close.svg';
  static const play = '$_icons/play.svg';
  static const next = '$_icons/next.svg';
  static const levels = '$_icons/levels.svg';
  static const island = '$_icons/island.svg';
  static const lock = '$_icons/lock.svg';
  static const check = '$_icons/check.svg';
  static const star = '$_icons/star.svg';
  static const starEmpty = '$_icons/star_empty.svg';
  static const music = '$_icons/music.svg';
  static const sound = '$_icons/sound.svg';
  static const haptic = '$_icons/haptic.svg';
  static const language = '$_icons/language.svg';
  static const appearance = '$_icons/appearance.svg';
  static const privacy = '$_icons/privacy.svg';
  static const trash = '$_icons/trash.svg';
  static const ad = '$_icons/ad.svg';
  static const challenge = '$_icons/challenge.svg';

  static const allIcons = [
    coin, screw, undo, addBolt, hint, restart, settings, home, back, close, //
    play, next, levels, island, lock, check, star, starEmpty, music, sound,
    haptic, language, appearance, privacy, trash, ad, challenge,
  ];

  static const meadow = 'assets/backgrounds/meadow.webp';

  static const islandBase = 'assets/island/island_base.svg';
  static String islandObject(String id) => 'assets/island/$id.svg';
}
