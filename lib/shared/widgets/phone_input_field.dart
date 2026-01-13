import 'package:flutter/material.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

class PhoneInputField extends StatelessWidget {
  final Function(String) onChanged;
  final String? Function(String?)? validator;

  const PhoneInputField({
    super.key,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return IntlPhoneField(
      decoration: InputDecoration(
          helperStyle: const TextStyle(color: Colors.white),
          errorStyle: const TextStyle(color: Colors.grey),
          fillColor: Colors.grey.shade100,
          filled: true,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade100, width: 1),
          ),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            borderSide: BorderSide(
              color: Colors.black,
            ),
          ),
          hintText: 'Phone Number',
          hintStyle: const TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 14,
            color: Colors.grey,
          )),
      initialCountryCode: 'IN',
      countries: countryList,
      onChanged: (phone) => onChanged(phone.completeNumber),
      dropdownIcon: Icon(
        Icons.phone,
        color: Colors.grey.shade600,
      ),
      showCountryFlag: false,
    );
  }
}

List<Country> countryList = [
  const Country(
      name: "India",
      flag: "🇮🇳",
      code: "IN",
      dialCode: "91",
      nameTranslations: {},
      minLength: 10,
      maxLength: 10),
];
