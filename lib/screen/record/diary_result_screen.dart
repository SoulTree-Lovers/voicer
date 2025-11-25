import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:voicer/core/theme/app_theme.dart';
import 'package:voicer/core/util/date_util.dart';
import 'package:voicer/model/emotion.dart';
import 'package:voicer/provider/diary_provider.dart';
import 'package:voicer/repository/api_client.dart';
import 'package:voicer/repository/diary_repository.dart';

class DiaryResultScreen extends ConsumerWidget {
  final String? diaryId;

  const DiaryResultScreen({super.key, this.diaryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (diaryId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('일기 결과')),
        body: const Center(child: Text('일기 ID가 없습니다.')),
      );
    }

    final diaryAsync = ref.watch(diaryDetailProvider(diaryId!));

    return Scaffold(
      appBar: AppBar(
        title: const Text('일기 결과'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // 공유 기능 구현
            },
          ),
        ],
      ),
      body: diaryAsync.when(
        data: (diary) => SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 날짜 및 감정 카드
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateUtil.formatDate(diary.createdAt),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateUtil.formatTime(diary.createdAt),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (diary.emotion != null)
                        _EmotionChip(emotion: diary.emotion!),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // 제목
              Text(
                diary.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              // 요약
              if (diary.summary != null) ...[
                Card(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '요약',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(diary.summary!),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              // 본문
              Text(
                diary.content,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              // 키워드
              if (diary.keywords.isNotEmpty) ...[
                const Text(
                  '키워드',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: diary.keywords.map((keyword) {
                    return Chip(
                      label: Text(keyword),
                      backgroundColor: AppTheme.secondaryColor.withOpacity(0.1),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
              ],
              // 액션 버튼
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // PDF 다운로드
                        _downloadPdf(context, ref, diaryId!);
                      },
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text('PDF 다운로드'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push('/diary/$diaryId');
                      },
                      icon: const Icon(Icons.visibility),
                      label: const Text('상세 보기'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('오류: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('돌아가기'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _downloadPdf(
    BuildContext context,
    WidgetRef ref,
    String diaryId,
  ) async {
    try {
      final repository = DiaryRepository(ApiClient(DioClient.createDio()));
      final response = await repository.downloadDiaryPdf(diaryId);
      // PDF 다운로드 처리 (path_provider 사용)
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF 다운로드가 시작되었습니다.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF 다운로드 실패: $e')),
        );
      }
    }
  }
}

class _EmotionChip extends StatelessWidget {
  final Emotion emotion;

  const _EmotionChip({required this.emotion});

  Color _getEmotionColor() {
    switch (emotion.type) {
      case EmotionType.happy:
        return Colors.amber;
      case EmotionType.sad:
        return Colors.blue;
      case EmotionType.angry:
        return Colors.red;
      case EmotionType.anxious:
        return Colors.orange;
      case EmotionType.calm:
        return Colors.green;
      case EmotionType.excited:
        return Colors.purple;
      case EmotionType.neutral:
        return Colors.grey;
    }
  }

  String _getEmotionText() {
    switch (emotion.type) {
      case EmotionType.happy:
        return '행복';
      case EmotionType.sad:
        return '슬픔';
      case EmotionType.angry:
        return '화남';
      case EmotionType.anxious:
        return '불안';
      case EmotionType.calm:
        return '평온';
      case EmotionType.excited:
        return '흥분';
      case EmotionType.neutral:
        return '중립';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getEmotionColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _getEmotionColor()),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.mood,
            size: 16,
            color: _getEmotionColor(),
          ),
          const SizedBox(width: 4),
          Text(
            _getEmotionText(),
            style: TextStyle(
              color: _getEmotionColor(),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

