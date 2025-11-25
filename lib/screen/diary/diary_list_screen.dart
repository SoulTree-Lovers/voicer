import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:voicer/core/theme/app_theme.dart';
import 'package:voicer/core/util/date_util.dart';
import 'package:voicer/model/diary.dart';
import 'package:voicer/model/emotion.dart';
import 'package:voicer/provider/diary_provider.dart';

class DiaryListScreen extends ConsumerStatefulWidget {
  const DiaryListScreen({super.key});

  @override
  ConsumerState<DiaryListScreen> createState() => _DiaryListScreenState();
}

class _DiaryListScreenState extends ConsumerState<DiaryListScreen> {
  int _currentPage = 1;
  final int _pageSize = 20;

  @override
  Widget build(BuildContext context) {
    final diaryListAsync = ref.watch(
      diaryListProvider((page: _currentPage, pageSize: _pageSize)),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('일기 목록'),
      ),
      body: diaryListAsync.when(
        data: (response) {
          if (response.diaries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.book_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '아직 작성한 일기가 없습니다',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context.push('/record'),
                    child: const Text('첫 일기 작성하기'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(
                diaryListProvider((page: _currentPage, pageSize: _pageSize)),
              );
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: response.diaries.length,
              itemBuilder: (context, index) {
                final diary = response.diaries[index];
                return _DiaryListItem(
                  diary: diary,
                  onTap: () => context.push('/diary/${diary.id}'),
                );
              },
            ),
          );
        },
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
                onPressed: () {
                  ref.invalidate(
                    diaryListProvider((page: _currentPage, pageSize: _pageSize)),
                  );
                },
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiaryListItem extends StatelessWidget {
  final Diary diary;
  final VoidCallback onTap;

  const _DiaryListItem({
    required this.diary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      DateUtil.formatDate(diary.createdAt),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  if (diary.emotion != null)
                    _EmotionChip(emotion: diary.emotion!),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                diary.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              if (diary.summary != null)
                Text(
                  diary.summary!,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              if (diary.keywords.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: diary.keywords.take(3).map((keyword) {
                    return Chip(
                      label: Text(
                        keyword,
                        style: const TextStyle(fontSize: 10),
                      ),
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getEmotionColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getEmotionColor(), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.mood,
            size: 12,
            color: _getEmotionColor(),
          ),
          const SizedBox(width: 4),
          Text(
            _getEmotionText(),
            style: TextStyle(
              color: _getEmotionColor(),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

