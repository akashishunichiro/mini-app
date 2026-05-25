class VideoFormat {
  final String formatId;
  final String quality;
  final String ext;
  final int? filesize;

  VideoFormat({
    required this.formatId,
    required this.quality,
    required this.ext,
    this.filesize,
  });

  factory VideoFormat.fromJson(Map<String, dynamic> json) => VideoFormat(
        formatId: json['format_id'] ?? '',
        quality: json['quality'] ?? '',
        ext: json['ext'] ?? '',
        filesize: json['filesize'],
      );
}

class VideoInfoModel {
  final String title;
  final String thumbnail;
  final int duration;
  final String channel;
  final int? viewCount;
  final List<VideoFormat> formats;

  VideoInfoModel({
    required this.title,
    required this.thumbnail,
    required this.duration,
    required this.channel,
    this.viewCount,
    required this.formats,
  });

  factory VideoInfoModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return VideoInfoModel(
      title: data['title'] ?? '',
      thumbnail: data['thumbnail'] ?? '',
      duration: data['duration'] ?? 0,
      channel: data['channel'] ?? '',
      viewCount: data['view_count'],
      formats: (data['formats'] as List<dynamic>? ?? [])
          .map((f) => VideoFormat.fromJson(f as Map<String, dynamic>))
          .toList(),
    );
  }

  String get formattedDuration {
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    final seconds = duration % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedViews {
    if (viewCount == null) return '';
    if (viewCount! >= 1000000) {
      return '${(viewCount! / 1000000).toStringAsFixed(1)}M';
    }
    if (viewCount! >= 1000) {
      return '${(viewCount! / 1000).toStringAsFixed(1)}K';
    }
    return viewCount.toString();
  }
}
