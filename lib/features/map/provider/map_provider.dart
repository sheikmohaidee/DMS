import 'dart:async';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/map/ui/map_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart' as loc;

import 'dart:math' show cos, sqrt, asin;

loc.Location location = loc.Location();

final googleMapControllerProvider =
    FutureProvider<Completer<GoogleMapController>>((ref) {
  final Completer<GoogleMapController> controller = Completer();
  return controller;
});

final customersProvider = FutureProvider<List<Customer>>((ref) async {
  final customerRepository = ref.read(customerRepositoryProvider);
  return await customerRepository.watchCustomers().first;
});

final totalDistanceProvider = StateProvider<String>((ref) => '0.0');

final pointsProvider = StateProvider<List<LatLng>>((ref) => []);

const kGoogleApiKey = 'AIzaSyCqrTNHZ4Yz1ezrjB49mhaD9qIUyKU4xj8';
final directionsProvider = FutureProvider<List<Directions>>((ref) async {
  final currentLocation = await location.getLocation();

  final customers = await ref.read(customersProvider.future);

  final directions = await Future.wait(customers.map((c) async {
    final shortestDistance = await DistanceCalculator().calculateRouteDistance([
      LatLng(currentLocation.latitude!, currentLocation.longitude!),
      LatLng(c.location.latitude, c.location.longitude)
    ], decimals: 2);
    return Directions(
      latLong: LatLng(c.location.latitude, c.location.longitude),
      distance: double.parse(shortestDistance.replaceAll(' km', '')),
      customer: c,
    );
  }));

  directions.sort((a, b) => a.distance.compareTo(b.distance));
  return directions;
});

/// Class for the distance calculator
class DistanceCalculator {
  /// Calculates the distance between two points
  double _routeDistance(lat1, lon1, lat2, lon2) {
    var p = 0.017453292519943295;
    var c = cos;
    var a = 0.5 -
        c(((lat2 - lat1) as num) * p) / 2 +
        c((lat1 as num) * p) *
            c((lat2 as num) * p) *
            (1 - c(((lon2 - lon1) as num) * p)) /
            2;
    return 12742 * asin(sqrt(a));
  }

  /// Calculates the distance between all points in a list
  String calculateRouteDistance(List<LatLng> points, {decimals}) {
    double totalDistance = 0.0;

    /// Defaults the number of decimals to 1 if not specified
    decimals ??= 1;

    /// Iterates through all points in the list and calculates
    /// the distance between each point
    for (int i = 0; i < points.length - 1; i++) {
      totalDistance += _routeDistance(
        points[i].latitude,
        points[i].longitude,
        points[i + 1].latitude,
        points[i + 1].longitude,
      );
    }

    return '${totalDistance.toStringAsFixed(decimals)} km';
  }
}

Future<String> getAddressFromLatLong(LatLng latLng) async {
  List<Placemark> newPlace =
      await placemarkFromCoordinates(latLng.latitude, latLng.longitude);
  Placemark placeMark = newPlace[0];
  String fullAddress = [
    placeMark.street,
    placeMark.subLocality,
    placeMark.locality,
    placeMark.postalCode,
    placeMark.country
  ].where((s) => s != null && s.isNotEmpty).join(', ');
  return fullAddress;
}
