import 'dart:async';
import 'dart:io';
import 'internet_state_service.dart';

class InternetStateServiceInternetPlusImplementation
    implements InternetStateService {
  @override
  Future<bool> isConnected() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<bool> connectionStream() {
    late StreamController<bool> controller;
    Timer? timer;

    controller = StreamController<bool>.broadcast(
      onListen: () {
        // Emit initial status
        isConnected().then((value) {
          if (!controller.isClosed) controller.add(value);
        });

        // Periodic checks
        timer = Timer.periodic(const Duration(seconds: 10), (_) async {
          if (!controller.isClosed) {
            final status = await isConnected();
            controller.add(status);
          }
        });
      },
      onCancel: () {
        timer?.cancel();
      },
    );

    return controller.stream;
  }
}
