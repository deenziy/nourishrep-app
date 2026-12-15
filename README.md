# NOURISHREP – Nutrition & Workout Tracker

## 1. Project Overview

NOURISHREP is a Flutter-based application designed to help users monitor their daily nutrition and support their fitness journey. The application allows users to manage food information, track daily food consumption, and monitor nutritional intake, including calories, protein, carbohydrates, and fat.

This project implements the **Model-View-ViewModel (MVVM)** architectural pattern to separate data management, application logic, and user interface components.

## 2. Key Features

- **Profile & Goals:** Estimated daily targets (Mifflin-St Jeor) that can be edited manually.
- **Food Search & Custom Food:** Starter catalog (estimated values) plus your own foods.
- **Online Search:** Open Food Facts and USDA FoodData Central (USDA needs `--dart-define=USDA_API_KEY=your_key`).
- **Food Diary:** Log by grams and meal, edit or delete entries, browse by date.
- **Recipe Builder:** Calculate nutrition from ingredients.
- **Workout Tracker:** Routines, exercise library, per-set weight, reps and RPE, history.
- **Progress:** Daily and weekly summaries and exercise progress charts.
- **Local Data Storage:** SharedPreferences.

*Not implemented yet: authentication, Cloud Firestore, TKPI food data and the Nourish AI assistant.*

## 3. MVVM Architecture

The project follows the Model-View-ViewModel (MVVM) architectural pattern.

### Models
Contains the data structures and entities used in the application, such as `FoodItem` and `FoodLogEntry`.

### Repositories
Responsible for handling data operations and connecting ViewModels with the data storage layer.

### ViewModels
Manage application state and business logic using Flutter's `ChangeNotifier`. They communicate with repositories and notify the UI when data changes.

### Views
Responsible for displaying the user interface. The Views are organized into:

- `pages/`: Contains the main application screens.
- `widgets/`: Contains reusable UI components.

### Services
Handles local data persistence using SharedPreferences.

## 4. Project Structure

```text
lib/
├── main.dart
├── models/
├── repositories/
├── services/
├── viewmodels/
└── views/
    ├── pages/
    └── widgets/
```

## 5. Technologies Used

- Flutter
- Dart
- Provider
- SharedPreferences
- Material UI

## 6. Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Visual Studio Code or another Flutter-compatible IDE

### Installation

1. Clone this repository:

```bash
git clone <repository-url>
```

2. Navigate to the project directory:

```bash
cd nourishrep_app
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

To run the application in Chrome:

```bash
flutter run -d chrome
```

## 7. Learning Reflection

Through this project, I learned how to implement the Model-View-ViewModel (MVVM) architectural pattern in Flutter. I gained a better understanding of how to separate data models, repositories, ViewModels, and user interface components to create a more organized and maintainable application.

I also learned how to use Provider and ChangeNotifier to manage application state and update the user interface when data changes. Implementing repositories helped me understand the importance of separating data operations from application logic. Additionally, using SharedPreferences introduced me to local data persistence.

One of the main challenges was organizing the project structure and ensuring that each layer had a clear responsibility. Overall, this assignment improved my understanding of software architecture and gave me practical experience in developing a structured Flutter application.

## 8. Author

Developed as part of the Mobile Application Development course assignment.