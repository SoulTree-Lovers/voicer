import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voicer/model/diary.dart';
import 'package:voicer/repository/api_client.dart';
import 'package:voicer/repository/diary_repository.dart';

final diaryRepositoryProvider = Provider<DiaryRepository>((ref) {
  return DiaryRepository(ref.watch(apiClientProvider));
});

final diaryListProvider = FutureProvider.family<DiaryListResponse, ({int page, int pageSize})>((ref, params) async {
  final repository = ref.watch(diaryRepositoryProvider);
  return await repository.getDiaries(page: params.page, pageSize: params.pageSize);
});

final diaryDetailProvider = FutureProvider.family<Diary, String>((ref, diaryId) async {
  final repository = ref.watch(diaryRepositoryProvider);
  return await repository.getDiary(diaryId);
});

final diaryCreateProvider = StateNotifierProvider<DiaryCreateNotifier, DiaryCreateState>((ref) {
  return DiaryCreateNotifier(ref.watch(diaryRepositoryProvider));
});

class DiaryCreateState {
  final bool isUploading;
  final bool isProcessing;
  final Diary? diary;
  final String? error;
  final double? uploadProgress;

  DiaryCreateState({
    this.isUploading = false,
    this.isProcessing = false,
    this.diary,
    this.error,
    this.uploadProgress,
  });

  DiaryCreateState copyWith({
    bool? isUploading,
    bool? isProcessing,
    Diary? diary,
    String? error,
    double? uploadProgress,
  }) {
    return DiaryCreateState(
      isUploading: isUploading ?? this.isUploading,
      isProcessing: isProcessing ?? this.isProcessing,
      diary: diary ?? this.diary,
      error: error,
      uploadProgress: uploadProgress,
    );
  }
}

class DiaryCreateNotifier extends StateNotifier<DiaryCreateState> {
  final DiaryRepository _repository;

  DiaryCreateNotifier(this._repository) : super(DiaryCreateState());

  Future<Diary?> createDiary(
    String audioFilePath, {
    Map<String, dynamic>? calendarEvents,
  }) async {
    state = state.copyWith(
      isUploading: true,
      error: null,
      uploadProgress: 0.0,
    );

    try {
      final response = await _repository.createDiary(
        audioFilePath,
        calendarEvents: calendarEvents,
      );

      state = state.copyWith(
        isUploading: false,
        isProcessing: response.processingStatus != null,
        diary: response.diary,
      );

      return response.diary;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  void reset() {
    state = DiaryCreateState();
  }
}

