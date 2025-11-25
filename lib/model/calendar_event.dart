import 'package:json_annotation/json_annotation.dart';

part 'calendar_event.g.dart';

@JsonSerializable()
class CalendarEvent {
  final String id;
  final String title;
  final String? description;
  final DateTime startTime;
  final DateTime endTime;
  final String? location;
  final String? calendarId;

  CalendarEvent({
    required this.id,
    required this.title,
    this.description,
    required this.startTime,
    required this.endTime,
    this.location,
    this.calendarId,
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> json) =>
      _$CalendarEventFromJson(json);
  Map<String, dynamic> toJson() => _$CalendarEventToJson(this);
}

@JsonSerializable()
class CalendarEventsResponse {
  final List<CalendarEvent> events;
  final DateTime date;

  CalendarEventsResponse({
    required this.events,
    required this.date,
  });

  factory CalendarEventsResponse.fromJson(Map<String, dynamic> json) =>
      _$CalendarEventsResponseFromJson(json);
  Map<String, dynamic> toJson() => _$CalendarEventsResponseToJson(this);
}

