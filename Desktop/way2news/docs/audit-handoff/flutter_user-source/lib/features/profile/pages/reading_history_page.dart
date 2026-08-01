import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/constants/api_constants.dart';
import '../../../core/error/failure_user_message.dart';
import '../../../core/network/api_exception_mapper.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../shared/widgets/widgets.dart';

final readingHistoryProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get<dynamic>(ApiConstants.meHistory);
  final data = response.data;
  if (data is List) {
    return data.whereType<Map<String, dynamic>>().toList();
  }
  if (data is Map && data['items'] is List) {
    return (data['items'] as List).whereType<Map<String, dynamic>>().toList();
  }
  return const [];
});

class ReadingHistoryPage extends ConsumerWidget {
  const ReadingHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = !ref.watch(authStateProvider).isAuthenticated;
    if (isGuest) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reading history')),
        body: AppEmptyState(
          title: 'Sign in to view history',
          message: 'Your reading history syncs when you sign in.',
          icon: Icons.history_rounded,
          actionLabel: 'Sign in',
          onAction: () => context.push('/login'),
        ),
      );
    }

    final historyAsync = ref.watch(readingHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reading history')),
      body: historyAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, _) => AppErrorView(
          message: error is DioException
              ? mapDioExceptionToFailure(error).userMessage
              : 'Could not load reading history. Try again.',
          onRetry: () => ref.invalidate(readingHistoryProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return AppEmptyState(
              title: 'No reading history yet',
              message: 'Stories you open will show up here.',
              icon: Icons.history_rounded,
              actionLabel: 'Explore news',
              onAction: () => context.go('/home'),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              final articleId = item['articleId']?.toString() ?? '';

              // The history endpoint may return either:
              //  - a denormalized payload { title, excerpt, imageUrl, ... }  (preferred)
              //  - a sparse payload { articleId, createdAt }                  (older versions)
              // We display a useful title in either case instead of an opaque ID.
              final title = (item['title'] as String?)?.trim().isNotEmpty == true
                  ? item['title'] as String
                  : 'Story';
              final subtitle = (item['excerpt'] as String?)?.trim().isNotEmpty == true
                  ? item['excerpt'] as String
                  : null;
              final imageUrl = item['imageUrl'] as String?;
              final createdAtRaw = item['createdAt']?.toString();
              final createdAt = _parseDate(createdAtRaw);

              return ListTile(
                leading: imageUrl != null && imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          imageUrl,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _placeholderTile(),
                        ),
                      )
                    : _placeholderTile(),
                title: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (subtitle != null)
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (createdAt != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Read ${timeago.format(createdAt)}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                  ],
                ),
                isThreeLine: subtitle != null,
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: articleId.isEmpty
                    ? null
                    : () => context.push('/article/$articleId'),
              );
            },
          );
        },
      ),
    );
  }

  Widget _placeholderTile() => Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.article_outlined, color: Colors.grey),
      );

  DateTime? _parseDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}