import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../constants/api_constants.dart';

class BreakingNews {
  const BreakingNews({
    required this.id,
    required this.title,
    required this.content,
    required this.publishedAt,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String content;
  final DateTime publishedAt;
  final String? imageUrl;
}

/// Realtime breaking-news alerts via WebSocket.
///
/// Disabled by default until the gateway exposes a WS route. Enable with:
/// `--dart-define=REALTIME_WS_ENABLED=true`
class BreakingNewsService extends ChangeNotifier {
  BreakingNewsService() {
    if (_realtimeEnabled) {
      _connect();
    }
  }

  static const _maxReconnectAttempts = 3;
  static const _baseReconnectDelay = Duration(seconds: 10);

  static bool get _realtimeEnabled {
    const fromEnv = String.fromEnvironment('REALTIME_WS_ENABLED');
    return fromEnv.toLowerCase() == 'true';
  }

  static const int _maxQueueLength = 10;

  final List<BreakingNews> _breakingNewsQueue = [];
  BreakingNews? _currentBreakingNews;
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  bool _disposed = false;

  BreakingNews? get currentBreakingNews => _currentBreakingNews;
  List<BreakingNews> get breakingNewsQueue =>
      List.unmodifiable(_breakingNewsQueue);

  void _connect() {
    if (_disposed || !_realtimeEnabled) return;

    _subscription?.cancel();
    _channel?.sink.close();

    try {
      final uri = Uri.parse(ApiConstants.webSocketUrl);
      _channel = WebSocketChannel.connect(uri);

      _subscription = _channel!.stream.listen(
        _handleBreakingNewsEvent,
        onError: _onSocketError,
        onDone: _onSocketClosed,
        cancelOnError: true,
      );
      _reconnectAttempts = 0;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Breaking news WS unavailable: $e');
      }
      _scheduleReconnect();
    }
  }

  void _onSocketError(Object error) {
    if (kDebugMode && _reconnectAttempts == 0) {
      debugPrint(
          'Breaking news WS error (realtime disabled after retries): $error');
    }
    _scheduleReconnect();
  }

  void _onSocketClosed() {
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed || !_realtimeEnabled) return;
    if (_reconnectAttempts >= _maxReconnectAttempts) return;

    _reconnectTimer?.cancel();
    _reconnectAttempts += 1;
    final delay = _baseReconnectDelay * _reconnectAttempts;

    _reconnectTimer = Timer(delay, () {
      if (!_disposed) _connect();
    });
  }

  void _handleBreakingNewsEvent(dynamic message) {
    try {
      final Map<String, dynamic> data;
      if (message is String) {
        final decoded = jsonDecode(message);
        if (decoded is! Map<String, dynamic>) return;
        data = decoded;
      } else if (message is Map<String, dynamic>) {
        data = message;
      } else {
        return;
      }

      if (data['type'] != 'breaking_news') return;

      final breakingNews = BreakingNews(
        id: data['id']?.toString() ?? '',
        title: data['title']?.toString() ?? '',
        content: data['content']?.toString() ?? '',
        publishedAt: DateTime.tryParse(
              data['publishedAt']?.toString() ?? '',
            ) ??
            DateTime.now(),
        imageUrl: data['imageUrl']?.toString(),
      );

      _breakingNewsQueue.add(breakingNews);
      // MEDIUM FIX: bound the queue. During high event rates (e.g. election
      // night) the queue would otherwise grow unbounded. Drop the oldest.
      if (_breakingNewsQueue.length > _maxQueueLength) {
        _breakingNewsQueue.removeRange(
            0, _breakingNewsQueue.length - _maxQueueLength);
      }
      if (_currentBreakingNews == null) {
        _showNextBreakingNews();
      }

      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error handling breaking news event: $e');
      }
    }
  }

  void _showNextBreakingNews() {
    if (_breakingNewsQueue.isEmpty) return;

    _currentBreakingNews = _breakingNewsQueue.removeAt(0);

    Future.delayed(const Duration(seconds: 30), () {
      if (!_disposed) dismissBreakingNews();
    });

    notifyListeners();
  }

  void dismissBreakingNews() {
    _currentBreakingNews = null;
    notifyListeners();
  }

  void dismissAllBreakingNews() {
    _currentBreakingNews = null;
    _breakingNewsQueue.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _channel?.sink.close();
    super.dispose();
  }
}

final breakingNewsServiceProvider =
    ChangeNotifierProvider<BreakingNewsService>((ref) {
  return BreakingNewsService();
});
