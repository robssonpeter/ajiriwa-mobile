/// Formats an amount of Tanzanian shillings: `TZS 5,000`. Ajiriwa prices everything in TZS.
String formatTzs(num amount) {
  final whole = amount.round().toString();
  final grouped = whole.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return 'TZS $grouped';
}
