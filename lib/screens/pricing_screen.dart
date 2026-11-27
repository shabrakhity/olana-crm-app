import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart'; // <--- ضيف ده
import '../l10n/app_localizations.dart';

class PricingScreen extends StatelessWidget {
  const PricingScreen({super.key});

  // دالة لفتح لينك الدفع
  Future<void> _openPaymentLink(BuildContext context) async {
    final Uri url = Uri.parse('https://paymob.link/usjcQ'); // <--- اللينك بتاعك
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open payment link'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pricingTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.choosePlan, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(l10n.flexiblePlans, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),

            // خطة البداية
            _buildPricingCard(
              title: l10n.basicPlan,
              price: '199',
              period: l10n.aedMonth,
              features: [
                l10n.feature1,
                l10n.feature2,
                l10n.feature3,
                l10n.feature4,
              ],
              isPopular: false,
              context: context,
              onSubscribe: () => _openPaymentLink(context), // <--- ربط الزرار
            ),
            const SizedBox(height: 16),

            // خطة الاحترافية
            _buildPricingCard(
              title: l10n.professionalPlan,
              price: '399',
              period: l10n.aedMonth,
              features: [
                l10n.feature5,
                l10n.feature6,
                l10n.feature7,
                l10n.feature8,
                l10n.feature9,
              ],
              isPopular: true,
              context: context,
              onSubscribe: () => _openPaymentLink(context), // <--- ربط الزرار
            ),
            const SizedBox(height: 16),

            // خطة الشركات
            _buildPricingCard(
              title: l10n.enterprisePlan,
              price: l10n.onRequest,
              period: l10n.contactUs,
              features: [
                l10n.feature10,
                l10n.feature11,
                l10n.feature12,
                l10n.feature13,
              ],
              isPopular: false,
              context: context,
              onSubscribe: () => _openPaymentLink(context), // <--- ربط الزرار
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPricingCard({
    required String title,
    required String price,
    required String period,
    required List<String> features,
    required bool isPopular,
    required BuildContext context,
    required VoidCallback onSubscribe, // <--- ضيف ده
  }) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isPopular ? Border.all(color: Colors.blue, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isPopular)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(l10n.mostPopular, style: const TextStyle(color: Colors.white, fontSize: 12)),
              ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(price, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue)),
                const SizedBox(width: 8),
                Text(period, style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
            const SizedBox(height: 24),
            ...features.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(f)),
                ],
              ),
            )),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onSubscribe, // <--- نستخدم الدالة
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                ),
                child: Text(l10n.subscribeNow, style: const TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}