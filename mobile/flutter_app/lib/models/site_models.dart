class LocalizedText {
  final String en;
  final String te;

  const LocalizedText({required this.en, required this.te});

  factory LocalizedText.fromJson(dynamic json, {String fallback = ''}) {
    if (json is Map<String, dynamic>) {
      return LocalizedText(
        en: (json['en'] ?? fallback).toString(),
        te: (json['te'] ?? json['en'] ?? fallback).toString(),
      );
    }
    return LocalizedText(en: fallback, te: fallback);
  }

  String of(String lang) => lang == 'te' && te.isNotEmpty ? te : en;
}

class ProductItem {
  final String slug;
  final LocalizedText title;
  final LocalizedText desc;
  final String price;
  final double rating;
  final bool stock;
  final String image;
  final String badge;
  final String category;
  final int sortOrder;

  const ProductItem({
    required this.slug,
    required this.title,
    required this.desc,
    required this.price,
    required this.rating,
    required this.stock,
    required this.image,
    required this.badge,
    required this.category,
    required this.sortOrder,
  });

  double get numericPrice {
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(price);
    return match != null ? double.tryParse(match.group(1)!) ?? 0 : 0;
  }

  bool get isCustomPricing => numericPrice <= 0;

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    final slug = (json['slug'] ?? '').toString();
    return ProductItem(
      slug: slug,
      title: LocalizedText.fromJson(json['title'], fallback: slug),
      desc: LocalizedText.fromJson(json['desc']),
      price: (json['price'] ?? '').toString(),
      rating: (json['rating'] is num) ? (json['rating'] as num).toDouble() : 4.8,
      stock: json['stock'] ?? true,
      image: (json['image'] ?? '').toString(),
      badge: (json['badge'] ?? 'FRESH').toString(),
      category: _inferCategory(slug),
      sortOrder: (json['sortOrder'] is num) ? (json['sortOrder'] as num).toInt() : 99,
    );
  }

  static String _inferCategory(String slug) {
    switch (slug) {
      case 'tender':
      case 'mature':
      case 'water':
        return 'fresh';
      case 'dry':
      case 'copra':
      case 'oil':
        return 'pantry';
      case 'husk':
      case 'shell':
      case 'leaves':
        return 'eco';
      case 'bulk':
      default:
        return 'wholesale';
    }
  }
}

class DeliveryZone {
  final String key;
  final LocalizedText name;
  final String distance;
  final int baseFee;
  final int freeQty;
  final String timeRange;
  final String truckTime;

  const DeliveryZone({
    required this.key,
    required this.name,
    required this.distance,
    required this.baseFee,
    required this.freeQty,
    required this.timeRange,
    required this.truckTime,
  });

  factory DeliveryZone.fromJson(Map<String, dynamic> json) {
    return DeliveryZone(
      key: (json['key'] ?? '').toString(),
      name: LocalizedText.fromJson(json['name']),
      distance: (json['distance'] ?? '').toString(),
      baseFee: (json['baseFee'] is num) ? (json['baseFee'] as num).toInt() : 0,
      freeQty: (json['freeQty'] is num) ? (json['freeQty'] as num).toInt() : 100,
      timeRange: (json['timeRange'] ?? '').toString(),
      truckTime: (json['truckTime'] ?? '').toString(),
    );
  }
}

class GalleryItem {
  final LocalizedText title;
  final LocalizedText description;
  final String category;
  final String src;

  const GalleryItem({
    required this.title,
    required this.description,
    required this.category,
    required this.src,
  });

  factory GalleryItem.fromJson(Map<String, dynamic> json) {
    return GalleryItem(
      title: LocalizedText.fromJson(json['title']),
      description: LocalizedText.fromJson(json['description']),
      category: (json['category'] ?? 'harvesting').toString(),
      src: (json['src'] ?? '').toString(),
    );
  }
}

class ReviewItem {
  final String name;
  final String location;
  final int rating;
  final LocalizedText text;
  final String dateLabel;

  const ReviewItem({
    required this.name,
    required this.location,
    required this.rating,
    required this.text,
    required this.dateLabel,
  });

  factory ReviewItem.fromJson(Map<String, dynamic> json) {
    return ReviewItem(
      name: (json['name'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      rating: (json['rating'] is num) ? (json['rating'] as num).toInt() : 5,
      text: LocalizedText.fromJson(json['text']),
      dateLabel: (json['dateLabel'] ?? 'Verified Customer').toString(),
    );
  }
}

class FaqItem {
  final LocalizedText question;
  final LocalizedText answer;

  const FaqItem({required this.question, required this.answer});

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      question: LocalizedText.fromJson(json['question']),
      answer: LocalizedText.fromJson(json['answer']),
    );
  }
}

class FestivalBanner {
  final String titleEn;
  final String titleTe;
  final String subtitleEn;
  final String subtitleTe;
  final String badgeText;

  const FestivalBanner({
    required this.titleEn,
    required this.titleTe,
    required this.subtitleEn,
    required this.subtitleTe,
    required this.badgeText,
  });

  factory FestivalBanner.fromJson(Map<String, dynamic> json) {
    return FestivalBanner(
      titleEn: (json['titleEn'] ?? '').toString(),
      titleTe: (json['titleTe'] ?? json['titleEn'] ?? '').toString(),
      subtitleEn: (json['subtitleEn'] ?? '').toString(),
      subtitleTe: (json['subtitleTe'] ?? json['subtitleEn'] ?? '').toString(),
      badgeText: (json['badgeText'] ?? 'SEASONAL').toString(),
    );
  }
}

class SiteSettings {
  final String whatsappPhone;
  final String whatsappGreeting;
  final String upiId;
  final String payeeName;
  final bool announcementEnabled;
  final String announcementTitleEn;
  final String announcementTitleTe;
  final String announcementBodyEn;
  final String announcementBodyTe;
  final bool maintenanceEnabled;
  final String maintenanceMode;
  final bool maintenanceAllowDismiss;
  final String maintenanceTitleEn;
  final String maintenanceTitleTe;
  final String maintenanceMessageEn;
  final String maintenanceMessageTe;

  const SiteSettings({
    required this.whatsappPhone,
    required this.whatsappGreeting,
    required this.upiId,
    required this.payeeName,
    required this.announcementEnabled,
    required this.announcementTitleEn,
    required this.announcementTitleTe,
    required this.announcementBodyEn,
    required this.announcementBodyTe,
    required this.maintenanceEnabled,
    this.maintenanceMode = 'fullpage',
    this.maintenanceAllowDismiss = false,
    required this.maintenanceTitleEn,
    required this.maintenanceTitleTe,
    required this.maintenanceMessageEn,
    required this.maintenanceMessageTe,
  });

  factory SiteSettings.fromJson(Map<String, dynamic> json) {
    final wa = (json['whatsapp'] as Map<String, dynamic>?) ?? {};
    final upi = (json['upi'] as Map<String, dynamic>?) ?? {};
    final ann = (json['announcementModal'] as Map<String, dynamic>?) ?? {};
    final maint = (json['maintenanceBanner'] as Map<String, dynamic>?) ?? {};
    return SiteSettings(
      whatsappPhone: (wa['phoneNumber'] ?? '919989152333').toString(),
      whatsappGreeting: (wa['defaultGreeting'] ?? '🌴 KSR COCONUTS™').toString(),
      upiId: (upi['upiId'] ?? '9989152333@ybl').toString(),
      payeeName: (upi['payeeName'] ?? 'KSR COCONUTS').toString(),
      announcementEnabled: ann['enabled'] ?? false,
      announcementTitleEn: (ann['titleEn'] ?? '').toString(),
      announcementTitleTe: (ann['titleTe'] ?? '').toString(),
      announcementBodyEn: (ann['bodyEn'] ?? '').toString(),
      announcementBodyTe: (ann['bodyTe'] ?? '').toString(),
      maintenanceEnabled: maint['enabled'] ?? false,
      maintenanceMode: (maint['mode'] ?? 'fullpage').toString(),
      maintenanceAllowDismiss: maint['allowDismiss'] ?? false,
      maintenanceTitleEn: (maint['titleEn'] ?? '').toString(),
      maintenanceTitleTe: (maint['titleTe'] ?? '').toString(),
      maintenanceMessageEn: (maint['messageEn'] ?? '').toString(),
      maintenanceMessageTe: (maint['messageTe'] ?? '').toString(),
    );
  }
}

class SiteData {
  final String source;
  final SiteSettings settings;
  final List<ProductItem> products;
  final List<DeliveryZone> deliveryZones;
  final List<GalleryItem> galleryItems;
  final List<ReviewItem> reviews;
  final List<FaqItem> faqs;
  final List<FestivalBanner> festivalBanners;

  const SiteData({
    required this.source,
    required this.settings,
    required this.products,
    required this.deliveryZones,
    required this.galleryItems,
    required this.reviews,
    required this.faqs,
    required this.festivalBanners,
  });

  factory SiteData.fromJson(Map<String, dynamic> json) {
    return SiteData(
      source: (json['source'] ?? 'api').toString(),
      settings: SiteSettings.fromJson((json['settings'] as Map<String, dynamic>?) ?? {}),
      products: (json['products'] as List<dynamic>? ?? [])
          .map((e) => ProductItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      deliveryZones: (json['deliveryZones'] as List<dynamic>? ?? [])
          .map((e) => DeliveryZone.fromJson(e as Map<String, dynamic>))
          .toList(),
      galleryItems: (json['galleryItems'] as List<dynamic>? ?? [])
          .map((e) => GalleryItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      reviews: (json['reviews'] as List<dynamic>? ?? [])
          .map((e) => ReviewItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      faqs: (json['faqs'] as List<dynamic>? ?? [])
          .map((e) => FaqItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      festivalBanners: (json['festivalBanners'] as List<dynamic>? ?? [])
          .map((e) => FestivalBanner.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CartItem {
  final ProductItem product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get lineTotal => product.numericPrice * quantity;
}

class OrderItemEntry {
  final String slug;
  final String title;
  final int quantity;
  final double unitPrice;

  const OrderItemEntry({
    required this.slug,
    required this.title,
    required this.quantity,
    required this.unitPrice,
  });

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'title': title,
        'quantity': quantity,
        'unitPrice': unitPrice,
      };

  factory OrderItemEntry.fromJson(Map<String, dynamic> json) {
    return OrderItemEntry(
      slug: (json['slug'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      quantity: (json['quantity'] is num) ? (json['quantity'] as num).toInt() : 1,
      unitPrice: (json['unitPrice'] is num) ? (json['unitPrice'] as num).toDouble() : 0,
    );
  }
}

class OrderRecord {
  final String orderRef;
  final DateTime createdAt;
  final List<OrderItemEntry> items;
  final String zoneName;
  final int deliveryFee;
  final double totalAmount;
  final String paymentMethod; // 'UPI' or 'WhatsApp'
  final String utrNumber;
  final String customerName;
  final String customerPhone;
  final String status; // 'received', 'harvesting', 'out_for_delivery', 'delivered'

  const OrderRecord({
    required this.orderRef,
    required this.createdAt,
    required this.items,
    required this.zoneName,
    required this.deliveryFee,
    required this.totalAmount,
    required this.paymentMethod,
    this.utrNumber = '',
    this.customerName = '',
    this.customerPhone = '',
    this.status = 'received',
  });

  String get itemsSummary =>
      items.map((i) => '${i.title} x${i.quantity}').join(', ');

  Map<String, dynamic> toJson() => {
        'orderRef': orderRef,
        'createdAt': createdAt.toIso8601String(),
        'items': items.map((i) => i.toJson()).toList(),
        'zoneName': zoneName,
        'deliveryFee': deliveryFee,
        'totalAmount': totalAmount,
        'paymentMethod': paymentMethod,
        'utrNumber': utrNumber,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'status': status,
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    return OrderRecord(
      orderRef: (json['orderRef'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItemEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      zoneName: (json['zoneName'] ?? 'Local').toString(),
      deliveryFee: (json['deliveryFee'] is num) ? (json['deliveryFee'] as num).toInt() : 0,
      totalAmount: (json['totalAmount'] is num) ? (json['totalAmount'] as num).toDouble() : 0,
      paymentMethod: (json['paymentMethod'] ?? 'UPI').toString(),
      utrNumber: (json['utrNumber'] ?? '').toString(),
      customerName: (json['customerName'] ?? '').toString(),
      customerPhone: (json['customerPhone'] ?? '').toString(),
      status: (json['status'] ?? 'received').toString(),
    );
  }
}
