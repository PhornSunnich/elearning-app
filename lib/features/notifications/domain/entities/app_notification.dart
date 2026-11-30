import 'package:equatable/equatable.dart';

enum NotificationType {
  enrolled,
  lessonCompleted,
  courseCompleted,
  review,
  system,
}

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.refId, // the course id, so a tap can open that course
    this.read = false,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final String? refId;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        type: type,
        title: title,
        body: body,
        createdAt: createdAt,
        refId: refId,
        read: read ?? this.read,
      );

  @override
  List<Object?> get props => [id, type, title, body, createdAt, refId, read];
}