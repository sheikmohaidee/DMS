import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/routes/provider/route_repository.dart';
import 'package:beez_dms/features/trail/provider/trail_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/button_widget.dart';
import 'package:beez_dms/shared/widgets/image_memory_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../provider/customer_provider.dart';
import '../models/customer_model.dart';
import 'package:location/location.dart' as loc;
import 'package:geocoding/geocoding.dart';

class AddEditCustomerScreen extends ConsumerStatefulWidget {
  final Customer? customer;
  const AddEditCustomerScreen({this.customer, super.key});

  @override
  ConsumerState<AddEditCustomerScreen> createState() =>
      _AddEditCustomerScreenState();
}

class _AddEditCustomerScreenState extends ConsumerState<AddEditCustomerScreen> {
  loc.Location location = loc.Location();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _landmarkController;
  late TextEditingController _shopNameController;
  late TextEditingController _gstController;
  late TextEditingController _visitingOrderController;
  late TextEditingController _latController;
  late TextEditingController _lngController;
  late TextEditingController _routeIdController;

  File? _imageFile;
  String? _imageUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.customer?.name ?? '');
    _emailController =
        TextEditingController(text: widget.customer?.email ?? '');
    _phoneController =
        TextEditingController(text: widget.customer?.phoneNo ?? '');
    _addressController =
        TextEditingController(text: widget.customer?.address ?? '');
    _cityController = TextEditingController(text: widget.customer?.city ?? '');
    _landmarkController =
        TextEditingController(text: widget.customer?.landmark ?? '');
    _shopNameController =
        TextEditingController(text: widget.customer?.shopName ?? '');
    _gstController = TextEditingController(text: widget.customer?.gst ?? '');
    _visitingOrderController = TextEditingController(
        text: widget.customer?.visitingOrder.toString() ?? '');
    _routeIdController =
        TextEditingController(text: widget.customer?.routeId ?? '');
    _latController = TextEditingController(
        text: widget.customer?.location.latitude == 0
            ? ''
            : widget.customer?.location.latitude.toString() ?? '');
    _lngController = TextEditingController(
        text: widget.customer?.location.longitude == 0
            ? ''
            : widget.customer?.location.longitude.toString() ?? '');
    _imageUrl = widget.customer?.image;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _landmarkController.dispose();
    _shopNameController.dispose();
    _gstController.dispose();
    _visitingOrderController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _imageUrl = widget.customer?.image;
    super.dispose();
  }

  Future<XFile?> compressImage(File pickedFile) async {
    final File imageFile = File(pickedFile.path);
    // Get temporary directory
    final tempDir = await getTemporaryDirectory();
    final path = tempDir.path;

    // Generate a new file name for the compressed image
    int random = DateTime.now().millisecondsSinceEpoch;
    final compressedImageFile = File('$path/img_$random.jpg');

    try {
      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        imageFile.path,
        compressedImageFile.path,
        quality: 10, // Adjust quality as needed (0 - 100)
        minWidth: 100, // Adjust minWidth and minHeight as needed
        minHeight: 100,
      );
      return compressedFile;
    } catch (e) {
      log('Error compressing image: $e');
      return null;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _imageUrl = null; // Clear existing URL if picking new image
      });
    }

    var bytes = await _imageFile!.readAsBytes();
    if (_imageFile!.lengthSync() > 15 * 1024) {
      final compressedImageFile = await compressImage(_imageFile!);
      bytes = await compressedImageFile!.readAsBytes();
      final size = bytes.length / 1024;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Image size exceeds 15KB, will be compressed to ${size}KB'),
        ),
      );
    }
    final base64Image = base64Encode(bytes);
    setState(() {
      _imageUrl = 'data:image/jpeg;base64,$base64Image';
    });
  }

  Future<String?> _uploadImage() async {
    if (_imageFile == null) return _imageUrl;

    try {
      final storage = ref.read(firebaseStorageProvider);
      final fileName = 'products/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final reference = storage.ref().child(fileName);
      await reference.putFile(_imageFile!);
      return await reference.getDownloadURL();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload image: ${e.toString()}')),
      );
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final routeRepository = ref.watch(routeRepositoryProvider.notifier);
    final isTrialActive = ref.watch(trialStatusProvider).value ?? false;

    return Scaffold(
      appBar: AppBarWidget(
        title: widget.customer == null ? 'Add Customer' : 'Edit Customer',
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                GestureDetector(
                  onTap: kIsWeb ? null : _pickImage,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _imageFile != null
                        ? Image.file(_imageFile!, fit: BoxFit.cover)
                        : _imageUrl != null
                            ? ImageMemoryWidget(
                                image: _imageUrl!,
                                radius: 10,
                                height: 100,
                                width: 100,
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, size: 50),
                                  Text('Add Image'),
                                ],
                              ),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter customer name';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: _emailController.text.isNotEmpty
                      ? (value) {
                          if (value == null) {
                            return 'Please enter customer email';
                          }
                          if (!RegExp(
                                  r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                              .hasMatch(value)) {
                            return 'Please enter valid email';
                          }
                          return null;
                        }
                      : null,
                ),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter customer phone';
                    }
                    if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                      return 'Please enter valid phone number';
                    }
                    return null;
                  },
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(labelText: 'Address'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter customer address';
                          }
                          return null;
                        },
                      ),
                    ),
                    if (isTrialActive && !kIsWeb)
                      IconButton(
                        onPressed: onTapLocation,
                        icon: Icon(Icons.location_on_outlined),
                      ),
                  ],
                ),
                TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(labelText: 'City'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter customer city';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _landmarkController,
                  decoration: const InputDecoration(labelText: 'Landmark'),
                  validator: _landmarkController.text.isNotEmpty
                      ? (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter customer landmark';
                          }
                          return null;
                        }
                      : null,
                ),
                TextFormField(
                  controller: _shopNameController,
                  decoration: const InputDecoration(labelText: 'Shop Name'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter customer shop name';
                    }
                    return null;
                  },
                ),
                TextFormField(
                    controller: _gstController,
                    decoration: const InputDecoration(labelText: 'GST No'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter GSTIN';
                      }
                      final bool gstInValid = RegExp(
                              r"^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$")
                          .hasMatch(value);
                      return !gstInValid ? 'Please Enter valid GSTIN No' : null;
                    }),
                TextFormField(
                  controller: _visitingOrderController,
                  decoration:
                      const InputDecoration(labelText: 'Visiting Order'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter customer visiting order';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Please enter valid visiting order';
                    }
                    return null;
                  },
                ),
                FutureBuilder<List<RouteModel>>(
                  future: routeRepository.getAllRoute(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      final routes = snapshot.data!;
                      return DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Select Route',
                        ),
                        value: _routeIdController.text.isEmpty
                            ? null
                            : _routeIdController.text,
                        onChanged: (value) {
                          _routeIdController.text = value!;
                        },
                        items: routes
                            .map((route) => DropdownMenuItem<String>(
                                  value: route.routeId,
                                  child: Text(route.name),
                                ))
                            .toList(),
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
                const SizedBox(
                  height: 20,
                ),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ButtonWidget(
                        context,
                        onPressed: _saveCustomer,
                        text: widget.customer == null
                            ? 'Add Customer'
                            : 'Update Customer',
                        isEnabled: true,
                      ),
                 
              ],
            ),
          ),
        ),
      ),
    );
  }

  void onTapLocation() async {
    final loc = await location.getLocation();
    final selectedLocation = await showDialog<LatLng>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Select Location on Map'),
          content: Container(
            width: double.infinity,
            height: 400,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target:
                    LatLng(loc.latitude!, loc.longitude!), // Default position
                zoom: 18,
              ),
              markers: {
                Marker(
                  markerId: MarkerId('Current Selected Location'),
                  position:
                      LatLng(loc.latitude!, loc.longitude!), // Default position
                ),
              },
              onLongPress: (argument) {
                Navigator.of(context).pop(argument);
              },
            ),
          ),
        );
      },
    );

    if (selectedLocation != null) {
      _latController.text = selectedLocation.latitude.toString();
      _lngController.text = selectedLocation.longitude.toString();
      List<Placemark> newPlace = await placemarkFromCoordinates(
          selectedLocation.latitude, selectedLocation.longitude);
      Placemark placeMark = newPlace[0];
      _addressController.text =
          '${placeMark.street}, ${placeMark.thoroughfare} ${placeMark.subLocality}';
      // _cityController.text = placeMark.locality!;
      // _landmarkController.text = placeMark.street!;
    }
    setState(() {});
  }

  Future<void> _saveCustomer() async {
    final isTrialActive = ref.watch(trialStatusProvider).value ?? false;
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final imageUrl = await _uploadImage();
        final name = _nameController.text.trim();
        final email = _emailController.text.trim();
        final phoneNo = _phoneController.text.trim();
        final address = _addressController.text.trim();
        final city = _cityController.text.trim();
        final landmark = _landmarkController.text.trim();
        final shopName = _shopNameController.text.trim();
        final gst = _gstController.text.trim();
        final visitingOrder = int.parse(_visitingOrderController.text.trim());
        final location = isTrialActive && !kIsWeb
            ? LocationModel(
                latitude: double.parse(
                    _latController.text.isEmpty ? '0' : _latController.text),
                longitude: double.parse(
                    _lngController.text.isEmpty ? '0' : _lngController.text))
            : LocationModel.emptyModel;

        if (widget.customer == null) {
          await ref.read(customerRepositoryProvider).addCustomer(
                name: name,
                email: email,
                phoneNo: phoneNo,
                image: imageUrl ?? '',
                address: address,
                city: city,
                landmark: landmark,
                shopName: shopName,
                gst: gst,
                visitingOrder: visitingOrder,
                location: location,
                routeId: _routeIdController.text,
              );
        } else {
          await ref.read(customerRepositoryProvider).updateCustomer(
                Customer(
                    id: widget.customer!.id,
                    name: name,
                    email: email,
                    phoneNo: phoneNo,
                    image: imageUrl ?? widget.customer!.image,
                    address: address,
                    city: city,
                    landmark: landmark,
                    shopName: shopName,
                    gst: gst,
                    visitingOrder: visitingOrder,
                    createdAt: widget.customer!.createdAt,
                    location: location,
                    routeId: _routeIdController.text),
              );
        }

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }
}
