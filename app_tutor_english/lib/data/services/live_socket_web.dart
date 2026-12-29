import 'package:web_socket_channel/web_socket_channel.dart';

// The browser WebSocket API has no custom headers. Only a one-use, short-lived
// constrained token is transmitted here, never the AI Studio credential.
WebSocketChannel openLiveSocket(Uri endpoint, String token) =>
    WebSocketChannel.connect(endpoint.replace(queryParameters: {'access_token': token}));
