import 'package:web_socket_channel/web_socket_channel.dart';
import '../constants/api_constants.dart';

/// WebSocket client for realtime notifications and breaking news alerts.
class AppWebSocketClient {
  AppWebSocketClient({String? url}) : _url = url ?? ApiConstants.webSocketUrl;

  final String _url;
  WebSocketChannel? _channel;

  Stream<dynamic>? get stream => _channel?.stream;

  Future<void> connect({required String accessToken}) async {
    await disconnect();
    final uri = Uri.parse('$_url?token=$accessToken');
    _channel = WebSocketChannel.connect(uri);
  }

  void send(Map<String, dynamic> message) {
    _channel?.sink.add(message);
  }

  Future<void> disconnect() async {
    await _channel?.sink.close();
    _channel = null;
  }
}
