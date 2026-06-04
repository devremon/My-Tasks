import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/subscription.dart';
import '../models/user.dart';
import '../services/hive_service.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/services.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final HiveService _hiveService = HiveService();

  void _showPaymentCode(String planTitle, double amount, String planType, int months) {
    final paymentCode = "F${DateTime.now().millisecondsSinceEpoch.toString().substring(4, 12)}";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Payment Code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Use this code in Fawry, Vodafone Cash or Paymob',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue, width: 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: Text(
                        paymentCode,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.copy, color: Colors.blue),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: paymentCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('✅ Code copied!'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Text(
              '$planTitle - $amount EGP',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'After payment, press "I Paid"',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _activateSubscription(planType, amount, months);
            },
            child: const Text('I Paid'),
          ),
        ],
      ),
    );
  }

  void _activateSubscription(String planType, double amount, int months) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) return;

    final now = DateTime.now();
    final expiryDate = DateTime(now.year, now.month + months, now.day);

    final subscription = Subscription(
      id: const Uuid().v4(),
      planType: planType,
      startDate: now,
      expiryDate: expiryDate,
      amount: amount,
      isActive: true,
    );

    final updatedUser = User(
      id: user.id,
      name: user.name,
      email: user.email,
      password: user.password,
      subscription: subscription,
    );

    authProvider.updateCurrentUser(updatedUser);
    _hiveService.updateUser(updatedUser);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Subscription activated successfully!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Plan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'You have reached the free limit (3 tasks)',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Upgrade now for unlimited tasks',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),

            _buildPlanCard("Monthly", 49.0, "1 month", 'monthly', 1, false),
            _buildPlanCard("3 Months", 129.0, "3 months", 'quarterly', 3, true, "Save 12%"),
            _buildPlanCard("6 Months", 229.0, "6 months", 'semi_annual', 6, false, "Save 22%"),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(String title, double price, String duration, String planType, int months, bool isPopular, [String? discount]) {
    return GestureDetector(
      onTap: () => _showPaymentCode(title, price, planType, months),
      child: Card(
        elevation: 4,
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: isPopular ? Border.all(color: Colors.amber, width: 2.5) : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isPopular) ...[
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text("Most Popular", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(duration, style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    if (discount != null) ...[
                      const SizedBox(height: 2),
                      Text(discount, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ]
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "$price EGP",
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}