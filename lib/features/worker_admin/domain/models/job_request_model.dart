/// Status of a job request in the worker flow
enum JobRequestStatus {
  pending,
  accepted,
  inProgress,
  completed,
  declined,
}

/// Represents an incoming or previous job request
class JobRequestModel {
  final String id;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final String trade;
  final String issueDescription;
  final double distanceKm;
  final int visitFee;
  final int hourlyRate;
  final int estimatedTotal;
  final JobRequestStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final int? durationMinutes;
  final double? rating;
  final String? review;
  final String paymentMode;

  const JobRequestModel({
    required this.id,
    required this.customerName,
    this.customerPhone = '+91 97902 44321',
    required this.customerAddress,
    required this.trade,
    required this.issueDescription,
    required this.distanceKm,
    required this.visitFee,
    required this.hourlyRate,
    required this.estimatedTotal,
    this.status = JobRequestStatus.pending,
    required this.createdAt,
    this.completedAt,
    this.durationMinutes,
    this.rating,
    this.review,
    this.paymentMode = 'UPI Online',
  });

  bool get isPending => status == JobRequestStatus.pending;
  bool get isAccepted => status == JobRequestStatus.accepted;
  bool get isInProgress => status == JobRequestStatus.inProgress;
  bool get isCompleted => status == JobRequestStatus.completed;
  bool get isDeclined => status == JobRequestStatus.declined;

  String get formattedVisitFee => '₹$visitFee';
  String get formattedHourlyRate => '₹$hourlyRate/hr';
  String get formattedEstimatedTotal => '₹$estimatedTotal';
  String get formattedDistance => '${distanceKm.toStringAsFixed(1)} km away';

  JobRequestModel copyWith({
    String? id,
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    String? trade,
    String? issueDescription,
    double? distanceKm,
    int? visitFee,
    int? hourlyRate,
    int? estimatedTotal,
    JobRequestStatus? status,
    DateTime? createdAt,
    DateTime? completedAt,
    int? durationMinutes,
    double? rating,
    String? review,
    String? paymentMode,
  }) {
    return JobRequestModel(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerAddress: customerAddress ?? this.customerAddress,
      trade: trade ?? this.trade,
      issueDescription: issueDescription ?? this.issueDescription,
      distanceKm: distanceKm ?? this.distanceKm,
      visitFee: visitFee ?? this.visitFee,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      estimatedTotal: estimatedTotal ?? this.estimatedTotal,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      paymentMode: paymentMode ?? this.paymentMode,
    );
  }
}
