class Fee {
  final String name;
  final double amount;

  Fee({required this.name, required this.amount});
}

class Receipt {
  final String id;
  final String date;
  final String action;
  final List<Fee> fees;
  final double total;

  Receipt({
    required this.id,
    required this.date,
    required this.action,
    required this.fees,
    required this.total,
  });
}

class UserStats {
  int photosTaken;
  int paymentsMade;
  double moneyLost;
  int galleryVisits;
  int cameraSwitches;

  UserStats({
    this.photosTaken = 0,
    this.paymentsMade = 0,
    this.moneyLost = 0.0,
    this.galleryVisits = 0,
    this.cameraSwitches = 0,
  });

  UserStats copyWith({
    int? photosTaken,
    int? paymentsMade,
    double? moneyLost,
    int? galleryVisits,
    int? cameraSwitches,
  }) {
    return UserStats(
      photosTaken: photosTaken ?? this.photosTaken,
      paymentsMade: paymentsMade ?? this.paymentsMade,
      moneyLost: moneyLost ?? this.moneyLost,
      galleryVisits: galleryVisits ?? this.galleryVisits,
      cameraSwitches: cameraSwitches ?? this.cameraSwitches,
    );
  }
}
