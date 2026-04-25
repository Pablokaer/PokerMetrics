class DashboardModel {
  final double currentBankroll;
  final double netProfit;
  final double roi;
  final double itm;
  final double abi;
  final int tournamentsPlayed;
  final double changeToday;
  final double change7d;
  final BankrollStatus bankrollStatus;
  final String period;
  final List<ChartPoint> chartPoints;

  const DashboardModel({
    required this.currentBankroll,
    required this.netProfit,
    required this.roi,
    required this.itm,
    required this.abi,
    required this.tournamentsPlayed,
    required this.changeToday,
    required this.change7d,
    required this.bankrollStatus,
    required this.period,
    required this.chartPoints,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) => DashboardModel(
    currentBankroll:   (json['currentBankroll']   as num).toDouble(),
    netProfit:         (json['netProfit']          as num).toDouble(),
    roi:               (json['roi']                as num).toDouble(),
    itm:               (json['itm']                as num).toDouble(),
    abi:               (json['abi']                as num).toDouble(),
    tournamentsPlayed: (json['tournamentsPlayed']  as num).toInt(),
    changeToday:       (json['changeToday']        as num? ?? 0).toDouble(),
    change7d:          (json['change7d']           as num? ?? 0).toDouble(),
    bankrollStatus:    BankrollStatus.values.firstWhere(
      (e) => e.name == json['bankrollStatus'],
      orElse: () => BankrollStatus.healthy,
    ),
    period:      json['period'] as String? ?? '30D',
    chartPoints: (json['chartPoints'] as List<dynamic>? ?? [])
        .map((e) => ChartPoint.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

enum BankrollStatus { healthy, warning, risk }

class ChartPoint {
  final DateTime date;
  final double bankroll;

  const ChartPoint({required this.date, required this.bankroll});

  factory ChartPoint.fromJson(Map<String, dynamic> json) => ChartPoint(
    date:     DateTime.parse(json['date'] as String),
    bankroll: (json['bankroll'] as num).toDouble(),
  );
}
