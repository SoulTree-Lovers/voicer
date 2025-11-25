import 'package:json_annotation/json_annotation.dart';
import 'emotion.dart';

part 'diary.g.dart';

@JsonSerializable()
class Diary {
  final String id;
  final String userId;
  final String title;
  final String content;
  final String? summary;
  final List<String> keywords;
  final Emotion? emotion;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? audioFileUrl;
  final String? pdfFileUrl;
  final String? audioBookUrl;
  final Map<String, dynamic>? metadata;

  Diary({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    this.summary,
    required this.keywords,
    this.emotion,
    required this.createdAt,
    this.updatedAt,
    this.audioFileUrl,
    this.pdfFileUrl,
    this.audioBookUrl,
    this.metadata,
  });

  factory Diary.fromJson(Map<String, dynamic> json) => _$DiaryFromJson(json);
  Map<String, dynamic> toJson() => _$DiaryToJson(this);
}

@JsonSerializable()
class DiaryListResponse {
  final List<Diary> diaries;
  final int total;
  final int page;
  final int pageSize;

  DiaryListResponse({
    required this.diaries,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory DiaryListResponse.fromJson(Map<String, dynamic> json) =>
      _$DiaryListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$DiaryListResponseToJson(this);
}

@JsonSerializable()
class DiaryCreateRequest {
  final String audioFileUrl;
  final Map<String, dynamic>? calendarEvents;

  DiaryCreateRequest({
    required this.audioFileUrl,
    this.calendarEvents,
  });

  Map<String, dynamic> toJson() => _$DiaryCreateRequestToJson(this);
}

@JsonSerializable()
class DiaryCreateResponse {
  final Diary diary;
  final String? processingStatus;

  DiaryCreateResponse({
    required this.diary,
    this.processingStatus,
  });

  factory DiaryCreateResponse.fromJson(Map<String, dynamic> json) =>
      _$DiaryCreateResponseFromJson(json);
  Map<String, dynamic> toJson() => _$DiaryCreateResponseToJson(this);
}

