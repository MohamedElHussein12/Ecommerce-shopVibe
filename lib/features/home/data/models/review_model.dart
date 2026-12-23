import 'package:equatable/equatable.dart';

/// Represents a customer review entry on a DummyJSON product.
class ReviewModel extends Equatable {
  const ReviewModel({
    required this.rating,
    required this.comment,
    required this.date,
    required this.reviewerName,
    required this.reviewerEmail,
  });

  final int rating;
  final String comment;
  final DateTime? date;
  final String reviewerName;
  final String reviewerEmail;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date']?.toString();
    return ReviewModel(
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: (json['comment'] ?? '').toString(),
      date: rawDate != null ? DateTime.tryParse(rawDate) : null,
      reviewerName: (json['reviewerName'] ?? 'Verified Buyer').toString(),
      reviewerEmail: (json['reviewerEmail'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'comment': comment,
      'date': date?.toIso8601String(),
      'reviewerName': reviewerName,
      'reviewerEmail': reviewerEmail,
    };
  }

  @override
  List<Object?> get props => [rating, comment, date, reviewerName, reviewerEmail];
}
