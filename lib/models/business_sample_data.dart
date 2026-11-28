import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/models/business_item.dart';

/// Master list of sample verified businesses used as fallback or in tests.
const List<BusinessItem> sampleBusinessItems = [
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
