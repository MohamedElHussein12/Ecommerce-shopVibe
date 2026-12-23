import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../home/data/models/category_model.dart';
import '../../../home/presentation/cubit/home_cubit.dart';
import '../../../home/presentation/cubit/home_state.dart';

/// Form screen that calls `POST /products/add` and prepends the item to local state.
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _brandController = TextEditingController(text: 'ShopVibe');
  final _discountController = TextEditingController(text: '0');
  final _imageUrlController = TextEditingController();
  final _imagePicker = ImagePicker();

  String? _selectedCategory;
  String? _pickedImagePath;

  static const List<CategoryModel> _fallbackCategories = [
    CategoryModel(slug: 'beauty', name: 'Beauty'),
    CategoryModel(slug: 'electronics', name: 'Electronics'),
    CategoryModel(slug: 'fragrances', name: 'Fragrances'),
    CategoryModel(slug: 'furniture', name: 'Furniture'),
    CategoryModel(slug: 'groceries', name: 'Groceries'),
  ];

  @override
  void initState() {
    super.initState();
    final categories = context.read<HomeCubit>().state.categories;
    _selectedCategory = categories.isNotEmpty
        ? categories.first.slug
        : _fallbackCategories.first.slug;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _brandController.dispose();
    _discountController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 900,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() {
          _pickedImagePath = file.path;
          _imageUrlController.clear();
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open image picker.')),
      );
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final price = double.parse(_priceController.text.trim());
    final discount = double.tryParse(_discountController.text.trim()) ?? 0;
    final image = _pickedImagePath ?? _imageUrlController.text.trim();

    final success = await context.read<HomeCubit>().addProduct(
          title: _titleController.text.trim(),
          price: price,
          description: _descriptionController.text.trim(),
          category: _selectedCategory ?? 'beauty',
          brand: _brandController.text.trim().isEmpty
              ? 'ShopVibe'
              : _brandController.text.trim(),
          discountPercentage: discount.clamp(0, 90),
          imageUrlOrPath: image.isEmpty ? null : image,
        );

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final apiCategories = context.select<HomeCubit, List<CategoryModel>>(
      (cubit) => cubit.state.categories,
    );
    final categories =
        apiCategories.isNotEmpty ? apiCategories : _fallbackCategories;

    final previewImage = _pickedImagePath ?? _imageUrlController.text.trim();

    return Scaffold(
      appBar: AppBar(title: const Text('Add New Product')),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Image Preview + Picker
                    Container(
                      height: 170,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.dividerTheme.color ?? Colors.grey.shade300,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: previewImage.isNotEmpty
                          ? Stack(
                              fit: StackFit.expand,
                              children: [
                                AppNetworkImage(
                                  imageUrl: previewImage,
                                  fit: BoxFit.contain,
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: IconButton.filledTonal(
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () {
                                      setState(() {
                                        _pickedImagePath = null;
                                        _imageUrlController.clear();
                                      });
                                    },
                                  ),
                                ),
                              ],
                            )
                          : InkWell(
                              onTap: _pickImage,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_outlined,
                                    size: 42,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Pick Product Photo from Gallery',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Or paste an image URL below',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _imageUrlController,
                      onChanged: (_) => setState(() => _pickedImagePath = null),
                      keyboardType: TextInputType.url,
                      validator: Validators.optionalUrl,
                      decoration: InputDecoration(
                        labelText: 'Image URL (optional)',
                        hintText: 'https://example.com/product.png',
                        prefixIcon: const Icon(Icons.link_rounded),
                        suffixIcon: IconButton(
                          tooltip: 'Pick from gallery',
                          icon: const Icon(Icons.photo_library_outlined),
                          onPressed: _pickImage,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.words,
                      validator: (v) =>
                          Validators.requiredField(v, fieldName: 'Title'),
                      decoration: const InputDecoration(
                        labelText: 'Product Title',
                        hintText: 'Wireless Noise-Canceling Headphones',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _priceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: Validators.price,
                            decoration: const InputDecoration(
                              labelText: 'Price (\$)',
                              hintText: '99.99',
                              prefixIcon: Icon(Icons.attach_money_rounded),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _discountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Discount (%)',
                              hintText: '0',
                              prefixIcon: Icon(Icons.percent_rounded),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      initialValue: categories.any(
                        (c) => c.slug == _selectedCategory,
                      )
                          ? _selectedCategory
                          : categories.first.slug,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: categories
                          .map(
                            (c) => DropdownMenuItem<String>(
                              value: c.slug,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedCategory = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _brandController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Brand',
                        hintText: 'ShopVibe',
                        prefixIcon: Icon(Icons.storefront_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      validator: (v) =>
                          Validators.requiredField(v, fieldName: 'Description'),
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Describe the product features and specs...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),

                    FilledButton.icon(
                      onPressed: state.isMutating ? null : _submit,
                      icon: state.isMutating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(
                        state.isMutating ? 'Adding Product...' : 'Add Product',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
