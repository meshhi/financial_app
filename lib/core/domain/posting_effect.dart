// Направление влияния проводки на чистую стоимость.
///
/// Не является бухгалтерским дебетом или кредитом.
enum PostingEffect { increase, decrease }

extension PostingEffectX on PostingEffect {
  int get value => this == PostingEffect.increase ? 1 : -1;

  String get label =>
      this == PostingEffect.increase ? 'Увеличение' : 'Уменьшение';
}
