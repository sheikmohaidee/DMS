import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/routes/provider/route_repository.dart';
import 'package:beez_dms/features/users/models/user_model.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/button_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:beez_dms/core/utils/common_utils.dart' as utils;

class AddEditRouteScreen extends ConsumerStatefulWidget {
  final RouteModel? route;
  const AddEditRouteScreen({this.route, super.key});

  @override
  ConsumerState<AddEditRouteScreen> createState() => _AddEditRouteScreenState();
}

class _AddEditRouteScreenState extends ConsumerState<AddEditRouteScreen> {
  final _formKey = GlobalKey<FormState>();
  final routeNameController = TextEditingController();
  final routeDateController = TextEditingController();
  final routeVehicleIdController = TextEditingController();
  final routeSalesmanIdController = TextEditingController();
  final routeStatusController = TextEditingController();
  final visitDays = <WeekDay>[];

  @override
  void initState() {
    super.initState();
    if (widget.route == null) {
      routeNameController.text = '';
      routeVehicleIdController.text = '';
      routeSalesmanIdController.text = '';
      visitDays.clear();
    } else {
      routeNameController.text = widget.route!.name;
      routeVehicleIdController.text = widget.route!.vehicleId;
      routeSalesmanIdController.text = widget.route!.salesmanId;
      visitDays.clear();
      visitDays.addAll(widget.route!.visitDays);
    }
  }

  @override
  void dispose() {
    routeNameController.dispose();
    routeDateController.dispose();
    routeVehicleIdController.dispose();
    routeSalesmanIdController.dispose();
    routeStatusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routeRepository = ref.watch(routeRepositoryProvider.notifier);

    return Scaffold(
      appBar: AppBarWidget(
          title: widget.route == null ? 'Add Route' : 'Edit Route'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: routeNameController,
                  decoration: const InputDecoration(
                    labelText: 'Route Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a route name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: routeVehicleIdController,
                  decoration: const InputDecoration(
                    labelText: 'License Number (TN 00 AA 0000)',
                    hintText: 'TN 00 AA 0000',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.isEmpty ||
                        !utils.isValidLicensePlate(value)) {
                      return 'Please enter a valid (TN 00 AA 0000) license plate';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8.0),
                FutureBuilder<List<UserModel>>(
                  future: routeRepository.getAllUsers(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      final users = snapshot.data!;
                      return DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Select salesman',
                          border: OutlineInputBorder(),
                        ),
                        value: routeSalesmanIdController.text.isEmpty
                            ? null
                            : routeSalesmanIdController.text,
                        onChanged: (value) {
                          routeSalesmanIdController.text = value!;
                        },
                        items: users
                            .map((user) => DropdownMenuItem<String>(
                                  value: user.userId,
                                  child: Text(user.name),
                                ))
                            .toList(),
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
                const SizedBox(height: 8.0),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Wrap(
                    spacing: 8.0,
                    children: WeekDay.values.map((day) {
                      return InkWell(
                        onTap: () {
                          setState(() {
                            if (visitDays.contains(day)) {
                              visitDays.remove(day);
                            } else {
                              visitDays.add(day);
                            }
                          });
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: visitDays.contains(day)
                                ? Colors.grey.shade600
                                : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: visitDays.contains(day)
                                  ? Colors.grey.shade800
                                  : Colors.grey,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Align(
                                alignment: Alignment.center,
                                child: Text(
                                  day
                                      .toString()
                                      .split('.')
                                      .last[0]
                                      .toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: visitDays.contains(day)
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16.0),
                ButtonWidget(
                  context,
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      if (widget.route == null) {
                        final routeModel = RouteModel(
                          routeId: const Uuid().v4(),
                          name: routeNameController.text,
                          visitDays: visitDays,
                          createdAt: Timestamp.now(),
                          vehicleId: routeVehicleIdController.text,
                          salesmanId: routeSalesmanIdController.text,
                          status: RouteStatus.active,
                          inventory: [],
                        );
                        routeRepository.addRoute(routeModel);
                      } else {
                        final routeModel = RouteModel(
                          routeId: widget.route!.routeId,
                          name: routeNameController.text,
                          visitDays: visitDays,
                          createdAt: Timestamp.now(),
                          vehicleId: routeVehicleIdController.text,
                          salesmanId: routeSalesmanIdController.text,
                          status: widget.route!.status,
                          inventory: widget.route!.inventory,
                        );
                        routeRepository.editRoute(routeModel);
                      }
                      Navigator.pop(context);
                    }
                  },
                  text:
                      widget.route == null ? 'Add Route' : 'Update Route',
              isEnabled: true,
            
                        ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
