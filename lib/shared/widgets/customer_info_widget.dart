// ignore_for_file: non_constant_identifier_names, deprecated_member_use

import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

Widget CustomerInfoWidget(
  BuildContext context,
  WidgetRef ref, {
  Color? color,
  bool? displayShopName = false,
  bool isCartDialog = false,
}) {
  Future<void> makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
  }

  final customer = ref.watch(selectedCustomerNotifier);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (displayShopName == true)
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 1),
              child: Text(customer.shopName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: isCartDialog ? 14 : 18,
                  ))),
        if (!isCartDialog)
          CustomerTitleWidget(context,
              title: customer.name,
              icon: Icons.person,
              color: color ?? Colors.grey.shade600),
        InkWell(
          onTap: () => makePhoneCall(customer.phoneNo),
          child: CustomerTitleWidget(context,
              title: customer.phoneNo,
              icon: Icons.phone,
              color: color ?? Colors.grey.shade600),
        ),
        CustomerTitleWidget(context,
            title: "${customer.address}, ${customer.city}",
            icon: Icons.location_on,
            color: color ?? Colors.grey.shade600),
      ],
    ),
  );
}

Widget CustomerTitleWidget(BuildContext context,
    {required String title, required IconData icon, required Color color}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 1),
    child: Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          title,
          style: TextStyle(fontSize: 14, color: color),
        ),
      ],
    ),
  );
}
