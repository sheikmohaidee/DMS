import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// ignore: must_be_immutable
class RevenueLineChart extends StatelessWidget {
  RevenueLineChart({super.key, required this.allOrders});
  List<Sale> allOrders;

  @override
  Widget build(BuildContext context) {
    List<FlSpot> spots = [];
    Map<DateTime, double> salesPerDay =
        Map.fromEntries(List.generate(7, (index) {
      DateTime date = DateTime.now().subtract(Duration(days: index));
      double totalAmount = allOrders
          .where((element) =>
              element.createdAt.toDate().day == date.day &&
              element.createdAt.toDate().month == date.month &&
              element.createdAt.toDate().year == date.year)
          .fold(0, (previous, element) => previous + element.total);
      return MapEntry(date, totalAmount);
    }));
    for (var entry in salesPerDay.entries) {
      spots.add(FlSpot(entry.key.day.toDouble(), entry.value));
    }

    return Card(
  color: Colors.white,
  elevation: 2,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  child: Padding(
    padding: const EdgeInsets.all(18),
    child: SizedBox(
      height: 260,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: _getChartMaxY(spots), // dynamically set max, see below
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42,
                interval: _getChartInterval(spots), // consistent intervals (see below)
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const Text('0');
                  if (value >= 1000) {
                    return Text('${(value ~/ 1000)}K');
                  }
                  return Text(value.toInt().toString());
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  switch (value.toInt()) {
                    case 0:
                      return const Text("Mon");
                    case 1:
                      return const Text("Tue");
                    case 2:
                      return const Text("Wed");
                    case 3:
                      return const Text("Thu");
                    case 4:
                      return const Text("Fri");
                    case 5:
                      return const Text("Sat");
                    case 6:
                      return const Text("Sun");
                    default:
                      return const Text("");
                  }
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: const FlGridData(show: true),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              barWidth: 3,
              color: Colors.green,
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
      ),
    ),
  ),
);



  }
}
// Helper functions
double _getChartMaxY(List<FlSpot> spots) {
  double maxY = 0;
  for (final spot in spots) {
    if (spot.y > maxY) maxY = spot.y;
  }
  maxY *= 1.25;
  // Round up to next 50K or 10K for clean axis
  if (maxY > 50000) return (maxY/50000).ceil() * 50000;
  if (maxY > 10000) return (maxY/10000).ceil() * 10000;
  if (maxY > 1000) return (maxY/1000).ceil() * 1000;
  return ((maxY / 10).ceil() * 10).toDouble();
}

double _getChartInterval(List<FlSpot> spots) {
  double maxY = _getChartMaxY(spots);
  if (maxY > 250000) return 50000;
  if (maxY > 100000) return 25000;
  if (maxY > 10000) return 5000;
  if (maxY > 1000) return 1000;
  if (maxY > 100) return 50;
  return 10;
}