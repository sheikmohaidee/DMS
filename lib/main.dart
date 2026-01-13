import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/core/utils/session_manager.dart';
import 'package:beez_dms/features/customerConfig/model/customer_app_config_model.dart';
import 'package:beez_dms/features/customerConfig/services/customer_app_config_controller.dart';
import 'package:beez_dms/features/customers/ui/customer_list_screen.dart';
import 'package:beez_dms/features/map/ui/map_screen.dart';
import 'package:beez_dms/features/admin/ui/data_seeder_screen.dart';
import 'package:beez_dms/features/orders/ui/orders_list_screen.dart';
import 'package:beez_dms/features/products/ui/add_edit_product_screen.dart';
import 'package:beez_dms/features/products/ui/product_list_screen.dart';
import 'package:beez_dms/features/users/ui/user_list_screen.dart';
import 'package:beez_dms/features/routes/ui/route_list_screen.dart';
import 'package:beez_dms/features/settings/screens/printer_selection_screen.dart';
import 'package:beez_dms/features/splash/ui/splash_screen.dart';
import 'package:beez_dms/firebase_config.dart';
import 'package:beez_dms/theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  // my sample db replace with your db
  await Firebase.initializeApp(options: DefaultFirebaseOptions.dbConfig);
  
  // Initialize global Firebase instances
  fireStore = FirebaseFirestore.instance;
  fireStoreAuth = FirebaseAuth.instance;
  firebaseStorage = FirebaseStorage.instance;


  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Require Hybrid Composition mode on Android.
  final GoogleMapsFlutterPlatform mapsImplementation =
      GoogleMapsFlutterPlatform.instance;
  if (mapsImplementation is GoogleMapsFlutterAndroid) {
    // Force Hybrid Composition mode.
    mapsImplementation.useAndroidViewSurface = true;
  }
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    initialize();
  }

  void initialize() async {
    AUTH_CODE = await SessionManager().getAuthCode() ?? '';
    if (AUTH_CODE == '') {
      await fetchCustomers();
      setState(() => isLoading = false);
      return;
    }
    await fetchCustomers();
    await fetchAuthData();
    setState(() => isLoading = false);
  }

  Future<void> fetchCustomers() async {
    try {
      await CustomerAppController().getCustomerAppConfig().then((value) {
        if (value.isNotEmpty) CustomerAppConfig.allCustomerList = value;
        setState(() {});
      });
    } catch (e) {
      return;
    }
  }

  Future<void> fetchAuthData() async {
    try {
      var authorizedCustomer = CustomerAppConfig.allCustomerList
          .where((customer) => customer.authCode == AUTH_CODE);
      if (authorizedCustomer.isNotEmpty) {
        var dbName = authorizedCustomer.first.authCode;
        await Firebase.initializeApp(
          name: dbName,
          options: FirebaseOptions(
            apiKey: authorizedCustomer.first.apiKey,
            appId: authorizedCustomer.first.appId,
            messagingSenderId: authorizedCustomer.first.measurementId,
            projectId: authorizedCustomer.first.projectId,
            storageBucket: authorizedCustomer.first.storageBucket,
          ),
        );
        FirebaseApp otherFirebase = Firebase.app(dbName);
        await SessionManager().setAuthCode(dbName);
        setState(() {
          fireStore = FirebaseFirestore.instanceFor(app: otherFirebase);
          fireStoreAuth = FirebaseAuth.instanceFor(app: otherFirebase);
          firebaseStorage = FirebaseStorage.instanceFor(app: otherFirebase);
        });
      }
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Distribution Management',
      routes: {
        '/customerList': (context) => const CustomerListScreen(),
        '/productList': (context) => const ProductListScreen(),
        '/productAddEdit': (context) => const AddEditProductScreen(),
        '/printerSetup': (context) => const PrinterSelectionScreen(),
        '/routeList': (context) => const RouteListScreen(),
        '/map': (context) => MapSample(),
        '/userList': (context) => const UserListScreen(),
        '/ordersList': (context) => const OrdersListScreen(),
        '/dataSeeder': (context) => const DataSeederScreen(),
      },
      theme: ThemeData(
        scaffoldBackgroundColor: AppTheme.appBackgroundColor,
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: isLoading
          ? Center(child: const CircularProgressIndicator())
          : const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
