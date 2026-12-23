import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend_admin/config/api_config.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/app_exception.dart';
import '../models/Book.dart';
import '../models/book_update.dart';
import '../models/book_category.dart';
import '../models/new_book.dart';
import '../providers/book_form_provider.dart';
import '../theme/app_colors.dart';

const _maxCategorySelections = 3;

class BookFormScreen extends StatefulWidget {
  const BookFormScreen({
    required this.book,
    required this.onBookSaved,
    required this.onCancel,
    super.key,
  });

  final Book? book;
  final VoidCallback onBookSaved;
  final VoidCallback onCancel;

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleEnController = TextEditingController();
  final _titleArController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionEnController = TextEditingController();
  final _descriptionArController = TextEditingController();
  final _totalCopiesController = TextEditingController(text: '1');
  final _rentPriceController = TextEditingController();

  Uint8List? _imageBytes;
  String? _imageName;
  String? _existingImageUrl;
  List<int> _selectedCategoryIds = const [];
  bool _isEditFormReady = false;
  final _categoryFieldKey = GlobalKey<FormFieldState<List<int>>>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadFormData();
      }
    });
  }

  Future<void> _loadFormData() async {
    final provider = context.read<BookFormProvider>();
    final book = widget.book;
    if (book == null) {
      await provider.loadCategories();
      return;
    }

    await Future.wait([
      provider.loadCategories(),
      provider.loadBookDetails(book.id),
    ]);
    if (!mounted) {
      return;
    }

    final details = provider.bookDetails;
    if (details == null) {
      return;
    }

    setState(() {
      _titleEnController.text = details.titleEn;
      _titleArController.text = details.titleAr;
      _authorController.text = details.author;
      _descriptionEnController.text = details.descriptionEn;
      _descriptionArController.text = details.descriptionAr;
      _totalCopiesController.text = '0';
      _rentPriceController.text = details.rentPrice.toString();
      _selectedCategoryIds = details.categoryIds;
      _existingImageUrl = details.imageUrl;
      _isEditFormReady = true;
    });
    _categoryFieldKey.currentState?.didChange(_selectedCategoryIds);
  }

  @override
  void dispose() {
    _titleEnController.dispose();
    _titleArController.dispose();
    _authorController.dispose();
    _descriptionEnController.dispose();
    _descriptionArController.dispose();
    _totalCopiesController.dispose();
    _rentPriceController.dispose();
    super.dispose();
  }

  Future<void> _pickCoverImage() async {
    final localizations = S.of(context);
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      );
      if (!mounted || files.isEmpty) {
        return;
      }

      final file = files.single;
      final fileSize = await file.length();
      if (!mounted) {
        return;
      }
      if (fileSize != null && fileSize > 2 * 1024 * 1024) {
        _showMessage(localizations.imageTooLarge);
        return;
      }
      final imageBytes = await file.readAsBytes();
      if (!mounted) {
        return;
      }
      if (imageBytes.length > 2 * 1024 * 1024) {
        _showMessage(localizations.imageTooLarge);
        return;
      }
      if (imageBytes.isEmpty) {
        _showMessage(localizations.imageReadFailed);
        return;
      }

      setState(() {
        _imageBytes = imageBytes;
        _imageName = file.name;
      });
    } on Exception {
      if (mounted) {
        _showMessage(localizations.imageReadFailed);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    final localizations = S.of(context);
    final categoryIds = _selectedCategoryIds;
    if (categoryIds.isEmpty) {
      _categoryFieldKey.currentState?.validate();
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<BookFormProvider>();
    final isEditing = widget.book != null;
    final copies = int.parse(_totalCopiesController.text.trim());
    final saved = isEditing
        ? await provider.updateBook(
            widget.book!.id,
            BookUpdate(
              titleEn: _titleEnController.text.trim(),
              titleAr: _titleArController.text.trim(),
              author: _authorController.text.trim(),
              descriptionEn: _descriptionEnController.text.trim(),
              descriptionAr: _descriptionArController.text.trim(),
              copiesChange: copies,
              rentPrice: double.parse(_rentPriceController.text.trim()),
              categoryIds: categoryIds,
              imageBytes: _imageBytes,
              imageName: _imageName,
            ),
          )
        : await provider.createBook(
            NewBook(
              titleEn: _titleEnController.text.trim(),
              titleAr: _titleArController.text.trim(),
              author: _authorController.text.trim(),
              descriptionEn: _descriptionEnController.text.trim(),
              descriptionAr: _descriptionArController.text.trim(),
              totalCopies: copies,
              rentPrice: double.parse(_rentPriceController.text.trim()),
              categoryIds: categoryIds,
              imageBytes: _imageBytes,
              imageName: _imageName,
            ),
          );
    if (!mounted) {
      return;
    }
    if (saved) {
      _showMessage(
        isEditing ? localizations.bookUpdated : localizations.bookCreated,
      );
      widget.onBookSaved();
    }
  }

  String _errorMessage(S localizations, AppException error) {
    if (error.type == AppExceptionType.validation) {
      for (final messages in error.fieldErrors.values) {
        if (messages.isNotEmpty) {
          return messages.first;
        }
      }
      return localizations.bookValidationFailed;
    }

    return switch (error.type) {
      AppExceptionType.unauthorized ||
      AppExceptionType.sessionExpired => localizations.sessionExpired,
      AppExceptionType.forbidden => localizations.adminAccessDenied,
      AppExceptionType.conflict => localizations.copyReductionFailed,
      AppExceptionType.network => localizations.networkError,
      AppExceptionType.timeout => localizations.timeoutError,
      AppExceptionType.server => localizations.serverError,
      AppExceptionType.validation => localizations.bookValidationFailed,
      AppExceptionType.unknown =>
        widget.book == null
            ? localizations.bookCreateFailed
            : localizations.bookUpdateFailed,
    };
  }

  String? _requiredText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return S.of(context).requiredField;
    }
    return null;
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      validator: validator,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textInputAction: maxLines > 1
          ? TextInputAction.newline
          : TextInputAction.next,
    );
  }

  Widget _buildLanguagePair(Widget englishField, Widget arabicField) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 500) {
          return Column(
            children: [englishField, const SizedBox(height: 16), arabicField],
          );
        }

        return Row(
          textDirection: TextDirection.ltr,
          children: [
            Expanded(child: englishField),
            const SizedBox(width: 16),
            Expanded(child: arabicField),
          ],
        );
      },
    );
  }

  Widget _buildCategories(BookFormProvider provider, S localizations) {
    if (provider.isLoadingCategories) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.categoriesError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(localizations.categoriesLoadFailed),
          Text(
            provider.categoriesError!.message,
          ), // <--- أضف هذا السطر مؤقتاً لتشوف سبب الخطأ
          TextButton(
            onPressed: provider.loadCategories,
            child: Text(localizations.retry),
          ),
        ],
      );
    }
    if (provider.categories.isEmpty) {
      return Text(localizations.noCategoriesAvailable);
    }

    return FormField<List<int>>(
      key: _categoryFieldKey,
      initialValue: _selectedCategoryIds,
      validator: (value) =>
          value == null || value.isEmpty
              ? localizations.selectBookCategory
              : null,
      builder: (field) {
        final selectedIds = field.value ?? const <int>[];
        final selectedCategories = provider.categories
            .where((category) => selectedIds.contains(category.id))
            .toList();

        Future<void> openCategoryDialog() async {
          final categoryIds = await showDialog<List<int>>(
            context: context,
            builder: (context) => _CategorySearchDialog(
              categories: provider.categories,
              selectedCategoryIds: selectedIds,
              searchHint: localizations.searchCategories,
              clearSearchHint: localizations.clearSearch,
              noMatchesMessage: localizations.noMatchingCategories,
              selectedCountLabel: localizations.categoryDialogSelectedCount,
              doneLabel: localizations.doneSelectingCategories,
              cancelLabel: localizations.cancel,
            ),
          );
          if (categoryIds == null || !mounted) {
            return;
          }

          setState(() => _selectedCategoryIds = categoryIds);
          field.didChange(categoryIds);
          field.validate();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: openCategoryDialog,
              child: InputDecorator(
                isEmpty: selectedCategories.isEmpty,
                decoration: InputDecoration(
                  errorText: field.errorText,
                  filled: true,
                  fillColor: AppColors.surface,
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.border),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final category in selectedCategories)
                            InputChip(
                              label: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 120,
                                ),
                                child: Text(
                                  category.nameEn,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              tooltip:
                                  '${category.nameEn} • ${category.nameAr}',
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              onDeleted: () {
                                final updatedIds = selectedIds
                                    .where((id) => id != category.id)
                                    .toList();
                                setState(
                                  () => _selectedCategoryIds = updatedIds,
                                );
                                field.didChange(updatedIds);
                                field.validate();
                              },
                            ),
                          TextButton.icon(
                            onPressed: openCategoryDialog,
                            icon: const Icon(Icons.add, size: 16),
                            label: Text(localizations.addCategory),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      localizations.categoryFieldSelectedCount(
                        selectedIds.length,
                      ),
                      maxLines: 1,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.search),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _changeCopies(int change) {
    final minimumCopies = widget.book == null ? 1 : null;
    final currentCopies =
        int.tryParse(_totalCopiesController.text) ?? minimumCopies ?? 0;
    final newCopies = currentCopies + change;
    if (minimumCopies != null && newCopies < minimumCopies) {
      return;
    }

    setState(() {
      _totalCopiesController.value = TextEditingValue(
        text: newCopies.toString(),
        selection: TextSelection.collapsed(offset: newCopies.toString().length),
      );
    });
  }

  Widget _buildCopiesCounter(S localizations, {required bool isEditing}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEditing
              ? localizations.copiesChangeLabel
              : localizations.totalCopiesLabel,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: localizations.decreaseCopies,
              onPressed: () => _changeCopies(-1),
              icon: const Icon(Icons.remove),
            ),
            SizedBox(
              width: 88,
              child: TextFormField(
                key: const ValueKey('copies-input'),
                controller: _totalCopiesController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  if (isEditing)
                    FilteringTextInputFormatter.allow(RegExp(r'^-?\d*'))
                  else
                    FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
                validator: (value) {
                  final copies = int.tryParse(value?.trim() ?? '');
                  if (copies == null || (!isEditing && copies < 1)) {
                    return isEditing
                        ? localizations.invalidCopiesChange
                        : localizations.invalidCopies;
                  }
                  return null;
                },
              ),
            ),
            IconButton(
              tooltip: localizations.increaseCopies,
              onPressed: () => _changeCopies(1),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCoverSection(S localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          localizations.coverImageTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Container(
          height: 220,
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: _imageBytes != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(_imageBytes!, fit: BoxFit.contain),
                )
              : _existingImageUrl != null && _existingImageUrl!.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    ApiConfig.normalizeImageUrl(_existingImageUrl!),
                    fit: BoxFit.contain,
                    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                    errorBuilder: (_, _, _) => const Center(
                      child: Icon(Icons.broken_image_outlined, size: 40),
                    ),
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_upload_outlined, size: 40),
                    const SizedBox(height: 8),
                    Text(localizations.coverImageUploadHint),
                  ],
                ),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _pickCoverImage,
          child: Text(localizations.chooseCoverImage),
        ),
        if (_imageName != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(_imageName!, overflow: TextOverflow.ellipsis),
              ),
              IconButton(
                tooltip: localizations.removeCoverImage,
                onPressed: () {
                  setState(() {
                    _imageBytes = null;
                    _imageName = null;
                  });
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        _buildCopiesCounter(localizations, isEditing: widget.book != null),
        const SizedBox(height: 20),
        TextFormField(
          controller: _rentPriceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: localizations.rentPricePerDayLabel,
            suffixText: '\$',
          ),
          validator: (value) {
            final price = double.tryParse(value?.trim() ?? '');
            if (price == null || !price.isFinite || price < 0) {
              return localizations.invalidRentPrice;
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildBookFields(BookFormProvider provider, S localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLanguagePair(
          _buildTextField(
            label: localizations.bookTitleEn,
            controller: _titleEnController,
            validator: _requiredText,
          ),
          _buildTextField(
            label: localizations.bookTitleAr,
            controller: _titleArController,
            validator: _requiredText,
          ),
        ),
        const SizedBox(height: 20),
        _buildTextField(
          label: localizations.bookAuthorNameEnglish,
          controller: _authorController,
          validator: _requiredText,
        ),
        const SizedBox(height: 20),
        Text(
          localizations.bookCategoryLabel,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(localizations.bookCategoriesHint),
        const SizedBox(height: 12),
        _buildCategories(provider, localizations),
        const SizedBox(height: 20),
        _buildLanguagePair(
          _buildTextField(
            label: localizations.bookDescriptionEn,
            controller: _descriptionEnController,
            validator: _requiredText,
            maxLines: 5,
          ),
          _buildTextField(
            label: localizations.bookDescriptionAr,
            controller: _descriptionArController,
            validator: _requiredText,
            maxLines: 5,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final book = widget.book;
    final provider = context.watch<BookFormProvider>();
    if (book != null && provider.bookDetailsError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localizations.bookDetailsLoadFailed),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loadFormData,
              child: Text(localizations.retry),
            ),
            TextButton(
              onPressed: widget.onCancel,
              child: Text(localizations.cancel),
            ),
          ],
        ),
      );
    }
    if (book != null && !_isEditFormReady) {
      return const Center(child: CircularProgressIndicator());
    }
    final submitError = provider.submitError;
    final isEditing = book != null;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Card(
          color: AppColors.surface,
          margin: const EdgeInsets.all(24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border),
          ),
          child: SingleChildScrollView(
            // padding: const EdgeInsets.all(29),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 9),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isEditing
                        ? localizations.editBook
                        : localizations.addNewBook,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 760) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildCoverSection(localizations),
                            const SizedBox(height: 24),
                            const Divider(),
                            const SizedBox(height: 24),
                            _buildBookFields(provider, localizations),
                          ],
                        );
                      }

                      return Row(
                        textDirection: TextDirection.ltr,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 24),
                              child: _buildCoverSection(localizations),
                            ),
                          ),
                          Expanded(
                            flex: 6,
                            child: Container(
                              padding: const EdgeInsets.only(left: 24),
                              decoration: const BoxDecoration(
                                border: Border(
                                  left: BorderSide(color: AppColors.border),
                                ),
                              ),
                              child: _buildBookFields(provider, localizations),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  if (submitError != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      _errorMessage(localizations, submitError),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: widget.onCancel,
                        child: Text(localizations.cancel),
                      ),
                      FilledButton.icon(
                        onPressed: provider.isSubmitting ? null : _submit,
                        icon: provider.isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          provider.isSubmitting
                              ? (isEditing
                                    ? localizations.updatingBook
                                    : localizations.creatingBook)
                              : (isEditing
                                    ? localizations.updateBook
                                    : localizations.createBook),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategorySearchDialog extends StatefulWidget {
  const _CategorySearchDialog({
    required this.categories,
    required this.selectedCategoryIds,
    required this.searchHint,
    required this.clearSearchHint,
    required this.noMatchesMessage,
    required this.selectedCountLabel,
    required this.doneLabel,
    required this.cancelLabel,
  });

  final List<BookCategory> categories;
  final List<int> selectedCategoryIds;
  final String searchHint;
  final String clearSearchHint;
  final String noMatchesMessage;
  final String Function(int) selectedCountLabel;
  final String Function(int) doneLabel;
  final String cancelLabel;

  @override
  State<_CategorySearchDialog> createState() => _CategorySearchDialogState();
}

class _CategorySearchDialogState extends State<_CategorySearchDialog> {
  final _searchController = TextEditingController();
  final Set<int> _selectedCategoryIds = {};
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedCategoryIds.addAll(widget.selectedCategoryIds);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = _query.trim().toLowerCase();
    final categories = widget.categories.where((category) {
      return category.nameEn.toLowerCase().contains(normalizedQuery) ||
          category.nameAr.toLowerCase().contains(normalizedQuery);
    }).toList();

    return Dialog(
      child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420, maxHeight: 480),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: widget.clearSearchHint,
                    onPressed: _query.isEmpty
                        ? null
                        : () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                    icon: const Icon(Icons.close),
                  ),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  widget.selectedCountLabel(_selectedCategoryIds.length),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: categories.isEmpty
                    ? Center(child: Text(widget.noMatchesMessage))
                    : ListView.builder(
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final isSelected = _selectedCategoryIds.contains(
                            category.id,
                          );
                          final canSelect =
                              isSelected ||
                              _selectedCategoryIds.length <
                                  _maxCategorySelections;

                          return CheckboxListTile(
                            dense: true,
                            title: Text(
                              '${category.nameEn} — ${category.nameAr}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            value: isSelected,
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            onChanged: canSelect
                                ? (selected) {
                                    setState(() {
                                      if (selected == true) {
                                        _selectedCategoryIds.add(category.id);
                                      } else {
                                        _selectedCategoryIds.remove(
                                          category.id,
                                        );
                                      }
                                    });
                                  }
                                : null,
                          );
                        },
                      ),
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(widget.cancelLabel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => Navigator.of(
                      context,
                    ).pop(_selectedCategoryIds.toList()),
                    child: Text(
                      widget.doneLabel(_selectedCategoryIds.length),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// هي مؤقتاً مشان الصفحات غير الموجودة
class DashboardPlaceholderScreen extends StatelessWidget {
  const DashboardPlaceholderScreen({
    required this.title,
    required this.message,
    required this.icon,
    this.detail,
    super.key,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 48, color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (detail != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      detail!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(message, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
