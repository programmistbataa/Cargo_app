# Карго апп

Flutter аппын өгөгдөл SQLite-д хадгалагдаж, Firebase Authentication болон Cloud Firestore-той давхар синхрончлогдоно.

## Ажиллуулах

```powershell
flutter pub get
flutter run
flutter build apk --release
```

## Firebase тохируулах

Firebase project ID нь `cargo-app-e3cba`. Android тохиргоо `android/app/google-services.json` болон `lib/firebase_options.dart`-д байна. Firestore database-ийг Firebase Console дээр үүсгэсэн байх шаардлагатай.

1. Firebase Console-ийн **Authentication → Sign-in method** хэсэгт **Email/Password** идэвхтэй эсэхийг шалгана. Энэ төсөлд идэвхтэй байна. Апп утасны дугаарыг Firebase Auth-д `утас@cargo-app-e3cba.firebaseapp.com` хэлбэрийн дотоод хаяг болгон ашигладаг.
2. **Firestore Database → Rules** таб дээрх дүрмийг `firestore.rules` файлаас хуулж тавиад **Publish** дарна.
3. Аппаас туршилтын админаар нэг удаа нэвтэрнэ. Утас `99999999`, нууц үг `admin123`. Firebase Authentication-ийн Users хэсгээс үүссэн хэрэглэгчийн UID-г хуулна.
4. Firestore Data хэсэгт `users` цуглуулгын тухайн UID бичлэгийн `role` талбарыг `admin` болгоно. Апп анх профайл үүсгэхдээ аюулгүй байдлын үүднээс `user` гэж тавьдаг.
5. Админ аппаас дахин нэвтэрнэ. Үүний дараа админы жин, төлөвийн өөрчлөлтийг Firestore Rules зөвшөөрнө.

`cargo` цуглуулгад трак код нь document ID болно. Хэрэглэгчийн профайл `users/{Firebase UID}` хэлбэрээр үүснэ. Firestore Rules хэрэглэгчийг UID-аар нь таньж, зөвхөн өөрийн ачаанд хандахыг зөвшөөрдөг. Админ бүх ачааг харах, жин болон төлөв шинэчлэх эрхтэй.

## Туршилтын админ

- Утас: `99999999`
- Нууц үг: `admin123`

## Оюутны код ба тариф

Оюутны код `23b1num2271`. Тариф `2500 + 100 × кодын сүүлийн цифр`, одоогийн утга 3200₮. `lib/rules.dart` доторх `studentDigit`-ийг өөрчилж болно.

## Бүтэц

- `lib/rules.dart` бизнес дүрэм ба шалгалтууд
- `lib/db.dart` SQLite болон Firestore өгөгдлийн давхарга
- `lib/state.dart` Provider төлөв ба Firebase Authentication
- `lib/*_screen.dart`, `lib/widgets.dart` интерфэйс
- `lib/main.dart` аппын эхлэл ба чиглүүлэлт
- `firestore.rules` Firestore хандалтын дүрэм
- `test/` unit болон widget тестүүд

## Загвар ба хамгаалалт

- Интерфэйс хар суурьтай, шар өнгийг үндсэн үйлдэл, үнэ, явцын тэмдэглэгээнд ашиглана. Өнгөний тохиргоо `lib/theme.dart`-д байна.
- Нууц үгийг апп SQLite-д ил текстээр хадгалахгүй. Firebase Authentication нэвтрэлтийг баталгаажуулна. `SharedPreferences`-д зөвхөн орон нутгийн хэрэглэгчийн ID хадгална.
- Firestore Rules хэрэглэгчийн UID болон профайлын ролиор ачаанд хандах эрхийг шалгана. Админы профайлыг анхны нэвтрэлтийн дараа Console дээр нэг удаа ахиулна.
- Апп файл upload хийдэггүй тул Firebase Storage тохируулаагүй. `cloud_firestore` нь ачаа болон төлөвийн түүхийн мэдээлэл хадгална.

`firestore.rules` дүрэм Firebase Console-д нийтлэгдсэн. Өмнө SQLite-д байсан хэрэглэгчийн ачаа Firebase профайл үүссэний дараах нэвтрэлтээр Firestore руу синхрончлогдоно. Аппын жагсаалтыг SQLite-ээс уншсаар байна.
