import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';

/// Data model representing a product in Layatanahi.
class Product {
  final String id;
  final String name;
  final String model;
  final String sellerBusiness;
  final String brand;
  final String? sellerAvatarUrl;
  final String price;
  final String? oldPrice;
  final String? imageUrl;
  final List<String> images;
  final IconData fallbackIcon;
  final double? rating;
  final int reviewsCount;
  final String category;
  final String description;
  final Map<String, String> attributes;

  const Product({
    required this.id,
    required this.name,
    required this.model,
    required this.sellerBusiness,
    this.brand = '',
    this.sellerAvatarUrl,
    required this.price,
    this.oldPrice,
    this.imageUrl,
    this.images = const [],
    this.fallbackIcon = Icons.inventory_2_rounded,
    this.rating,
    this.reviewsCount = 0,
    this.category = 'Electronics',
    this.description = '',
    this.attributes = const {},
  });

  /// Returns the complete list of images for gallery and selectors
  List<String> get allImages {
    if (images.isNotEmpty) return images;
    if (imageUrl != null && imageUrl!.isNotEmpty) return [imageUrl!];
    return const [];
  }

  /// Parse numeric value of price for calculations
  double get numericPrice {
    final clean = price.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(clean) ?? 0.0;
  }

  /// Master list of sample products distributed across all categories
  static const List<Product> sampleProducts = [
    // 1. Electronics
    Product(
      id: 'p1',
      name: 'Sony WH-1000XM5 Wireless Headphones',
      model: 'WH-1000XM5 / Matte Black',
      sellerBusiness: 'Sony Official Store',
      brand: 'Sony',
      category: 'Electronics',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100&q=80',
      price: '24,500 AFN',
      oldPrice: '28,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=700&q=80',
        'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=700&q=80',
        'https://images.unsplash.com/photo-1546435770-a3e426bf472b?w=700&q=80',
      ],
      fallbackIcon: Icons.headphones_rounded,
      rating: 4.9,
      reviewsCount: 142,
      description:
          'Industry-leading noise canceling with two processors and 8 microphones. Exceptional sound quality with newly developed driver unit. Up to 30-hour battery life with quick charging.',
      attributes: {
        'Brand': 'Sony',
        'Model': 'WH-1000XM5',
        'Color': 'Matte Black',
        'Connectivity': 'Bluetooth 5.2, 3.5mm Aux',
        'Battery Life': '30 Hours (ANC on)',
        'Condition': 'Brand New (Sealed)',
        'Warranty': '1 Year Official Sony Warranty',
      },
    ),
    Product(
      id: 'p3',
      name: 'Keychron Q1 Pro Wireless Mechanical Keyboard',
      model: 'Q1P-M1 / Carbon Black',
      sellerBusiness: 'Keychron Flagship',
      brand: 'Keychron',
      category: 'Electronics',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=100&q=80',
      price: '14,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=700&q=80',
        'https://images.unsplash.com/photo-1618384887929-16ec33fab9ef?w=700&q=80',
      ],
      fallbackIcon: Icons.keyboard_rounded,
      rating: 4.8,
      reviewsCount: 88,
      description:
          'A fully customizable 75% layout mechanical keyboard with full aluminum CNC machined body, QMK/VIA support, and Bluetooth 5.1 wireless connectivity.',
      attributes: {
        'Brand': 'Keychron',
        'Model': 'Q1 Pro (ISO/ANSI)',
        'Switches': 'Keychron K Pro Red',
        'Material': 'Full CNC Aluminum',
        'Connectivity': 'Bluetooth 5.1 / Type-C',
        'Warranty': '1 Year Factory Warranty',
      },
    ),
    Product(
      id: 'p4',
      name: 'Apple Watch Series 9 GPS + Cellular 45mm',
      model: 'MR993LL/A / Midnight',
      sellerBusiness: 'iStore Authorized Reseller',
      brand: 'Apple',
      category: 'Electronics',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100&q=80',
      price: '28,500 AFN',
      oldPrice: '31,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=700&q=80',
        'https://images.unsplash.com/photo-1508685096489-7aacd43bd3b1?w=700&q=80',
      ],
      fallbackIcon: Icons.watch_rounded,
      rating: 4.9,
      reviewsCount: 210,
      description:
          'S9 SiP enables a super-bright display and a magical new way to quickly and easily interact with your Apple Watch without touching the screen.',
      attributes: {
        'Brand': 'Apple',
        'Model': 'Series 9 (45mm)',
        'Connectivity': 'GPS + Cellular LTE',
        'Case': 'Midnight Aluminum',
        'Water Resistance': '50 meters',
        'Warranty': '1 Year Apple Care Eligible',
      },
    ),
    Product(
      id: 'p5',
      name: 'Logitech MX Master 3S Ergonomic Mouse',
      model: '910-006557 / Graphite',
      sellerBusiness: 'TechDepot Electronics',
      brand: 'Logitech',
      category: 'Electronics',
      price: '7,100 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1615663245857-ac93bb7c39e7?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1615663245857-ac93bb7c39e7?w=700&q=80',
      ],
      fallbackIcon: Icons.mouse_rounded,
      rating: 4.9,
      reviewsCount: 95,
      description:
          'An iconic mouse remastered. Feel every single moment of your workflow with Quiet Clicks and an 8,000 DPI track-on-glass sensor.',
      attributes: {
        'Brand': 'Logitech',
        'Model': 'MX Master 3S',
        'Sensor': '8,000 DPI Darkfield',
        'Battery Life': 'Up to 70 Days',
        'Compatibility': 'Windows, macOS, Linux, iPadOS',
      },
    ),
    Product(
      id: 'p6',
      name: 'Fujifilm X-T5 Mirrorless Digital Camera',
      model: '16782345 / Silver Edition',
      sellerBusiness: 'CamCenter Pro Imaging',
      brand: 'Fujifilm',
      category: 'Electronics',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=100&q=80',
      price: '120,000 AFN',
      oldPrice: '128,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=700&q=80',
        'https://images.unsplash.com/photo-1502920917128-1aa500764cbd?w=700&q=80',
      ],
      fallbackIcon: Icons.photo_camera_rounded,
      rating: 5.0,
      reviewsCount: 64,
      description:
          '40.2MP X-Trans CMOS 5 HR sensor in a compact, lightweight body that maximizes functionality and portability. 7-stop in-body image stabilization.',
      attributes: {
        'Brand': 'Fujifilm',
        'Model': 'X-T5 Body',
        'Resolution': '40.2 Megapixels',
        'Video': '6.2K 30p / 4K 60p',
        'Stabilization': '7.0 Stops 5-Axis IBIS',
        'Warranty': '2 Years Official Warranty',
      },
    ),

    // 2. Fashion & Apparel
    Product(
      id: 'p2',
      name: 'Nike Air Zoom Pegasus 40 Running Shoes',
      model: 'DV3853-100 / Size 42',
      sellerBusiness: 'Nike Global Athletics',
      brand: 'Nike',
      category: 'Fashion & Apparel',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=100&q=80',
      price: '9,200 AFN',
      oldPrice: '10,500 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=700&q=80',
        'https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?w=700&q=80',
      ],
      fallbackIcon: Icons.directions_run_rounded,
      rating: 4.8,
      reviewsCount: 310,
      description:
          'A springy ride for any run, the Peg’s familiar, just-for-you feel returns to help you accomplish your goals. This milestone edition has improved midfoot comfort.',
      attributes: {
        'Brand': 'Nike',
        'Model': 'Air Zoom Pegasus 40',
        'Size': 'EU 42 / US 8.5',
        'Color': 'Sport Red / Pure White',
        'Closure': 'Lace-up',
        'Surface': 'Road / Track',
      },
    ),
    Product(
      id: 'p9',
      name: 'Levi\'s 501 Original Fit Jeans',
      model: '00501-0114 / Classic Blue',
      sellerBusiness: 'Denim Lounge Kabul',
      brand: 'Levi\'s',
      category: 'Fashion & Apparel',
      price: '4,800 AFN',
      oldPrice: '5,500 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=700&q=80',
      ],
      fallbackIcon: Icons.checkroom_rounded,
      rating: 4.7,
      reviewsCount: 180,
      description:
          'Since 1873, the original blue jean with straight leg fit and iconic button fly. Crafted with premium 100% cotton denim.',
      attributes: {
        'Brand': 'Levi\'s',
        'Model': '501 Original',
        'Fit': 'Straight Leg',
        'Material': '100% Cotton Denim',
        'Wash': 'Classic Indigo Stone',
      },
    ),
    Product(
      id: 'p10',
      name: 'Ray-Ban Aviator Classic Gold Frame',
      model: 'RB3025-001/58 / Polarized G-15',
      sellerBusiness: 'Pamir Optical Gallery',
      brand: 'Ray-Ban',
      category: 'Fashion & Apparel',
      price: '11,500 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=700&q=80',
      ],
      fallbackIcon: Icons.visibility_rounded,
      rating: 4.9,
      reviewsCount: 92,
      description:
          'Originally designed for U.S. aviators in 1937, Ray-Ban Aviator Classic sunglasses are a timeless model that combines great aviator styling with exceptional quality.',
      attributes: {
        'Brand': 'Ray-Ban',
        'Model': 'RB3025 Aviator',
        'Frame': 'Polished Gold Metal',
        'Lenses': 'Polarized G-15 Green',
        'UV Protection': '100% UV400',
      },
    ),

    // 3. Home & Living
    Product(
      id: 'p12',
      name: 'Dyson V15 Detect Cordless Vacuum',
      model: '368340-01 / Yellow & Nickel',
      sellerBusiness: 'Smart Home Appliances',
      brand: 'Dyson',
      category: 'Home & Living',
      price: '54,000 AFN',
      oldPrice: '59,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1558317374-067fb5f30001?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1558317374-067fb5f30001?w=700&q=80',
      ],
      fallbackIcon: Icons.cleaning_services_rounded,
      rating: 4.9,
      reviewsCount: 84,
      description:
          'Dyson’s most powerful, intelligent cordless vacuum. Laser reveals invisible dust. Automatically optimizes suction and run time based on floor type.',
      attributes: {
        'Brand': 'Dyson',
        'Model': 'V15 Detect Absolute',
        'Run Time': 'Up to 60 Minutes',
        'Filtration': 'Whole-machine HEPA',
        'Weight': '3.1 kg',
      },
    ),
    Product(
      id: 'p14',
      name: 'Ariana Traditional Handwoven Herat Carpet',
      model: 'AR-HRT-2024 / 2m x 3m',
      sellerBusiness: 'Herat Heritage Carpets',
      brand: 'Ariana Heritage',
      category: 'Home & Living',
      price: '38,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1600121848594-d8644e57abab?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1600121848594-d8644e57abab?w=700&q=80',
      ],
      fallbackIcon: Icons.chair_rounded,
      rating: 5.0,
      reviewsCount: 52,
      description:
          'Authentic Afghan hand-knotted wool rug crafted by master artisans in Herat. Rich natural vegetable dyes, intricate floral geometry, and lifetime durability.',
      attributes: {
        'Material': '100% Ghazni Mountain Wool',
        'Dyes': 'Organic Vegetable Pigments',
        'Dimensions': '2.0m x 3.0m',
        'Knot Density': '350,000 knots/m²',
        'Origin': 'Herat, Afghanistan',
      },
    ),

    // 4. Beauty & Health
    Product(
      id: 'p15',
      name: 'Dyson Supersonic Hair Dryer',
      model: 'HD08 / Iron & Fuchsia',
      sellerBusiness: 'Glow Beauty Lounge',
      brand: 'Dyson',
      category: 'Beauty & Health',
      price: '32,000 AFN',
      oldPrice: '35,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=700&q=80',
      ],
      fallbackIcon: Icons.spa_rounded,
      rating: 4.9,
      reviewsCount: 118,
      description:
          'Engineered for different hair types. Fast drying with intelligent heat control to protect hair from extreme heat damage and maintain natural shine.',
      attributes: {
        'Brand': 'Dyson',
        'Model': 'Supersonic HD08',
        'Power': '1600W Air Multiplier',
        'Attachments': 'Flyaway, Styling Concentrator, Diffuser',
        'Warranty': '2 Years Official Warranty',
      },
    ),
    Product(
      id: 'p16',
      name: 'Oral-B iO Series 9 Electric Toothbrush',
      model: 'iO9 / Black Onyx',
      sellerBusiness: 'MedCare Health Supplies',
      brand: 'Oral-B',
      category: 'Beauty & Health',
      price: '16,500 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1559591937-e10693a18a56?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1559591937-e10693a18a56?w=700&q=80',
      ],
      fallbackIcon: Icons.medical_services_rounded,
      rating: 4.8,
      reviewsCount: 76,
      description:
          'Revolutionary magnetic iO technology for a professional clean feeling and gentle brushing experience. 3D teeth tracking with AI to monitor brushing coverage.',
      attributes: {
        'Brand': 'Oral-B',
        'Model': 'iO Series 9',
        'Modes': '7 Smart Brushing Modes',
        'Display': 'Interactive Color OLED',
        'Charging': 'Magnetic Fast Charger (3 hrs)',
      },
    ),

    // 5. Sports & Fitness
    Product(
      id: 'p18',
      name: 'Garmin Forerunner 265 Running Smartwatch',
      model: '010-02810-00 / Black & Aqua',
      sellerBusiness: 'Kabul Sports Pro',
      brand: 'Garmin',
      category: 'Sports & Fitness',
      price: '34,000 AFN',
      oldPrice: '37,500 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1510017803434-a899398421b3?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1510017803434-a899398421b3?w=700&q=80',
      ],
      fallbackIcon: Icons.fitness_center_rounded,
      rating: 4.9,
      reviewsCount: 104,
      description:
          'Brilliant AMOLED touchscreen display with traditional button controls. Advanced training metrics, recovery insights, and multi-band GNSS with SatIQ technology.',
      attributes: {
        'Brand': 'Garmin',
        'Model': 'Forerunner 265 (46mm)',
        'Screen': '1.3" AMOLED Display',
        'Battery Life': 'Up to 13 Days in Smartwatch Mode',
        'Water Rating': '5 ATM',
      },
    ),
    Product(
      id: 'p19',
      name: 'Bowflex SelectTech 552 Adjustable Dumbbells',
      model: 'Pair / 5 to 52.5 lbs',
      sellerBusiness: 'IronFit Equipment',
      brand: 'Bowflex',
      category: 'Sports & Fitness',
      price: '29,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?w=700&q=80',
      ],
      fallbackIcon: Icons.sports_gymnastics_rounded,
      rating: 4.8,
      reviewsCount: 65,
      description:
          'Combines 15 sets of weights into one using a unique dial system. Easily switch from 5 to 52.5 lbs with the turn of a dial.',
      attributes: {
        'Brand': 'Bowflex',
        'Model': 'SelectTech 552',
        'Weight Range': '5 to 52.5 lbs per dumbbell',
        'Settings': '15 Weight Settings',
      },
    ),

    // 6. Food & Groceries
    Product(
      id: 'p21',
      name: 'Herat Royal Grade A+ Pure Saffron (10g)',
      model: 'HRT-SF-10G / Organic Certified',
      sellerBusiness: 'Hindukush Organic Goods',
      brand: 'Hindukush Organics',
      category: 'Food & Groceries',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=100&q=80',
      price: '3,200 AFN',
      oldPrice: '3,800 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=700&q=80',
      ],
      fallbackIcon: Icons.shopping_basket_rounded,
      rating: 5.0,
      reviewsCount: 240,
      description:
          'World-renowned Grade A+ Super Negin Saffron harvested by hand in Herat, Afghanistan. ISO 3632 certified purity with rich aroma and intense natural coloring.',
      attributes: {
        'Weight': '10 Grams',
        'Grade': 'Super Negin (Grade A+)',
        'Harvest': 'Late 2024 Crop',
        'Origin': 'Ghurian, Herat, Afghanistan',
        'Purity': '100% All-Red Filaments',
      },
    ),
    Product(
      id: 'p22',
      name: 'Kandahar Sun-Dried Figs & Dry Fruits Mix (1kg)',
      model: 'KND-DFM-1KG / Luxury Gift Box',
      sellerBusiness: 'Hindukush Organic Goods',
      brand: 'Hindukush Organics',
      category: 'Food & Groceries',
      price: '1,850 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1595247064243-7f2495b5fc0e?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1595247064243-7f2495b5fc0e?w=700&q=80',
      ],
      fallbackIcon: Icons.eco_rounded,
      rating: 4.9,
      reviewsCount: 160,
      description:
          'Premium assortment of Kandahar black figs, Samangan almonds, Herat raisins, and Kunduz walnuts. 100% natural and sun-dried without preservatives.',
      attributes: {
        'Weight': '1.0 kg (Net)',
        'Contents': 'Figs, Almonds, Pistachios, Walnuts',
        'Origin': 'Kandahar & Mazar-i-Sharif',
      },
    ),

    // 7. Automotive
    Product(
      id: 'p24',
      name: 'Michelin High Power Digital Tyre Inflator',
      model: '12266 / 12V Programmable DC',
      sellerBusiness: 'AutoPro Parts & Accessories',
      brand: 'Michelin',
      category: 'Automotive',
      price: '4,200 AFN',
      oldPrice: '4,800 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1486006920555-c77dce18193b?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1486006920555-c77dce18193b?w=700&q=80',
      ],
      fallbackIcon: Icons.directions_car_rounded,
      rating: 4.8,
      reviewsCount: 72,
      description:
          'Fast inflation from flat to 35 PSI in under 3 minutes. Digital gauge with automatic preset shut-off and high-intensity white LED light for night use.',
      attributes: {
        'Brand': 'Michelin',
        'Model': '12266',
        'Power': '12V DC Vehicle Socket',
        'Max Pressure': '50 PSI',
      },
    ),
    Product(
      id: 'p25',
      name: 'Garmin Dash Cam 67W 1440p Ultra-Wide',
      model: '010-02505-05 / 180-Degree FOV',
      sellerBusiness: 'AutoPro Parts & Accessories',
      brand: 'Garmin',
      category: 'Automotive',
      price: '19,500 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1549399542-7e3f8b79c341?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1549399542-7e3f8b79c341?w=700&q=80',
      ],
      fallbackIcon: Icons.videocam_rounded,
      rating: 4.7,
      reviewsCount: 48,
      description:
          'Pocket-sized dash camera captures extra-wide 180-degree field of view in crisp 1440p HD. Voice control allows hands-free recording and snapshots.',
      attributes: {
        'Brand': 'Garmin',
        'Model': 'Dash Cam 67W',
        'Resolution': '1440p HDR @ 60fps',
        'Field of View': '180 Degrees',
      },
    ),

    // 8. Books & Stationery
    Product(
      id: 'p27',
      name: 'Moleskine Classic Hardcover Notebook',
      model: 'QP060 / Sapphire Blue / Ruled',
      sellerBusiness: 'Kabul Books & Art',
      brand: 'Moleskine',
      category: 'Books & Stationery',
      price: '1,950 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=700&q=80',
      ],
      fallbackIcon: Icons.menu_book_rounded,
      rating: 4.9,
      reviewsCount: 130,
      description:
          'The legendary notebook with rounded corners, ribbon bookmark, and elastic closure band. 240 acid-free ivory pages for fountain pens, pencils, and gel ink.',
      attributes: {
        'Brand': 'Moleskine',
        'Size': 'Large (13 x 21 cm)',
        'Cover': 'Sapphire Blue Hardcover',
        'Pages': '240 Ruled Pages (70 gsm)',
      },
    ),
    Product(
      id: 'p29',
      name: 'Amazon Kindle Paperwhite 16GB (11th Gen)',
      model: 'B08KTZ8249 / 6.8" 300 ppi',
      sellerBusiness: 'Kabul Books & Art',
      brand: 'Amazon',
      category: 'Books & Stationery',
      price: '13,500 AFN',
      oldPrice: '15,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1592496431122-2349e0fbc666?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1592496431122-2349e0fbc666?w=700&q=80',
      ],
      fallbackIcon: Icons.tablet_rounded,
      rating: 4.9,
      reviewsCount: 220,
      description:
          'Now with a 6.8” glare-free display and thinner borders, adjustable warm light, up to 10 weeks of battery life, and 20% faster page turns.',
      attributes: {
        'Brand': 'Amazon',
        'Model': 'Kindle Paperwhite (11th Gen)',
        'Storage': '16 GB',
        'Display': '6.8" Glare-free 300 ppi',
        'Waterproofing': 'IPX8 (Submersion in water)',
      },
    ),
  ];
}

/// Represents an item stored in the user's shopping cart.
class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get totalPrice => product.numericPrice * quantity;
}

/// Helper widget that guarantees "Price + AFN" (price on the left and AFN on the right)
/// in both LTR and RTL layouts, without cyan coloration on AFN.
class PriceTag extends StatelessWidget {
  final String price;
  final String? oldPrice;
  final double fontSize;
  final Color? priceColor;
  final Color? brandColor;
  final bool isDark;

  const PriceTag({
    super.key,
    required this.price,
    this.oldPrice,
    this.fontSize = 14,
    this.priceColor,
    this.brandColor,
    required this.isDark,
  });

  static String cleanPrice(String val) =>
      val.replaceAll('AFN', '').replaceAll('\$', '').trim();

  @override
  Widget build(BuildContext context) {
    final clean = cleanPrice(price);
    final cleanOld = oldPrice != null ? cleanPrice(oldPrice!) : null;

    // Neutral AFN color (removed cyan color)
    final afnColor = priceColor != null
        ? priceColor!.withValues(alpha: 0.75)
        : (isDark ? Colors.grey.shade400 : Colors.grey.shade600);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            // Price number ALWAYS on the left
            Text(
              clean,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: priceColor ?? (isDark ? Colors.white : const Color(0xFF1B232D)),
              ),
            ),
            const SizedBox(width: 3),
            // AFN ALWAYS on the right (neutral color, no cyan)
            Text(
              'AFN',
              style: TextStyle(
                fontSize: (fontSize * 0.75).clamp(9.0, 14.0),
                fontWeight: FontWeight.w600,
                color: afnColor,
              ),
            ),
            if (cleanOld != null && cleanOld.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(
                '$cleanOld AFN',
                style: TextStyle(
                  fontSize: (fontSize * 0.75).clamp(9.0, 14.0),
                  color: Colors.grey.shade500,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Product card component featuring:
/// 1. Square image with inset padding from card border and smaller rounded corners
/// 2. Small fully rounded seller avatar beside seller name and product brand underneath
/// 3. Product name
/// 4. Product model
/// 5. Price & optional strike-through old price (Price on left, AFN on right in LTR & RTL)
/// 6. "View Product" button and "Add to Cart" icon button (bg color only when in cart)
class ProductCard extends StatelessWidget {
  final Product product;
  final Color brandColor;
  final bool isInCart;
  final VoidCallback? onViewProduct;
  final void Function(BuildContext buttonContext)? onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    this.brandColor = Colors.cyan,
    this.isInCart = false,
    this.onViewProduct,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: 1),
      ),
      elevation: isDark ? 0 : 1,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onViewProduct,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // 1. Square Product Image (with inset padding from card border and smaller rounded corners)
          AspectRatio(
            aspectRatio: 1.0,
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImageThumbnail(
                    imageUrl: product.imageUrl,
                    fallbackIcon: product.fallbackIcon,
                    brandColor: brandColor,
                    borderRadius: 10,
                    iconSize: 44,
                  ),
                  // Optional Sale/Discount Badge if oldPrice is present
                  if (product.oldPrice != null && product.oldPrice!.isNotEmpty)
                    PositionedDirectional(
                      top: 6,
                      start: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          l10n?.saleTag ?? 'SALE',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Details section
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 2. Seller Section: centered vertically between the product image and product name
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SellerAvatar(
                                  imageUrl: product.sellerAvatarUrl,
                                  sellerBusiness: product.sellerBusiness,
                                  radius: 10,
                                  brandColor: brandColor,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        product.sellerBusiness,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: isDark ? Colors.white : const Color(0xFF1B232D),
                                          letterSpacing: 0.1,
                                        ),
                                      ),
                                      if (product.brand.isNotEmpty)
                                        Text(
                                          product.brand,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w500,
                                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),

                          // 3. Product Name (scaled to a more balanced compact size)
                          Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 2),

                          // 4. Product Model
                          Text(
                            product.model,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: subtextColor,
                            ),
                          ),
                          const SizedBox(height: 4),

                          // 5. Price & Strike-through Old Price (price on left and AFN on right in both LTR and RTL)
                          PriceTag(
                            price: product.price,
                            oldPrice: product.oldPrice,
                            fontSize: 13,
                            brandColor: brandColor,
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),

                  // 6. Action Row: "View Product" button and "Add to Cart" icon button
                  Row(
                    children: [
                      // View Product Button
                      Expanded(
                        child: SizedBox(
                          height: 32,
                          child: OutlinedButton(
                            onPressed: onViewProduct,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              side: BorderSide(
                                color: isDark ? Colors.white24 : Colors.grey.shade300,
                              ),
                              foregroundColor: isDark ? Colors.white : const Color(0xFF1B232D),
                            ),
                            child: Text(
                              l10n?.viewProduct ?? 'View Product',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Add to Cart Icon Button (no bg color unless product is in cart)
                      Builder(
                        builder: (btnCtx) {
                          return Material(
                            color: isInCart ? brandColor : Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color: isInCart
                                    ? brandColor
                                    : (isDark ? Colors.white24 : Colors.grey.shade300),
                                width: 1,
                              ),
                            ),
                            child: Tooltip(
                              message: isInCart
                                  ? (l10n?.addedToCart ?? 'Added to Cart')
                                  : (l10n?.addToCart ?? 'Add to Cart'),
                              child: InkWell(
                                onTap: onAddToCart != null ? () => onAddToCart!(btnCtx) : null,
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  width: 32,
                                  height: 32,
                                  child: Icon(
                                    isInCart
                                        ? Icons.shopping_cart_rounded
                                        : Icons.add_shopping_cart_rounded,
                                    size: 16,
                                    color: isInCart
                                        ? Colors.white
                                        : (isDark ? Colors.grey.shade300 : const Color(0xFF1B232D)),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }
}

