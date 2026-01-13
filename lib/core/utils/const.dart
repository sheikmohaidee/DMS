import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

final String PMK_AUTH_CODE = 'DMS-PMK';

final String COLLECTION_PRODUCTS =
    AUTH_CODE == PMK_AUTH_CODE ? "dmsProducts" : "products";
final String COLLECTION_CUSTOMERS =
    AUTH_CODE == PMK_AUTH_CODE ? "dmsCustomers" : "customers";
final String COLLECTION_INVOICES =
    AUTH_CODE == PMK_AUTH_CODE ? "dmsInvoices" : "invoices";
final String COLLECTION_SALE_PRODUCTS =
    AUTH_CODE == PMK_AUTH_CODE ? "dmsSaleProducts" : "saleProducts";
final String COLLECTION_ROUTES_INVENTORY =
    AUTH_CODE == PMK_AUTH_CODE ? "dmsRoutesInventory" : "routesInventory";
final String COLLECTION_ROUTES =
    AUTH_CODE == PMK_AUTH_CODE ? "dmsRoutes" : "routes";
final String COLLECTION_SALES =
    AUTH_CODE == PMK_AUTH_CODE ? "dmsSales" : "sales";
final String COLLECTION_USERS =
    AUTH_CODE == PMK_AUTH_CODE ? "dmsUsers" : "users";
final String COLLECTION_DELIVERY_CONFIRMATION = AUTH_CODE == PMK_AUTH_CODE
    ? "dmsDeliveryConfirmation"
    : "deliveryConfirmation";
final String COLLECTION_APP_CONFIG =
    AUTH_CODE == PMK_AUTH_CODE ? "dmsAppConfig" : "appConfig";
final String COLLECTION_PURCHASE_ORDERS =
    AUTH_CODE == PMK_AUTH_CODE ? "dmsPurchaseOrders" : "purchaseOrders";

// date format
const dateFormat = 'dd-MMM-yyyy hh:mm a';

const String TEST_NUMBER = '+919876543210';

// categories
List<String> category = [];

const String CURRENCY = '₹';

String AUTH_CODE = '';

double BORDER_RADIUS = 12.0;

int HISTORY_OF_DATES = 10;
FirebaseFirestore? fireStore;
FirebaseAuth? fireStoreAuth;
FirebaseStorage? firebaseStorage;

enum WeekDay {
  sunday,
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
}

// Note: OrderStatus is now defined in order_model.dart
// Legacy enum kept for backward compatibility only
enum LegacyOrderStatus { pending, success }

// For new order lifecycle, use OrderStatus from order_model.dart
// enum OrderStatus { pending, dispatched, completed }

enum PaymentMode { cash, upi, none }

enum CustomerSorting { A_Z, Z_A, Visited, VisitingOrder }

const bool SHOW_LOGO = true;
