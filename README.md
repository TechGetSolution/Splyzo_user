# Splyzo Customer App (Flutter)

Building materials marketplace customer app: splash, onboarding, login/OTP,
signup, home, categories, nearby suppliers, supplier detail, search + filter,
product detail, cart, checkout, order placed, my orders, track order,
profile aur bulk quote form. Full responsive (phone + tablet).

## Advance UI (latest)
- **Nearby Suppliers (sabse aage)**: home ke upar wale hisse mein
  "Nearby Suppliers" section - aas-paas ki dukaanen horizontal scroll
  mein, real shop photo, naam, distance (km/m), rating, Open/Closed,
  delivery time aur categories ke saath, sabse nazdeek pehle, "See
  All" ke saath. Demo mein 8 suppliers hain alag-alag
  distance/rating/category ke.
- **Nearby Suppliers screen**: upar map view (user beech mein,
  suppliers ke pins distance label ke saath, pin tap par supplier
  khulta hai), List/Map toggle, filter chips All / Open Now / Top
  Rated / Fastest + category filter, neeche list distance se sort.
  Real map launch par Google Maps key se judega (code mein comment hai).
- **Supplier detail**: badi photo, rating, distance, timing, delivery
  time, category chips, Call aur Directions button, uske products
  ADD/stepper ke saath.
- **Product card par supplier**: har card par supplier ka naam +
  distance dikhta hai, taaki pata chale material kahan se aa raha hai.
- **Home header**: "Deliver to" + address dropdown (tap par saved
  addresses ki sheet, naya address add bhi hota hai), right mein
  availability pill - store open (subah 8 - raat 10) ho to
  "30 min delivery", band ho to "Not Available" + band hone ka banner
  ("Store is closed. We'll open at 8:00 AM."). Search bar mein mic icon.
- **Popular Categories**: home par 4-column grid, real photos ke saath.
- **Bottom nav**: Home / Category / Help / Profile. Help screen mein
  call, WhatsApp, email, FAQ aur order help hai. Cart floating pill se
  aur Orders home/profile/help se khulta hai.
- **Floating View Cart pill**: har shopping screen par (home, category,
  search, product, supplier, help) cart items ki chhoti photo
  thumbnails (3 tak overlap) + "View Cart" + "X Items", slide-in
  animation ke saath. Cart khaali ho to gayab.
- **Category screen**: header mein category naam + "Select product to
  add" + search icon, left rail mein selected subcategory par orange
  side bar. Grid ke neeche "Didn't find what you were looking for?
  Suggest a product" card - form (naam, category, photo note) submit
  par thank-you; backend ho to `POST /products/suggest` try hota hai.
- **Product card (naya style)**: white card, badi real photo, ADD
  button photo ke bottom-right par overlap, brand naam chhota grey,
  product naam bold, price bold. Jin products ke pack-size variants
  hain (demo mein 20 products, jaise 25kg/50kg, 1L/4L/20L) unpar ADD
  ke neeche "2 options" subtext; tap par bottom sheet se variant
  choose karo, wahi variant cart mein alag line bankar jata hai.
  Product detail par bhi variant selector hai.
- **Bulk stepper**: add hone ke baad "<< - qty + >>" pill (animation
  ke saath), `<<` `>>` se quantity 10-10, `-` `+` se 1-1 badhti hai -
  bricks/cement jaise bulk material ke liye.
- **Cart**: item photo, variant chip, price, "- qty +" pill stepper,
  Price Details aur Instant Delivery badge.
- **Track Order (real Google Map + live status)**: API key mili ho to
  asli Google Map (`google_maps_flutter`) - Splyzo Store pin, ghar
  pin, truck icon wala delivery partner marker, route polyline aur
  current location ka neela dot (location permission mili ho tab).
  Key na ho to purana drawn map fallback dikhta hai note ke saath
  ("Google Map key lagane par real map dikhega"), app crash/blank
  nahi hoti. Screen khuli ho to har 5 second backend
  `GET /api/v1/orders/:id/tracking` poll hota hai - status, ETA,
  marker aur timeline khud update; screen band to timer band.
  Backend na mile to demo simulation aage badhti rehti hai. Map ke
  neeche poori timeline time ke saath: Order placed, Confirmed,
  Packed, Out for delivery, Delivered (ho gaya hara tick, abhi wala
  orange pulse + LIVE, baki grey). Code: `lib/tracking.dart` +
  `lib/screens_order.dart` ka Track Order section.
- **Checkout payment modes**: Cash on Delivery (COD), UPI, Card, Bank
  Transfer radio list + "Proceed to Pay" + secure note. Coupon aur
  Express/Standard/Scheduled delivery options pehle jaise hi hain.
- **Polish**: shimmer loading (data load hote time + image loading),
  sundar empty states, ADD se stepper aur cart pill ki smooth
  animations.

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
bottom nav: Home / Category / Help / Profile.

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

## Google Maps API key lagana (real map ke liye)

Key code mein hardcode nahi hai. Google Cloud Console se Maps SDK
for Android + Maps SDK for iOS enabled key banao, phir:

### Android (ek hi command, key har jagah khud jaati hai)

```bash
flutter run --dart-define=GOOGLE_MAPS_API_KEY=YOUR_KEY_HERE
# APK (universal, saare Android phones):
flutter build apk --release --target-platform android-arm,android-arm64 --dart-define=GOOGLE_MAPS_API_KEY=YOUR_KEY_HERE
```

Ye ek dart-define do kaam karta hai: (1) app ko pata chalta hai ki
key hai, isliye real GoogleMap widget banta hai (`lib/tracking.dart`
mein `googleMapsApiKey`), (2) `android/app/build.gradle.kts` usi
dart-define ko padhkar `manifestPlaceholders` se
`AndroidManifest.xml` ke `${GOOGLE_MAPS_API_KEY}` meta-data
(`com.google.android.geo.API_KEY`) mein bhar deta hai. Chaaho to
environment variable `GOOGLE_MAPS_API_KEY` ya
`-PGOOGLE_MAPS_API_KEY=...` gradle property bhi chalegi, lekin app
ko key hai ye batane ke liye `--dart-define` phir bhi dena hoga.

### iOS (key do jagah, dono zaroori)

1. `ios/Flutter/Debug.xcconfig` aur `ios/Flutter/Release.xcconfig`
   dono mein khali line mein key lagao: `GOOGLE_MAPS_API_KEY = YOUR_KEY_HERE`
   (ye `ios/Runner/Info.plist` ke `GoogleMapsApiKey` placeholder
   `$(GOOGLE_MAPS_API_KEY)` mein jaati hai, aur
   `ios/Runner/AppDelegate.swift` use padhkar
   `GMSServices.provideAPIKey(...)` call karta hai).
2. Run/build mein wahi key dart-define se bhi do:
   `flutter run --dart-define=GOOGLE_MAPS_API_KEY=YOUR_KEY_HERE`

### Key na ho to?

Kuch mat karo - app normal chalegi. Tracking screen par purana
drawn map fallback dikhega chhote note ke saath: "Google Map key
lagane par real map dikhega". GoogleMap widget banta hi nahi,
isliye blank map ya crash nahi hoga. Backend bhi na ho to demo
simulation (truck aage badhta hai, ETA ghatta hai) chalti rahegi.
