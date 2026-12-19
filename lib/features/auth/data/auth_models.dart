class AppUser {
  final int id;
  final String email;
  final String username;
  final String firstName;
  final String lastName;
  final String phone;
  final String? avatar;
  final String activeRole; // customer/provider
  final bool isCustomer;
  final bool isProvider;
  /// False for Google-only accounts, which confirm deletion without a password.
  final bool hasPassword;
  final ProviderProfile? providerProfile;
  final CustomerProfile? customerProfile;

  AppUser({
    required this.id,
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.activeRole,
    required this.isCustomer,
    required this.isProvider,
    this.hasPassword = true,
    this.avatar,
    this.providerProfile,
    this.customerProfile,
  });

  String get displayName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? username : name;
  }

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as int,
        email: j['email'] ?? '',
        username: j['username'] ?? '',
        firstName: j['first_name'] ?? '',
        lastName: j['last_name'] ?? '',
        phone: j['phone'] ?? '',
        avatar: j['avatar'],
        activeRole: j['active_role'] ?? 'customer',
        isCustomer: j['is_customer'] ?? true,
        isProvider: j['is_provider'] ?? false,
        hasPassword: j['has_password'] ?? true,
        providerProfile: j['provider_profile'] != null
            ? ProviderProfile.fromJson(j['provider_profile'] as Map<String, dynamic>)
            : null,
        customerProfile: j['customer_profile'] != null
            ? CustomerProfile.fromJson(j['customer_profile'] as Map<String, dynamic>)
            : null,
      );
}

class CustomerProfile {
  final String defaultAddress;
  final String city;
  final String notes;
  CustomerProfile({required this.defaultAddress, required this.city, required this.notes});
  factory CustomerProfile.fromJson(Map<String, dynamic> j) => CustomerProfile(
        defaultAddress: j['default_address'] ?? '',
        city: j['city'] ?? '',
        notes: j['notes'] ?? '',
      );
}

class ProviderProfile {
  final int id;
  final String displayName;
  final String description;
  final int experienceYears;
  final String city;
  final String address;
  final double? latitude;
  final double? longitude;
  final double? distanceKm;
  final bool isAvailable;
  final bool isVerified;
  final double ratingAvg;
  final int reviewsCount;
  final int completedOrdersCount;
  final String? avatar;
  final String? phone;
  final List<ProviderServiceItem> services;
  final List<Map<String, dynamic>> portfolio;

  ProviderProfile({
    required this.id,
    required this.displayName,
    required this.description,
    required this.experienceYears,
    required this.city,
    required this.address,
    required this.isAvailable,
    required this.isVerified,
    required this.ratingAvg,
    required this.reviewsCount,
    required this.completedOrdersCount,
    this.latitude,
    this.longitude,
    this.distanceKm,
    this.avatar,
    this.phone,
    this.services = const [],
    this.portfolio = const [],
  });

  factory ProviderProfile.fromJson(Map<String, dynamic> j) => ProviderProfile(
        id: j['id'] as int,
        displayName: j['display_name'] ?? '',
        description: j['description'] ?? '',
        experienceYears: j['experience_years'] ?? 0,
        city: j['city'] ?? '',
        address: j['address'] ?? '',
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
        distanceKm: (j['distance_km'] as num?)?.toDouble(),
        isAvailable: j['is_available'] ?? true,
        isVerified: j['is_verified'] ?? false,
        ratingAvg: double.tryParse(j['rating_avg']?.toString() ?? '0') ?? 0,
        reviewsCount: j['reviews_count'] ?? 0,
        completedOrdersCount: j['completed_orders_count'] ?? 0,
        avatar: j['avatar'],
        phone: j['phone'],
        services: (j['services'] as List? ?? [])
            .map((e) => ProviderServiceItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        portfolio: (j['portfolio'] as List? ?? [])
            .map((e) => (e as Map).cast<String, dynamic>())
            .toList(),
      );
}

class ProviderServiceItem {
  final int id;
  final int serviceId;
  final String serviceName;
  final String categoryName;
  final int categoryId;
  final double price;
  final String pricingType;
  final String priceUnit;
  final String description;
  final int? experienceYears;
  final bool isActive;
  final String? createdAt;

  ProviderServiceItem({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.categoryName,
    required this.categoryId,
    required this.price,
    this.pricingType = 'fixed',
    required this.priceUnit,
    required this.description,
    this.experienceYears,
    required this.isActive,
    this.createdAt,
  });

  factory ProviderServiceItem.fromJson(Map<String, dynamic> j) => ProviderServiceItem(
        id: j['id'] as int,
        serviceId: j['service'] as int,
        serviceName: j['service_name'] ?? '',
        categoryName: j['category_name'] ?? '',
        categoryId: j['category_id'] ?? 0,
        price: double.tryParse(j['price']?.toString() ?? '0') ?? 0,
        pricingType: j['pricing_type'] ?? 'fixed',
        priceUnit: j['price_unit'] ?? '',
        description: j['description'] ?? '',
        experienceYears: j['experience_years'] as int?,
        isActive: j['is_active'] ?? true,
        createdAt: j['created_at']?.toString(),
      );
}
