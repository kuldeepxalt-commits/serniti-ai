import 'package:equatable/equatable.dart';

class VideoEntity extends Equatable {
  final String id;
  final String title;
  final String category;
  final String videoUrl;
  final String thumbnailUrl;
  final int duration;

  const VideoEntity({
    required this.id,
    required this.title,
    required this.category,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.duration,
  });

  @override
  List<Object?> get props => [id, title, category, videoUrl, thumbnailUrl, duration];
}
