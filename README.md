# 🛍️ Marketly
### Smart Shopping. Better Living.

**Marketly** is a Flutter-based e-commerce mobile application designed to provide users with a simple, smooth, and convenient online shopping experience.

The application allows users to explore products, browse categories, search for items, manage their shopping cart and favorites, and complete a simulated checkout process through a clean and modern interface.

---

## ✨ Features

- **User Authentication**
  - User registration and login.
  - Email verification using OTP.
  - Forgot and reset password screens.
  - Profile management.

- **Product Browsing**
  - Browse available products.
  - Explore products by category.
  - Search for specific products.
  - View detailed product information.

- **Shopping Experience**
  - Add and remove products from the cart.
  - Update product quantities.
  - Add and remove favorite products.
  - View price details and discounts.
  - Simulated checkout and order success screen.

- **Personalization**
  - Light and dark themes.
  - Language settings.
  - User profile settings.

- **Product Management**
  - Add new products through the product management functionality.

---

## 📸 Application Screenshots

Explore the Marketly mobile application through the following screenshots.

### 🚀 Splash Screen

![Splash Screen](screenshots/splash.png)

### 🔐 Authentication

| Login | Register |
|---|---|
| ![Login](screenshots/login.png) | ![Register](screenshots/register.png) |

### 🏠 Home & Categories

| Home Screen | Categories |
|---|---|
| ![Home](screenshots/home.png) | ![Categories](screenshots/categories.png) |

### 🛍️ Product Details

![Product Details](screenshots/product_details.png)

### 🛒 Shopping Features

| Shopping Cart | Favorites |
|---|---|
| ![Cart](screenshots/cart.png) | ![Favorites](screenshots/favorites.png) |

### 💳 Checkout

| Checkout | Order Success |
|---|---|
| ![Checkout](screenshots/checkout.png) | ![Order Success](screenshots/order_success.png) |

### 👤 Profile & Settings

| Profile | Dark Mode |
|---|---|
| ![Profile](screenshots/profile.png) | ![Dark Mode](screenshots/dark_mode.png) |

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Application programming language |
| REST APIs | Backend communication and data retrieval |
| SharedPreferences | Local data persistence |
| Android Studio | Development environment |

---

## 🎨 UI & Design

Marketly follows a modern and minimal design approach focused on simplicity and usability.

**Color Palette:**
- Dark Olive — `#343B2B`
- Secondary Olive — `#687052`
- Warm Beige — `#E9DFC9`
- Soft Cream — `#F7F4EC`

**Typography:**
- Crimson Pro
- Commissioner

---

## 🏗️ Project Structure

The project follows a structured organization to separate application screens, models, and services.

```text
lib/
│
├── models/
│   ├── product_model.dart
│   ├── category_model.dart
│   └── cart_item_model.dart
│
├── services/
│   ├── auth_service.dart
│   ├── product_service.dart
│   ├── cart_service.dart
│   ├── favorites_service.dart
│   ├── theme_service.dart
│   └── language_service.dart
│
├── screens/
│   └── Application Screens
│
└── main.dart
```

*Note: This is a simplified overview of the main project components.*

---

## 🚀 Getting Started

### Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK
- Android Studio
- An Android emulator or a physical device

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/amalmohamed5/Marketly.git
```

**2. Navigate to the project directory**

```bash
cd Marketly
```

**3. Install dependencies**

```bash
flutter pub get
```

**4. Run the application**

```bash
flutter run
```

---

## 📱 Application Workflow

The application provides a complete shopping flow:

1. Launch the application.
2. Navigate through the onboarding screens.
3. Register or log in.
4. Browse products and categories.
5. Search for products and view their details.
6. Add products to favorites or the shopping cart.
7. Review cart items and quantities.
8. Proceed to the simulated checkout.
9. View the order success screen.

---

## 🔮 Future Improvements

- Integrate a real payment gateway.
- Implement complete order management.
- Improve product recommendations.
- Add order tracking and purchase history.
- Enhance product reviews and ratings.

---

## 👩‍💻 Developed By

Amal Mohamed Elsayed
Salma Ibrahim Elshal

---
