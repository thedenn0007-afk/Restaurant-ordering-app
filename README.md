# 🔥 Ember & Oak — Premium Restaurant Ordering App

A fully functional, production-quality Flutter restaurant ordering app built for portfolio showcase. Features Apple-inspired design, smooth animations, real-time cart, order tracking simulation, and an Owner Dashboard — all 100% offline with no backend.

---

## 📱 App Preview

| Screen | Description |
|---|---|
| **Splash** | Animated logo entrance with elastic scale |
| **Home** | Hero cover, category chips, bestsellers carousel, full menu list |
| **Search** | Live search with popular suggestion chips |
| **Cart** | Item quantity controls, bill breakdown, special instructions |
| **Checkout** | Address input, payment selection (Online / COD) |
| **Order Success** | Animated check, order summary, payment confirmation |
| **Order Tracking** | Live status progression with auto-advance timer |
| **Owner Dashboard** | Dark-themed admin panel — accept/reject/update orders |

---

## ✨ Features

### Customer Flow
- 🍽️ **Restaurant home** with hero image, ratings, delivery info
- 🗂️ **Category filtering** — All, Starters, Main, Pizza, Burgers, Desserts, Drinks
- ⭐ **Bestsellers carousel** with horizontal scroll
- 🔍 **Live search** with popular suggestions
- 🛒 **Floating cart bar** with real-time item count and total
- ➕➖ **Add/Remove** quantity stepper with haptic feedback
- 🧾 **Bill details** — subtotal, GST (5%), delivery fee logic (free above ₹500)
- 📍 **Checkout** with editable address and address type chips
- 💳 **Payment options** — Online (simulated success) / Cash on Delivery
- 🎉 **Animated order success** screen with elastic check animation
- 📍 **Order tracking** with auto-progressing status steps

### Owner Mode
- 🏪 **One-tap toggle** — no login required
- 🔴 **New orders tab** — live incoming orders with items, customer, instructions
- ✅ **Accept / ❌ Reject** actions with animated feedback
- 👨‍🍳 **Active orders tab** — update Confirmed → Preparing → Ready → Delivered
- 📋 **Completed tab** — history of delivered and rejected orders
- 📊 **Stats row** — real-time pending/active/done counts
- 🌙 **Dark themed** admin UI with orange accent

### Design System
- Clean, Apple-inspired minimal aesthetic
- **Fonts**: Fraunces (display/headings) + DM Sans (body/UI)
- **Accent**: `#FF6B35` (warm orange) on white/off-white backgrounds
- Soft shadows, 16–20px corner radii, generous whitespace
- Smooth transitions and micro-interactions throughout
- Animated category chips, quantity steppers, status badges
- Veg/Non-veg indicators on all food items
- Discount badges, bestseller tags, rating stars

---

## 🏗️ Project Structure

```
restaurant_app/
├── lib/
│   ├── main.dart                    # Entry point, providers, splash screen
│   ├── models/
│   │   ├── menu_item.dart           # MenuItem, MenuCategory, Restaurant
│   │   └── cart_item.dart           # CartItem (also contains Order model inline)
│   ├── screens/
│   │   ├── home_screen.dart         # Main menu screen with sticky category tabs
│   │   ├── search_screen.dart       # Live search with suggestions
│   │   ├── cart_screen.dart         # Cart with bill details
│   │   ├── checkout_screen.dart     # Address, payment, place order
│   │   ├── order_success_screen.dart # Animated success + order summary
│   │   ├── order_tracking_screen.dart # Live tracking with auto-progress
│   │   └── owner_screen.dart        # Owner dashboard (dark mode)
│   ├── widgets/
│   │   ├── common_widgets.dart      # VegBadge, StarRating, TagChip, QuantityStepper, etc.
│   │   ├── menu_item_card.dart      # Horizontal + Vertical card variants
│   │   └── floating_cart_bar.dart   # Animated bottom cart bar
│   ├── state/
│   │   ├── cart_provider.dart       # Cart state (Provider)
│   │   └── order_provider.dart      # Orders + Owner mode state
│   ├── services/
│   │   └── menu_data.dart           # JSON loader + data access helpers
│   └── theme/
│       └── app_theme.dart           # Colors, shadows, radii, spacing, typography
├── assets/
│   └── data/
│       └── menu.json                # Full restaurant + menu item data (16 items)
└── pubspec.yaml
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK `>=3.1.0`
- Dart SDK `>=3.1.0`
- Android Studio / VS Code with Flutter extension
- Android emulator or physical device

### Installation

```bash
# 1. Clone or extract the project
cd restaurant_app

# 2. Get dependencies
flutter pub get

# 3. Run on device/emulator
flutter run

# 4. Build release APK
flutter build apk --release
```

### Running on Web (bonus)
```bash
flutter run -d chrome
```

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `provider ^6.1.1` | State management (Cart + Orders) |
| `google_fonts ^6.1.0` | Fraunces + DM Sans fonts |
| `cached_network_image ^3.3.1` | Efficient image loading with placeholders |
| `flutter_animate ^4.3.0` | Declarative animations |
| `badges ^3.1.2` | Cart count badges |
| `intl ^0.19.0` | Date/time formatting |
| `uuid ^4.3.3` | Unique order ID generation |

---

## 🗃️ Sample Data

The app ships with **16 rich menu items** across 6 categories:

| Category | Items |
|---|---|
| 🥗 Starters | Paneer Tikka, Truffle Bruschetta, Chicken Wings Inferno |
| 🍛 Main Course | Dal Makhani, Butter Chicken, Rogan Josh, Paneer Lababdar |
| 🍕 Pizza | Ember Truffle Pizza, BBQ Pulled Chicken Pizza |
| 🍔 Burgers | Ember Smash Burger, Crispy Veg Slider Stack |
| 🍮 Desserts | Mango Saffron Panna Cotta, Dark Chocolate Lava Cake |
| 🥤 Drinks | Cold Brew Tonic, Watermelon Mint Cooler, Mango Lassi |

Each item includes: price, original price (discounts), rating, review count, prep time, calories, veg/non-veg flag, bestseller flag, spicy flag, tags, and a real Unsplash photo URL.

---

## 🎮 Demo Walkthrough

1. **Launch** → Watch the animated splash
2. **Home** → Scroll through bestsellers, filter by category
3. **Add items** → Tap ADD, watch floating cart bar appear
4. **Cart** → Adjust quantities, see bill auto-update
5. **Checkout** → Select payment method, place order
6. **Success** → Watch the animated checkmark
7. **Track Order** → Watch status auto-advance every 5 seconds
8. **Owner Mode** → Tap the "Owner?" button in the top-right on the home screen
9. **Accept/Reject** → See demo orders, use action buttons
10. **Active Orders** → Mark preparing → ready → delivered

---

## 🔧 Customization

### Change restaurant data
Edit `assets/data/menu.json` — all restaurant info, categories, and menu items are data-driven.

### Add more menu items
Add a new object to the `menuItems` array in `menu.json` following the existing schema.

### Change accent color
Update `AppColors.accent` in `lib/theme/app_theme.dart`.

### Add a backend
- Replace `MenuData.load()` with an HTTP call
- Replace `CartProvider` / `OrderProvider` with your API calls
- The UI is fully decoupled from data sources

---

## 📋 Architecture Notes

- **State management**: Provider pattern — `CartProvider` and `OrderProvider` are injected at the root and consumed anywhere via `context.watch` / `context.read`
- **Data layer**: `MenuData` is a simple static singleton that loads JSON once at startup
- **Navigation**: Standard `Navigator.push` / `MaterialPageRoute` — no router package needed at this scale
- **Order simulation**: `OrderProvider` auto-adds demo orders when the first real order is placed, and the tracking screen uses a `Timer.periodic` to auto-advance status every 5 seconds

---

## 🎨 Design Decisions

- **Fraunces** for restaurant name and headings — editorial, warm, food-friendly
- **DM Sans** for all UI text — clean, modern, highly legible
- **Off-white (#FAFAFA) background** instead of pure white — easier on eyes, gives cards natural depth
- **Orange accent (#FF6B35)** — energetic, appetite-stimulating, distinct from Zomato red and Swiggy orange
- **Owner dark mode** — deliberately contrasting to signal a mode switch; practical for kitchen environments

---

## 📄 License

MIT — free for personal and portfolio use.

---

*Built with Flutter · No backend · No authentication · 100% offline*
