import '../../../core/l10n/l10n.dart';

String islandItemName(AppLocalizations l10n, String id) => switch (id) {
  'palm' => l10n.itemPalm,
  'beach' => l10n.itemBeach,
  'garden' => l10n.itemGarden,
  'cottage' => l10n.itemCottage,
  'bridge' => l10n.itemBridge,
  'fountain' => l10n.itemFountain,
  'pine' => l10n.itemPine,
  'windmill' => l10n.itemWindmill,
  'statue' => l10n.itemStatue,
  'lighthouse' => l10n.itemLighthouse,
  'balloon' => l10n.itemBalloon,
  'castle' => l10n.itemCastle,
  _ => throw ArgumentError.value(id, 'id', 'unknown island item'),
};
