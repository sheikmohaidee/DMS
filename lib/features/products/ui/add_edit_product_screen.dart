import 'dart:convert';
import 'dart:developer';

import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/features/products/provider/product_provider.dart';
import 'package:beez_dms/features/sales/provider/sale_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/button_widget.dart';
import 'package:beez_dms/shared/widgets/image_memory_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beez_dms/features/products/models/product_model.dart';
import 'package:searchfield/searchfield.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  final Product? product;
  const AddEditProductScreen({this.product, super.key});

  @override
  ConsumerState<AddEditProductScreen> createState() =>
      _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _loadQuantityController;
  final TextEditingController _categoryController = TextEditingController();
  late TextEditingController _cessController;
  late TextEditingController _cgstController;
  late TextEditingController _sgstController;

  File? _imageFile;
  String? _imageUrl;
  bool _isLoading = false;
  ProductUnit unitType = ProductUnit(type: UnitType.pieces);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.product?.description ?? '');
    _priceController =
        TextEditingController(text: widget.product?.price.toString() ?? '');
    _stockController =
        TextEditingController(text: widget.product?.stock.toString() ?? '');
    _loadQuantityController = TextEditingController(
        text: widget.product?.bulkQuantity.toString() ?? '');
    _categoryController.text = widget.product?.category ?? '';
    unitType = widget.product?.unit ?? ProductUnit(type: UnitType.pieces);
    _imageUrl = widget.product?.image;

    // Initialize tax controllers with existing values or defaults
    _initializeTaxControllers();
  }

  void _initializeTaxControllers() {
    double cess = 0.0;
    double cgst = 0.0;
    double sgst = 0.0;

    if (widget.product?.taxes != null) {
      for (final tax in widget.product!.taxes!) {
        switch (tax.taxType.toLowerCase()) {
          case 'cess':
            cess = tax.percentage;
            break;
          case 'cgst':
            cgst = tax.percentage;
            break;
          case 'sgst':
            sgst = tax.percentage;
            break;
        }
      }
    }

    _cessController = TextEditingController(text: cess.toStringAsFixed(2));
    _cgstController = TextEditingController(text: cgst.toStringAsFixed(2));
    _sgstController = TextEditingController(text: sgst.toStringAsFixed(2));
  }

  List<Taxes> _getTaxesList() {
    final taxes = <Taxes>[];

    final cess = double.tryParse(_cessController.text) ?? 0.0;
    final cgst = double.tryParse(_cgstController.text) ?? 0.0;
    final sgst = double.tryParse(_sgstController.text) ?? 0.0;

    if (cess > 0) {
      taxes.add(Taxes(taxType: 'cess', percentage: cess));
    }
    if (cgst > 0) {
      taxes.add(Taxes(taxType: 'cgst', percentage: cgst));
    }
    if (sgst > 0) {
      taxes.add(Taxes(taxType: 'sgst', percentage: sgst));
    }

    return taxes;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _loadQuantityController.dispose();
    _categoryController.dispose();
    _imageUrl = widget.product?.image;
    _cessController.dispose();
    _cgstController.dispose();
    _sgstController.dispose();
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
    // final compressedImageFile = await compressImage(_imageFile!);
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
    final title = widget.product == null ? 'Add Product' : 'Edit Product';
    return Scaffold(
      appBar: AppBarWidget(title: title),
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
                                width: 100)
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
                      return 'Please enter product name';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter description';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(labelText: 'Price'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter price';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Please enter valid price';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _cessController,
                  decoration: const InputDecoration(labelText: 'Cess(%)'),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter cess value';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Please enter valid cess value';
                    }
                    final cessValue = double.tryParse(value);
                    if (cessValue != null && cessValue < 0) {
                      return 'Cess cannot be negative';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _cgstController,
                  decoration: const InputDecoration(labelText: 'CGST(%)'),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter CGST value';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Please enter valid CGST value';
                    }
                    final cgstValue = double.tryParse(value);
                    if (cgstValue != null && cgstValue < 0) {
                      return 'CGST cannot be negative';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _sgstController,
                  decoration: const InputDecoration(labelText: 'SGST(%)'),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter SGST value';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Please enter valid SGST value';
                    }
                    final sgstValue = double.tryParse(value);
                    if (sgstValue != null && sgstValue < 0) {
                      return 'SGST cannot be negative';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _stockController,
                  decoration: const InputDecoration(labelText: 'Stock'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter stock quantity';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Please enter valid quantity';
                    }
                    return null;
                  },
                ),
                Row(
                  children: [
                    SizedBox(
                      width: 150,
                      child: DropdownButton<String>(
                        value: unitType.type.name,
                        icon: const Icon(Icons.arrow_downward),
                        iconSize: 24,
                        elevation: 16,
                        style: const TextStyle(color: Colors.deepPurple),
                        underline: Container(
                          height: 2,
                          color: Colors.deepPurpleAccent,
                        ),
                        onChanged: (String? newValue) {
                          setState(() {
                            unitType = ProductUnit(
                              type: UnitType.values.firstWhere(
                                  (element) => element.name == newValue),
                            );
                          });
                        },
                        items: UnitType.values
                            .map<DropdownMenuItem<String>>((UnitType value) {
                          return DropdownMenuItem<String>(
                            value: value.name,
                            child: Text(value.name),
                          );
                        }).toList(),
                      ),
                    ),
                    SizedBox(width: 20),
                    Expanded(
                      child: TextFormField(
                        controller: _loadQuantityController,
                        decoration:
                            const InputDecoration(labelText: 'Load Quantity'),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty ||
                              int.tryParse(value) == null) {
                            return 'Please enter valid load quantity';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                if (unitType.type == UnitType.caseUnit)
                  TextFormField(
                    decoration: const InputDecoration(
                        labelText: 'Items per Unit (e.g., 30 eggs per case)'),
                    keyboardType: TextInputType.number,
                    onChanged: (value) => setState(() {
                      unitType = ProductUnit(
                        type: UnitType.caseUnit,
                        itemsPerUnit: int.tryParse(value),
                      );
                    }),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter items per unit';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Please enter valid quantity';
                      }
                      return null;
                    },
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.89,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.78,
                    child: SearchField(
                      controller: _categoryController,
                      hint: 'Search category or add new category',
                      maxSuggestionsInViewPort: 6,
                      itemHeight: 40,
                      validator: (value) {
                        if (_categoryController.text.isEmpty) {
                          return 'Please enter category';
                        }
                        return null;
                      },
                      onSaved: (value) {},
                      suggestions: ref
                          .watch(categoryListProvider)
                          .map((e) => SearchFieldListItem(e,
                              child: Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: Text(e),
                              )))
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ButtonWidget(
                        context,
                        onPressed: _saveProduct,
                        text: widget.product == null
                            ? 'Add Product'
                            : 'Update Product',
                        isEnabled: true,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // final image = await _uploadImage();
        final name = _nameController.text.trim();
        final description = _descriptionController.text.trim();
        final price = double.parse(_priceController.text.trim());
        final stock = int.parse(_stockController.text.trim());
        final loadQuantity = int.parse(_loadQuantityController.text.trim());
        final category = _categoryController.text.trim();
        final type = unitType;
        final taxes = _getTaxesList();

        if (widget.product == null) {
          await ref.read(productRepositoryProvider).addProduct(
                name: name,
                description: description,
                price: price,
                stock: stock,
                category: category,
                image: _imageUrl ?? '',
                bulkQuantity: loadQuantity,
                unit: type,
                taxes: taxes,
              );
        } else {
          await ref.read(productRepositoryProvider).updateProduct(
                Product(
                  id: widget.product!.id,
                  name: name,
                  description: description,
                  price: price,
                  stock: stock,
                  category: category,
                  createdAt: widget.product!.createdAt,
                  image: _imageUrl ?? widget.product!.image,
                  bulkQuantity: loadQuantity,
                  unit: type,
                  taxes: taxes,
                ),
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
