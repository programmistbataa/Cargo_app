import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';

/// Засах, устгах: зөвхөн эзэн нь, "Бүртгүүлсэн" төлөвт.
bool canEditParcel(AppUser user, Parcel p) =>
    user.role == UserRole.customer &&
    p.ownerId == user.id &&
    p.status == ParcelStatus.registered;

/// Жин бүртгэх: зөвхөн админ, "Агуулахад ирсэн" төлөвт.
bool canSetWeight(AppUser user, Parcel p) =>
    user.role == UserRole.admin && p.status == ParcelStatus.inWarehouse;
