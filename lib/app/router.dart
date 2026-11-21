import 'package:go_router/go_router.dart';

import '../features/items/presentation/home_page.dart';
import '../features/items/presentation/item_form_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/taxonomy/presentation/classifier_management_page.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomePage()),
    GoRoute(
      path: '/item/new',
      builder: (context, state) => const ItemFormPage(),
    ),
    GoRoute(
      path: '/item/:id/edit',
      builder: (context, state) =>
          ItemFormPage(itemId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
      routes: [
        GoRoute(
          path: 'categories-rooms',
          builder: (context, state) => const ClassifierManagementPage(),
        ),
      ],
    ),
  ],
);
