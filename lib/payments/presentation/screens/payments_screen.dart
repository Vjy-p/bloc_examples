import 'package:bloc_examples/payments/bloc/payment_bloc.dart';
import 'package:bloc_examples/payments/bloc/payment_event.dart';
import 'package:bloc_examples/payments/bloc/payment_state.dart';
import 'package:bloc_examples/payments/models/payment_status.dart';
import 'package:bloc_examples/payments/presentation/widgets/payment_tile.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PaymentBloc(),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          final state = context.read<PaymentBloc>().state;
          bool isExit = false;
          if (state.status == PaymentStatus.pending ||
              state.status == PaymentStatus.refundPending ||
              state.isLoading) {
            // isExit = await openExitDialog();
            isExit = false;
          } else {
            isExit = true;
          }
          if (isExit) {
            Navigator.of(context).pop();
          }
          // final bool isExit = await openExitDialog();
          // if (isExit) {
          //    Navigator.of(context).pop();
          // }
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: AppColors.background,
            title: const Text('Payments'),
          ),
          backgroundColor: AppColors.background,
          body: BlocBuilder<PaymentBloc, PaymentState>(
            builder: (context, state) {
              if (state.isLoadingHistory) {
                return const Center(
                  child: CircularProgressIndicator.adaptive(),
                );
              }

              if (state.payments.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<PaymentBloc>().add(const LoadPaymentHistory());
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 250),
                      Center(child: Text('No Payments Yet')),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  final bloc = context.read<PaymentBloc>();

                  bloc.add(const LoadPaymentHistory());

                  bloc.add(const RefreshPaymentStatus());
                },

                child: ListView.separated(
                  itemCount: state.payments.length,

                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),

                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),

                  itemBuilder: (context, index) {
                    final payment = state.payments[index];

                    return PaymentTile(payment: payment);
                  },
                  separatorBuilder: (context, index) {
                    return const SizedBox(height: 10);
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
