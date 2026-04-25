class TournamentModel {
  final String id;
  final DateTime playedAt;
  final String? name;
  final String? platform;
  final double buyIn;
  final int entries;
  final String tournamentType;
  final int? resultPosition;
  final double prizeWon;
  final double totalInvested;
  final double netResult;
  final bool itm;
  final String? notes;
  final DateTime createdAt;

  const TournamentModel({
    required this.id,
    required this.playedAt,
    this.name,
    this.platform,
    required this.buyIn,
    required this.entries,
    required this.tournamentType,
    this.resultPosition,
    required this.prizeWon,
    required this.totalInvested,
    required this.netResult,
    required this.itm,
    this.notes,
    required this.createdAt,
  });

  factory TournamentModel.fromJson(Map<String, dynamic> json) => TournamentModel(
    id:              json['id'] as String,
    playedAt:        DateTime.parse(json['playedAt'] as String),
    name:            json['name'] as String?,
    platform:        json['platform'] as String?,
    buyIn:           (json['buyIn'] as num).toDouble(),
    entries:         (json['entries'] as num).toInt(),
    tournamentType:  json['tournamentType'] as String,
    resultPosition:  json['resultPosition'] as int?,
    prizeWon:        (json['prizeWon'] as num).toDouble(),
    totalInvested:   (json['totalInvested'] as num).toDouble(),
    netResult:       (json['netResult'] as num).toDouble(),
    itm:             json['itm'] as bool,
    notes:           json['notes'] as String?,
    createdAt:       DateTime.parse(json['createdAt'] as String),
  );

  String get displayName => name ?? tournamentType;
  bool get isProfit => netResult > 0;
}

class TournamentPagedResponse {
  final List<TournamentModel> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  const TournamentPagedResponse({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
  });

  factory TournamentPagedResponse.fromJson(Map<String, dynamic> json) =>
      TournamentPagedResponse(
        content:       (json['content'] as List)
            .map((e) => TournamentModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        page:          json['page'] as int,
        size:          json['size'] as int,
        totalElements: (json['totalElements'] as num).toInt(),
        totalPages:    json['totalPages'] as int,
      );

  bool get hasMore => page < totalPages - 1;
}
