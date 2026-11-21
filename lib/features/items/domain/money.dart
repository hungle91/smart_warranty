class Money {
  const Money(this.minor, this.currency);

  final int minor;
  final String currency;

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);
}
