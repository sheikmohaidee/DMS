// ignore_for_file: deprecated_member_use
import 'package:beez_dms/app/sales_app_flow.dart';
import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/app/load_app_flow.dart';
import 'package:beez_dms/features/eod/end_of_day_screen.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/routes/provider/route_inventory_repository.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/po_app_flow.dart';

class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final routeInventory = ref
        .read(routeInventoryRepositoryProvider.notifier)
        .getRouteInventory(user!.userId);
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 111, 107, 107),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment(1, -3),
            colors: <Color>[
              Color(0xDA212121),
              Color(0x54424242),
            ],
            tileMode: TileMode.mirror,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const HeaderSection(
                showDate: true,
              ),
              OptionCard(
                icon: Icons.shopping_cart_checkout,
                title: 'Take Order',
                subtitle: 'Take orders from customers',
                onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const App()),
                  (Route<dynamic> route) => false,
                ),
              ),
              OptionCard(
                icon: Icons.local_shipping,
                title: 'Sell Product',
                subtitle: 'Distribute the product to customer',
                onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const App()),
                  (Route<dynamic> route) => false,
                ),
              ),
              if (user.role == AppContext.admin.name)
                OptionCard(
                  icon: Icons.shopping_cart,
                  title: 'Purchase Order',
                  subtitle: 'Get product from supplier',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PoAppFlow(),
                    ),
                  ),
                ),
              FutureBuilder<List<RouteModel>>(
                future: routeInventory,
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    return OptionCard(
                      icon: Icons.close,
                      title: 'End of Day',
                      subtitle: 'Return products to warehouse',
                      onTap: () async {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => EndOfDayScreen(
                                  routeModel: snapshot.data!.length == 1
                                      ? snapshot.data!.first
                                      : snapshot.data!.firstWhere(
                                          (element) =>
                                              element.status !=
                                              RouteStatus.closed,
                                          orElse: () => snapshot.data!.last))),
                        );
                      },
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HeaderSection extends ConsumerWidget {
  const HeaderSection({
    super.key,
    this.trailing,
    this.showDate,
  });

  final Widget? trailing;
  final bool? showDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String dateTime =
        DateFormat('EEEE\n d MMMM yyyy').format(DateTime.now());

    final user = ref.watch(userProvider);

    return Padding(
      padding: const EdgeInsets.only(left: 15, right: 10, top: 60),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "Hello, ${user?.name}",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text("👋", style: TextStyle(fontSize: 20)),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    "Welcome Back",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              trailing ?? Container(),
              // const CircleAvatar(
              //   radius: 20,
              //   backgroundColor: Color(0xFFF3F3F3),
              //   child: Icon(Icons.person, color: Colors.black38),
              // ),
            ],
          ),
          if (showDate ?? false) ...[
            SizedBox(height: MediaQuery.of(context).size.height * 0.05),
            const Text(
              "Today",
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              dateTime,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.05),
          ]
        ],
      ),
    );
  }
}

class OptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final ValueGetter onTap;
  const OptionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          width: double.infinity,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFCD67B), // light yellow
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F3),
                  borderRadius: BorderRadius.circular(60),
                ),
                child: const Icon(Icons.arrow_forward_rounded,
                    size: 24, color: Colors.black45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
