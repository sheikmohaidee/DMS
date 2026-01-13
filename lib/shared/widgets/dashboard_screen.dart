import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/orders/provider/customer_order_provider.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/chart.dart';
import 'package:beez_dms/shared/widgets/dashboard_card.dart';
import 'package:beez_dms/shared/widgets/invoice_wdget.dart';
import 'package:beez_dms/shared/widgets/salesperson_report_widget.dart';
import 'package:beez_dms/shared/widgets/routes_visited_wdget.dart';
import 'package:beez_dms/shared/widgets/top_sales_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardDetails = ref.watch(dashboardData);
    final user = ref.watch(userProvider);

    bool isAdmin = user!.role == AppContext.admin.name;

    final metrics = [
      if (isAdmin)
        MetricCardData(
            'Total cash',
            '$CURRENCY${dashboardDetails.allCashPayments.toStringAsFixed(2)}',
            Icons.payments),
      if (isAdmin)
        MetricCardData(
            'Total UPI',
            '$CURRENCY${dashboardDetails.allUpiPayments.toStringAsFixed(2)}',
            Icons.paypal),
      MetricCardData(
          'Visited Shops', '${dashboardDetails.shopVisited}', Icons.business),
      MetricCardData(
          'Pending Dues',
          '$CURRENCY${dashboardDetails.allPendingPayments}',
          Icons.pending_actions_outlined),
    ];

    return Scaffold(
      appBar: AppBarWidget(title: 'Dashboard', isVisibleBackArrow: false),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // const SizedBox(height: 100),
                        if (isAdmin) ...[
                          MetricCard(
                            data: MetricCardData(
                                'Total Sales',
                                '$CURRENCY${dashboardDetails.allSales.toStringAsFixed(2)}',
                                Icons.account_balance_wallet),
                            trailing: true,
                          ),
                          const SizedBox(height: 10),
                        ],
                   if (isAdmin)
  Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
        childAspectRatio: 2.1, // Lower number = taller cards = more room!
      ),
      itemBuilder: (context, index) => MetricCard(data: metrics[index]),
    ),
  ),

//                      

                        if (isAdmin) ...[
                           const SizedBox(height: 16),
  const Padding(
    padding: EdgeInsets.only(left: 6, bottom: 8),
                        
                            child: Text("Weekly Revenue",
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                            Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: RevenueLineChart(allOrders: dashboardDetails.allOrders),
          ),
                        ],
                        const SizedBox(height: 10),
                        TopSalesWidget(allOrders: dashboardDetails.allOrders),

                        const SizedBox(height: 16),

                        InvoiceWidget(allOrders: dashboardDetails.allOrders),
                        if (user.role == AppContext.admin.name) ...[
                          const SizedBox(height: 10),
                          SalespersonWidget(),
                          const SizedBox(height: 10),
                          RoutesVisitedWidget(
                              allOrders: dashboardDetails.allOrders),
                        ]
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}