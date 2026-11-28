enum SpaceKind { personal, family }

extension SpaceKindX on SpaceKind {
  String get label =>
      this == SpaceKind.personal ? 'Личные финансы' : 'Семейные финансы';
}
