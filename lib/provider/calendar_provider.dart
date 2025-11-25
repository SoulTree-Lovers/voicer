import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voicer/model/calendar_event.dart';
import 'package:voicer/repository/api_client.dart';
import 'package:voicer/repository/calendar_repository.dart';

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  return CalendarRepository(ref.watch(apiClientProvider));
});

final calendarEventsProvider = FutureProvider.family<CalendarEventsResponse, DateTime?>((ref, date) async {
  final repository = ref.watch(calendarRepositoryProvider);
  return await repository.getCalendarEvents(date: date);
});

final calendarConnectProvider = FutureProvider.family<void, ({String provider, String accessToken})>((ref, params) async {
  final repository = ref.watch(calendarRepositoryProvider);
  return await repository.connectCalendar(params.provider, params.accessToken);
});

