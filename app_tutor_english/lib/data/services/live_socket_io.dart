import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

WebSocketChannel openLiveSocket(Uri endpoint, String token) => IOWebSocketChannel.connect(
  endpoint,
  headers: {'Authorization': 'Token $token'},
  connectTimeout: const Duration(seconds: 15),
  // Detects a dead network. Otherwise a lost Wi-Fi can stay silent for minutes.
  pingInterval: const Duration(seconds: 15),
);
