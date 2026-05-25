class DownloadHistoryItem {
  final String id;
  final String title;
  final String thumbnail;
  final String quality;
  final String filePath;
  final DateTime downloadedAt;
  final int? fileSize;

  DownloadHistoryItem({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.quality,
    required this.filePath,
    required this.downloadedAt,
    this.fileSize,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'thumbnail': thumbnail,
        'quality': quality,
        'filePath': filePath,
        'downloadedAt': downloadedAt.toIso8601String(),
        'fileSize': fileSize,
      };

  factory DownloadHistoryItem.fromJson(Map<String, dynamic> json) =>
      DownloadHistoryItem(
        id: json['id'] as String,
        title: json['title'] as String,
        thumbnail: json['thumbnail'] as String,
        quality: json['quality'] as String,
        filePath: json['filePath'] as String,
        downloadedAt: DateTime.parse(json['downloadedAt'] as String),
        fileSize: json['fileSize'] as int?,
      );

  String get formattedSize {
    if (fileSize == null) return '';
    if (fileSize! >= 1024 * 1024 * 1024) {
      return '${(fileSize! / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
    if (fileSize! >= 1024 * 1024) {
      return '${(fileSize! / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(fileSize! / 1024).toStringAsFixed(1)} KB';
  }
}
