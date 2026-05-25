import 'package:dio/dio.dart';
import 'package:yt_downloader/core/constants/app_constants.dart';
import 'package:yt_downloader/data/models/video_info_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(minutes: 10),
      sendTimeout: const Duration(seconds: 15),
    ));
    _dio.interceptors.add(LogInterceptor(responseBody: false));
  }

  Future<VideoInfoModel> getVideoInfo(String url) async {
    final response = await _dio.post('/info', data: {
      'url': url,
      'quality': '720p',
    });
    if (response.data['status'] != 'success') {
      throw Exception(response.data['error'] ?? 'Failed to fetch video info');
    }
    return VideoInfoModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<String> downloadVideo({
    required String url,
    required String quality,
    void Function(int, int)? onReceiveProgress,
  }) async {
    final infoResponse = await _dio.post('/download', data: {
      'url': url,
      'quality': quality,
    });

    if (infoResponse.data['status'] != 'success') {
      throw Exception(infoResponse.data['error'] ?? 'Download failed');
    }

    final downloadUrl = infoResponse.data['download_url'] as String;
    final filename = infoResponse.data['filename'] as String;

    return '${AppConstants.baseUrl}$downloadUrl';
  }

  Future<Response> downloadFile(
    String fileUrl, {
    void Function(int, int)? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    return _dio.get(
      fileUrl,
      options: Options(responseType: ResponseType.bytes),
      onReceiveProgress: onReceiveProgress,
      cancelToken: cancelToken,
    );
  }
}
