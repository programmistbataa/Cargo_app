import 'parcel_status.dart';

class Parcel {
  const Parcel({
    this.id,
    required this.ownerId,
    required this.trackCode,
    required this.description,
    this.status = ParcelStatus.registered,
    this.weight,
    this.price,
  });

  final int? id;
  final int ownerId;
  final String trackCode;
  final String description;
  final ParcelStatus status;
  final double? weight;
  final int? price;

  factory Parcel.fromMap(Map<String, Object?> m) => Parcel(
        id: m['id'] as int,
        ownerId: m['owner_id'] as int,
        trackCode: m['track_code'] as String,
        description: m['description'] as String,
        status: ParcelStatus.values.byName(m['status'] as String),
        weight: (m['weight'] as num?)?.toDouble(),
        price: m['price'] as int?,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'owner_id': ownerId,
        'track_code': trackCode,
        'description': description,
        'status': status.name,
        'weight': weight,
        'price': price,
      };
}
