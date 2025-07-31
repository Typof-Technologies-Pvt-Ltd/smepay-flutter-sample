import 'package:flutter/material.dart';
import '../models/upi_app.dart';
import '../utils/app_colors.dart';

class PaymentAppButton extends StatelessWidget {
  final UpiApp app;
  final VoidCallback onTap;
  final bool isInstalled;

  const PaymentAppButton({
    super.key,
    required this.app,
    required this.onTap,
    this.isInstalled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: isInstalled ? Colors.transparent : AppColors.error.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: _getAppColor().withOpacity(0.1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  app.iconPath,
                  width: 32,
                  height: 32,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.payment,
                      color: _getAppColor(),
                      size: 32,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              app.displayName,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isInstalled ? AppColors.textPrimary : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (!isInstalled) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Install',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.warning,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getAppColor() {
    switch (app.name) {
      case 'phonepe':
        return AppColors.phonepe;
      case 'gpay':
        return AppColors.gpay;
      case 'paytm':
        return AppColors.paytm;
      case 'bhim':
        return AppColors.bhim;
      case 'amazonpay':
        return AppColors.amazonPay;
      case 'mobikwik':
        return AppColors.mobikwik;
      case 'freecharge':
        return AppColors.freecharge;
      case 'whatsapp':
        return AppColors.whatsapp;
      default:
        return AppColors.primary;
    }
  }
}
