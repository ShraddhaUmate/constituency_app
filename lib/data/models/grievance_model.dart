enum SyncStatus { pending, synced }

class GrievanceModel {
  final String id;
  final String citizenName;
  final String mobile;
  final String clientId;
  final String clientName;
  final String wardId;
  final String wardName;
  final String category;
  final String sentiment;
  final String? photoPath;
  final String notes;
  final DateTime createdAt;
  final SyncStatus status;

  const GrievanceModel({
    required this.id,
    required this.citizenName,
    required this.mobile,
    required this.clientId,
    required this.clientName,
    required this.wardId,
    required this.wardName,
    required this.category,
    required this.sentiment,
    this.photoPath,
    this.notes = '',
    required this.createdAt,
    this.status = SyncStatus.pending,
  });

  GrievanceModel copyWith({String? photoPath, SyncStatus? status}) {
    return GrievanceModel(
      id: id,
      citizenName: citizenName,
      mobile: mobile,
      clientId: clientId,
      clientName: clientName,
      wardId: wardId,
      wardName: wardName,
      category: category,
      sentiment: sentiment,
      photoPath: photoPath ?? this.photoPath,
      notes: notes,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'citizenName': citizenName,
    'mobile': mobile,
    'clientId': clientId,
    'clientName': clientName,
    'wardId': wardId,
    'wardName': wardName,
    'category': category,
    'sentiment': sentiment,
    'photoPath': photoPath,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
  };

  factory GrievanceModel.fromJson(Map<String, dynamic> json) {
    return GrievanceModel(
      id: json['id'] as String,
      citizenName: json['citizenName'] as String,
      mobile: json['mobile'] as String,
      clientId: json['clientId'] as String,
      clientName: json['clientName'] as String,
      wardId: json['wardId'] as String,
      wardName: json['wardName'] as String,
      category: json['category'] as String,
      sentiment: json['sentiment'] as String,
      photoPath: json['photoPath'] as String?,
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: SyncStatus.values.byName(json['status'] as String),
    );
  }
}