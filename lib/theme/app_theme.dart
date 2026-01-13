import 'package:flutter/material.dart';

class AppTheme {
  // static const Color appBackgroundColor = Color(0xFFEAFBF6);
  static Color appBackgroundColor = Colors.grey.shade100;

  static Color gray1Color = const Color(0xff4C4F54);
  static Color gray2Color = const Color(0xff52575D);
  static Color gray3Color = const Color(0xff83868D);
  static var AppBarBackGroundColor = const Color(0xDA212121);
  static var appBarTextColor = Colors.grey.shade300;
  static var AppPrimaryColor = Color(0xFF313131);

  static Color buttonColor = gray1Color;
  static Color buttonTextColor = const Color.fromARGB(255, 187, 187, 187);

  // AppBar
  static Decoration appBarDecoration = const BoxDecoration(
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(18),
        bottomRight: Radius.circular(18),
      ),
      gradient: LinearGradient(
          colors: <Color>[
            Color(0xDA212121),
            Color(0x8F424242),
          ],
          begin: Alignment.bottomCenter,
          end: Alignment(10, -12),
          tileMode: TileMode.mirror));

  static Decoration showDialogDecoration = BoxDecoration(
      color: AppTheme.appBackgroundColor,
      borderRadius: BorderRadius.circular(22));

  // Search
  static TextStyle searchTextStyle = const TextStyle(
    color: Color(0xff52575D),
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  //Product Card TextStyle
  static const Color productCardBgColor = Colors.white;
  static Color productCardButtonInactiveColor = Colors.grey.shade200;
  static Color productCardButtonActiveColor = Colors.grey; //Apricot Peach
  static Decoration productCardDecoration = BoxDecoration(
    color: AppTheme.productCardBgColor,
    borderRadius: BorderRadius.circular(20),
    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
  );
  static TextStyle productCardNameStyle = const TextStyle(
    color: Colors.black,
    fontSize: 14,
    fontWeight: FontWeight.bold,
  );
  static TextStyle productCardStockStyle = const TextStyle(
    color: Colors.grey,
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );
  static TextStyle productCardPriceStyle = const TextStyle(
    color: Colors.black,
    fontSize: 14,
    fontWeight: FontWeight.bold,
  );
  static TextStyle productCardQuantityStyle = const TextStyle(
    color: Colors.black,
    fontSize: 14,
    fontWeight: FontWeight.bold,
  );

  //Customer Card TextStyle
  static const Color customerCardBgColor = Colors.white;
  static Decoration customerCardDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: Colors.white,
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))
      ]);

  static TextStyle customerCardShopNameStyle = const TextStyle(
    color: Colors.black,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
  static TextStyle customerCardOtherStyle =
      const TextStyle(color: Colors.grey, fontSize: 13);

  //Title TextStyle
  static TextStyle TitleTextStyle =
      TextStyle(fontWeight: FontWeight.w600, fontSize: 17, color: Colors.black);
}
