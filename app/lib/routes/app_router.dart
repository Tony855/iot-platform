import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../ui/pages/splash/splash_page.dart';
import '../ui/pages/auth/login_page.dart';
import '../ui/pages/auth/register_page.dart';
import '../ui/pages/auth/forgot_password_page.dart';
import '../ui/pages/home/home_page.dart';
import '../ui/pages/device/device_list_page.dart';
import '../ui/pages/device/device_detail_page.dart';
import '../ui/pages/device/device_control_page.dart';
import '../ui/pages/device/device_map_page.dart';
import '../ui/pages/map/map_center_page.dart';
import '../ui/pages/message/message_center_page.dart';
import '../ui/pages/ota/ota_center_page.dart';
import '../ui/pages/scene/scene_list_page.dart';
import '../ui/pages/scene/scene_edit_page.dart';
import '../ui/pages/profile/profile_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/devices',
      builder: (context, state) => const DeviceListPage(),
    ),
    GoRoute(
      path: '/devices/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return DeviceDetailPage(deviceId: id);
      },
    ),
    GoRoute(
      path: '/devices/:id/control',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return DeviceControlPage(deviceId: id);
      },
    ),
    GoRoute(
      path: '/devices/:id/map',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return DeviceMapPage(deviceId: id);
      },
    ),
    GoRoute(
      path: '/map',
      builder: (context, state) => const MapCenterPage(),
    ),
    GoRoute(
      path: '/messages',
      builder: (context, state) => const MessageCenterPage(),
    ),
    GoRoute(
      path: '/ota',
      builder: (context, state) => const OtaCenterPage(),
    ),
    GoRoute(
      path: '/scenes',
      builder: (context, state) => const SceneListPage(),
    ),
    GoRoute(
      path: '/scenes/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        return SceneEditPage(sceneId: id);
      },
    ),
    GoRoute(
      path: '/scenes/new/edit',
      builder: (context, state) => const SceneEditPage(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfilePage(),
    ),
  ],
);
