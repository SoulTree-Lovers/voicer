import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:voicer/core/theme/app_theme.dart';
import 'package:voicer/provider/diary_provider.dart';

class RecordScreen extends ConsumerStatefulWidget {
  const RecordScreen({super.key});

  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends ConsumerState<RecordScreen> {
  FlutterSoundRecorder? _recorder;
  FlutterSoundPlayer? _player;
  bool _isRecording = false;
  bool _isPaused = false;
  bool _isPlaying = false;
  String? _recordedFilePath;
  Duration _recordDuration = Duration.zero;
  Duration _playDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initRecorder();
  }

  Future<void> _initRecorder() async {
    _recorder = FlutterSoundRecorder();
    _player = FlutterSoundPlayer();
    
    await _recorder!.openRecorder();
    await _player!.openPlayer();
  }

  @override
  void dispose() {
    _recorder?.closeRecorder();
    _player?.closePlayer();
    super.dispose();
  }

  Future<bool> _requestPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<void> _startRecording() async {
    if (!await _requestPermission()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('마이크 권한이 필요합니다.'),
          ),
        );
      }
      return;
    }

    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
      
      await _recorder!.startRecorder(
        toFile: filePath,
        codec: Codec.aacADTS,
      );

      setState(() {
        _isRecording = true;
        _isPaused = false;
        _recordedFilePath = filePath;
        _recordDuration = Duration.zero;
      });

      // 녹음 시간 업데이트
      _updateRecordDuration();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('녹음 시작 실패: $e')),
        );
      }
    }
  }

  void _updateRecordDuration() {
    if (_isRecording && !_isPaused) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted && _isRecording && !_isPaused) {
          setState(() {
            _recordDuration = Duration(seconds: _recordDuration.inSeconds + 1);
          });
          _updateRecordDuration();
        }
      });
    }
  }

  Future<void> _stopRecording() async {
    try {
      await _recorder!.stopRecorder();
      setState(() {
        _isRecording = false;
        _isPaused = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('녹음 중지 실패: $e')),
        );
      }
    }
  }

  Future<void> _playRecording() async {
    if (_recordedFilePath == null) return;

    try {
      await _player!.startPlayer(
        fromURI: _recordedFilePath,
        codec: Codec.aacADTS,
      );

      setState(() {
        _isPlaying = true;
      });

      _player!.onProgress!.listen((e) {
        if (mounted) {
          setState(() {
            _playDuration = e.position;
          });
        }
      });

      await _player!.onPlayerStateChanged!.firstWhere(
        (state) => state == PlayerState.isStopped,
      );

      setState(() {
        _isPlaying = false;
        _playDuration = Duration.zero;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('재생 실패: $e')),
        );
      }
    }
  }

  Future<void> _stopPlaying() async {
    await _player!.stopPlayer();
    setState(() {
      _isPlaying = false;
      _playDuration = Duration.zero;
    });
  }

  Future<void> _uploadAndCreateDiary() async {
    if (_recordedFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('녹음 파일이 없습니다.')),
      );
      return;
    }

    final file = File(_recordedFilePath!);
    if (!await file.exists()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('녹음 파일을 찾을 수 없습니다.')),
      );
      return;
    }

    final diary = await ref.read(diaryCreateProvider.notifier).createDiary(
      _recordedFilePath!,
    );

    if (diary != null && mounted) {
      context.push('/diary-result?diaryId=${diary.id}');
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref.read(diaryCreateProvider).error ?? '일기 생성에 실패했습니다.',
          ),
        ),
      );
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final diaryCreateState = ref.watch(diaryCreateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('음성 녹음'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 녹음 상태 표시
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isRecording
                      ? AppTheme.errorColor.withOpacity(0.1)
                      : AppTheme.primaryColor.withOpacity(0.1),
                  border: Border.all(
                    color: _isRecording
                        ? AppTheme.errorColor
                        : AppTheme.primaryColor,
                    width: 3,
                  ),
                ),
                child: Icon(
                  _isRecording ? Icons.mic : Icons.mic_none,
                  size: 80,
                  color: _isRecording
                      ? AppTheme.errorColor
                      : AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 32),
              // 녹음 시간
              Text(
                _formatDuration(_recordDuration),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 48),
              // 녹음 컨트롤 버튼
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_isRecording && _recordedFilePath != null) ...[
                    IconButton(
                      onPressed: _isPlaying ? _stopPlaying : _playRecording,
                      icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow),
                      iconSize: 48,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 24),
                  ],
                  ElevatedButton(
                    onPressed: _isRecording ? _stopRecording : _startRecording,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isRecording
                          ? AppTheme.errorColor
                          : AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                    child: Text(
                      _isRecording ? '녹음 중지' : '녹음 시작',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              // 업로드 버튼
              if (_recordedFilePath != null && !_isRecording)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: diaryCreateState.isUploading
                        ? null
                        : _uploadAndCreateDiary,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: diaryCreateState.isUploading
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('업로드 중...'),
                            ],
                          )
                        : const Text('일기 생성하기'),
                  ),
                ),
              if (diaryCreateState.uploadProgress != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: LinearProgressIndicator(
                    value: diaryCreateState.uploadProgress,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

