import 'package:flutter/widgets.dart';

import '../bloc/payment_bloc.dart';
import '../bloc/payment_event.dart';

class PaymentLifecycleObserver with WidgetsBindingObserver {
  PaymentLifecycleObserver(this.bloc);

  final PaymentBloc bloc;

  void start() {
    WidgetsBinding.instance.addObserver(this);
  }

  void stop() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      bloc.add(const RecoverPendingPayment());
    }
  }
}
