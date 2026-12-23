import 'nut.dart';

/// A threaded bolt holding a stack of nuts (index 0 = bottom). Immutable.
class Bolt {
  const Bolt({
    required this.id,
    required this.nuts,
    required this.capacity,
    this.unlockAt = 0,
    bool? isLocked,
    this.isTemporary = false,
  }) : isLocked = isLocked ?? unlockAt > 0;

  final int id;
  final List<Nut> nuts;
  final int capacity;

  /// Locked bolts accept no nuts and release none.
  final bool isLocked;

  /// Number of finished colours that unlocks this bolt (0 = never locked).
  final int unlockAt;

  /// True for bolts added by the Add Bolt power-up.
  final bool isTemporary;

  bool get isEmpty => nuts.isEmpty;
  bool get isNotEmpty => nuts.isNotEmpty;
  bool get isFull => nuts.length >= capacity;
  Nut? get topNut => nuts.isEmpty ? null : nuts.last;

  /// True when every nut on the bolt shares one colour (false when empty).
  bool get isSingleColor =>
      nuts.isNotEmpty && nuts.every((n) => n.colorId == nuts.first.colorId);

  Bolt copyWith({List<Nut>? nuts, bool? isLocked}) => Bolt(
    id: id,
    nuts: nuts == null ? this.nuts : List.unmodifiable(nuts),
    capacity: capacity,
    isLocked: isLocked ?? this.isLocked,
    unlockAt: unlockAt,
    isTemporary: isTemporary,
  );

  Map<String, dynamic> toJson() => {
    'i': id,
    'n': [for (final n in nuts) n.toJson()],
    'cap': capacity,
    if (isLocked) 'l': 1,
    if (unlockAt > 0) 'u': unlockAt,
    if (isTemporary) 't': 1,
  };

  factory Bolt.fromJson(Map<String, dynamic> j) => Bolt(
    id: j['i'] as int,
    nuts: List.unmodifiable([
      for (final n in j['n'] as List)
        Nut.fromJson(Map<String, dynamic>.from(n as Map)),
    ]),
    capacity: j['cap'] as int,
    isLocked: j['l'] == 1,
    unlockAt: j['u'] as int? ?? 0,
    isTemporary: j['t'] == 1,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Bolt ||
        other.id != id ||
        other.capacity != capacity ||
        other.isLocked != isLocked ||
        other.unlockAt != unlockAt ||
        other.isTemporary != isTemporary ||
        other.nuts.length != nuts.length) {
      return false;
    }
    for (var i = 0; i < nuts.length; i++) {
      if (nuts[i] != other.nuts[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    id,
    capacity,
    isLocked,
    unlockAt,
    isTemporary,
    Object.hashAll(nuts),
  );

  @override
  String toString() => 'Bolt($id/$capacity ${isLocked ? 'locked ' : ''}$nuts)';
}
