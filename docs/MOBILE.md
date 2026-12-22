# JulNow Mobile

How to use the Flutter template in `julnow-mobile`. First-time setup is in [SETUP.md](SETUP.md) (A1, A6), Git in [WORKFLOW.md](WORKFLOW.md).
The example to copy is the categories row on Home: `lib/features/category`.

## Same Flutter, same format

- Everyone uses **Flutter 3.44.3** (Dart 3.12.2). Never run `flutter upgrade`.
- Run `dart format .` before every commit. If one person skips it, the next PR is full of lines nobody changed.

## Run the app

1. Start the database, listing-service and the Gateway ([SETUP.md](SETUP.md) A4). The app does not need auth or booking yet.
2. Start the emulator, then:

```powershell
cd D:\julnow\julnow-mobile
flutter pub get
flutter run -d emulator-5554
```

Home shows the **All** card, then Rental, Stay and Travel. The button at the top right changes the language.
Real phone or another port: see [SETUP.md](SETUP.md) A6.

## Folders

```
lib/
├── main.dart            start: loads the saved language, turns off Riverpod auto retry
├── app.dart             MaterialApp: theme, language, router
├── core/                shared by all features
│   ├── network/         Dio (base URL, timeouts, Accept-Language), ApiException
│   ├── router/          all routes (app_router.dart)
│   ├── theme/           colours from Figma (app_colors.dart), app theme
│   ├── l10n/            app_en.arb, app_km.arb, saved language, error texts
│   │   └── gen/         made by flutter gen-l10n, never edit by hand
│   └── widgets/         LoadingView, ErrorView, EmptyView, LanguageButton
└── features/<feature>/
    ├── data/            model + repository (the API call)
    └── presentation/    providers, screens, widgets
test/
├── core/, features/     same folders as lib/
└── helpers/             FakeAdapter (fake network), pumpTestApp (app setup for one widget)
```

How the data moves in the categories example:

```
CategoryList  →  categoriesProvider  →  CategoryRepository  →  Dio  →  Gateway
```

A widget never uses Dio. Only the repository does.

## Add a new screen

Example: a `wishlist` feature.

1. **API:** find the endpoint in `julnow-admin-web/docs/api-contract.md` (path, fields, error codes). Not there? Ask first.
2. **Folders:** make `lib/features/wishlist/data/` and `lib/features/wishlist/presentation/`.
3. **Model:** copy `category.dart`. Write `fromJson` by hand. A field that can be null uses `as String?`.
   The class there is `ListingCategory` because Flutter already has a `Category`.
4. **Repository:** copy `category_repository.dart`. Change the path and the model. Keep the `catch` that throws `ApiException.from(e)`.
5. **Provider:** copy `categoriesProvider` from `categories_provider.dart`. Keep `ref.watch(localeProvider)` only if the API sends translated text.
6. **Screen:** copy the `.when(...)` part of `category_list.dart`.
   - Use `LoadingView`, `ErrorView` and `EmptyView`, do not make your own.
   - Try again is `ref.invalidate(yourProvider)`.
   - `compact: true` is for small places like the row. Leave it out on a full screen.
   - A full screen also needs a `Scaffold`, see `home_screen.dart`.
7. **Text:** add it to the ARB files (see Text below).
8. **Route:** add a `GoRoute` in `core/router/app_router.dart`. Open it with `context.push('/wishlist')`.
9. **Tests:** copy the two files in `test/features/category/`.
   - Repository test: data, empty list, error body, no network (`FakeAdapter`).
   - Widget test: loading, data, empty, error then Try again (a fake repository with `pumpTestApp`).
10. Do the checks before commit (below) and look at the screen in both languages.

## Mock data

Categories uses the real API, so the template has no mock data in `lib/` today. When your API is not ready, put it here:

```
lib/features/wishlist/data/
├── mock/wishlist_mock.dart      the fake list
├── wishlist_item.dart
└── wishlist_repository.dart     returns the fake list for now
```

```dart
// mock/wishlist_mock.dart, same fields as api-contract.md
const wishlistMock = [
  WishlistItem(id: 1, title: 'Room near RUPP'),
  WishlistItem(id: 2, title: 'Condo in BKK1'),
];
```

```dart
// wishlist_repository.dart
final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return WishlistRepository();
});

class WishlistRepository {
  // TODO: call the API when listing-service has it
  Future<List<WishlistItem>> getWishlist() async => wishlistMock;
}
```

Never put mock data in a screen or a provider. Data used only by a test stays in `test/`.

### Switch to the real API

1. Check the fields in `api-contract.md` again.
2. In the repository, take `Dio` and call the path, the same as `category_repository.dart`. The provider becomes `WishlistRepository(ref.watch(dioProvider))`.
3. Delete the `mock/` folder.
4. Add the repository test.

The provider and the screen stay the same.

## Text (Khmer and English)

No text in Dart code. For every new text:

1. Add the same key to `app_en.arb` (with a `description`) and `app_km.arb`.
2. Run `flutter gen-l10n`.
3. Use it: `AppLocalizations.of(context).yourKey`.
4. Commit the ARB files and `lib/core/l10n/gen` together.

Khmer: short and simple, technical words in English. Dates are dd-mm-yyyy (`DateFormat('dd-MM-yyyy')` from intl).
Text from the API (like a category name) is already in the app language. For logic use the `code`, never the name.
The language button is on Home for now. It moves to Settings later.

## Errors

The repository throws `ApiException`, and `ErrorView` shows the right text. The server `detail` is never shown to the user.
Your feature has its own error code? Add a key in both ARB files and one line in `core/l10n/error_text.dart`.

## Packages

We use go_router, flutter_riverpod, dio, intl and shared_preferences. No new package without asking the leader.
`fromJson` is written by hand, so no freezed or json_serializable.

`pubspec.yaml` keeps `shared_preferences_android` at `2.4.28`. Newer 2.5.x needs `jni`, which does not build with Android Gradle Plugin 9.
Remove that line only when `jni` supports it.

## Before commit

```powershell
flutter gen-l10n     # only if you changed an ARB file
dart format .
flutter analyze
flutter test
```

- `flutter analyze` says `No issues found!` and all tests pass. The tests need no backend and no emulator.
- `git status --short` shows only your own files.
