import '../utils/safe_parse.dart';

/// Varian produk (mis. ukuran/rasa) — harga & stok per varian dipakai
/// server saat checkout (`product_variant_id`).
class ProductVariant {
  final int id;
  final String name;
  final String? sku;
  final String? barcode;
  final double sellingPrice;
  final int currentStock;

  ProductVariant({
    required this.id,
    required this.name,
    this.sku,
    this.barcode,
    required this.sellingPrice,
    required this.currentStock,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: safeInt(json['id']),
      name: safeString(json['name'], 'Varian'),
      sku: json['sku']?.toString(),
      barcode: json['barcode']?.toString(),
      sellingPrice: safeDouble(json['selling_price']),
      currentStock: safeInt(json['current_stock']),
    );
  }
}

/// Opsi modifier resmi dari backend (`modifier_options`).
/// ID dipakai langsung sebagai `modifier_option_id` saat checkout —
/// jangan membuat opsi palsu (API menolaknya).
class ModifierOption {
  final int id;
  final String name;
  final double priceDelta;

  ModifierOption({required this.id, required this.name, this.priceDelta = 0});

  factory ModifierOption.fromJson(Map<String, dynamic> json) {
    return ModifierOption(
      id: safeInt(json['id'] ?? json['modifier_option_id']),
      name: safeString(json['name'], 'Opsi'),
      priceDelta: safeDouble(json['price_delta'] ?? json['price']),
    );
  }
}

/// Grup modifier (`modifier_groups`): required/optional + batas pilihan.
class ModifierGroup {
  final int id;
  final String name;
  final bool required;
  final int maxSelect;
  final String selectionType;
  final List<ModifierOption> options;

  ModifierGroup({
    required this.id,
    required this.name,
    this.required = false,
    this.maxSelect = 0,
    this.selectionType = 'multiple',
    this.options = const [],
  });

  /// Batas minimal: grup wajib minimal 1 pilihan.
  int get minSelect => required ? 1 : 0;

  bool get singleChoice =>
      selectionType == 'single' || maxSelect == 1;

  factory ModifierGroup.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    return ModifierGroup(
      id: safeInt(json['id'] ?? json['modifier_group_id']),
      name: safeString(json['name'], 'Tambahan'),
      required: json['required'] == true || json['required'] == 1,
      maxSelect: safeInt(json['max_select']),
      selectionType: (json['selection_type']?.toString() ?? 'multiple'),
      options: rawOptions is List
          ? rawOptions
                .whereType<Map<String, dynamic>>()
                .map(ModifierOption.fromJson)
                .toList()
          : const [],
    );
  }
}

class Product {
  final int id;
  final String name;
  final String? sku;
  final String? barcode;
  final double sellingPrice;
  final double? memberPrice;
  final double? wholesalePrice;
  final int currentStock;
  final String? image;
  final String? categoryName;
  final String? unitName;
  final List<ProductVariant> variants;

  /// Grup modifier resmi dari `/resto/menu` (key `modifiers`).
  /// Kosong = produk tanpa modifier (atau katalog `/products` tanpa grup).
  final List<ModifierGroup> modifierGroups;

  /// Field resto (opsional, backward-compat dengan backend retail).
  /// Bila backend resto mengirim `is_available=false` / `available=false`,
  /// menu dianggap habis walau `current_stock` > 0.
  final bool isAvailable;
  final String? station;
  final int preparationMinutes;

  Product({
    required this.id,
    required this.name,
    this.sku,
    this.barcode,
    required this.sellingPrice,
    this.memberPrice,
    this.wholesalePrice,
    required this.currentStock,
    this.image,
    this.categoryName,
    this.unitName,
    this.variants = const [],
    this.modifierGroups = const [],
    this.isAvailable = true,
    this.station,
    this.preparationMinutes = 0,
  });

  /// Produk dianggap bervarian bila server mengirim daftar varian.
  bool get hasVariants => variants.isNotEmpty;

  /// Produk punya modifier bila server mengirim grup modifier resmi.
  bool get hasModifiers => modifierGroups.isNotEmpty;

  /// Total stok yang bisa dijual: varian (bila ada) atau stok produk.
  int get sellableStock => hasVariants
      ? variants.fold(0, (sum, v) => sum + v.currentStock)
      : currentStock;

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawVariants = json['variants'];
    final availRaw = json.containsKey('is_available')
        ? json['is_available']
        : json['available'];
    return Product(
      id: safeInt(json['id']),
      name: safeString(json['name']),
      sku: json['sku']?.toString(),
      barcode: json['barcode']?.toString(),
      sellingPrice: safeDouble(json['selling_price']),
      memberPrice: json['member_price'] != null
          ? safeDouble(json['member_price'])
          : null,
      wholesalePrice: json['wholesale_price'] != null
          ? safeDouble(json['wholesale_price'])
          : null,
      currentStock: safeInt(json['current_stock']),
      image: json['image']?.toString() ?? json['image_url']?.toString(),
      categoryName: json['category'] is Map
          ? safeString(json['category']['name'], '')
          : json['category_name']?.toString(),
      unitName: json['unit'] is Map
          ? safeString(json['unit']['name'], '')
          : json['unit_name']?.toString(),
      variants: rawVariants is List
          ? rawVariants
                .whereType<Map<String, dynamic>>()
                .map(ProductVariant.fromJson)
                .toList()
          : const [],
      modifierGroups: _parseModifierGroups(json),
      isAvailable: availRaw == null
          ? true
          : (availRaw is bool
                ? availRaw
                : (availRaw is num
                      ? availRaw != 0
                      : availRaw.toString() != '0' &&
                            availRaw.toString().toLowerCase() != 'false')),
      station: json['station']?.toString() ?? json['kitchen_station']?.toString(),
      preparationMinutes: safeInt(
        json['preparation_minutes'] ?? json['prep_time'],
      ),
    );
  }

  /// Grup modifier resmi: `/resto/menu` mengirim key `modifiers`,
  /// bentuk generik lain memakai `modifier_groups`. Publik agar layar POS
  /// bisa memakainya untuk merge menu → katalog (tanpa parsing ulang).
  static List<ModifierGroup> parseModifierGroups(
    Map<String, dynamic> json,
  ) {
    final raw = json['modifiers'] ?? json['modifier_groups'];
    if (raw is! List) return const [];
    final groups = raw
        .whereType<Map<String, dynamic>>()
        .map(ModifierGroup.fromJson)
        .where((g) => g.options.isNotEmpty)
        .toList();
    return groups;
  }

  static List<ModifierGroup> _parseModifierGroups(
    Map<String, dynamic> json,
  ) =>
      parseModifierGroups(json);

  /// Salinan produk dengan grup modifier ditempel (hasil merge `/resto/menu`).
  Product copyWithModifiers(List<ModifierGroup> groups) => Product(
        id: id,
        name: name,
        sku: sku,
        barcode: barcode,
        sellingPrice: sellingPrice,
        memberPrice: memberPrice,
        wholesalePrice: wholesalePrice,
        currentStock: currentStock,
        image: image,
        categoryName: categoryName,
        unitName: unitName,
        variants: variants,
        modifierGroups: groups,
        isAvailable: isAvailable,
        station: station,
        preparationMinutes: preparationMinutes,
      );

  /// Menu bisa dijual bila tersedia dan (bila backend masih pakai stok)
  /// stok > 0. Produk varian mengikuti stok varian.
  bool get sellableNow {
    if (!isAvailable) return false;
    return sellableStock > 0;
  }
}

