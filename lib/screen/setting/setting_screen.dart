import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:voicer/provider/auth_provider.dart';

class SettingScreen extends ConsumerWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('설정'),
      ),
      body: ListView(
        children: [
          // 사용자 정보
          ListTile(
            leading: CircleAvatar(
              child: Text(
                authState.user?.name?.substring(0, 1) ??
                    authState.user?.email.substring(0, 1).toUpperCase() ??
                    'U',
              ),
            ),
            title: Text(authState.user?.name ?? '사용자'),
            subtitle: Text(authState.user?.email ?? ''),
          ),
          const Divider(),
          // 캘린더 연동
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text('캘린더 연동'),
            subtitle: const Text('Google Calendar 또는 Outlook 연동'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showCalendarConnectDialog(context, ref);
            },
          ),
          const Divider(),
          // 알림 설정
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('알림 설정'),
            trailing: Switch(
              value: true, // 실제로는 SharedPreferences에서 가져오기
              onChanged: (value) {
                // 알림 설정 저장
              },
            ),
          ),
          const Divider(),
          // 로그아웃
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              '로그아웃',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              _showLogoutDialog(context, ref);
            },
          ),
        ],
      ),
    );
  }

  void _showCalendarConnectDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('캘린더 연동'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Google Calendar'),
              onTap: () {
                Navigator.pop(context);
                // Google Calendar 연동 로직
                _connectGoogleCalendar(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('Outlook Calendar'),
              onTap: () {
                Navigator.pop(context);
                // Outlook Calendar 연동 로직
                _connectOutlookCalendar(context, ref);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
        ],
      ),
    );
  }

  Future<void> _connectGoogleCalendar(
    BuildContext context,
    WidgetRef ref,
  ) async {
    // Google Sign In을 사용한 캘린더 연동
    // 실제 구현 시 google_sign_in 패키지 사용
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Google Calendar 연동 기능은 구현 중입니다.')),
    );
  }

  Future<void> _connectOutlookCalendar(
    BuildContext context,
    WidgetRef ref,
  ) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Outlook Calendar 연동 기능은 구현 중입니다.')),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('로그아웃'),
        content: const Text('정말 로그아웃하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            child: const Text(
              '로그아웃',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

