class FeedbackModel {
  final String feedbackId;
  final String appointmentId;
  final int rating;
  final String comments;
  final DateTime createdAt;
  final String workshopId;

  FeedbackModel({
    required this.feedbackId,
    required this.appointmentId,
    required this.rating,
    required this.comments,
    required this.createdAt,
    required this.workshopId,
  });

  factory FeedbackModel.fromMap(Map<String, dynamic> map) {
    return FeedbackModel(
      feedbackId: map['feedbackId'],
      appointmentId: map['appointmentId'],
      rating: map['rating'],
      comments: map['comments'],
      createdAt: DateTime.parse(map['createdAt']),
      workshopId: map['workshopId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'feedbackId': feedbackId,
      'appointmentId': appointmentId,
      'rating': rating,
      'comments': comments,
      'createdAt': createdAt.toIso8601String(),
      'workshopId': workshopId,
    };
  }
}
