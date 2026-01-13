// ignore_for_file: non_constant_identifier_names

import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/shared/widgets/button_widget.dart';
import 'package:flutter/material.dart';

Widget CartNavBarWidget(
  BuildContext context, {
  required String title,
  required String cartTotal,
  required ValueGetter onTop,
}) {
  return Container(
    height: MediaQuery.of(context).size.height * 0.08,
    decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20), topRight: Radius.circular(20))),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    "Total : ",
                    style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 15,
                        color: Colors.grey.shade600),
                  ),
                  Text(
                    "$CURRENCY$cartTotal",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.grey.shade600),
                  ),
                ],
              ),
              SizedBox(
                  width: MediaQuery.of(context).size.width * 0.42,
                  child: ButtonWidget(
                    context,
                    text: title,
                    isEnabled: true,
                    onPressed: onTop,
                  )),
            ],
          ),
        ),
      ],
    ),
  );
}
