import 'package:flutter/material.dart';
import '../config/app_config.dart';

class OfflineView extends StatelessWidget {
  const OfflineView({
    super.key,
    required this.onRetry,
    this.isOffline = true,
    this.errorDetail,
  });

  final VoidCallback onRetry;
  final bool isOffline;
  final String? errorDetail;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppConfig.backgroundDark,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppConfig.cardDark,
              shape: BoxShape.circle,
              border: Border.all(color: AppConfig.borderDark),
            ),
            child: Icon(
              isOffline
                  ? Icons.wifi_off_rounded
                  : Icons.cloud_off_rounded,
              size: 48,
              color: AppConfig.primaryRed,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            isOffline ? 'No Internet Connection' : 'Unable to Reach Server',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppConfig.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isOffline
                ? 'Please check your Wi-Fi or mobile data. Hosting Baba will automatically sync as soon as you are back online.'
                : (errorDetail?.isNotEmpty == true
                    ? errorDetail!
                    : 'Something interrupted the connection to Hosting Baba. Tap retry to sync again.'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppConfig.textMuted,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: 180,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: const Text(
                'Retry Sync',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConfig.primaryRed,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

