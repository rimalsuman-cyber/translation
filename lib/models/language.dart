class Language {
  const Language({
    required this.code,
    required this.name,
    required this.nativeName,
  });

  final String code;
  final String name;
  final String nativeName;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Language &&
            code == other.code &&
            name == other.name &&
            nativeName == other.nativeName;
  }

  @override
  int get hashCode => Object.hash(code, name, nativeName);
}
