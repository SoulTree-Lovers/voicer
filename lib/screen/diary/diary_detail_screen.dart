import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:voicer/core/theme/app_theme.dart';
import 'package:voicer/core/util/date_util.dart';
import 'package:voicer/model/emotion.dart';
import 'package:voicer/provider/diary_provider.dart';
import 'package:voicer/repository/diary_repository.dart';
import 'package:voicer/repository/api_client.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class DiaryDetailScreen extends ConsumerWidget {
  final String diaryId;

  const DiaryDetailScreen({super.key, required this.diaryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diaryAsync = ref.watch(diaryDetailProvider(diaryId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('일기 상세'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // 공유 기능
            },
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('삭제', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'delete') {
                _showDeleteDialog(context, ref);
              }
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
              // 헤더 카드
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
                              DateUtil.formatDateTime(diary.createdAt),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (diary.updatedAt != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                '수정: ${DateUtil.formatDateTime(diary.updatedAt!)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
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
                  fontSize: 28,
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
                        const Row(
                          children: [
                            Icon(Icons.summarize, size: 20),
                            SizedBox(width: 8),
                            Text(
                              '요약',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          diary.summary!,
                          style: const TextStyle(fontSize: 14),
                        ),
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
                  height: 1.8,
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
                  if (diary.pdfFileUrl != null)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _downloadPdf(context, ref),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('PDF'),
                ),
              ),
                  if (diary.pdfFileUrl != null) const SizedBox(width: 8),
                  if (diary.audioBookUrl != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _playAudioBook(diary.audioBookUrl!),
                        icon: const Icon(Icons.headphones),
                        label: const Text('오디오북'),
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
  ) async {
    try {
      final repository = DiaryRepository(ApiClient(DioClient.createDio()));
      final response = await repository.downloadDiaryPdf(diaryId);

      if (response.statusCode == 200) {
        final directory = await getApplicationDocumentsDirectory();
        final diary = await ref.read(diaryDetailProvider(diaryId).future);
        final filePath = '${directory.path}/diary_${diary.id}.pdf';
        final file = File(filePath);
        await file.writeAsBytes(response.data);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('PDF가 저장되었습니다: $filePath'),
              action: SnackBarAction(
                label: '열기',
                onPressed: () {
                  // 파일 열기 (플랫폼별 처리 필요)
                },
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF 다운로드 실패: $e')),
        );
      }
    }
  }

  Future<void> _playAudioBook(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('일기 삭제'),
        content: const Text('정말 이 일기를 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final repository = DiaryRepository(ApiClient(DioClient.createDio()));
                await repository.deleteDiary(diaryId);
                if (context.mounted) {
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('일기가 삭제되었습니다.')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('삭제 실패: $e')),
                  );
                }
              }
            },
            child: const Text(
              '삭제',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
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

