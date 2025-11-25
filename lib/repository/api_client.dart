import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:voicer/core/util/storage_util.dart';
import 'package:voicer/model/auth.dart';
import 'package:voicer/model/diary.dart';
import 'package:voicer/model/calendar_event.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  // 인증 관련
  @POST('/api/auth/login')
  Future<LoginResponse> login(@Body() LoginRequest request);

  @POST('/api/auth/register')
  Future<LoginResponse> register(@Body() RegisterRequest request);

  @POST('/api/auth/refresh')
  Future<LoginResponse> refreshToken(@Body() Map<String, dynamic> request);

  // 일기 관련
  @POST('/api/diaries')
  @MultiPart()
  Future<DiaryCreateResponse> createDiary(
    @Part() String audioFile,
    @Part() Map<String, dynamic>? calendarEvents,
  );

  @GET('/api/diaries')
  Future<DiaryListResponse> getDiaries({
    @Query('page') int page = 1,
    @Query('pageSize') int pageSize = 20,
  });

  @GET('/api/diaries/{id}')
  Future<Diary> getDiary(@Path('id') String id);

  @DELETE('/api/diaries/{id}')
  Future<void> deleteDiary(@Path('id') String id);

  @GET('/api/diaries/{id}/pdf')
  Future<Response> downloadDiaryPdf(@Path('id') String id);

  // 캘린더 관련
  @GET('/api/calendar/events')
  Future<CalendarEventsResponse> getCalendarEvents({
    @Query('date') String? date,
  });

  @POST('/api/calendar/connect')
  Future<void> connectCalendar(@Body() Map<String, dynamic> request);
}

class DioClient {
  static Dio createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://your-api-server.com', // 실제 서버 URL로 변경 필요
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );

    // 인터셉터 추가
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await StorageUtil.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            // 토큰 만료 시 리프레시 토큰으로 갱신 시도
            final refreshToken = await StorageUtil.getRefreshToken();
            if (refreshToken != null) {
              try {
                final apiClient = ApiClient(dio);
                final response = await apiClient.refreshToken({
                  'refreshToken': refreshToken,
                });
                await StorageUtil.saveAccessToken(response.accessToken);
                await StorageUtil.saveRefreshToken(response.refreshToken);

                // 원래 요청 재시도
                final opts = error.requestOptions;
                opts.headers['Authorization'] = 'Bearer ${response.accessToken}';
                final cloneReq = await dio.request(
                  opts.path,
                  options: Options(
                    method: opts.method,
                    headers: opts.headers,
                  ),
                  data: opts.data,
                  queryParameters: opts.queryParameters,
                );
                return handler.resolve(cloneReq);
              } catch (e) {
                // 리프레시 실패 시 로그아웃 처리
                await StorageUtil.clearAll();
                return handler.next(error);
              }
            }
          }
          return handler.next(error);
        },
      ),
    );

    return dio;
  }
}

