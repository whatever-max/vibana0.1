// lib/features/businesses/domain/entities/business.dart
import 'package:equatable/equatable.dart';

// It's good practice to define your ENUMs in Dart as well,
// especially if you'll be working with them directly in your app logic
// or forms. This ensures type safety.
// These should mirror the exact string values in your PostgreSQL ENUM.
// YOU MUST VERIFY THESE VALUES against your actual business_type ENUM in PostgreSQL.
enum BusinessType {
  hotel, // Example: 'hotel'
  restaurant, // Example: 'restaurant'
  nightclub,
  bar,
  lounge,
  casino,
  partySpot,
  liveMusicVenue,
  beach,
  spa,
  wellnessCenter,
  viewPoint,
  gamingLounge,
  eventVenue,
  festivalGround,
  concerthall, // Note: PostgreSQL enums are case-sensitive. Check if it's 'ConcertHall' or 'concerthall'
  adventuretouroperator,
  lodge,
  villa,
  apartment,
  guesthouse,
  homestay,
  localfoodspot,
  streetfoodvendor,
  other; // Make sure 'other' is also in your DB ENUM if you use it

  // Helper to convert string from DB to enum
  static BusinessType fromString(String? typeString) {
    if (typeString == null) return BusinessType.other; // Default or handle error
    try {
      return BusinessType.values.firstWhere(
            (e) => e.name.toLowerCase() == typeString.toLowerCase().replaceAll('_', ''),
      );
    } catch (e) {
      print('Error parsing BusinessType: $typeString. Defaulting to other. Error: $e');
      return BusinessType.other; // Fallback
    }
  }

  // Helper to convert enum to string for DB (if needed for sending data)
  String toJson() => name;
}


class Business extends Equatable {
  final String id; // PK, auto-generated UUID
  final String? ownerId; // FK to profiles.auth_id
  final String name;
  final String? slug;
  final BusinessType type; // Use the ENUM
  final String? description;
  final String? address;
  final String? city;
  final String? region;
  final String? country;
  final double lat;
  final double lng;
  // final String? geom; // We can omit geom for now if not directly used in app
  final String? status; // e.g., 'pending', 'active', 'blocked'
  final DateTime? createdAt;

  const Business({
    required this.id,
    this.ownerId,
    required this.name,
    this.slug,
    required this.type,
    this.description,
    this.address,
    this.city,
    this.region,
    this.country,
    required this.lat,
    required this.lng,
    this.status,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    ownerId,
    name,
    slug,
    type,
    description,
    address,
    city,
    region,
    country,
    lat,
    lng,
    status,
    createdAt,
  ];

  factory Business.fromMap(Map<String, dynamic> map) {
    return Business(
      id: map['id'] as String,
      ownerId: map['owner_id'] as String?,
      name: map['name'] as String,
      slug: map['slug'] as String?,
      type: BusinessType.fromString(map['type'] as String?),
      description: map['description'] as String?,
      address: map['address'] as String?,
      city: map['city'] as String?,
      region: map['region'] as String?,
      country: map['country'] as String?,
      lat: (map['lat'] as num).toDouble(), // Ensure it's parsed as double
      lng: (map['lng'] as num).toDouble(), // Ensure it's parsed as double
      status: map['status'] as String?,
      createdAt: map['created_at'] == null
          ? null
          : DateTime.tryParse(map['created_at'] as String),
    );
  }

  Business copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? slug,
    BusinessType? type,
    String? description,
    String? address,
    String? city,
    String? region,
    String? country,
    double? lat,
    double? lng,
    String? status,
    DateTime? createdAt,
    bool clearOwnerId = false, // For explicitly setting ownerId to null
    // Add other nullable fields here if you need to explicitly set them to null
  }) {
    return Business(
      id: id ?? this.id,
      ownerId: clearOwnerId ? null : ownerId ?? this.ownerId,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      type: type ?? this.type,
      description: description ?? this.description,
      address: address ?? this.address,
      city: city ?? this.city,
      region: region ?? this.region,
      country: country ?? this.country,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Optional: A toMap method if you ever need to send this data for creation/update
  // For creation, 'id' and 'createdAt' would usually be omitted as DB handles them.
  Map<String, dynamic> toMapForUpsert() {
    final map = <String, dynamic>{
      if (ownerId != null) 'owner_id': ownerId, // owner_id is crucial for creation
      'name': name,
      if (slug != null) 'slug': slug,
      'type': type.toJson(), // Use the enum's toJson method
      if (description != null) 'description': description,
      if (address != null) 'address': address,
      if (city != null) 'city': city,
      if (region != null) 'region': region,
      if (country != null) 'country': country,
      'lat': lat,
      'lng': lng,
      if (status != null) 'status': status,
      // 'id' and 'created_at' are typically not sent for inserts/upserts
    };
    // If updating a specific business, include its 'id' for the .eq() condition
    // For upsert, if 'id' is present, it acts as an update key if ON CONFLICT is used.
    // For a simple insert, 'id' is generated. For a simple update, 'id' is the filter.
    return map;
  }
}
