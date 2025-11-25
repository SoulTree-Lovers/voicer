import 'package:dio/dio.dart';
import 'package:voicer/core/util/storage_util.dart';
import 'package:voicer/model/diary.dart';
import 'api_client.dart';

class DiaryRepository {
  final ApiClient _apiClient;

  DiaryRepository(this._apiClient);

  Future<DiaryCreateResponse> createDiary(
    String audioFilePath, {
    Map<String, dynamic>? calendarEvents,
  }) async {
    final formData = FormData.fromMap({
      'audioFile': await MultipartFile.fromFile(audioFilePath),
      if (calendarEvents != null) 'calendarEvents': calendarEvents,
    });

    // Retrofit의 @MultiPart는 파일 업로드를 위해 수정 필요
    // 여기서는 직접 Dio를 사용
    final dio = DioClient.createDio();
    final token = await StorageUtil.getAccessToken();
    
    final response = await dio.post(
      '/api/diaries',
      data: formData,
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'multipart/form-data',
        },
      ),
    );

    return DiaryCreateResponse.fromJson(response.data);
  }

  Future<DiaryListResponse> getDiaries({
    int page = 1,
    int pageSize = 20,
  }) async {
    return await _apiClient.getDiaries(page: page, pageSize: pageSize);
  }

  Future<Diary> getDiary(String id) async {
    return await _apiClient.getDiary(id);
  }

  Future<void> deleteDiary(String id) async {
    return await _apiClient.deleteDiary(id);
  }

  Future<Response> downloadDiaryPdf(String id) async {
    return await _apiClient.downloadDiaryPdf(id);
  }
}

