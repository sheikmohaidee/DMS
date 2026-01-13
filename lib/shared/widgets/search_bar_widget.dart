// ignore_for_file: must_be_immutable
import 'package:beez_dms/theme/app_theme.dart';
import 'package:flutter/material.dart';

class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({
    super.key,
    required this.onTap,
    required this.onChanged,
    required this.controller,
    required this.isSearch,
    required this.searchText,
    required this.onCancel,
    required this.placeholder,
  });

  final VoidCallback onTap;
  final Function onChanged;
  final TextEditingController controller;
  final bool isSearch;
  final String searchText;
  final VoidCallback onCancel;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(30)),
      child: TextField(
        onTap: () => onTap(),
        onChanged: (value) => onChanged(value),
        controller: controller,
        style: AppTheme.searchTextStyle,
        decoration: InputDecoration(
            contentPadding: const EdgeInsets.only(top: 15, bottom: 15),
            prefixIcon: Icon(
              Icons.search,
              size: 25,
              color: !isSearch ? Colors.grey.shade700 : Colors.grey.shade400,
            ),
            suffixIcon: isSearch || searchText != ''
                ? IconButton(
                    icon: Icon(
                      Icons.cancel,
                      size: 25,
                      color: Colors.grey.shade700,
                    ),
                    onPressed: () => onCancel(),
                  )
                : null,
            hintText: placeholder,
            hintStyle: TextStyle(
              fontSize: 14,
              color: !isSearch ? Colors.grey.shade700 : Colors.grey.shade400,
            ),
            border: InputBorder.none),
      ),
    );
  }
}

//
