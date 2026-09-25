import 'package:bloc_examples/payments/models/payment_history_model.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PaymentTile extends StatelessWidget {
  const PaymentTile({super.key, required this.payment});
  final PaymentHistoryModel payment;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(16),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(16),
      ),
      backgroundColor: AppColors.surface,
      collapsedBackgroundColor: AppColors.surface,
      splashColor: AppColors.surface2,
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 16,
        children: [
          Text(
            payment.amountInRupees.toString(),
            style: const TextStyle(color: AppColors.text, fontSize: 14),
          ),
          Expanded(
            child: Text(
              DateFormat('dd/MMM/yyyy').format(payment.createdAt),
              textAlign: TextAlign.end,
              style: const TextStyle(color: AppColors.muted, fontSize: 14),
            ),
          ),
        ],
      ),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      expandedAlignment: Alignment.centerLeft,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 16,
          children: [
            const Expanded(
              flex: 2,
              child: Text(
                'Payment id :',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                payment.id,
                style: const TextStyle(color: AppColors.text, fontSize: 12),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 16,
            children: [
              const Expanded(
                flex: 2,
                child: Text(
                  'Payment amount :',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  payment.amountInRupees.toString(),
                  style: const TextStyle(color: AppColors.text, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 16,
          children: [
            const Expanded(
              flex: 2,
              child: Text(
                'Razorpay id :',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  // fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                payment.razorpayPaymentId ?? '',
                style: const TextStyle(color: AppColors.text, fontSize: 12),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 16,
            children: [
              const Expanded(
                flex: 2,
                child: Text(
                  'Payment method :',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  payment.paymentMethod ?? '',
                  style: const TextStyle(color: AppColors.text, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 16,
          children: [
            const Expanded(
              flex: 2,
              child: Text(
                'Payment receipt :',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                payment.receipt ?? '',
                style: const TextStyle(color: AppColors.text, fontSize: 12),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 16,
            children: [
              const Expanded(
                flex: 2,
                child: Text(
                  'Created at :',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  DateFormat('dd MMM yyyy').format(payment.createdAt),
                  style: const TextStyle(color: AppColors.text, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        if (payment.paidAt != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 16,
            children: [
              const Expanded(
                flex: 2,
                child: Text(
                  'Paid at :',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  DateFormat('dd MMM yyyy').format(payment.paidAt!),
                  style: const TextStyle(color: AppColors.text, fontSize: 12),
                ),
              ),
            ],
          )
        else if (payment.failedAt != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 16,
            children: [
              const Expanded(
                flex: 2,
                child: Text(
                  'Failed at :',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  DateFormat('dd MMM yyyy').format(payment.failedAt!),
                  style: const TextStyle(color: AppColors.text, fontSize: 12),
                ),
              ),
            ],
          ),
        if (payment.errorReason != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 16,
              children: [
                const Expanded(
                  flex: 2,
                  child: Text(
                    'Failed due to :',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    payment.errorReason ?? '',
                    style: const TextStyle(color: AppColors.text, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 16,
            children: [
              const Expanded(
                flex: 2,
                child: Text(
                  'status :',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  payment.status,
                  style: const TextStyle(color: AppColors.text, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        // Padding(
        //   padding: const EdgeInsets.symmetric(
        //     vertical: 32,
        //   ),
        //   child: Row(
        //     crossAxisAlignment: CrossAxisAlignment.center,
        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //     spacing: 16,
        //     children: [
        //       Expanded(
        //         flex: 2,
        //         child: Text(
        //           'Fullfilment status :',
        //           style: TextStyle(
        //             color: AppColors.muted,
        //             fontSize: 12,
        //           ),
        //         ),
        //       ),
        //       Expanded(
        //         flex: 3,
        //         child: Text(
        //           payment.fulfilmentStatus ?? '',
        //           style: TextStyle(
        //             color: AppColors.text,
        //             fontSize: 12,
        //           ),
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
        // if (payment.errorDescription != null)
        //   Row(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //     spacing: 16,
        //     children: [
        //       Expanded(
        //         flex: 2,
        //         child: Text(
        //           'Failed due to :',
        //           style: TextStyle(
        //             color: AppColors.muted,
        //             fontSize: 12,
        //           ),
        //         ),
        //       ),
        //       Expanded(
        //         flex: 3,
        //         child: Text(
        //           payment.errorDescription ?? '',
        //           style: TextStyle(
        //             color: AppColors.text,
        //             fontSize: 12,
        //           ),
        //         ),
        //       ),
        //     ],
        //   ),
        // Align(
        //   alignment: AlignmentGeometry.centerRight,
        //   child: IconButton(
        //     onPressed: () {
        //       controller.refreshStatus();
        //     },
        //     icon: Icon(Icons.refresh, size: 16, color: AppColors.text),
        //   ),
        // ),
      ],
    );
  }
}
