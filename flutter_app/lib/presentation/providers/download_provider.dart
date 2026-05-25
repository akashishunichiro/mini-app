import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:yt_downloader/core/constants/app_constants.dart';
import 'package:yt_downloader/data/models/download_history_model.dart';
import 'package:yt_downloader/data/models/video_info_model.dart';
import 'package:yt_downloader/data/services/api_service.dart';

enum DownloadState { idle, fetchingInfo, ready, downloading, done, error }

class DownloadProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final _uuid = const Uuid();

  DownloadState _state = DownloadState.idle;
  VideoInfoModel? _videoInfo;
  String _selectedQuality = '720p';
  String _errorMessage = '';
  double _downloadProgress = 0.0;
  int _downloadedBytes = 0;
  int _totalBytes = 0;
  String? _currentUrl;
  CancelToken? _cancelToken;
  List<DownloadHistoryItem> _history = [];

  DownloadState get state => _state;
  VideoInfoModel? get videoInfo => _videoInfo;
  String get selectedQuality => _selectedQuality;
  String get errorMessage => _errorMessage;
  double get downloadProgress => _downloadProgress;
  int get downloadedBytes => _downloadedBytes;
  int get totalBytes => _totalBytes;
  List<DownloadHistoryItem> get history => _history;

  Future<void> init() async {
    await _loadHistory();
  }

  void setQuality(String quality) {
    _selectedQuality = quality;
    notifyListeners();
  }

  Future<void> fetchVideoInfo(String url) async {
    _currentUrl = url;
    _state = DownloadState.fetchingInfo;
    _errorMessage = '';
    _videoInfo = null;
    notifyListeners();

    try {
      _videoInfo = await _api.getVideoInfo(url);
      _state = DownloadState.ready;
    } catch (e) {
      _state = DownloadState.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<String?> startDownload() async {
    if (_currentUrl == null || _videoInfo == null) return null;

    _state = DownloadState.downloading;
    _downloadProgress = 0;
    _downloadedBytes = 0;
    _totalBytes = 0;
    _cancelToken = CancelToken();
    notifyListeners();

    try {
      final fileUrl = await _api.downloadVideo(
        url: _currentUrl!,
        quality: _selectedQuality,
      );

      final savePath = await _getSavePath(_videoInfo!.title);

      final response = await _api.downloadFile(
        fileUrl,
        cancelToken: _cancelToken,
        onReceiveProgress: (received, total) {
          _downloadedBytes = received;
          _totalBytes = total;
          _downloadProgress = total > 0 ? received / total : 0;
          notifyListeners();
        },
      );

      final file = File(savePath);
      await file.writeAsBytes(response.data as List<int>);

      final item = DownloadHistoryItem(
        id: _uuid.v4(),
        title: _videoInfo!.title,
        thumbnail: _videoInfo!.thumbnail,
        quality: _selectedQuality,
        filePath: savePath,
        downloadedAt: DateTime.now(),
        fileSize: response.data.length as int?,
      );
      await _addToHistory(item);

      _state = DownloadState.done;
      notifyListeners();
      return savePath;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        _state = DownloadState.idle;
      } else {
        _state = DownloadState.error;
        _errorMessage = 'Download failed: ${e.message}';
      }
    } catch (e) {
      _state = DownloadState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
    return null;
  }

  void cancelDownload() {
    _cancelToken?.cancel('User cancelled');
    _state = DownloadState.idle;
    notifyListeners();
  }

  void reset() {
    _state = DownloadState.idle;
    _videoInfo = null;
    _errorMessage = '';
    _downloadProgress = 0;
    _downloadedBytes = 0;
    _totalBytes = 0;
    _currentUrl = null;
    notifyListeners();
  }

  Future<String> _getSavePath(String title) async {
    Directory? dir;
    if (Platform.isAndroid) {
      dir = Directory('/storage/emulated/0/Movies');
      if (!await dir.exists()) {
        dir = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
      }
    } else if (Platform.isIOS) {
      dir = await getApplicationDocumentsDirectory();
    } else {
      dir = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
    }

    await dir.create(recursive: true);
    final ext = _selectedQuality == 'mp3' ? 'mp3' : 'mp4';
    final sanitized = title.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    return '${dir.path}/$sanitized.$ext';
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(AppConstants.historyKey) ?? [];
    _history = raw
        .map((s) => DownloadHistoryItem.fromJson(json.decode(s) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    notifyListeners();
  }

  Future<void> _addToHistory(DownloadHistoryItem item) async {
    _history.insert(0, item);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      AppConstants.historyKey,
      _history.map((e) => json.encode(e.toJson())).toList(),
    );
  }

  Future<void> deleteHistory(String id) async {
    _history.removeWhere((e) => e.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      AppConstants.historyKey,
      _history.map((e) => json.encode(e.toJson())).toList(),
    );
    notifyListeners();
  }

  String get speedText {
    if (_totalBytes <= 0) return '';
    return _formatBytes(_downloadedBytes);
  }

  String _formatBytes(int bytes) {
    if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '$bytes B';
  }
}
