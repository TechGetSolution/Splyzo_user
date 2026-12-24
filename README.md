# Splyzo Customer App (Flutter)

Building materials marketplace customer app: splash, onboarding, login/OTP,
signup, home, categories, nearby suppliers, supplier detail, search + filter,
product detail, cart, checkout, order placed, my orders, track order,
profile aur bulk quote form. Full responsive (phone + tablet).

## Naye features
- **Category screen (quick-commerce style)**: upar search bar
  ("Cement search karo..." jaisa category-wise placeholder) + filter icon
  (in stock / discount / price sort). Left side vertical rail mein
  subcategories (real photo + naam, selected orange highlight), right side
  2-column product grid. Har main category (18) ke andar 5 subcategories
  hain, jaise Cement: OPC/PPC/White Cement, Wall Putty, POP & Gypsum;
  Electrical: Wires & Cables, Switches & Sockets, MCB & DB, Lighting,
  Motor & Pumps; Plumbing: Pipes & Fittings, Taps & Faucets, WC & Bath,
  Showers & Basins. Rail select karne par grid filter ho jata hai.
- **ADD TO CART button**: har product card ke neeche poori chaudi orange
  button. Dabane par wahi button `- qty +` stepper ban jata hai (bina
  screen change hue), qty 0 karne par wapas ADD TO CART. Ye Home,
  Best Sellers/Trending/Limited Sale, Search, Supplier, Category - har
  jagah kaam karta hai.
- **Floating cart bar**: cart mein item ho to neeche
  `X items | Rs total` + **View Cart** bar dikhta hai, tap par cart khulta hai.
- **Real material images**: har category, subcategory aur product par asli
  photo (cement bag, bricks, steel, sand, paint, wire, pipe, tiles,
  plywood, tools aadi). Sirf free/stable Pexels/Unsplash direct URLs hain,
  sab curl se 200 + image/jpeg verify ki gayi hain. Image load fail ho to
  icon + rang wala sundar fallback dikhta hai, app crash nahi hoti.
  Backend se `imageUrl` aaye to wahi use hota hai; na aaye to category ki
  real photo automatic lag jati hai.
- Home: **30 minute delivery** banner, **No Minimum Quantity** badge,
  Best Sellers, Trending Products, **Limited Sale** (live countdown timer),
  Offers section.
- **18 categories** (cement, bricks, steel, sand, paint, electrical,
  plumbing, tiles, plywood, false ceiling, adhesive, lights, hardware,
  sanitary, waterproofing, tools, tile chemical, home appliances) aur
  har category mein demo products.
- **Quantity Calculator**: Cement (area se bags), Bricks (wall area se
  pieces), Paint (area se litre/bucket), Tiles (area + tile size se
  pieces/boxes). Result se seedha Add to Cart.
- **Expert Services**: plumber, electrician, painter, mason (raj mistri),
  carpenter, tile mistri - visit charge/day rate, date + time slot +
  address ke saath booking, booking confirm aur meri bookings list.
  Backend ho to `POST /services/bookings` try hota hai, warna demo save.
- Product card par **30 min delivery badge**, **discount % badge**,
  MRP strikethrough aur **Out of Stock** state (add band).
- Checkout: delivery option **Express 30 min (Rs 99) / Standard (Rs 49) /
  Scheduled (date-time choose karo)**, no minimum quantity note.
- **Demo coupon: `SPLYZO10`** - checkout par 10% off, max Rs 500 discount.
- My Orders mein **Reorder** button - purane items cart mein wapas.

Design: Navy `#0B2E5F`, Orange `#FF7A00`, white cards, rounded corners,
bottom nav: Home / Categories / Cart / Orders / Profile.

## Run kaise karein

Pehle Flutter SDK install karein: https://docs.flutter.dev/get-started/install

```bash
cd customer_app
# Agar android/ios/web folders nahi hain (pehli baar), platform folders banao:
flutter create --platforms=android,ios,web --project-name splyzo_customer .
flutter pub get
flutter run
```

Note: `flutter create .` ke baad `pubspec.yaml` check kar lein ki `http`
dependency maujood hai (agar overwrite ho jaye to wapas add kar dein).

## Backend connect karna

API base URL `--dart-define` se milta hai (default Android emulator ke liye
`http://10.0.2.2:4000/api/v1` hai):

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api/v1
# Real device / production:
flutter run --dart-define=API_BASE_URL=https://your-api.example.com/api/v1
```

API contract: `../docs/MASTER_PLAN.md` (base `/api/v1`).
Backend band ho ya API fail ho to app automatic demo data par chalti hai
(cement ₹360/bag, bricks ₹7/piece, steel ₹52/kg, Sharma Traders,
Gupta Hardware, Lal Bazar), taaki pura flow test ho sake.

## Demo OTP

Demo mode mein koi bhi 6-digit OTP chalega, example: **123456**.
Real SMS OTP ke liye backend mein MSG91/Twilio jaisa provider lagega.
