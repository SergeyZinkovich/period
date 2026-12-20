import 'package:go_router/go_router.dart';
import '../../features/categories/presentation/screens/categories_screen.dart';
import '../../features/categories/presentation/screens/category_form_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/tasks/presentation/screens/main_tasks_screen.dart';
import '../../features/tasks/presentation/screens/task_detail_screen.dart';
import '../../features/tasks/presentation/screens/task_form_screen.dart';

class AppRouter {
  static const String main = '/';
  static const String newTask = '/tasks/new';
  static const String editTask = '/tasks/edit/:id';
  static const String taskDetail = '/tasks/detail/:id';
  static const String categories = '/categories';
  static const String newCategory = '/categories/new';
  static const String editCategory = '/categories/edit/:id';
  static const String settings = '/settings';

  static final router = GoRouter(
    initialLocation: main,
    routes: [
      GoRoute(
        path: main,
        builder: (context, state) => const MainTasksScreen(),
      ),
      GoRoute(
        path: newTask,
        builder: (context, state) => const TaskFormScreen(),
      ),
      GoRoute(
        path: editTask,
        builder: (context, state) {
          final idStr = state.pathParameters['id'];
          final id = int.tryParse(idStr ?? '');
          return TaskFormScreen(taskId: id);
        },
      ),
      GoRoute(
        path: taskDetail,
        builder: (context, state) {
          final idStr = state.pathParameters['id'];
          final id = int.parse(idStr!);
          return TaskDetailScreen(taskId: id);
        },
      ),
      GoRoute(
        path: categories,
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: newCategory,
        builder: (context, state) => const CategoryFormScreen(),
      ),
      GoRoute(
        path: editCategory,
        builder: (context, state) {
          final idStr = state.pathParameters['id'];
          final id = int.tryParse(idStr ?? '');
          return CategoryFormScreen(categoryId: id);
        },
      ),
      GoRoute(
        path: settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
