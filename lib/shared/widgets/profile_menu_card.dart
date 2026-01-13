// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';

Widget ProfileMenuCard(BuildContext context,
    {required final String title,
    required final String subtitle,
    required final IconData leadingIcon,
    final String? routeName,
    final ValueGetter? onTap}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 15),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        onTap: routeName != null
            ? () {
                Navigator.pushNamed(context, routeName);
              }
            : onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        leading: CircleAvatar(
          backgroundColor: Colors.grey[200],
          child: Icon(leadingIcon, color: const Color(0xFFF6AF67)),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF808080),
            fontWeight: FontWeight.w400,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded,
            size: 20, color: Colors.grey),
      ),
    ),
  );
}
