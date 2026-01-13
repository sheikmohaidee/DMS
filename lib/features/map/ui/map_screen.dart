import 'dart:async';
import 'package:beez_dms/features/cart/provider/cart_provider.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/customers/ui/customer_orders_screen.dart';
import 'package:beez_dms/features/map/provider/map_provider.dart';
import 'package:beez_dms/features/orders/provider/customer_order_provider.dart';
import 'package:beez_dms/features/products/ui/sale_products_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart' as loc;
import 'package:location/location.dart';

loc.Location location = loc.Location();

class MapSample extends ConsumerStatefulWidget {
  const MapSample({super.key});

  @override
  _MapSampleState createState() => _MapSampleState();
}

class _MapSampleState extends ConsumerState<MapSample> {
  late final Completer<GoogleMapController> _controller;
  LocationData? currentLocation;
  DistanceCalculator distanceCalculator = new DistanceCalculator();
  List<Directions> directions = [];
  List<LatLng> points = [];
  String selectedAddress = '';

  @override
  void initState() {
    _controller = Completer();
    getCurrentLocation();
    setState(() => isLoading = false);
    super.initState();
  }

  void getCurrentLocation() async {
    if (!mounted) return;
    await location.getLocation().then((locationData) {
      currentLocation = locationData;
    });
    try {
      await location.onLocationChanged.listen((locationData) {
        if (!mounted) return;
        currentLocation = locationData;

        setState(() => isLoading = false);
      });
    } catch (e) {
      print(e);
    }
  }

  bool isLoading = true;

  @override
  Widget build(BuildContext context) {
    final customersAsyncValue = ref.watch(customersProvider);
    final totalDistance = ref.watch(totalDistanceProvider.notifier);
    final points = ref.watch(pointsProvider.notifier);
    final distance = double.parse(totalDistance.state.replaceAll(' km', ''));

    return Scaffold(
      body: isLoading || currentLocation == null
          ? const Center(child: CircularProgressIndicator())
          : customersAsyncValue.when(
              data: (customers) => Stack(
                children: [
                  GoogleMap(
                    zoomControlsEnabled: true,
                    zoomGesturesEnabled: true,
                    mapType: MapType.normal,
                    myLocationEnabled: true,
                    scrollGesturesEnabled: true,
                    compassEnabled: true,
                    mapToolbarEnabled: true,
                    myLocationButtonEnabled: true,
                    initialCameraPosition: CameraPosition(
                      target: LatLng(currentLocation!.latitude!,
                          currentLocation!.longitude!),
                      zoom: 15.4746,
                    ),
                    onMapCreated: _onMapCreated,
                    polylines: {
                      Polyline(
                        polylineId: const PolylineId('route'),
                        consumeTapEvents: true,
                        endCap: Cap.buttCap,
                        startCap: Cap.squareCap,
                        points: points.state,
                        color: Colors.blue,
                        width: 10,
                        jointType: JointType.mitered,
                        geodesic: true,
                      ),
                    },
                    markers: {
                      Marker(
                        markerId: const MarkerId('currentLocation'),
                        position: LatLng(currentLocation!.latitude!,
                            currentLocation!.longitude!),
                        infoWindow: const InfoWindow(title: 'My Location'),
                        icon: AssetMapBitmap("images/logo.png",
                            height: 40, width: 40),
                      ),
                      for (var customer in customers)
                        Marker(
                          onTap: () => _onTapMarker(LatLng(
                              customer.location.latitude,
                              customer.location.longitude)),
                          markerId: MarkerId(customer.id),
                          position: LatLng(customer.location.latitude,
                              customer.location.longitude),
                          infoWindow: InfoWindow(
                              title: customer.name,
                              onTap: () =>
                                  _onTapMarkerWindow(ref, customer, context),
                              snippet: getDistance(customer) < 1
                                  ? '${(getDistance(customer) * 1000).toStringAsFixed(0)} m'
                                  : '${getDistance(customer).toStringAsFixed(2)} km'),
                          icon: AssetMapBitmap("images/user-avatar.png",
                              height: 40, width: 40),
                        ),
                    },
                  ),
                  if (selectedAddress != "")
                    Padding(
                      padding:
                          const EdgeInsets.only(top: 70, left: 20, right: 20),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 20, 103, 26),
                            borderRadius: BorderRadius.circular(15.0),
                          ),
                          child: ListTile(
                              trailing: IconButton(
                                onPressed: () {
                                  setState(() {
                                    selectedAddress = '';
                                    points.state = [];
                                  });
                                },
                                icon: Icon(
                                  Icons.cancel,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                              leading: Text(
                                distance < 1
                                    ? '${(distance * 1000).toStringAsFixed(0)}\n m'
                                    : '${distance.toStringAsFixed(2)}\n km',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 20.0, color: Colors.white),
                              ),
                              title: Text(selectedAddress,
                                  style: const TextStyle(
                                      fontSize: 20.0, color: Colors.white))),
                        ),
                      ),
                    ),
                  Positioned(
                      bottom: 10,
                      left: 15,
                      child: Column(
                        children: [
                          FloatingActionButton(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50.0)),
                              child: Icon(Icons.gps_fixed),
                              onPressed: () async {
                                final controller = await _controller.future;
                                controller.animateCamera(
                                  CameraUpdate.newCameraPosition(
                                    CameraPosition(
                                      target: LatLng(currentLocation!.latitude!,
                                          currentLocation!.longitude!),
                                      zoom: 18.4746,
                                    ),
                                  ),
                                );
                              }),
                          SizedBox(height: 10),
                          FloatingActionButton(
                              backgroundColor: Colors.white,
                              child: Icon(Icons.directions),
                              onPressed: () async {
                                final directionsAsyncValue =
                                    ref.watch(directionsProvider);
                                directionsAsyncValue.when(
                                  data: (directions) {
                                    final first = directions.first;
                                    _onTapMarker(first.latLong);
                                  },
                                  loading: () => CircularProgressIndicator(),
                                  error: (err, stack) => Text('Error: $err'),
                                );
                              }),
                        ],
                      )),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
    );
  }

  double getDistance(Customer customer) {
    return double.parse(distanceCalculator.calculateRouteDistance([
      LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
      LatLng(customer.location.latitude, customer.location.longitude)
    ], decimals: 2).replaceAll(' km', ''));
  }

  void _onTapMarker(LatLng targetLocation) async {
    final totalDistanceNotifier = ref.watch(totalDistanceProvider.notifier);
    final currentLocation = await location.getLocation();
    final pointsNotifier = ref.watch(pointsProvider.notifier);

    final calculatedDistance = await DistanceCalculator()
        .calculateRouteDistance([
      LatLng(currentLocation.latitude!, currentLocation.longitude!),
      targetLocation
    ], decimals: 2);
    selectedAddress = await getAddressFromLatLong(targetLocation);
    totalDistanceNotifier.state = calculatedDistance;
    pointsNotifier.state
      ..clear()
      ..addAll([
        LatLng(currentLocation.latitude!, currentLocation.longitude!),
        targetLocation
      ]);

    final controller = await _controller.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: targetLocation,
          zoom: 17.4746,
        ),
      ),
    );

    setState(() {});
  }

  void _onMapCreated(GoogleMapController controller) {
    _controller.complete(controller);
  }

  void _onTapMarkerWindow(
      WidgetRef ref, Customer customer, BuildContext context) async {
    try {
      final todayOrders =
          await ref.watch(allTodayOrdersById(customer.id)).value;
      if (todayOrders!.isEmpty) {
        _navigateToSaleProductsScreen(context, ref, customer: customer);
      } else {
        _navigateToOrdersScreen(context, ref, customer: customer);
      }
    } catch (_) {}
  }

  void _navigateToSaleProductsScreen(BuildContext context, WidgetRef ref,
      {required Customer customer}) {
    ref.read(selectedCustomerNotifier.notifier).setCustomer(customer);
    ref.read(cartProvider.notifier).clearCart();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SaleProductsScreen(
          customer: customer,
        ),
      ),
    );
  }

  void _navigateToOrdersScreen(BuildContext context, WidgetRef ref,
      {required Customer customer}) {
    ref.read(selectedCustomerNotifier.notifier).setCustomer(customer);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomerOrdersScreen(
          customer: customer,
        ),
      ),
    );
  }
}

class Directions {
  final LatLng latLong;
  final Customer customer;
  final double distance;

  Directions({
    required this.latLong,
    required this.customer,
    required this.distance,
  });
}
