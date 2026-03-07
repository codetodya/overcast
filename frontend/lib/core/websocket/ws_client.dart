import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../constants.dart';
import '../../features/match/models/match_state_model.dart';

class WsClient {
  final String matchId;
  WebSocketChannel? _channel;
  StreamController<MatchStateModel>? _controller;
  Timer? _reconnectTimer;
  int _retryCount = 0;
  bool _disposed = false;

  static const int _maxRetries = 10;
  static const Duration _maxBackoff = Duration(seconds: 30);

  WsClient(this.matchId);

  Stream<MatchStateModel> get stream {
    _controller ??= StreamController<MatchStateModel>.broadcast(
      onListen: _connect,
      onCancel: dispose,
    );
    return _controller!.stream;
  }

  Future<void> _connect() async {
    if (_disposed) return;

    try {
      String? token;
      if (!kDevMode) {
        token = await FirebaseAuth.instance.currentUser?.getIdToken();
        if (token == null) return;
      }

      final uri = token != null
          ? Uri.parse('$kWsBaseUrl/$matchId?token=$token')
          : Uri.parse('$kWsBaseUrl/$matchId');
      _channel = WebSocketChannel.connect(uri);

      _channel!.stream.listen(
        (data) {
          _retryCount = 0;
          final json = jsonDecode(data as String) as Map<String, dynamic>;
          _controller?.add(MatchStateModel.fromJson(json));
        },
        onError: (error) => _scheduleReconnect(),
        onDone: _scheduleReconnect,
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_disposed || _retryCount >= _maxRetries) return;

    final delay = Duration(
      milliseconds: min(
        _maxBackoff.inMilliseconds,
        1000 * pow(2, _retryCount).toInt(),
      ),
    );
    _retryCount++;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, _connect);
  }

  void dispose() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _controller?.close();
    _controller = null;
  }
}
