import '../data/hindi_translations.dart';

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

  String of(String lang) {
    if (lang == 'te' && te.isNotEmpty) return te;
    if (lang == 'hi') return kHindiStrings[en] ?? en;
    return en;
  }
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
  final int? minOrderQty;
  final int? perPieceCharge;
  final String? orderRequirement;
  final String timeRange;
  final String truckTime;
  final bool showInApp;

  const DeliveryZone({
    required this.key,
    required this.name,
    required this.distance,
    required this.baseFee,
    required this.freeQty,
    this.minOrderQty,
    this.perPieceCharge,
    this.orderRequirement,
    required this.timeRange,
    required this.truckTime,
    this.showInApp = true,
  });

  factory DeliveryZone.fromJson(Map<String, dynamic> json) {
    return DeliveryZone(
      key: (json['key'] ?? '').toString(),
      name: LocalizedText.fromJson(json['name']),
      distance: (json['distance'] ?? '').toString(),
      baseFee: (json['baseFee'] is num) ? (json['baseFee'] as num).toInt() : 0,
      freeQty: (json['freeQty'] is num) ? (json['freeQty'] as num).toInt() : 100,
      minOrderQty: (json['minOrderQty'] is num) ? (json['minOrderQty'] as num).toInt() : null,
      perPieceCharge: (json['perPieceCharge'] is num) ? (json['perPieceCharge'] as num).toInt() : null,
      orderRequirement: json['orderRequirement']?.toString(),
      timeRange: (json['timeRange'] ?? '').toString(),
      truckTime: (json['truckTime'] ?? '').toString(),
      showInApp: json['showInApp'] != false,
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
  final String id;
  final String titleEn;
  final String titleTe;
  final String subtitleEn;
  final String subtitleTe;
  final String badgeText;
  final String offerCode;
  final String ctaTextEn;
  final String ctaTextTe;
  final String theme;
  final String imageUrl;

  const FestivalBanner({
    this.id = '',
    required this.titleEn,
    required this.titleTe,
    required this.subtitleEn,
    required this.subtitleTe,
    required this.badgeText,
    this.offerCode = '',
    this.ctaTextEn = 'Claim Offer on WhatsApp',
    this.ctaTextTe = 'వాట్సాప్‌లో ఆఫర్ పొందండి',
    this.theme = 'sankranti',
    this.imageUrl = '',
  });

  factory FestivalBanner.fromJson(Map<String, dynamic> json) {
    final titleObj = json['title'];
    final subtitleObj = json['subtitle'];
    final ctaObj = json['ctaText'];

    final titleEn = titleObj is Map<String, dynamic>
        ? (titleObj['en'] ?? '').toString()
        : (json['titleEn'] ?? '').toString();
    final titleTe = titleObj is Map<String, dynamic>
        ? (titleObj['te'] ?? titleEn).toString()
        : (json['titleTe'] ?? titleEn).toString();

    final subtitleEn = subtitleObj is Map<String, dynamic>
        ? (subtitleObj['en'] ?? '').toString()
        : (json['subtitleEn'] ?? '').toString();
    final subtitleTe = subtitleObj is Map<String, dynamic>
        ? (subtitleObj['te'] ?? subtitleEn).toString()
        : (json['subtitleTe'] ?? subtitleEn).toString();

    final ctaEn = ctaObj is Map<String, dynamic>
        ? (ctaObj['en'] ?? 'Claim Offer on WhatsApp').toString()
        : (json['ctaTextEn'] ?? 'Claim Offer on WhatsApp').toString();
    final ctaTe = ctaObj is Map<String, dynamic>
        ? (ctaObj['te'] ?? ctaEn).toString()
        : (json['ctaTextTe'] ?? ctaEn).toString();

    final rawId = (json['_id'] ?? json['id'] ?? '').toString();
    return FestivalBanner(
      id: rawId.isNotEmpty ? rawId : '${titleEn}_${json['badgeText'] ?? ''}',
      titleEn: titleEn,
      titleTe: titleTe.isNotEmpty ? titleTe : titleEn,
      subtitleEn: subtitleEn,
      subtitleTe: subtitleTe.isNotEmpty ? subtitleTe : subtitleEn,
      badgeText: (json['badgeText'] ?? 'FESTIVAL SPECIAL').toString(),
      offerCode: (json['offerCode'] ?? '').toString(),
      ctaTextEn: ctaEn,
      ctaTextTe: ctaTe.isNotEmpty ? ctaTe : ctaEn,
      theme: (json['theme'] ?? 'sankranti').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
    );
  }
}

enum SeasonalTheme { standard, winter, christmas, newYear, pongal }

class LaunchCountdown {
  final bool enabled;
  final String targetDate;
  final String headlineEn;
  final String subtextEn;
  final bool allowDismiss;

  const LaunchCountdown({
    required this.enabled,
    required this.targetDate,
    required this.headlineEn,
    required this.subtextEn,
    this.allowDismiss = true,
  });

  const LaunchCountdown.disabled()
      : enabled = false,
        targetDate = '2026-12-31T00:00:00+05:30',
        headlineEn = 'KSR COCONUTS IS LIVE ON PLAY STORE SOON',
        subtextEn = 'Dec 31 12:00 AM Midnight → Jan 1 New Year Launch',
        allowDismiss = true;

  DateTime get parsedTarget =>
      DateTime.tryParse(targetDate) ?? DateTime(2026, 12, 31, 0, 0);

  factory LaunchCountdown.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) return const LaunchCountdown.disabled();
    return LaunchCountdown(
      enabled: json['enabled'] == true,
      targetDate: (json['targetDate'] ?? '2026-12-31T00:00:00+05:30').toString(),
      headlineEn: (json['headlineEn'] ?? 'KSR COCONUTS IS LIVE ON PLAY STORE SOON').toString(),
      subtextEn: (json['subtextEn'] ?? 'Dec 31 12:00 AM Midnight → Jan 1 New Year Launch').toString(),
      allowDismiss: json['allowDismiss'] ?? true,
    );
  }
}

class ScheduledBanner {
  final bool enabled;
  final String startTime; // "HH:mm"
  final String endTime; // "HH:mm"
  final bool allowDismiss;
  final String titleEn;
  final String titleTe;
  final String messageEn;
  final String messageTe;

  const ScheduledBanner({
    required this.enabled,
    required this.startTime,
    required this.endTime,
    this.allowDismiss = true,
    required this.titleEn,
    required this.titleTe,
    required this.messageEn,
    required this.messageTe,
  });

  const ScheduledBanner.disabled()
      : enabled = false,
        startTime = '05:00',
        endTime = '09:00',
        allowDismiss = true,
        titleEn = '',
        titleTe = '',
        messageEn = '',
        messageTe = '';

  static int? _parseMinutes(String hhmm) {
    final parts = hhmm.trim().split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }

  bool isActiveAt(DateTime now) {
    if (!enabled) return false;
    final start = _parseMinutes(startTime);
    final end = _parseMinutes(endTime);
    if (start == null || end == null || start == end) return false;
    final current = now.hour * 60 + now.minute;
    if (start < end) {
      return current >= start && current < end;
    }
    // Overnight window (e.g. 22:00 -> 05:00)
    return current >= start || current < end;
  }

  factory ScheduledBanner.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) return const ScheduledBanner.disabled();
    return ScheduledBanner(
      enabled: json['enabled'] == true,
      startTime: (json['startTime'] ?? '05:00').toString(),
      endTime: (json['endTime'] ?? '09:00').toString(),
      allowDismiss: json['allowDismiss'] ?? true,
      titleEn: (json['titleEn'] ?? '').toString(),
      titleTe: (json['titleTe'] ?? json['titleEn'] ?? '').toString(),
      messageEn: (json['messageEn'] ?? '').toString(),
      messageTe: (json['messageTe'] ?? json['messageEn'] ?? '').toString(),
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
  final ScheduledBanner morningBanner;
  final ScheduledBanner nightBanner;
  final LaunchCountdown launchCountdown;
  final bool purlyEditPopupEnabled;
  final String activeTheme;
  final String aboutFounderImage;
  final String heroImage;
  final String aboutBadgeEn;
  final String aboutBadgeTe;
  final String aboutTitleEn;
  final String aboutTitleTe;
  final String aboutStoryEn;
  final String aboutStoryTe;
  final String contactPhone;
  final String contactEmail;
  final String contactAddressEn;
  final String contactAddressTe;
  final String contactHours;
  final String privacyPolicy;
  final String termsOfService;
  final String refundPolicy;
  final bool showDelivery;
  final bool showGallery;
  final bool showFaq;
  final bool showReviews;
  final AppUpdateConfig appUpdate;
  final TeamShowcaseConfig teamShowcase;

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
    this.morningBanner = const ScheduledBanner.disabled(),
    this.nightBanner = const ScheduledBanner.disabled(),
    this.launchCountdown = const LaunchCountdown.disabled(),
    this.purlyEditPopupEnabled = true,
    this.activeTheme = 'default',
    this.aboutFounderImage = '',
    this.heroImage = '',
    this.aboutBadgeEn = 'ETHAKOTA HERITAGE',
    this.aboutBadgeTe = 'ఈతకోట వారసత్వం',
    this.aboutTitleEn = 'KSR Coconuts™ Story',
    this.aboutTitleTe = 'KSR కోకోనట్స్ కథ',
    this.aboutStoryEn = 'Three generations of coastal Godavari palm cultivation—delivering pure, chemical-free coconuts directly from our family orchards.',
    this.aboutStoryTe = 'తూర్పు గోదావరి తీరప్రాంతంలో మూడు తరాల కొబ్బరి సాగు అనుభవంతో నేరుగా తోట నుండి తాజా ఉత్పత్తులు.',
    this.contactPhone = '+91 9989152333',
    this.contactEmail = 'ksrcoconuts@gmail.com',
    this.contactAddressEn = 'Ethakota, East Godavari, AP - 533238',
    this.contactAddressTe = 'ఈతకోట, తూర్పు గోదావరి, ఆంధ్రప్రదేశ్ - 533238',
    this.contactHours = '6:00 AM – 8:00 PM (Daily)',
    this.privacyPolicy = '',
    this.termsOfService = '',
    this.refundPolicy = '',
    this.showDelivery = true,
    this.showGallery = true,
    this.showFaq = true,
    this.showReviews = true,
    this.appUpdate = const AppUpdateConfig.disabled(),
    this.teamShowcase = const TeamShowcaseConfig.defaults(),
  });

  SeasonalTheme resolveSeasonalTheme(DateTime now) {
    switch (activeTheme) {
      case 'winter':
        return SeasonalTheme.winter;
      case 'christmas':
        return SeasonalTheme.christmas;
      case 'new_year':
        return SeasonalTheme.newYear;
      case 'pongal':
        return SeasonalTheme.pongal;
      case 'auto':
        final m = now.month;
        final d = now.day;
        if (m == 12 && d >= 20 && d <= 26) return SeasonalTheme.christmas;
        if ((m == 12 && d >= 27) || (m == 1 && d <= 3)) return SeasonalTheme.newYear;
        if (m == 1 && d >= 10 && d <= 18) return SeasonalTheme.pongal;
        if (m == 12 || m == 1 || (m == 2 && d <= 15)) return SeasonalTheme.winter;
        return SeasonalTheme.standard;
      default:
        return SeasonalTheme.standard;
    }
  }

  factory SiteSettings.fromJson(Map<String, dynamic> json) {
    final wa = (json['whatsapp'] as Map<String, dynamic>?) ?? {};
    final upi = (json['upi'] as Map<String, dynamic>?) ?? {};
    final ann = (json['announcementModal'] as Map<String, dynamic>?) ?? {};
    final maint = (json['maintenanceBanner'] as Map<String, dynamic>?) ?? {};
    final purly = (json['purlyEditPopup'] as Map<String, dynamic>?) ?? {};
    final themeObj = (json['appTheme'] as Map<String, dynamic>?) ?? {};
    final about = (json['aboutUs'] as Map<String, dynamic>?) ?? {};
    final contact = (json['contactInfo'] as Map<String, dynamic>?) ?? {};
    final legal = (json['legalPages'] as Map<String, dynamic>?) ?? {};
    final sections = (json['homepageSections'] as Map<String, dynamic>?) ?? {};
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
      morningBanner: ScheduledBanner.fromJson(json['morningBanner'] as Map<String, dynamic>?),
      nightBanner: ScheduledBanner.fromJson(json['nightBanner'] as Map<String, dynamic>?),
      launchCountdown: LaunchCountdown.fromJson(json['launchCountdown'] as Map<String, dynamic>?),
      purlyEditPopupEnabled: purly['enabled'] ?? true,
      activeTheme: (themeObj['activeTheme'] ?? 'default').toString(),
      aboutFounderImage: (about['founderImage'] ?? '').toString(),
      heroImage: (json['heroImage'] ?? '').toString(),
      aboutBadgeEn: (about['badgeEn'] ?? 'ETHAKOTA HERITAGE').toString().isNotEmpty
          ? (about['badgeEn'] ?? '').toString()
          : 'ETHAKOTA HERITAGE',
      aboutBadgeTe: (about['badgeTe'] ?? 'ఈతకోట వారసత్వం').toString().isNotEmpty
          ? (about['badgeTe'] ?? '').toString()
          : 'ఈతకోట వారసత్వం',
      aboutTitleEn: (about['titleEn'] ?? '').toString().isNotEmpty
          ? about['titleEn'].toString()
          : 'KSR Coconuts™ Story',
      aboutTitleTe: (about['titleTe'] ?? '').toString().isNotEmpty
          ? about['titleTe'].toString()
          : 'KSR కోకోనట్స్ కథ',
      aboutStoryEn: (about['storyEn'] ?? '').toString().isNotEmpty
          ? about['storyEn'].toString()
          : 'Three generations of coastal Godavari palm cultivation—delivering pure, chemical-free coconuts directly from our family orchards.',
      aboutStoryTe: (about['storyTe'] ?? '').toString().isNotEmpty
          ? about['storyTe'].toString()
          : 'తూర్పు గోదావరి తీరప్రాంతంలో మూడు తరాల కొబ్బరి సాగు అనుభవంతో నేరుగా తోట నుండి తాజా ఉత్పత్తులు.',
      contactPhone: (contact['phone'] ?? '+91 9989152333').toString(),
      contactEmail: (contact['email'] ?? 'ksrcoconuts@gmail.com').toString(),
      contactAddressEn: (contact['addressEn'] ?? 'Ethakota, East Godavari, AP - 533238').toString(),
      contactAddressTe: (contact['addressTe'] ?? 'ఈతకోట, తూర్పు గోదావరి, ఆంధ్రప్రదేశ్ - 533238').toString(),
      contactHours: (contact['hours'] ?? '6:00 AM – 8:00 PM (Daily)').toString(),
      privacyPolicy: (legal['privacyPolicy'] ?? '').toString(),
      termsOfService: (legal['termsOfService'] ?? '').toString(),
      refundPolicy: (legal['refundPolicy'] ?? '').toString(),
      showDelivery: sections['showDelivery'] ?? true,
      showGallery: sections['showGallery'] ?? true,
      showFaq: sections['showFaq'] ?? true,
      showReviews: sections['showReviews'] ?? true,
      appUpdate: AppUpdateConfig.fromJson(json['appUpdate'] as Map<String, dynamic>?),
      teamShowcase: TeamShowcaseConfig.fromJson(json['teamShowcase'] as Map<String, dynamic>?),
    );
  }
}

class AppUpdateConfig {
  final bool enabled;
  final String latestVersion;
  final bool forceUpdate;
  final String titleEn;
  final String titleTe;
  final String messageEn;
  final String messageTe;
  final String ctaEn;
  final String ctaTe;
  final String storeUrl;

  const AppUpdateConfig({
    required this.enabled,
    required this.latestVersion,
    required this.forceUpdate,
    required this.titleEn,
    required this.titleTe,
    required this.messageEn,
    required this.messageTe,
    required this.ctaEn,
    required this.ctaTe,
    required this.storeUrl,
  });

  const AppUpdateConfig.disabled()
      : enabled = false,
        latestVersion = '1.0.4',
        forceUpdate = false,
        titleEn = 'New App Update Available!',
        titleTe = 'కొత్త యాప్ అప్‌డేట్ సిద్ధంగా ఉంది!',
        messageEn = 'Update to the latest version for new features and faster checkout.',
        messageTe = 'కొత్త ఫీచర్ల కోసం యాప్‌ను అప్‌డేట్ చేయండి.',
        ctaEn = 'Update Now',
        ctaTe = 'ఇప్పుడే అప్‌డేట్ చేయండి',
        storeUrl = 'https://play.google.com/store/apps/details?id=com.ksrcoconuts.app';

  factory AppUpdateConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const AppUpdateConfig.disabled();
    return AppUpdateConfig(
      enabled: json['enabled'] == true,
      latestVersion: (json['latestVersion'] ?? '1.0.4').toString(),
      forceUpdate: json['forceUpdate'] == true,
      titleEn: (json['titleEn'] ?? 'New App Update Available!').toString(),
      titleTe: (json['titleTe'] ?? 'కొత్త యాప్ అప్‌డేట్ సిద్ధంగా ఉంది!').toString(),
      messageEn: (json['messageEn'] ?? 'Update to the latest version for new features and faster checkout.').toString(),
      messageTe: (json['messageTe'] ?? 'కొత్త ఫీచర్ల కోసం యాప్‌ను అప్‌డేట్ చేయండి.').toString(),
      ctaEn: (json['ctaEn'] ?? 'Update Now').toString(),
      ctaTe: (json['ctaTe'] ?? 'ఇప్పుడే అప్‌డేట్ చేయండి').toString(),
      storeUrl: (json['storeUrl'] ?? 'https://play.google.com/store/apps/details?id=com.ksrcoconuts.app').toString(),
    );
  }
}

class PurlyMember {
  final String name;
  final String role;
  final String badge;
  final String bio;
  final String photoUrl;

  const PurlyMember({
    required this.name,
    required this.role,
    this.badge = '',
    this.bio = '',
    this.photoUrl = '',
  });

  factory PurlyMember.fromJson(Map<String, dynamic> json) => PurlyMember(
        name: (json['name'] ?? '').toString(),
        role: (json['role'] ?? '').toString(),
        badge: (json['badge'] ?? '').toString(),
        bio: (json['bio'] ?? '').toString(),
        photoUrl: (json['photoUrl'] ?? '').toString(),
      );
}

class QaTeamMember {
  final String name;
  final String badge;
  final String role;
  final String description;
  final String photoUrl;

  const QaTeamMember({
    required this.name,
    this.badge = '',
    required this.role,
    required this.description,
    this.photoUrl = '',
  });

  factory QaTeamMember.fromJson(Map<String, dynamic> json) => QaTeamMember(
        name: (json['name'] ?? '').toString(),
        badge: (json['badge'] ?? '').toString(),
        role: (json['role'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        photoUrl: (json['photoUrl'] ?? '').toString(),
      );
}

class TeamShowcaseConfig {
  final String purlyTitle;
  final String purlySubtitle;
  final List<PurlyMember> purlyMembers;
  final String qaHeading;
  final String qaSubheading;
  final String qaTagline;
  final String qaMotto;
  final List<QaTeamMember> qaMembers;

  const TeamShowcaseConfig({
    required this.purlyTitle,
    required this.purlySubtitle,
    required this.purlyMembers,
    required this.qaHeading,
    required this.qaSubheading,
    required this.qaTagline,
    required this.qaMotto,
    required this.qaMembers,
  });

  static const List<PurlyMember> defaultPurlyMembers = [
    PurlyMember(
      name: 'K. MANIKANTA',
      role: 'App Developer',
      badge: 'Lead Developer',
      bio: 'Lead developer of the KSR Coconuts™ Flutter App, Admin Command Center, and live MongoDB sync.',
      photoUrl: 'assets/images/team/manikanta.jpg',
    ),
    PurlyMember(
      name: 'B. NAGAMANI SHANKAR',
      role: 'Founder of Purly Edit',
      badge: 'Founder',
      bio: 'Founder & Creative Director of PurlyEdit Studio — leading brand strategy and digital product craft.',
      photoUrl: 'assets/images/team/shankar.jpg',
    ),
    PurlyMember(
      name: 'P. KARTHIK',
      role: 'PurlyEdit Team',
      badge: 'Team',
      bio: 'Core contributor at PurlyEdit Studio supporting product testing, creative assets, and release quality.',
      photoUrl: 'assets/images/team/pkarthik.jpg',
    ),
    PurlyMember(
      name: 'Dara Sai Vybhav',
      role: 'PurlyEdit Team',
      badge: 'Team',
      bio: 'Core contributor at PurlyEdit Studio supporting product development, media, and user experience.',
      photoUrl: 'assets/images/team/vybhav.jpg',
    ),
  ];

  static const List<QaTeamMember> defaultQaMembers = [
    QaTeamMember(
      name: 'HEMANTH KRISHNA VARDHAN',
      badge: 'Senior Member',
      role: 'Senior QA & Testing Lead',
      description: 'Leads testing activities, coordinates the testing team, reviews critical bugs and validates application readiness.',
      photoUrl: 'assets/images/team/hemanth.jpg',
    ),
    QaTeamMember(
      name: 'N. HARINI',
      badge: 'Core Member',
      role: 'Core QA & Quality Assurance Analyst',
      description: 'Handles feature testing, identifies issues, evaluates app quality and verifies improvements.',
      photoUrl: 'assets/images/team/harini.png',
    ),
    QaTeamMember(
      name: 'N. HARI VENKATESH',
      role: 'Functional & Regression Testing Analyst',
      description: 'Tests app functionality, checks existing features after updates and reports technical issues.',
      photoUrl: 'assets/images/team/harivenkatesh.jpg',
    ),
    QaTeamMember(
      name: 'A. VEENA MADHURI',
      role: 'UI/UX Testing & Test Documentation Analyst',
      description: 'Evaluates interface usability, checks screen layouts, maintains test observations and documents testing results.',
    ),
    QaTeamMember(
      name: 'PANDRUVADA KARTHIK',
      role: 'Bug Detection & User Experience Testing Analyst',
      description: 'Identifies bugs, verifies fixes, tests user journeys and suggests improvements based on app usage.',
    ),
  ];

  const TeamShowcaseConfig.defaults()
      : purlyTitle = 'App Contributors – The Team Behind KSR Coconuts App',
        purlySubtitle = 'PURLY EDIT STUDIO',
        purlyMembers = defaultPurlyMembers,
        qaHeading = 'KSR COCONUTS',
        qaSubheading = 'APP TESTING & QUALITY ASSURANCE CORE TEAM',
        qaTagline = 'Testing • Innovation • Quality • Reliability',
        qaMotto = 'Every Detail Tested. Every Experience Improved.',
        qaMembers = defaultQaMembers;

  factory TeamShowcaseConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const TeamShowcaseConfig.defaults();
    final rawPurly = (json['purlyMembers'] as List?)
            ?.map((e) => PurlyMember.fromJson(e as Map<String, dynamic>))
            .where((m) => m.name.isNotEmpty)
            .toList() ??
        const [];
    final rawQa = (json['qaMembers'] as List?)
            ?.map((e) => QaTeamMember.fromJson(e as Map<String, dynamic>))
            .where((m) => m.name.isNotEmpty)
            .toList() ??
        const [];
    return TeamShowcaseConfig(
      purlyTitle: (json['purlyTitle'] ?? '').toString().isNotEmpty
          ? json['purlyTitle'].toString()
          : 'App Contributors – The Team Behind KSR Coconuts App',
      purlySubtitle: (json['purlySubtitle'] ?? '').toString().isNotEmpty
          ? json['purlySubtitle'].toString()
          : 'PURLY EDIT STUDIO',
      purlyMembers: rawPurly.isNotEmpty ? rawPurly : defaultPurlyMembers,
      qaHeading: (json['qaHeading'] ?? '').toString().isNotEmpty
          ? json['qaHeading'].toString()
          : 'KSR COCONUTS',
      qaSubheading: (json['qaSubheading'] ?? '').toString().isNotEmpty
          ? json['qaSubheading'].toString()
          : 'APP TESTING & QUALITY ASSURANCE CORE TEAM',
      qaTagline: (json['qaTagline'] ?? '').toString().isNotEmpty
          ? json['qaTagline'].toString()
          : 'Testing • Innovation • Quality • Reliability',
      qaMotto: (json['qaMotto'] ?? '').toString().isNotEmpty
          ? json['qaMotto'].toString()
          : 'Every Detail Tested. Every Experience Improved.',
      qaMembers: rawQa.isNotEmpty ? rawQa : defaultQaMembers,
    );
  }
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String target;
  final String type;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.target,
    required this.type,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawId = (json['_id'] ?? json['id'] ?? '').toString();
    final title = (json['title'] ?? '').toString();
    final createdStr = (json['createdAt'] ?? '').toString();
    return AppNotification(
      id: rawId.isNotEmpty ? rawId : '${title}_$createdStr',
      title: title,
      message: (json['message'] ?? '').toString(),
      target: (json['target'] ?? 'all').toString(),
      type: (json['type'] ?? 'promo').toString(),
      createdAt: DateTime.tryParse(createdStr) ?? DateTime.now(),
    );
  }
}

class CouponItem {
  final String id;
  final String code;
  final String title;
  final String discountType;
  final double discountValue;
  final double minOrderValue;
  final double maxDiscount;
  final int usageLimit;
  final int usedCount;
  final String expiresAt;
  final bool isActive;

  const CouponItem({
    required this.id,
    required this.code,
    required this.title,
    required this.discountType,
    required this.discountValue,
    this.minOrderValue = 0,
    this.maxDiscount = 0,
    this.usageLimit = 0,
    this.usedCount = 0,
    this.expiresAt = '',
    this.isActive = true,
  });

  factory CouponItem.fromJson(Map<String, dynamic> json) {
    return CouponItem(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString().trim().toUpperCase(),
      title: (json['title'] ?? '').toString(),
      discountType: (json['discountType'] ?? 'percent').toString(),
      discountValue: (json['discountValue'] is num) ? (json['discountValue'] as num).toDouble() : 0,
      minOrderValue: (json['minOrderValue'] is num) ? (json['minOrderValue'] as num).toDouble() : 0,
      maxDiscount: (json['maxDiscount'] is num) ? (json['maxDiscount'] as num).toDouble() : 0,
      usageLimit: (json['usageLimit'] is num) ? (json['usageLimit'] as num).toInt() : 0,
      usedCount: (json['usedCount'] is num) ? (json['usedCount'] as num).toInt() : 0,
      expiresAt: (json['expiresAt'] ?? '').toString(),
      isActive: json['isActive'] != false,
    );
  }

  String get badgeLabel => discountType == 'flat'
      ? '₹${discountValue.toStringAsFixed(0)} OFF'
      : '${discountValue.toStringAsFixed(0)}% OFF';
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
  final List<CouponItem> coupons;
  final List<AppNotification> notifications;

  const SiteData({
    required this.source,
    required this.settings,
    required this.products,
    required this.deliveryZones,
    required this.galleryItems,
    required this.reviews,
    required this.faqs,
    required this.festivalBanners,
    this.coupons = const [],
    this.notifications = const [],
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
      coupons: (json['coupons'] as List<dynamic>? ?? [])
          .map((e) => CouponItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      notifications: (json['notifications'] as List<dynamic>? ?? [])
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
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
