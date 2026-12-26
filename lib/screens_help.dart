import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens_order.dart';
import 'screens_shop.dart';
import 'theme.dart';
import 'widgets.dart';

/// Help screen: call, WhatsApp, email, FAQ aur order help.
class HelpScreen extends StatelessWidget {
  final AppState state;
  const HelpScreen({super.key, required this.state});

  void _contact(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
            child: const Text('Theek hai'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          bottomNavigationBar: floatingCart(context, state),
          appBar: AppBar(title: const Text('Help')),
          body: ResponsiveBody(
            maxWidth: 760,
            child: ListView(
              padding: const EdgeInsets.only(top: 16, bottom: 32),
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[AppColors.primaryDark, AppColors.primaryLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Koi dikkat hai?',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w900)),
                      SizedBox(height: 6),
                      Text(
                          'Order, delivery ya payment - hum madad ke liye yahan hain. Store subah 8 se raat 10 baje tak open rehta hai.',
                          style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                const SectionTitle(title: 'Humse baat karo'),
                Row(children: <Widget>[
                  _contactCard(
                    context,
                    Icons.call,
                    'Call karo',
                    'Turant baat',
                    () => _contact(context, 'Call karo',
                        'Demo mode: real support number launch par add hoga. Abhi ke liye order help se apna order check karo.'),
                  ),
                  const SizedBox(width: 12),
                  _contactCard(
                    context,
                    Icons.chat_bubble_outline,
                    'WhatsApp',
                    'Chat par madad',
                    () => _contact(context, 'WhatsApp',
                        'Demo mode: WhatsApp support number launch par add hoga.'),
                  ),
                  const SizedBox(width: 12),
                  _contactCard(
                    context,
                    Icons.email_outlined,
                    'Email',
                    'Likhit jawab',
                    () => _contact(context, 'Email',
                        'Demo mode: support email launch par add hoga.'),
                  ),
                ]),
                const SectionTitle(title: 'Order help'),
                _helpRow(
                  context,
                  Icons.receipt_long_outlined,
                  'Mere orders dekho',
                  'Order status aur tracking yahan milega',
                  () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => OrdersScreen(state: state))),
                ),
                _helpRow(
                  context,
                  Icons.shopping_cart_outlined,
                  'Mera cart',
                  'Cart mein rakha samaan dekho',
                  () => openCart(context, state),
                ),
                _helpRow(
                  context,
                  Icons.request_quote_outlined,
                  'Bulk quote maango',
                  'Bade order ke liye custom price',
                  () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => BulkQuoteScreen(state: state))),
                ),
                const SectionTitle(title: 'Aksar puche jaane wale sawaal'),
                const _Faq(
                  question: 'Delivery kitni der mein hoti hai?',
                  answer:
                      'Express delivery 30 minute mein hoti hai. Standard delivery aaj shaam tak, aur Scheduled mein aap apni date/time choose kar sakte ho.',
                ),
                const _Faq(
                  question: 'Kya minimum quantity zaroori hai?',
                  answer:
                      'Nahi. Splyzo par no minimum quantity hai - chhota order bhi chalega, ek bag cement bhi manga sakte ho.',
                ),
                const _Faq(
                  question: 'Payment kaise kar sakte hain?',
                  answer:
                      'Cash on Delivery, UPI, Card aur Bank Transfer - checkout par jo suvidha ho wo choose karo.',
                ),
                const _Faq(
                  question: 'Store kab open rehta hai?',
                  answer:
                      'Store subah 8:00 AM se raat 10:00 PM tak open rehta hai. Band hone par home screen par "Opens 8 AM" dikhega.',
                ),
                const _Faq(
                  question: 'Material kitna lagega, kaise pata chalega?',
                  answer:
                      'Home screen par Quantity Calculator hai - cement, bricks, paint aur tiles ka hisaab area daalte hi mil jata hai, aur wahi se cart mein add ho jata hai.',
                ),
                const _Faq(
                  question: 'Jo product chahiye wo nahi mil raha, kya karoon?',
                  answer:
                      'Category screen ke neeche "Suggest a product" card hai. Wahan product ka naam bhejo, hamari team use catalog mein add karne ki koshish karegi.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _contactCard(BuildContext context, IconData icon, String title,
      String subtitle, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 6),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border)),
          child: Column(children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                  color: Color(0xFFFFEFE0), shape: BoxShape.circle),
              child: Icon(icon, color: AppColors.orange, size: 24),
            ),
            const SizedBox(height: 10),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                    fontSize: 13.5)),
            const SizedBox(height: 2),
            Text(subtitle,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: AppColors.textGrey, fontSize: 11.5)),
          ]),
        ),
      ),
    );
  }

  Widget _helpRow(BuildContext context, IconData icon, String title,
      String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: AppColors.mintSoft,
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark)),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textGrey)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textGrey),
        ]),
      ),
    );
  }
}

class _Faq extends StatelessWidget {
  final String question;
  final String answer;
  const _Faq({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border)),
      child: ExpansionTile(
        shape: const Border(),
        title: Text(question,
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: AppColors.textDark)),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(answer,
                  style:
                      const TextStyle(color: AppColors.textGrey, height: 1.45)),
            ),
          ),
        ],
      ),
    );
  }
}
