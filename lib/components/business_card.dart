import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';

/// Branch representation for a verified business.
class BusinessBranch {
  final String id;
  final String name;
  final String address;
  final String phone;
  final String workingHours;
  final String? whatsapp;
  final String? city;
  final String? managerName;
  final String? email;
  final bool isOpenNow;
  final List<String> services;

  const BusinessBranch({
    this.id = '',
    required this.name,
    required this.address,
    required this.phone,
    required this.workingHours,
    this.whatsapp,
    this.city,
    this.managerName,
    this.email,
    this.isOpenNow = true,
    this.services = const [
      'In-Store Pickup',
      'Official Warranty',
      'Customer Support Desk',
      'Cash & Card Payment',
    ],
  });
}

/// Data model representing a registered merchant/business.
class BusinessItem {
  final String id;
  final String name;
  final String category;
  final String address;
  final String city;
  final IconData icon;
  final String? logoUrl;
  final String? coverUrl;
  final String website;
  final String phone;
  final String whatsapp;
  final String description;
  final bool isVerified;
  final List<BusinessBranch> branches;

  const BusinessItem({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.city,
    required this.icon,
    this.logoUrl,
    this.coverUrl,
    required this.website,
    required this.phone,
    required this.whatsapp,
    required this.description,
    this.isVerified = true,
    required this.branches,
  });

  factory BusinessItem.fromServerJson(Map<String, dynamic> json) {
    final rawBranches = json['branches'];
    List<BusinessBranch> branchesList = [];
    if (rawBranches is List) {
      branchesList = rawBranches.map((br) {
        if (br is Map<String, dynamic>) {
          return BusinessBranch(
            id: (br['id'] ?? '').toString(),
            name: (br['name'] ?? 'Branch').toString(),
            address: (br['address'] ?? '').toString(),
            phone: (br['phone'] ?? '').toString(),
            workingHours: 'Sat - Thu: 8:30 AM - 7:00 PM',
            city: br['city']?.toString() ?? 'Kabul',
          );
        }
        return const BusinessBranch(
          name: 'Main Branch',
          address: 'Kabul, Afghanistan',
          phone: '',
          workingHours: 'Sat - Thu: 8:30 AM - 7:00 PM',
        );
      }).toList();
    }

    final img = json['image']?.toString();
    final name = (json['name'] ?? json['business_name'] ?? 'Business').toString();
    final phone = (json['phone'] ?? '').toString();
    final address = (json['address'] ?? '').toString();
    final city = (json['city'] ?? 'Kabul').toString();
    final website = (json['website'] ?? '').toString();

    return BusinessItem(
      id: (json['id'] ?? '').toString(),
      name: name,
      category: (json['category'] ?? 'Official Merchant').toString(),
      address: address.isNotEmpty ? address : 'Central City, Afghanistan',
      city: city,
      icon: Icons.storefront_rounded,
      logoUrl: img,
      coverUrl: img,
      website: website,
      phone: phone,
      whatsapp: phone,
      description: (json['full_name'] ?? json['description'] ?? name).toString(),
      isVerified: json['is_verified'] == true || json['is_verified'] == 1,
      branches: branchesList,
    );
  }

  /// Master list of verified businesses
  static const List<BusinessItem> sampleBusinesses = [
    BusinessItem(
      id: 'b1',
      name: 'Kabul Tech Hub',
      category: 'Electronics & Computing',
      address: 'Street 4, Shar-e-Naw',
      city: 'Kabul',
      icon: Icons.computer_rounded,
      website: 'www.kabultechhub.af',
      phone: '+93 700 123 456',
      whatsapp: '+93 799 123 456',
      description:
          'Premier supplier of certified computers, hardware, audio gear, and electronic accessories in Afghanistan.',
      branches: [
        BusinessBranch(
          name: 'Shar-e-Naw Flagship Store',
          address: 'Street 4, Shar-e-Naw, Kabul',
          phone: '+93 700 123 456',
          workingHours: 'Sat - Thu: 8:00 AM - 7:00 PM',
        ),
        BusinessBranch(
          name: 'Kote Sangi Tech Branch',
          address: 'Mirwais Maidan, Kabul',
          phone: '+93 700 123 457',
          workingHours: 'Sat - Thu: 8:30 AM - 6:30 PM',
        ),
        BusinessBranch(
          name: 'Mazar City Hub',
          address: 'Darwaza-e-Balkh, Mazar-i-Sharif',
          phone: '+93 700 123 458',
          workingHours: 'Sat - Thu: 9:00 AM - 6:00 PM',
        ),
      ],
    ),
    BusinessItem(
      id: 'b2',
      name: 'Pamir Silk & Textiles',
      category: 'Traditional & Modern Apparel',
      address: 'Jadeh Behzad, City Center',
      city: 'Herat',
      icon: Icons.texture_rounded,
      website: 'www.pamirsilk.af',
      phone: '+93 700 234 567',
      whatsapp: '+93 799 234 567',
      description:
          'Authentic handcrafted Afghan textiles, modern fashion, and premium silk garments tailored with classic embroidery.',
      branches: [
        BusinessBranch(
          name: 'Herat Main Boutique',
          address: 'Jadeh Behzad, City Center, Herat',
          phone: '+93 700 234 567',
          workingHours: 'Sat - Thu: 9:00 AM - 7:00 PM',
        ),
        BusinessBranch(
          name: 'Kabul Fashion Showroom',
          address: 'Wazir Akbar Khan, Kabul',
          phone: '+93 700 234 568',
          workingHours: 'Sat - Thu: 9:30 AM - 6:30 PM',
        ),
      ],
    ),
    BusinessItem(
      id: 'b3',
      name: 'Hindukush Organic Goods',
      category: 'Fresh Groceries & Dry Fruits',
      address: 'Rawza Plaza',
      city: 'Mazar-i-Sharif',
      icon: Icons.eco_rounded,
      website: 'www.hindukushorganic.af',
      phone: '+93 700 345 678',
      whatsapp: '+93 799 345 678',
      description:
          '100% natural, certified organic dry fruits, saffron, wild mountain honey, and specialty groceries from northern Afghanistan.',
      branches: [
        BusinessBranch(
          name: 'Mazar Central Store',
          address: 'Rawza Plaza, Mazar-i-Sharif',
          phone: '+93 700 345 678',
          workingHours: 'Sat - Thu: 7:30 AM - 8:00 PM',
        ),
        BusinessBranch(
          name: 'Kabul Distribution Center',
          address: 'Karte Parwan, Kabul',
          phone: '+93 700 345 679',
          workingHours: 'Sat - Thu: 8:00 AM - 7:30 PM',
        ),
      ],
    ),
    BusinessItem(
      id: 'b4',
      name: 'Ariana Home Furnishings',
      category: 'Handcrafted Carpets & Decor',
      address: 'Main Boulevard, Wazir Akbar Khan',
      city: 'Kabul',
      icon: Icons.chair_rounded,
      website: 'www.arianahome.af',
      phone: '+93 700 456 789',
      whatsapp: '+93 799 456 789',
      description:
          'Award-winning hand-woven Afghan carpets, luxury walnut furniture, and authentic cultural living room decor.',
      branches: [
        BusinessBranch(
          name: 'Wazir Akbar Khan Gallery',
          address: 'Main Boulevard, Wazir Akbar Khan, Kabul',
          phone: '+93 700 456 789',
          workingHours: 'Sat - Thu: 9:00 AM - 6:30 PM',
        ),
        BusinessBranch(
          name: 'Herat Heritage Workshop',
          address: 'Shahr-e-Naw, Herat',
          phone: '+93 700 456 790',
          workingHours: 'Sat - Thu: 9:00 AM - 6:00 PM',
        ),
      ],
    ),
    BusinessItem(
      id: 'b5',
      name: 'TechDepot Electronics',
      category: 'Cameras, Audio & Gaming',
      address: 'Ansari Square, Shar-e-Naw',
      city: 'Kabul',
      icon: Icons.headphones_rounded,
      website: 'www.techdepot.af',
      phone: '+93 700 567 890',
      whatsapp: '+93 799 567 890',
      description:
          'Specialist digital imaging, studio headphones, ergonomic accessories, and high-performance gaming gear.',
      branches: [
        BusinessBranch(
          name: 'Ansari Center Branch',
          address: 'Ansari Square, Shar-e-Naw, Kabul',
          phone: '+93 700 567 890',
          workingHours: 'Sat - Thu: 8:30 AM - 7:00 PM',
        ),
      ],
    ),
    BusinessItem(
      id: 'b6',
      name: 'AutoPro Parts & Accessories',
      category: 'Automotive & Maintenance',
      address: 'Airport Road',
      city: 'Kabul',
      icon: Icons.directions_car_rounded,
      website: 'www.autopro.af',
      phone: '+93 700 678 901',
      whatsapp: '+93 799 678 901',
      description:
          'Official supplier of genuine vehicle maintenance components, performance tires, automotive diagnostics, and GPS systems.',
      branches: [
        BusinessBranch(
          name: 'Airport Road Superstore',
          address: 'Airport Road, Kabul',
          phone: '+93 700 678 901',
          workingHours: 'Sat - Thu: 8:00 AM - 6:00 PM',
        ),
        BusinessBranch(
          name: 'Jalalabad Road Service Hub',
          address: 'Industrial District, Jalalabad Road, Kabul',
          phone: '+93 700 678 902',
          workingHours: 'Sat - Thu: 8:00 AM - 5:30 PM',
        ),
      ],
    ),
  ];
}

/// Vertically oriented Business Card.
///
/// Features:
/// - Prominent circular logo/icon with brand accent
/// - Business Name with verified checkmark badge
/// - Category badge pill
/// - Address with location pin icon
/// - "View" button opening the full Business View Page
/// - Optimized for responsive 2 (phone portrait), 3 (phone landscape & tablet portrait), and 4 (tablet landscape) column grids.
class BusinessCard extends StatelessWidget {
  final BusinessItem business;
  final Color brandColor;
  final VoidCallback onView;

  const BusinessCard({
    super.key,
    required this.business,
    this.brandColor = Colors.cyan,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onView,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Top Logo with subtle halo
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: brandColor.withValues(alpha: 0.14),
                    child: Icon(business.icon, color: brandColor, size: 28),
                  ),
                  if (business.isVerified)
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: brandColor,
                        size: 16,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Business Name
              Text(
                business.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),

              // Category Label
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  business.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: brandColor,
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // Address with location icon
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 13,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      '${business.address}, ${business.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),

              // View Button
              SizedBox(
                width: double.infinity,
                height: 34,
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    foregroundColor: brandColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: onView,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n?.view ?? 'View',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
