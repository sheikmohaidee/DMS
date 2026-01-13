import 'package:flutter/material.dart';

class MetricCardData {
  final String title;
  final String value;

  final IconData icon;

  MetricCardData(
    this.title,
    this.value,
    this.icon,
  );
}

class MetricCard extends StatelessWidget {
  final MetricCardData data;
  final bool? trailing;

  const MetricCard({super.key, required this.data, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.grey[200],
              child: Icon(data.icon, color: const Color(0xFFF6AF67)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    child: Text(data.title.toUpperCase(),
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey)),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      data.value,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        height: 1.1,
                      ),
                    ),
                  ),
              
                  
                ],
              ),
            ),
            if (trailing ?? false)
              TextButton.icon(
                style: TextButton.styleFrom(
                    backgroundColor: Colors.grey.shade200,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8)),
                onPressed: null,
                icon: const Text('details',
                    style: TextStyle(color: Colors.black)),
                label: const Icon(Icons.open_in_new,
                    size: 16, color: Colors.black),
              )
          ],
        ),
      ),
    );
  }
}