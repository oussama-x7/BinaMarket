# BinaMarket
Project Description
BinaMarket – Mobile Application Project Description
BinaMarket is a mobile application designed to simplify the construction process for individuals, businesses, and organizations planning to build houses, schools, or other types of buildings. Users provide their land area, budget, and the application helps them plan and manage their construction projects efficiently.
Main Features
Budget Estimation: Estimate construction costs and allocate the budget across different construction stages.
Material Calculator: Calculate the estimated quantities of materials required for the project.
Construction Roadmap: Provide a step-by-step guide to the main stages of construction.
Material Marketplace: Browse construction materials, compare prices, and choose suppliers.
Material Delivery: Arrange the delivery of purchased materials to the client's wilaya, subject to service availability.
Project Tracking: Monitor construction progress, expenses, and the remaining budget.
Premium Services
BinaMarket offers access to qualified architects and civil engineers who can provide personalized architectural plans, 3D designs, professional consultations, and detailed cost estimates to help clients turn their ideas into practical building projects.
Objective
The objective of BinaMarket is to bring construction planning, budgeting, material purchasing, delivery, and professional expertise together in one mobile application, making building projects easier to plan, organize, and manage from start to finish.
## Project Structure

The app follows a **feature-first architecture** with **Cubit (flutter_bloc)** for state management. Code is organised by feature, and each feature is split into three layers: data, logic and presentation.

```
binamarket/lib/
├── main.dart                  # App entry point, MaterialApp & MainAppShell
│
├── core/                      # Shared infrastructure used across the whole app
│   ├── config/                # App-wide configuration
│   ├── constants/             # App-wide static values (algeria_wilayas.dart)
│   ├── theme/                 # AppTheme, AppColors, typography (colors.dart, theme.dart)
│   ├── database/              # Local SQLite setup (db_helper.dart)
│   ├── widgets/               # Global reusable UI components (appHeader.dart, bottomNavBar.dart)
│   ├── services/              # Shared app state & services (app_state.dart)
│   └── router/                # Routing configuration
│
├── features/                  # One folder per app feature
│   ├── auth/                  # Login & registration
│   │   ├── data/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   ├── logic/
│   │   └── presentation/
│   │       └── screens/
│   ├── calculator/            # Construction material estimator
│   ├── delivery/              # Cart & delivery (livraison)
│   ├── notifications/         # Alerts & activity feed
│   ├── premium/               # Expert services & professionals
│   ├── profile/               # Profile, settings & personal information
│   ├── projects/              # Project creation & tracking
│   ├── store/                 # Materials marketplace
│   └── welcome/               # Onboarding / landing screen
│
└── l10n/                      # Localisation files (.arb), one per language
```

### Architecture and data flow

```
UI (screens/widgets)
   │  BlocBuilder / BlocConsumer observe the state
   │  context.read<XCubit>().method() triggers actions
   ▼
Cubit (logic)          ← business logic, emits states
   ▼
Repository (data)      ← the only layer that touches data sources
   ▼
Local DB (SQLite)  /  Backend API  /  Cloud services
```

| Layer | Responsibility | Must NOT |
|---|---|---|
| **Presentation** | Display state, capture user input, form validation | Call the database or API directly |
| **Logic (Cubit)** | Hold and emit state, call repositories | Contain UI code or SQL |
| **Data (Repository)** | Read/write the local DB, call the backend, map models | Know anything about widgets |
| **Core** | Shared setup used by all features | Depend on a specific feature |

### Conventions

- **Feature isolation:** a feature should not import another feature's `presentation/` files. Shared UI goes in `core/widgets/`.
- **Where does a widget go?** Used by one feature → `features/<feature>/presentation/widgets/`. Used by several → `core/widgets/`.
- **Naming:** files use `snake_case`. Each feature has `<feature>_cubit.dart`, `<feature>_state.dart` and `<feature>_repository.dart`.
- **No direct data access from UI:** screens talk only to Cubits.
- **Strings:** user-facing text comes from `l10n/` (`AppLocalizations.of(context)!`), not hardcoded.

### Adding a new feature

1. Create `features/<feature>/` with `data/models`, `data/repositories`, `logic` and `presentation/screens|widgets`.
2. Add the model, repository, Cubit and State.
3. Register the Cubit in `MultiBlocProvider` in `main.dart`.
4. Add the screens and connect them with `BlocBuilder`.
5. Add the new strings to every `.arb` file in `l10n/`.