import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/appliance_repository.dart';
import '../../domain/models/appliance.dart';
import '../../services/appliance_scanner_service.dart';

/// Modal bottom sheet supporting 3 input methods:
/// 1. Catalog Search & Built-in Presets
/// 2. Smart Camera OCR & ML Kit Labeling Scan
/// 3. Manual Custom Entry
class AddApplianceSheet extends StatefulWidget {
  final ApplianceRepository repository;
  final ValueChanged<ControllableAppliance> onApplianceAdded;

  const AddApplianceSheet({
    super.key,
    required this.repository,
    required this.onApplianceAdded,
  });

  static Future<void> show(
    BuildContext context, {
    required ApplianceRepository repository,
    required ValueChanged<ControllableAppliance> onApplianceAdded,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddApplianceSheet(
        repository: repository,
        onApplianceAdded: onApplianceAdded,
      ),
    );
  }

  @override
  State<AddApplianceSheet> createState() => _AddApplianceSheetState();
}

class _AddApplianceSheetState extends State<AddApplianceSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ApplianceScannerService _scannerService;
  final ImagePicker _imagePicker = ImagePicker();

  // Search tab state
  final TextEditingController _searchController = TextEditingController();
  List<ControllableAppliance> _searchResults = [];
  bool _isSearching = false;
  ApplianceCategory? _selectedCategoryFilter;

  // Camera scan state
  bool _isScanning = false;
  ApplianceScanResult? _scanResult;

  // Manual entry controllers
  final _manualFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _wattController = TextEditingController();
  final _minUnitsController = TextEditingController(text: '10');
  final _maxUnitsController = TextEditingController(text: '60');
  final _brandController = TextEditingController();
  final _modelCodeController = TextEditingController();
  ApplianceCategory _manualCategory = ApplianceCategory.comfort;
  LoadBehavior _manualBehavior = LoadBehavior.hourly;
  bool _contributeToCatalog = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _scannerService = ApplianceScannerService(repository: widget.repository);
    _loadInitialPresets();
  }

  Future<void> _loadInitialPresets() async {
    setState(() => _isSearching = true);
    final results = await widget.repository.searchCatalog('');
    if (mounted) {
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    }
  }

  Future<void> _onSearch(String query) async {
    setState(() => _isSearching = true);
    final results = await widget.repository.searchCatalog(query);
    if (mounted) {
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    }
  }

  Future<void> _pickAndScanImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(source: source);
      if (picked == null) return;

      setState(() {
        _isScanning = true;
      });

      final result = await _scannerService.scanApplianceImage(picked.path);

      if (mounted) {
        setState(() {
          _scanResult = result;
          _isScanning = false;

          // Prepopulate manual form fields with scan findings
          if (result.suggestedName != null) {
            _nameController.text = result.suggestedName!;
          }
          if (result.detectedWattage != null) {
            _wattController.text = result.detectedWattage!.toStringAsFixed(0);
          }
          if (result.detectedBrand != null) {
            _brandController.text = result.detectedBrand!;
          }
          if (result.detectedModelCode != null) {
            _modelCodeController.text = result.detectedModelCode!;
          }
          if (result.detectedCategory != null) {
            _manualCategory = result.detectedCategory!;
          }
          if (result.suggestedBehavior != null) {
            _manualBehavior = result.suggestedBehavior!;
          }
        });
      }
    } catch (e) {
      debugPrint('Error picking or scanning image: $e');
      if (mounted) {
        setState(() => _isScanning = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر فحص الصورة: $e')),
        );
      }
    }
  }

  void _addAppliance(ControllableAppliance appliance) {
    widget.onApplianceAdded(appliance);
    if (_contributeToCatalog) {
      widget.repository.contributeNewModel(appliance);
    }
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scannerService.dispose();
    _searchController.dispose();
    _nameController.dispose();
    _wattController.dispose();
    _minUnitsController.dispose();
    _maxUnitsController.dispose();
    _brandController.dispose();
    _modelCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return SizedBox(
      height: mediaQuery.size.height * 0.88,
      child: Material(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Drag handle
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),

          // Sheet Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'إضافة جهاز كهربائي جديد',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          // Tabs
          TabBar(
            controller: _tabController,
            labelColor: Colors.teal.shade800,
            unselectedLabelColor: Colors.grey.shade600,
            indicatorColor: Colors.teal,
            tabs: const [
              Tab(icon: Icon(Icons.search), text: 'الكتالوج والنماذج'),
              Tab(icon: Icon(Icons.camera_alt), text: 'مسح الملصق/الكاميرا'),
              Tab(icon: Icon(Icons.edit_note), text: 'إدخال يدوي'),
            ],
          ),

          // Tab views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCatalogTab(),
                _buildCameraScanTab(),
                _buildManualEntryTab(),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

  // ==========================================
  // Method 1: Catalog Search & Egyptian Presets
  // ==========================================
  Widget _buildCatalogTab() {
    final filtered = _selectedCategoryFilter == null
        ? _searchResults
        : _searchResults
            .where((m) => m.category == _selectedCategoryFilter)
            .toList();

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'ابحث بالاسم، الماركة (شارب، كاريير..) أو الموديل...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _onSearch('');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: _onSearch,
          ),
        ),

        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              FilterChip(
                label: const Text('الكل'),
                selected: _selectedCategoryFilter == null,
                onSelected: (_) => setState(() => _selectedCategoryFilter = null),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('أساسي (ضروري)'),
                selected: _selectedCategoryFilter == ApplianceCategory.essential,
                onSelected: (_) => setState(() =>
                    _selectedCategoryFilter = ApplianceCategory.essential),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('راحة ومعيشة'),
                selected: _selectedCategoryFilter == ApplianceCategory.comfort,
                onSelected: (_) => setState(() =>
                    _selectedCategoryFilter = ApplianceCategory.comfort),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('ترفيه وإضافي'),
                selected: _selectedCategoryFilter == ApplianceCategory.leisure,
                onSelected: (_) => setState(() =>
                    _selectedCategoryFilter = ApplianceCategory.leisure),
              ),
            ],
          ),
        ),

        // Catalog List
        Expanded(
          child: _isSearching
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
                  ? Center(
                      child: Text(
                        'لا توجد نتائج مطابقة، يمكنك إضافة الجهاز يدوياً أو مسحه بالكاميرا.',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return _buildCatalogItemTile(item);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildCatalogItemTile(ControllableAppliance item) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getCategoryColor(item.category).withAlpha(38),
          child: Icon(
            item.behavior == LoadBehavior.hourly
                ? Icons.access_time
                : Icons.replay,
            color: _getCategoryColor(item.category),
          ),
        ),
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${item.brand ?? ''} • ${item.powerWatt.toStringAsFixed(0)} واط (${item.kwhPerUnit.toStringAsFixed(2)} ك.و.س/${item.behavior.unitNameAr})',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
        ),
        trailing: FilledButton.tonal(
          child: const Text('اختيار'),
          onPressed: () {
            _addAppliance(item.copyWith(
              id: 'app_${DateTime.now().millisecondsSinceEpoch}',
            ));
          },
        ),
      ),
    );
  }

  // ==========================================
  // Method 2: Smart Camera OCR & Labeling Scan
  // ==========================================
  Widget _buildCameraScanTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.teal.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.teal.shade800),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'وجّه الكاميرا نحو ملصق المواصفات (Nameplate sticker) أو صورة الجهاز لاستخراج القدرة (واط) والموديل أوتوماتيكياً.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Scan Actions: Camera or Gallery
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('التقاط بالكاميرا'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => _pickAndScanImage(ImageSource.camera),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.photo_library),
                  label: const Text('من المعرض'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => _pickAndScanImage(ImageSource.gallery),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          if (_isScanning) ...[
            const Center(
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('جاري تحليل الصورة والملصق بالذكاء الاصطناعي...'),
                ],
              ),
            ),
          ] else if (_scanResult != null) ...[
            _buildScanResultCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildScanResultCard() {
    final res = _scanResult!;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 22),
                const SizedBox(width: 8),
                const Text(
                  'نتائج الفحص والتعرف الذكي:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const Divider(height: 20),

            if (res.detectedWattage != null)
              _buildResultRow('القدرة المكتشفة:', '${res.detectedWattage!.toStringAsFixed(0)} واط'),
            if (res.detectedBrand != null)
              _buildResultRow('الماركة:', res.detectedBrand!),
            if (res.detectedModelCode != null)
              _buildResultRow('كود الموديل:', res.detectedModelCode!),
            if (res.suggestedName != null)
              _buildResultRow('الجهاز المقترح:', res.suggestedName!),

            if (res.rawLabels.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: res.rawLabels.take(4).map((label) {
                  return Chip(
                    label: Text(label, style: const TextStyle(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 14),

            // Confirm & Add Button
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.teal.shade700,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('تأكيد وإضافة الجهاز إلى الحسابات'),
              onPressed: () {
                final power = res.detectedWattage ?? 1000.0;
                final cat = res.detectedCategory ?? ApplianceCategory.comfort;
                final beh = res.suggestedBehavior ?? LoadBehavior.hourly;
                final name = res.suggestedName ??
                    (res.detectedBrand != null
                        ? '${res.detectedBrand} ${res.detectedModelCode ?? ""}'
                        : 'جهاز تم مسحه');

                final newApp = ControllableAppliance.create(
                  id: 'scan_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  category: cat,
                  behavior: beh,
                  powerWatt: power,
                  minUnits: 10,
                  maxUnits: 60,
                  brand: res.detectedBrand,
                  modelCode: res.detectedModelCode,
                );

                _addAppliance(newApp);
              },
            ),

            const SizedBox(height: 6),
            TextButton(
              child: const Text('تعديل البيانات في النموذج اليدوي'),
              onPressed: () {
                _tabController.animateTo(2);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  // ==========================================
  // Method 3: Manual Custom Entry
  // ==========================================
  Widget _buildManualEntryTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _manualFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الجهاز *',
                hintText: 'مثال: تكييف غرفة النوم، سخان الحمام',
                border: OutlineInputBorder(),
              ),
              validator: (val) => val == null || val.trim().isEmpty ? 'يرجى إدخال اسم الجهاز' : null,
            ),
            const SizedBox(height: 14),

            // Wattage & Behavior
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _wattController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'القدرة (واط) *',
                      hintText: '1500',
                      border: OutlineInputBorder(),
                      suffixText: 'W',
                    ),
                    validator: (val) {
                      final parsed = double.tryParse(val ?? '');
                      if (parsed == null || parsed <= 0) return 'قدرة غير صحيحة';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<LoadBehavior>(
                    initialValue: _manualBehavior,
                    decoration: const InputDecoration(
                      labelText: 'طريقة الحساب',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: LoadBehavior.hourly,
                        child: Text('بالساعة'),
                      ),
                      DropdownMenuItem(
                        value: LoadBehavior.cycleBased,
                        child: Text('بالدورة'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _manualBehavior = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Category
            DropdownButtonFormField<ApplianceCategory>(
              initialValue: _manualCategory,
              decoration: const InputDecoration(
                labelText: 'أهمية وفئة الجهاز *',
                border: OutlineInputBorder(),
              ),
              items: ApplianceCategory.values.map((cat) {
                return DropdownMenuItem(
                  value: cat,
                  child: Text(cat.displayNameAr),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _manualCategory = val);
              },
            ),
            const SizedBox(height: 14),

            // Min & Max Monthly Units
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minUnitsController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'الحد الأدنى الشهري',
                      suffixText: _manualBehavior.unitNameAr,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _maxUnitsController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'الحد الأقصى المطلوب',
                      suffixText: _manualBehavior.unitNameAr,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Brand & Model Code
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _brandController,
                    decoration: const InputDecoration(
                      labelText: 'الماركة (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _modelCodeController,
                    decoration: const InputDecoration(
                      labelText: 'كود الموديل (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Contribute to Supabase Checkbox
            CheckboxListTile(
              title: const Text('مشاركة هذا الموديل في كتالوج الأجهزة العام'),
              subtitle: const Text('يساعد المستخدمين الآخرين في التعرف على مواصفات هذا الجهاز'),
              value: _contributeToCatalog,
              onChanged: (val) => setState(() => _contributeToCatalog = val ?? false),
              contentPadding: EdgeInsets.zero,
            ),

            const SizedBox(height: 16),

            // Submit Button
            FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('إضافة الجهاز', style: TextStyle(fontSize: 16)),
              onPressed: () {
                if (_manualFormKey.currentState?.validate() ?? false) {
                  final power = double.parse(_wattController.text.trim());
                  final minU = int.tryParse(_minUnitsController.text.trim()) ?? 0;
                  final maxU = int.tryParse(_maxUnitsController.text.trim()) ?? 60;

                  final appliance = ControllableAppliance.create(
                    id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                    name: _nameController.text.trim(),
                    category: _manualCategory,
                    behavior: _manualBehavior,
                    powerWatt: power,
                    minUnits: minU,
                    maxUnits: maxU,
                    brand: _brandController.text.trim().isEmpty
                        ? null
                        : _brandController.text.trim(),
                    modelCode: _modelCodeController.text.trim().isEmpty
                        ? null
                        : _modelCodeController.text.trim(),
                  );

                  _addAppliance(appliance);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(ApplianceCategory cat) {
    switch (cat) {
      case ApplianceCategory.essential:
        return Colors.green.shade700;
      case ApplianceCategory.comfort:
        return Colors.blue.shade700;
      case ApplianceCategory.leisure:
        return Colors.orange.shade800;
    }
  }
}
