# Guten Books

Premium Flutter mobile experience for exploring the Project Gutenberg catalog.
The app embraces MVVM with BLoC for orchestration, reactive streams for search
and pagination, and a hydrated like system that synchronises across sessions.

Owner: **Nur Wahid Azhar**  
✉️ `nur.wahid.azhar@gmail.com`  
Portofolio: [https://porto-ku.excitech.id/user?id=nur.wahid.azhar](https://porto-ku.excitech.id/user?id=nur.wahid.azhar)

---

## Highlights
- **Reactive search & infinite scroll**: debounced query handling with seamless pagination from [gutendex.com/books](https://gutendex.com/books/).
- **MVVM + BLoC**: presentation blocs/cubits drive view models, clean repositories encapsulate API calls.
- **Hydrated likes**: favourite books persist across launches with a dedicated liked shelf.
- **Premium UI**: Material 3 aesthetics, glass-card lists, hero transitions, shimmering placeholders, and blueprint-inspired layouts.

---

## Architecture
```
lib/
├─ app/         -> entry, dependency injection, routing, theming
├─ data/        -> models, API client (Dio), repository abstractions
├─ feature/
│  ├─ home/     -> HomeBloc + view for catalog/search
│  ├─ detail/   -> DetailCubit + detailed metadata screen
│  ├─ liked/    -> LikedBooksCubit + liked list
│  └─ shared/   -> Hydrated LikedBloc shared between features
```

- **Dependency injection** via `get_it` (`lib/app/di.dart`).
- **Navigation** handled by `go_router` with deep-link friendly routes.
- **State**:
  - `HomeBloc` responds to `SearchQueryChanged`, `LoadMore`, etc.
  - `DetailCubit` fetches book metadata and exposes UI-ready state.
  - `LikedBloc` extends `HydratedBloc` for persistent favourites.

---

## Getting Started

### Prerequisites
- Flutter SDK (3.6.x)
- Dart (3.6.x)
- Access to the public Gutendex API

### Installation
```bash
flutter pub get
flutter run
```

### Useful Commands
| Action                       | Command                       |
|------------------------------|-------------------------------|
| Analyze static code          | `flutter analyze`             |
| Run automated tests          | `flutter test`                |
| Format codebase              | `dart format lib test`        |

---

## Feature Walkthrough
- **Home**
  - Curated landing query with graceful shimmer loading.
  - Search bar debounced for efficient requests.
  - Infinite scrolling with load-more and retry affordances.
- **Detail**
  - Hero image transition, stats chips, subject tags, and downloadable format list.
  - Like/unlike from the header or CTA at the bottom.
- **Liked Shelf**
  - Hydrated list of liked books with live updates when toggled anywhere in the app.

---

## MVVM Layering
- **Model**: plain `Book`, `Person`, `BookListResponse`.
- **ViewModel**: bloc/cubit states exposed to widgets (`HomeState`, `DetailState`, `LikedBooksState`).
- **View**: Flutter widgets binding via `BlocBuilder`, `BlocListener`, and reactive selectors.

---

## Assets & UI Blueprint
- Visual direction inspired by `/test-ui/image.png`.
- Google Fonts (`Nunito`) for typography harmony.
- Custom gradient cards, hero transitions, and Material 3 navigation bar.

---

## Contributing
1. Fork & clone.
2. Create a feature branch.
3. Ensure `flutter analyze` and `flutter test` pass.
4. Submit a PR with context and screenshots when UI changes are involved.

---

## License
This project is intended for internal portfolio use by **Nur Wahid Azhar**. Contact via email for collaboration or licensing discussions.
