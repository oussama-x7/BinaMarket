# BinaMarket — `lib/` Screens Guide

Architecture pattern used across all screens: **`widgets → logic (ChangeNotifier) → screen`** with `AppColors` (`lib/theme/colors.dart`) and `AppTheme.light()` (`lib/theme/theme.dart`).

---

## The 5 Screens Built

### 1. Profile & Settings (`lib/profileScreen/`)
- **Screen:** `ProfileScreen` (`ProfileScreen.dart`)
- **Logic:** `ProfileScreenLogic` (`ProfileScreenLogic.dart`)
- **Widgets:**
  - `widgets/profileHeader.dart` — Gradient/low-surface curved header with Zellige star watermark, avatar (initials or selected photo), edit button, name, phone, wilaya location, and member badge
  - `widgets/settingsSection.dart` — Grouped settings section card
  - `widgets/settingsRow.dart` — Reusable row with icon, title, subtitle, trailing widget, and divider
  - `widgets/languageBottomSheet.dart` — Language selector (`English`, `Français`, `العربية`)
  - `widgets/wilayaPickerSheet.dart` — Interactive OpenStreetMap (`flutter_map`) + searchable 69-wilaya picker
- **Notes:** Tapping the edit pen on the header opens `InformationPersonalScreen` and syncs saved changes (name, phone, wilaya, profile photo) back to `ProfileScreen`.

---

### 2. Personal Information (`lib/informationPersonal/`)
- **Screen:** `InformationPersonalScreen` (`informationPersonal.dart`)
- **Logic:** `InformationPersonalLogic` (`informationPersonalLogic.dart`)
- **Widgets:**
  - `widgets/personalInfoHeader.dart` — Gradient header with 96×96 avatar, terracotta camera upload button (`image_picker`), full name, and wilaya status pill
  - `widgets/personalInfoField.dart` — Reusable white rounded floating-label `TextFormField` card
  - `widgets/PrivacyNoticeCard.dart` — Privacy reassurance card
- **Data:** Loads all 69 wilayas (`lib/data/algeria_wilayas.dart`) and filters 1,541 Algerian communes offline from `assets/data/communes.json`.

---

### 3. Notifications & Activities (`lib/notification/`)
- **Screen:** `NotificationScreen` (`notification.dart`)
- **Logic:** `NotificationLogic` (`notificationLogic.dart`)
- **Widgets:**
  - `widgets/notificationFilterBar.dart` — Horizontal filter chips (`All`, `Quotes & Orders`, `DPA/CTC Experts`, `Site`)
  - `widgets/notificationSectionHeader.dart` — Section headers (`TODAY`, `YESTERDAY`, `THIS WEEK`) with Amazigh zigzag accent
  - `widgets/notificationCard.dart` — Activity/alert card with icon box, reference/status pill, unread indicator dot, optional budget impact row, timestamp, and action pill
- **Features:** Category filtering, unread counter badge, tap-to-mark-read, and `Mark all` button.

---

### 4. Material Calculator (`lib/calculator/`)
- **Screen:** `CalculatorScreen` (`calculator.dart`)
- **Logic:** `CalculatorLogic` (`calculatorLogic.dart`)
- **Widgets:**
  - `Widgets/calculatorParamsCard.dart` — Built ground area (`m²`) input, levels stepper (`GF only` → `GF+3`), waste/cutting margin stepper (`4%` – `20%`), and `Calculate Needs` button
  - `Widgets/materialEstimatedCard.dart` — Material estimate card (Cement, Washed Sand, Gravel, Terracotta Bricks, FeE500 Rebar) with quantity, DZD price range, and `View Offers` button
  - `Widgets/calculatorTotalCard.dart` — Estimated total materials budget box in DA, disclaimer notice, `Save to Project` toggle, and `View Offers` button
- **Features:** Dynamically scales material quantities and DZD price ranges from built area, floor count, and waste percentage.

---

### 5. Materials Marketplace (`lib/storeScreen/`)
- **Screen:** `StoreScreen` (`storeScreen.dart`)
- **Logic:** `StoreScreenLogic` (`storeScreenLogic.dart`)
- **Widgets:**
  - `widgets/storeCategoryGrid.dart` — 4×2 Casbah-arched category tiles (Cement, Bricks, Steel, Tiles, Paint, Plumbing, Electrical, Tools)
  - `widgets/storeProductCard.dart` — Product card with spec badge, norm/origin badge, verified supplier checkmark, DZD price, stock/delivery pills, and `add_shopping_cart` button
  - `widgets/storeFilterSheet.dart` — Bottom sheet with DA price range slider and toggles for *In Stock Only*, *Delivery to My Wilaya*, and *Verified Suppliers*
- **Features:** Live search, category filtering, price sorting (`↑ / ↓`), filter bottom sheet, cart counter feedback, and empty-state reset.

---

## Testing Any Screen Directly
Update `home:` in `lib/main.dart` to preview any screen standalone:
- `ProfileScreen()` *(also navigates to `InformationPersonalScreen`)*
- `InformationPersonalScreen()`
- `NotificationScreen()`
- `CalculatorScreen()`
- `StoreScreen()`
