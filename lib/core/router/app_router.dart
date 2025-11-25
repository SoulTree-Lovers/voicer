import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:voicer/provider/auth_provider.dart';
import 'package:voicer/screen/home/home_screen.dart';
import 'package:voicer/screen/diary/diary_detail_screen.dart';
import 'package:voicer/screen/diary/diary_list_screen.dart';
import 'package:voicer/screen/record/record_screen.dart';
import 'package:voicer/screen/record/diary_result_screen.dart';
import 'package:voicer/screen/setting/setting_screen.dart';
import 'package:voicer/screen/auth/login_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }
      if (isLoggedIn && isLoggingIn) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/record',
        name: 'record',
        builder: (context, state) => const RecordScreen(),
      ),
      GoRoute(
        path: '/diary',
        name: 'diary-list',
        builder: (context, state) => const DiaryListScreen(),
      ),
      GoRoute(
        path: '/diary/:id',
        name: 'diary-detail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DiaryDetailScreen(diaryId: id);
        },
      ),
      GoRoute(
        path: '/diary-result',
        name: 'diary-result',
        builder: (context, state) {
          final diaryId = state.uri.queryParameters['diaryId'];
          return DiaryResultScreen(diaryId: diaryId);
        },
      ),
      GoRoute(
        path: '/setting',
        name: 'setting',
        builder: (context, state) => const SettingScreen(),
      ),
    ],
  );
});

