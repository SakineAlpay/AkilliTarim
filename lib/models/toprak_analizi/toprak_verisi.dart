class ToprakVerisi {
  final double azot;
  final double fosfor;
  final double potasyum;
  final double sicaklik;
  final double nem;
  final double ph;
  final double yagis;

  const ToprakVerisi({
    required this.azot,
    required this.fosfor,
    required this.potasyum,
    required this.sicaklik,
    required this.nem,
    required this.ph,
    required this.yagis,
  });

  // Analiz algoritmasında kullanılacak değerler
  List<double> degerleriGetir() {
    return [
      azot,
      fosfor,
      potasyum,
      sicaklik,
      nem,
      ph,
      yagis,
    ];
  }
}