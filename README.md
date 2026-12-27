# Карго апп

## Ажиллуулах
    flutter create --platforms=android --project-name cargo .
    flutter pub get
    flutter analyze
    flutter test
    flutter run
    flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk

## Туршилтын админ
Утас: 99999999, нууц үг: admin123

## Оюутны код ба тариф
Оюутны код: ______. Тариф = 2500 + 100 × сүүлийн цифр = 3200₮ (цифр 7 гэж үзсэн;
`lib/rules.dart` доторх `studentDigit`-ийг солино).

## Бүтэц (давхарга)
- `lib/rules.dart`: бизнес дүрэм, validator
- `lib/db.dart`: өгөгдлийн давхарга (SQLite)
- `lib/state.dart`: Provider төлөв
- `lib/*_screen.dart`, `lib/widgets.dart`: UI
- `lib/main.dart`: go_router
- `test/`: unit ба widget тест

## Нэмэлт сангууд
- `crypto`: нууц үгийг salt-тай SHA-256-аар hash хийх
- `shared_preferences`: нэвтэрсэн төлөвийг хадгалах
- `path`: өгөгдлийн сангийн зам

## Дэлгэцийн зураг
(4–6 зураг нэмэх)

## Хийж амжаагүй
- Firebase болон Security Rules. Ролийн шалгалт зөвхөн апп дотор хийгдэнэ.

## AI ашиглалт
Claude (AI) lib, test болон README-ийн эхний хувилбарыг бичсэн.
