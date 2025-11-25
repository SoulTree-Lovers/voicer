import 'package:voicer/model/calendar_event.dart';
import 'api_client.dart';

class CalendarRepository {
  final ApiClient _apiClient;

  CalendarRepository(this._apiClient);

  Future<CalendarEventsResponse> getCalendarEvents({DateTime? date}) async {
    final dateString = date != null
        ? date.toIso8601String().split('T')[0]
        : DateTime.now().toIso8601String().split('T')[0];
    
    return await _apiClient.getCalendarEvents(date: dateString);
  }

  Future<void> connectCalendar(String provider, String accessToken) async {
    await _apiClient.connectCalendar({
      'provider': provider, // 'google' or 'outlook'
      'accessToken': accessToken,
    });
  }
}

