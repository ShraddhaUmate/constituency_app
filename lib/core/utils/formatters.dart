/// 221500 -> 221,500
String formatNumber(int n) => n.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
);