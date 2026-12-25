import '../models/site_models.dart';

class SeedData {
  static SiteData defaultSiteData() {
    return SiteData(
      source: 'offline-seed',
      settings: const SiteSettings(
        whatsappPhone: '919989152333',
        whatsappGreeting: '🌴 KSR COCONUTS™',
        upiId: '9989152333@ybl',
        payeeName: 'KSR COCONUTS',
        announcementEnabled: true,
        announcementTitleEn: 'Fresh Harvest Season Is Live!',
        announcementTitleTe: 'తాజా కొబ్బరి పంట సీజన్ ప్రారంభమైంది!',
        announcementBodyEn: 'Direct farm-to-door delivery across Ethakota, Rajahmundry & East Godavari.',
        announcementBodyTe: 'ఈతకోట, రాజమండ్రి & తూర్పు గోదావరి అంతటా నేరుగా తోట నుండి డెలివరీ.',
        maintenanceEnabled: false,
        maintenanceTitleEn: 'Website Under Maintenance',
        maintenanceTitleTe: 'వెబ్‌సైట్ నిర్వహణలో ఉంది',
        maintenanceMessageEn: 'For urgent orders, reach us directly on WhatsApp.',
        maintenanceMessageTe: 'అత్యవసర ఆర్డర్ల కోసం వాట్సాప్‌లో సంప్రదించండి.',
      ),
      products: const [
        ProductItem(
          slug: 'tender',
          title: LocalizedText(en: 'Fresh Tender Coconut', te: 'లేత కొబ్బరి బొండాలు'),
          desc: LocalizedText(
            en: 'Naturally sweet, mineral-rich hydration harvested at dawn from Ethakota coastal palms.',
            te: 'ఈతకోట తోటల నుండి ఉదయాన్నే కోసిన తియ్యని, ఖనిజాలు నిండిన లేత కొబ్బరి బొండాలు.',
          ),
          price: '₹35 / piece',
          rating: 4.9,
          stock: true,
          image: 'assets/images/products/tender.jpg',
          badge: 'BEST SELLER',
          category: 'fresh',
          sortOrder: 1,
        ),
        ProductItem(
          slug: 'mature',
          title: LocalizedText(en: 'Mature Pooja Coconut', te: 'పూజ కొబ్బరి కాయలు'),
          desc: LocalizedText(
            en: 'Thick-kernel mature coconuts ideal for temple rituals, auspicious events & daily cooking.',
            te: 'ఆలయ పూజలు, శుభకార్యాలు మరియు రోజువారీ వంటలకు అనువైన మందపాటి కొబ్బరికాయలు.',
          ),
          price: '₹30 / piece',
          rating: 4.8,
          stock: true,
          image: 'assets/images/products/mature.png',
          badge: 'ESSENTIAL',
          category: 'fresh',
          sortOrder: 2,
        ),
        ProductItem(
          slug: 'water',
          title: LocalizedText(en: 'Chilled Coconut Water', te: 'చల్లని కొబ్బరి నీరు'),
          desc: LocalizedText(
            en: '100% pure, unpasteurized tender coconut water bottled fresh with zero added sugar.',
            te: 'ఎటువంటి చక్కెర కలపని 100% స్వచ్ఛమైన, తాజా కొబ్బరి నీరు.',
          ),
          price: '₹40 / bottle',
          rating: 4.9,
          stock: true,
          image: 'assets/images/products/water.jpg',
          badge: 'HIGHLY RATED',
          category: 'fresh',
          sortOrder: 3,
        ),
        ProductItem(
          slug: 'dry',
          title: LocalizedText(en: 'Sun-Dried Dry Coconut', te: 'ఎండు కొబ్బరి'),
          desc: LocalizedText(
            en: 'Slow sun-dried sweet dry coconuts (Gola) rich in natural aroma for sweets & chutneys.',
            te: 'స్వీట్లు, పచ్చళ్ల కోసం సహజమైన సువాసనతో ఎండబెట్టిన ఎండు కొబ్బరి.',
          ),
          price: '₹180 / kg',
          rating: 4.7,
          stock: true,
          image: 'assets/images/products/dry.jpg',
          badge: 'NATURAL',
          category: 'pantry',
          sortOrder: 4,
        ),
        ProductItem(
          slug: 'copra',
          title: LocalizedText(en: 'Premium Milling Copra', te: 'నాణ్యమైన కొబ్బరి కురిడీ'),
          desc: LocalizedText(
            en: 'High-oil-content ball & cup copra graded for traditional wood-pressed oil extraction.',
            te: 'గానుగ నూనె కోసం అధిక నూనె శాతం ఉన్న నాణ్యమైన కొబ్బరి కురిడీ.',
          ),
          price: '₹120 / kg',
          rating: 4.8,
          stock: true,
          image: 'assets/images/products/copra.jpg',
          badge: 'OIL MILL GRADE',
          category: 'pantry',
          sortOrder: 5,
        ),
        ProductItem(
          slug: 'oil',
          title: LocalizedText(en: 'Cold-Pressed Coconut Oil', te: 'గానుగ కొబ్బరి నూనె'),
          desc: LocalizedText(
            en: 'Wood-pressed virgin coconut oil extracted in small batches—pure for cooking & hair care.',
            te: 'వంట మరియు జుట్టు సంరక్షణ కోసం చిన్న బ్యాచ్‌లలో తయారుచేసిన స్వచ్ఛమైన గానుగ కొబ్బరి నూనె.',
          ),
          price: '₹240 / Litre',
          rating: 5.0,
          stock: true,
          image: 'assets/images/products/oil.jpg',
          badge: '100% COLD-PRESSED',
          category: 'pantry',
          sortOrder: 6,
        ),
        ProductItem(
          slug: 'husk',
          title: LocalizedText(en: 'Natural Coconut Husk', te: 'కొబ్బరి పీచు / డొక్కలు'),
          desc: LocalizedText(
            en: 'Organic fibrous husk for coir rope, nursery mulching, gardening & eco-friendly fuel.',
            te: 'నర్సరీలు, తోటపని మరియు కాయిర్ తయారీకి సేంద్రీయ కొబ్బరి పీచు.',
          ),
          price: '₹5 / piece',
          rating: 4.6,
          stock: true,
          image: 'assets/images/products/husk.jpg',
          badge: 'ECO-FRIENDLY',
          category: 'eco',
          sortOrder: 7,
        ),
        ProductItem(
          slug: 'shell',
          title: LocalizedText(en: 'Clean Coconut Shells', te: 'కొబ్బరి చిప్పలు'),
          desc: LocalizedText(
            en: 'Hardened mature shells ideal for activated charcoal, handicraft bowls & eco-briquettes.',
            te: 'హస్తకళలు మరియు బొగ్గు తయారీకి గట్టి కొబ్బరి చిప్పలు.',
          ),
          price: '₹8 / kg',
          rating: 4.7,
          stock: true,
          image: 'assets/images/products/shell.jpg',
          badge: 'RAW CRAFT',
          category: 'eco',
          sortOrder: 8,
        ),
        ProductItem(
          slug: 'leaves',
          title: LocalizedText(en: 'Fresh Palm Leaves', te: 'పచ్చి కొబ్బరి ఆకులు'),
          desc: LocalizedText(
            en: 'Vibrant green coconut fronds freshly cut for wedding pandals, festivals & traditional decor.',
            te: 'పెళ్లి పందిళ్లు మరియు పండుగ అలంకరణ కోసం తాజా కొబ్బరి ఆకులు.',
          ),
          price: '₹10 / bundle',
          rating: 4.8,
          stock: true,
          image: 'assets/images/products/leaves.jpg',
          badge: 'FRESH CUT',
          category: 'eco',
          sortOrder: 9,
        ),
        ProductItem(
          slug: 'bulk',
          title: LocalizedText(en: 'Wholesale Bulk Supply', te: 'హోల్‌సేల్ బల్క్ సరఫరా'),
          desc: LocalizedText(
            en: 'Dedicated farm-direct truckloads (500 to 10,000+ nuts) for weddings, mandis & factories.',
            te: 'వివాహాలు, మార్కెట్లు మరియు పరిశ్రమలకు నేరుగా తోట నుండి లోడ్లు.',
          ),
          price: 'Custom Pricing',
          rating: 4.9,
          stock: true,
          image: 'assets/images/products/bulk.jpg',
          badge: 'WHOLESALE VALUE',
          category: 'wholesale',
          sortOrder: 10,
        ),
      ],
      deliveryZones: const [
        DeliveryZone(
          key: 'local',
          name: LocalizedText(en: 'Local / Ethakota (within 5 km)', te: 'ఈతకోట పరిసర ప్రాంతాలు (5 కి.మీ లోపు)'),
          distance: 'approx. 3 km',
          baseFee: 20,
          freeQty: 50,
          timeRange: '1-2 Hours',
          truckTime: '1-2 Hours',
        ),
        DeliveryZone(
          key: 'rajahmundry',
          name: LocalizedText(en: 'Rajahmundry', te: 'రాజమండ్రి'),
          distance: 'approx. 30 km',
          baseFee: 80,
          freeQty: 800,
          timeRange: '2-3 Hours (Order 1 day before)',
          truckTime: '2-4 Hours (Order 1 day before)',
        ),
        DeliveryZone(
          key: 'kakinada',
          name: LocalizedText(en: 'Kakinada', te: 'కాకినాడ'),
          distance: 'approx. 45 km',
          baseFee: 120,
          freeQty: 800,
          timeRange: '3-4 Hours (Order 1 day before)',
          truckTime: '3-5 Hours (Order 1 day before)',
        ),
        DeliveryZone(
          key: 'amalapuram',
          name: LocalizedText(en: 'Amalapuram', te: 'అమలాపురం'),
          distance: 'approx. 25 km',
          baseFee: 60,
          freeQty: 800,
          timeRange: '1-2 Hours (Order 1 day before)',
          truckTime: '1-3 Hours (Order 1 day before)',
        ),
        DeliveryZone(
          key: 'yanam',
          name: LocalizedText(en: 'Yanam', te: 'యానాం'),
          distance: 'approx. 50 km',
          baseFee: 90,
          freeQty: 100,
          timeRange: '2-3 Hours (Order 1 day before)',
          truckTime: '2-4 Hours (Order 1 day before)',
        ),
        DeliveryZone(
          key: 'samalkot',
          name: LocalizedText(en: 'Samalkot', te: 'సామర్లకోట'),
          distance: 'approx. 40 km',
          baseFee: 100,
          freeQty: 120,
          timeRange: '3-4 Hours (Order 1 day before)',
          truckTime: '3-5 Hours (Order 1 day before)',
        ),
        DeliveryZone(
          key: 'westGodavari',
          name: LocalizedText(en: 'West Godavari Cities', te: 'పశ్చిమ గోదావరి నగరాలు'),
          distance: 'approx. 60 km',
          baseFee: 150,
          freeQty: 200,
          timeRange: 'Next Day (Order 1 day before)',
          truckTime: 'Next Day (Order 1 day before)',
        ),
      ],
      galleryItems: const [
        GalleryItem(
          title: LocalizedText(en: 'Climbing Orchard Palms', te: 'తోటలో కొబ్బరి కాయల కోత'),
          description: LocalizedText(
            en: 'Skilled climbers harvesting fresh coconuts at 60ft height in Ethakota.',
            te: 'ఈతకోటలో 60 అడుగుల ఎత్తులో తాజా కొబ్బరి కాయల కోత.',
          ),
          category: 'harvesting',
          src: 'assets/images/gallery/gallery1.jpg',
        ),
        GalleryItem(
          title: LocalizedText(en: 'Water Sorting & Quality Check', te: 'నీటి నాణ్యత తనిఖీ'),
          description: LocalizedText(
            en: 'Coconuts sorted by water weight and size to ensure optimal fluid levels.',
            te: 'నీటి పరిమాణం మరియు పరిమాణం ఆధారంగా నాణ్యత ఎంపిక.',
          ),
          category: 'packing',
          src: 'assets/images/gallery/gallery2.png',
        ),
        GalleryItem(
          title: LocalizedText(en: 'Truck Dispatches', te: 'ట్రక్ లోడింగ్ & పంపిణీ'),
          description: LocalizedText(
            en: 'Loading fresh dispatches bound for local Godavari distribution centers.',
            te: 'గోదావరి ప్రాంతాలకు తాజా కొబ్బరి లోడింగ్.',
          ),
          category: 'loading',
          src: 'assets/images/gallery/gallery3.png',
        ),
        GalleryItem(
          title: LocalizedText(en: 'Grand Wedding Display', te: 'శుభకార్యాల కోసం ప్రత్యేక కొబ్బరి'),
          description: LocalizedText(
            en: 'Premium uniform size coconuts stacked beautifully for traditional ceremony.',
            te: 'వివాహాలు మరియు శుభకార్యాల కోసం ప్రత్యేకంగా ఎంపిక చేసిన కొబ్బరికాయలు.',
          ),
          category: 'events',
          src: 'assets/images/gallery/gallery4.png',
        ),
        GalleryItem(
          title: LocalizedText(en: 'De-husking Raw Yield', te: 'కొబ్బరి ఒలుచుట'),
          description: LocalizedText(
            en: 'Traditional manual de-husking by local experts to extract premium nuts.',
            te: 'అనుభవజ్ఞులైన కార్మికులచే నాణ్యమైన కొబ్బరికాయల తయారీ.',
          ),
          category: 'harvesting',
          src: 'assets/images/gallery/gallery5.png',
        ),
        GalleryItem(
          title: LocalizedText(en: 'Cold Press Extraction', te: 'కోల్డ్ ప్రెస్ నూనె తయారీ'),
          description: LocalizedText(
            en: 'Fresh mature copra processed hygienically for 100% pure oil bottling.',
            te: 'స్వచ్ఛమైన కొబ్బరి నూనె కోసం పరిశుభ్రమైన కోల్డ్ ప్రెస్ ప్రాసెసింగ్.',
          ),
          category: 'packing',
          src: 'assets/images/gallery/gallery6.png',
        ),
      ],
      reviews: const [
        ReviewItem(
          name: 'Suresh Reddy',
          location: 'Rajahmundry • Wedding Caterer',
          rating: 5,
          text: LocalizedText(
            en: 'Ordered 1,500 tender coconuts for a 3-day wedding. Every single nut was sweet, full of water, and delivered right on time.',
            te: '3 రోజుల పెళ్లి కోసం 1,500 లేత బొండాలు ఆర్డర్ చేశాము. ప్రతి కాయ తియ్యగా, నీళ్లతో నిండి సమయానికి డెలివరీ అయింది.',
          ),
          dateLabel: 'Verified Buyer',
        ),
        ReviewItem(
          name: 'Lakshmi Narayana',
          location: 'Kakinada • Cold-Press Oil Mill',
          rating: 5,
          text: LocalizedText(
            en: 'Their milling copra has consistently high oil yield and zero moisture issues. Best farm-direct supplier in East Godavari.',
            te: 'వీరి కొబ్బరి కురిడీలో నూనె శాతం చాలా ఎక్కువగా ఉంటుంది. తూర్పు గోదావరిలో అత్యుత్తమ సరఫరాదారు.',
          ),
          dateLabel: 'Wholesale Partner',
        ),
        ReviewItem(
          name: 'Priya Sharma',
          location: 'Amalapuram • Home Customer',
          rating: 5,
          text: LocalizedText(
            en: 'The wood-pressed coconut oil smells like pure fresh coconut. My whole family switched to KSR Coconuts.',
            te: 'గానుగ కొబ్బరి నూనె స్వచ్ఛమైన కొబ్బరి సువాసనతో చాలా బాగుంది. మా కుటుంబమంతా ఇదే వాడుతున్నాము.',
          ),
          dateLabel: 'Verified Customer',
        ),
      ],
      faqs: const [
        FaqItem(
          question: LocalizedText(
            en: 'How fresh are the coconuts when delivered?',
            te: 'డెలివరీ చేసే కొబ్బరికాయలు ఎంత తాజాగా ఉంటాయి?',
          ),
          answer: LocalizedText(
            en: 'We harvest daily at 5:30 AM in Ethakota orchards and dispatch within hours—no cold storage middlemen.',
            te: 'మేము ప్రతిరోజూ ఉదయం 5:30 గంటలకు ఈతకోట తోటల్లో కోసి కొన్ని గంటల్లోనే డెలివరీ చేస్తాము.',
          ),
        ),
        FaqItem(
          question: LocalizedText(
            en: 'What is the minimum quantity for free delivery?',
            te: 'ఉచిత డెలివరీకి కనీస ఆర్డర్ ఎంత?',
          ),
          answer: LocalizedText(
            en: 'Free delivery starts at 50 pieces in Ethakota, 80 in Amalapuram, and 100 in Rajahmundry & Yanam.',
            te: 'ఈతకోటలో 50 కాయలు, అమలాపురంలో 80, రాజమండ్రి & యానాంలో 100 కాయల నుండి ఉచిత డెలివరీ ఉంటుంది.',
          ),
        ),
        FaqItem(
          question: LocalizedText(
            en: 'How do UPI payments work?',
            te: 'UPI చెల్లింపు ఎలా పనిచేస్తుంది?',
          ),
          answer: LocalizedText(
            en: 'Pay directly to our verified UPI ID (9989152333@ybl) via PhonePe, GPay, or Paytm, enter your UTR, and confirm on WhatsApp.',
            te: 'PhonePe, GPay లేదా Paytm ద్వారా మా UPI ID (9989152333@ybl) కు చెల్లించి UTR నంబర్ నమోదు చేయండి.',
          ),
        ),
      ],
      festivalBanners: const [],
    );
  }

  static String mapAssetPath(String webPath) {
    if (webPath.startsWith('assets/')) return webPath;
    if (webPath.startsWith('/products/')) {
      final file = webPath.split('/').last;
      return 'assets/images/products/$file';
    }
    if (webPath.startsWith('/gallery/')) {
      final file = webPath.split('/').last;
      return 'assets/images/gallery/$file';
    }
    if (webPath.startsWith('/banners/')) {
      final file = webPath.split('/').last;
      return 'assets/images/banners/$file';
    }
    if (webPath.startsWith('/')) {
      return 'assets/images/${webPath.substring(1)}';
    }
    return webPath;
  }
}
