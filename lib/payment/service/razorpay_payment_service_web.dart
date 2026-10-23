import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import '../../core/config/app_config.dart';
import 'payment_gateway.dart';

@JS('Razorpay')
extension type RazorpayJS._(JSObject _) implements JSObject {
  external factory RazorpayJS(JSObject options);
  external void open();
}

class RazorpayPaymentService implements PaymentGateway {
  bool _disposed = false;

  @override
  void openCheckout({
    required double amount,
    required String name,
    required String description,
    required String email,
    required String contact,
    String? orderId,
    required void Function(PaymentSuccessResult result) onSuccess,
    required void Function(String message) onFailure,
  }) {
    if (_disposed) {
      onFailure('Unable to open payment gateway.');
      return;
    }

    if (!AppConfig.hasRazorpayKey) {
      onFailure('Razorpay Key ID is not configured.');
      return;
    }

    try {
      final options = JSObject()
        ..setProperty('key'.toJS, AppConfig.razorpayKeyId.toJS)
        ..setProperty('amount'.toJS, (amount * 100).round().toJS)
        ..setProperty('currency'.toJS, 'INR'.toJS)
        ..setProperty('name'.toJS, name.toJS)
        ..setProperty('description'.toJS, description.toJS);

      final prefill = JSObject()
        ..setProperty('email'.toJS, email.toJS)
        ..setProperty('contact'.toJS, contact.toJS);
      options.setProperty('prefill'.toJS, prefill);

      final theme = JSObject()..setProperty('color'.toJS, '#673AB7'.toJS);
      options.setProperty('theme'.toJS, theme);

      options.setProperty(
        'handler'.toJS,
        ((JSObject response) {
          final paymentId =
              response.getProperty<JSAny?>('razorpay_payment_id'.toJS);
          final razorpayOrderId =
              response.getProperty<JSAny?>('razorpay_order_id'.toJS);
          final signature =
              response.getProperty<JSAny?>('razorpay_signature'.toJS);

          onSuccess(
            PaymentSuccessResult(
              paymentId: paymentId?.dartify()?.toString(),
              orderId: razorpayOrderId?.dartify()?.toString(),
              signature: signature?.dartify()?.toString(),
            ),
          );
        }).toJS,
      );

      final modal = JSObject()
        ..setProperty(
          'ondismiss'.toJS,
          (() {
            onFailure('Payment cancelled.');
          }).toJS,
        );
      options.setProperty('modal'.toJS, modal);

      if (orderId != null && orderId.trim().isNotEmpty) {
        options.setProperty('order_id'.toJS, orderId.trim().toJS);
      }

      final razorpay = RazorpayJS(options);
      razorpay.open();
    } catch (e) {
      onFailure('Unable to open payment gateway.');
    }
  }

  @override
  void dispose() {
    _disposed = true;
  }
}
