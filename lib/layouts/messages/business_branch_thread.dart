import 'package:flutter/material.dart';

/// Model representing a verified business branch conversation thread.
class BusinessBranchThread {
  /// Unique identifier of the business branch.
  final String branchId;

  /// Display name of the parent business.
  final String businessName;

  /// Display label for the branch location.
  final String branchLocation;

  /// Category used for thread filtering.
  final String category;

  /// Preview text of the most recent message in the thread.
  final String lastMessage;

  /// Human-readable timestamp of the last activity.
  final String time;

  /// Number of unread messages in the thread.
  final int unreadCount;

  /// Whether the branch representative is currently online.
  final bool isOnline;

  /// Leading icon displayed in the thread avatar.
  final IconData icon;

  /// Creates a [BusinessBranchThread] instance.
  const BusinessBranchThread({
    required this.branchId,
    required this.businessName,
    required this.branchLocation,
    required this.category,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.isOnline = true,
    required this.icon,
  });

  /// Combined title containing both business name and branch location.
  String get fullBranchTitle => '$businessName • $branchLocation';

  /// Returns a copy of this thread with updated fields.
  BusinessBranchThread copyWith({
    String? branchId,
    String? businessName,
    String? branchLocation,
    String? category,
    String? lastMessage,
    String? time,
    int? unreadCount,
    bool? isOnline,
    IconData? icon,
  }) {
    return BusinessBranchThread(
      branchId: branchId ?? this.branchId,
      businessName: businessName ?? this.businessName,
      branchLocation: branchLocation ?? this.branchLocation,
      category: category ?? this.category,
      lastMessage: lastMessage ?? this.lastMessage,
      time: time ?? this.time,
      unreadCount: unreadCount ?? this.unreadCount,
      isOnline: isOnline ?? this.isOnline,
      icon: icon ?? this.icon,
    );
  }
}

/// Returns the initial list of verified business branch conversation threads.
List<BusinessBranchThread> initialBusinessBranchThreads() {
  return const [
    BusinessBranchThread(
      branchId: 'b_1',
      businessName: 'Kabul Tech Hub',
      branchLocation: 'Shar-e-Naw Branch',
      category: 'Electronics',
      lastMessage:
          'Yes, the Keychron Q1 Pro is available for direct pickup at our Shar-e-Naw showroom.',
      time: '12:35 PM',
      unreadCount: 2,
      isOnline: true,
      icon: Icons.computer_rounded,
    ),
    BusinessBranchThread(
      branchId: 'b_2',
      businessName: 'Sony Official Store',
      branchLocation: 'City Center Branch',
      category: 'Electronics',
      lastMessage:
          'Your invoice and official 1-year Sony warranty card have been issued.',
      time: '10:15 AM',
      unreadCount: 0,
      isOnline: true,
      icon: Icons.headphones_rounded,
    ),
    BusinessBranchThread(
      branchId: 'b_3',
      businessName: 'Pamir Silk & Textiles',
      branchLocation: 'Herat Main Branch',
      category: 'Apparel',
      lastMessage:
          'We received new handmade silk shawls in traditional turquoise and gold patterns.',
      time: 'Yesterday',
      unreadCount: 1,
      isOnline: false,
      icon: Icons.texture_rounded,
    ),
    BusinessBranchThread(
      branchId: 'b_4',
      businessName: 'Hindukush Organic Goods',
      branchLocation: 'Mazar-i-Sharif Branch',
      category: 'Groceries',
      lastMessage:
          'Fresh harvest Afghan pine nuts and Herat saffron packs are ready for shipment.',
      time: 'Yesterday',
      unreadCount: 0,
      isOnline: true,
      icon: Icons.eco_rounded,
    ),
    BusinessBranchThread(
      branchId: 'b_5',
      businessName: 'iStore Authorized Reseller',
      branchLocation: 'Wazir Akbar Khan Branch',
      category: 'Electronics',
      lastMessage:
          'AppleCare replacement parts arrived at our authorized service desk today.',
      time: 'Nov 6',
      unreadCount: 0,
      isOnline: false,
      icon: Icons.phone_iphone_rounded,
    ),
    BusinessBranchThread(
      branchId: 'b_6',
      businessName: 'Ariana Home Furnishings',
      branchLocation: 'Karte Seh Branch',
      category: 'Home Decor',
      lastMessage:
          'Our interior showroom is open daily from 9:00 AM to 7:00 PM for custom carpet viewings.',
      time: 'Nov 3',
      unreadCount: 0,
      isOnline: false,
      icon: Icons.home_rounded,
    ),
  ];
}
