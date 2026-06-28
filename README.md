# FoodDash — iOS Food Delivery App

A native iOS app (SwiftUI) for ordering food. Customers browse restaurants,
build a cart and place orders with live status tracking, while restaurant
admins manage their menu and fulfill incoming orders. Two roles —
**Customer** and **Restaurant** — each with a tailored experience.

> Portfolio project demonstrating SwiftUI, role-based auth, a full cart &
> checkout flow, and clean app architecture. Data is stored locally
> (no backend) — the focus is a complete, production-quality UI/UX mockup.

## ✨ Features

### Authentication
- Email/password **registration** and **login**
- **Role selection** on sign-up: Customer or Restaurant
- Role-based routing into separate tab experiences
- Demo accounts seeded for instant preview

### Customer
- 🏠 **Home** — search, category filters, "Popular Now" and restaurant list
- 🍽 **Restaurant menu** — dishes with descriptions, prices & quick add
- 🛒 **Cart** — quantity steppers, subtotal, delivery fee & total
- ✅ **Checkout** — one-tap order placement
- 📦 **Orders** — order history with live status (Preparing → On the way → Delivered)

### Restaurant (Admin)
- 📊 **Dashboard** — orders, active orders, revenue & menu size at a glance
- 🍴 **Menu management** — add & delete dishes (name, price, category, emoji, restaurant)
- 🛵 **Incoming orders** — advance each order through its delivery stages

## 📱 Screenshots

| Login | Sign Up (roles) | Home | Restaurant Menu |
|---|---|---|---|
| ![Login](screenshots/01-login.png) | ![Sign Up](screenshots/02-signup.png) | ![Home](screenshots/03-home.png) | ![Menu](screenshots/04-menu.png) |

| Cart | Orders | Admin Dashboard | Menu Management |
|---|---|---|---|
| ![Cart](screenshots/05-cart.png) | ![Orders](screenshots/06-orders.png) | ![Dashboard](screenshots/07-admin-dashboard.png) | ![Menu Admin](screenshots/08-admin-menu.png) |

## 🧱 Tech Stack

- **SwiftUI** — declarative UI, `NavigationStack`, `TabView` with cart badge
- **MVVM-ish** — `ObservableObject` stores injected via `@EnvironmentObject`
- **Local persistence** — `Codable` + `UserDefaults`
- **iOS 17+ · Xcode 16**

## 🗂 Project Structure

```
Food delivery/
├── Models.swift              # User, Restaurant, Dish, Order, OrderStatus
├── AuthStore.swift           # Registration, login, session
├── FoodStore.swift           # Restaurants, dishes, cart, orders, stats
├── RootView.swift            # Auth gate
├── AuthView.swift            # Login / Sign up with role picker
├── MainTabView.swift         # Role-based tab bar
├── HomeView.swift            # Categories, popular dishes, restaurants
├── RestaurantDetailView.swift# Menu + add to cart
├── CartView.swift            # Cart + checkout
├── OrdersView.swift          # Customer order history
├── AdminDashboardView.swift  # Stats
├── AdminMenuView.swift       # Manage menu
├── AddDishView.swift         # Add a dish
├── AdminOrdersView.swift     # Fulfill incoming orders
└── ProfileView.swift         # Account + logout
```

## 🚀 Run It

```bash
git clone https://github.com/nureke-dev/FoodDash.git
cd FoodDash
open "Food delivery.xcodeproj"
```

Then press **▶** in Xcode (iOS Simulator).

**Demo accounts**

| Role | Email | Password |
|---|---|---|
| Restaurant | `admin@tasty.app` | `123456` |
| Customer | `customer@tasty.app` | `123456` |

Or tap **Sign Up** and create your own account.

## 🛣 Possible Next Steps

- Real backend & auth (Firebase / Supabase)
- Real payments (Apple Pay / Stripe)
- Live courier tracking on a map
- Push notifications for order updates
- Search, ratings & reviews
