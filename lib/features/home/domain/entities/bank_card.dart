class BankCard {
  final double balance;
  final String expiry;
  final String number;
  final String cardholderName;

  const BankCard({
    required this.balance,
    required this.expiry,
    required this.number,
    this.cardholderName = '',
  });
}
