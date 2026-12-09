import 'package:go_router/go_router.dart';

import '../features/notices/presentation/screens/notices_screen.dart';

/// One route only: notices open in place, there is no detail screen.
final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const NoticesScreen()),
  ],
);
