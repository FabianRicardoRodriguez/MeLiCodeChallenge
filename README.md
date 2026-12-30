# MeLi Code Challenge

An iOS app that browses the MercadoLibre Colombia catalog: categories, the products of a category, product search, and a product detail with a picture pager.

I wrote the app in **June 2021** as a code challenge. In **December 2026** I refactored it to current Swift and SwiftUI. The features are the same; almost everything under them changed. This README describes the code as it is now, and [what the refactor changed](#what-the-refactor-changed).

| Home | Products of a category | Product detail | Dark mode |
| --- | --- | --- | --- |
| ![Home screen with category cards](docs/screenshots/home.png) | ![Product list](docs/screenshots/products.png) | ![Product detail](docs/screenshots/detail.png) | ![Product list in dark mode](docs/screenshots/products-dark.png) |

## The app shows sample data

In 2021 the MercadoLibre API answered catalog requests without a login. It no longer does. In December 2026, without an access token:

| Request | Answer |
| --- | --- |
| `GET /sites/MCO/categories` | 403 |
| `GET /categories/{id}` | 200 |
| `GET /sites/MCO/search?q=…` | 403 |
| `GET /sites/MCO/search?category=…` | 403 |
| `GET /items/{id}` | 403 |

So that every screen still works, **the app reads sample data bundled with it by default**, and says so on the home screen.

- The sample data has 13 real categories of the Colombian site with their real pictures, and 33 products that I made up. The products reuse category pictures as their own pictures.
- The sample files have the shape of the real API answers. They go through the same decoding and mapping code as live answers.
- The code that calls the live API is still there and is tested against stubbed answers. To run the app against the live API, start it with the launch argument `-catalog live`. Today that shows the error screen with a 403, because the app has no token.
- There is no access token in this repository, and the app does not ask for one.

## Requirements

- Xcode 26 or later (Swift 6.2)
- iOS 17.0 or later
- No third-party dependencies

## Run it

```bash
git clone https://github.com/FabianRicardoRodriguez/MeLiCodeChallenge.git
open MeLiCodeChallenge/MeLiCodeChallenge/MeLiCodeChallenge.xcodeproj
```

Choose the `MeLiCodeChallenge` scheme and an iPhone simulator, then press Run. There is no `pod install` step and no workspace.

## Tests

```bash
cd MeLiCodeChallenge/MeLiCodeChallenge
xcodebuild test \
  -project MeLiCodeChallenge.xcodeproj \
  -scheme MeLiCodeChallenge \
  -destination "platform=iOS Simulator,name=iPhone 17"
```

- **48 unit tests** with Swift Testing. None of them uses the network.
  - Networking: the real `URLSession` client against a `URLProtocol` stub (success, HTTP errors, wrong JSON, offline, cancelled), and URL building with percent-encoding.
  - Repository: category order when pictures arrive out of order, a failed picture, mapping, exact decimal prices, and the integrity of the sample data.
  - View models: every state of every screen, retry, and a slow old search that must not replace a newer one.
  - Texts: the VoiceOver label of a product, and a Spanish text for every string.
- **3 UI tests** with XCTest walk through the app on the sample data: category to product to detail and back, search and clearing it, and a search without results.

A GitHub Actions workflow (`.github/workflows/ci.yml`) builds and runs all of them on each pull request. It has read-only permissions and uses no secrets.

## Architecture

```
SwiftUI views  ──▶  @Observable view models  ──▶  CatalogRepository (protocol)
 (main actor)        (main actor,                  ├─ SampleCatalogRepository ──▶ bundled JSON
                      one LoadState per screen)    └─ RemoteCatalogRepository ──▶ HTTPClient (protocol)
                                                                                   └─ URLSessionHTTPClient
```

- **Views** show a state and send user actions to their view model. They contain no loading logic.
- **View models** (`HomeViewModel`, `ProductListViewModel`, `ProductDetailViewModel`, `ProductSearchModel`) hold one `LoadState` each: `loading`, `loaded`, `empty` or `failed`. They receive the repository in their initializer.
- **`CatalogRepository`** is the one protocol between the screens and the data. It has four async methods and throws one error type, `APIError`.
- **`HTTPClient`** is a one-method protocol under the remote repository. It is the seam for the `URLProtocol` tests.
- **Navigation** is a `NavigationStack` in `RootView`. Rows are `NavigationLink(value:)` with a `Route`, and `RootView` is the only place that maps a route to a screen.

### Project layout

```
MeLiCodeChallenge/
├── App/            App entry point, RootView, Route
├── Features/
│   ├── Home/           HomeView, HomeViewModel, CategoryCard
│   ├── Products/       ProductListView, ProductListViewModel, ProductSearchModel, ProductRow, …
│   └── ProductDetail/  ProductDetailView, ProductDetailViewModel
├── Catalog/        CatalogRepository, Remote and Sample implementations, models, DTOs
├── Networking/     HTTPClient, Endpoint, APIError
├── DesignSystem/   RemoteImage, loading placeholders, ErrorStateView, navigation bar style
├── Common/         LoadState, URL(secure:)
├── SampleData/     The bundled JSON
└── Localizable.xcstrings   English and Spanish
MeLiCodeChallengeTests/     Swift Testing unit tests
MeLiCodeChallengeUITests/   XCTest UI smoke tests
```

## What the refactor changed

| | 2021 | 2026 |
| --- | --- | --- |
| Language | Swift 5.0 | Swift 6 language mode, strict concurrency |
| Minimum iOS | 14.3 | 17.0 |
| Dependencies | CocoaPods, Kingfisher | None (`AsyncImage`) |
| App lifecycle | `AppDelegate`, `SceneDelegate`, hosting controllers | SwiftUI `App` |
| Navigation | Coordinator on `UINavigationController` | `NavigationStack` with a `Route` enum |
| Search bar | `UISearchBar` in `UIViewRepresentable` | `.searchable` |
| Screen state | `ObservableObject` + presenter + view protocol, three booleans | `@Observable` view model, one `LoadState` enum |
| Data access | View → observable object → presenter → adapter → service → provider → manager | View → view model → repository → HTTP client |
| Async code | Completion handlers, `DispatchGroup` | `async`/`await`, task group, typed throws |
| Errors | `NetworkingError`, mostly ignored | `APIError`, shown with a retry button |
| Prices | `Float` | `Decimal` with a currency code |
| Strings | `Localizable.strings`, English | String Catalog, English and Spanish |
| Accessibility | Tap gestures, fixed font sizes, light mode only | Buttons with labels, Dynamic Type, dark mode, Reduce Motion |
| App source | 80 Swift files, 3,080 lines (10 files in no target) | 36 Swift files, 1,666 lines |
| Project file | 1,300 lines, every file listed | 556 lines, folders synchronized with disk |
| Tests | Two empty template tests | 48 unit tests, 3 UI tests, CI |

### Bugs the refactor fixed

- **A failed load never ended.** The shimmer or the spinner stayed on screen behind an alert without a message. A failure now shows the reason and a "Try again" button.
- **Data race on the home screen.** Many callbacks appended to one array at the same time. Categories came in random order, and a category whose picture failed was dropped. Pictures now load in a task group that keeps the order and keeps categories without a picture.
- **Search text was not URL encoded.** A search with a space or an accent failed.
- **Cancel left old search results on screen.**
- **A slow answer to an old search could replace newer results.**
- **A product with a `null` warranty failed to load.**
- **Prices were `Float`.**
- **Color names did not match the asset catalog**, and plain `http` picture links needed an App Transport Security exception. Pictures now load over `https` and the exception is gone.

## Design decisions

**One repository protocol instead of five layers.** The adapter, service, factory, provider and manager each forwarded a call to the next one. One protocol with four methods gives the same test seam. It also made the sample data a second implementation instead of a special case.

**One state enum per screen.** With separate `isLoading`, `showError` and data properties, the screen could be "loading" and "failed" at once, which is the bug that left the shimmer on screen. A view that switches over `LoadState` cannot show that combination.

**The latest search wins.** Each search gets a generation number, and only an answer with the current number may change the results. Cancelling the old task is not enough on its own, because a request that ignores cancellation can still answer late. A unit test holds an old request open, completes a newer one, then releases the old one.

**Sample data is the default, and the app says so.** The alternative was an app that opens on an error screen. The live repository stays in the code and under test, so the app works again against the real API once it has a way to authenticate.

**Explicit isolation.** Views and view models are `@MainActor`. Repositories, the HTTP client and the models are `Sendable` values without mutable state, so requests and decoding run off the main actor. The project does not use the "main actor by default" build setting, so the code shows which side each type is on.

## Known limits

- The live API path cannot be checked end to end without an access token. It is covered by tests with stubbed answers only.
- Lists show the first page of results. There is no paging, as in 2021.
- Pictures are cached by `URLSession`'s default cache only.
- Product titles and warranty texts come from the catalog in Spanish and are not translated.

## License

[Apache License 2.0](LICENSE)
