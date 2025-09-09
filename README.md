# Habit Tracker 📱

A beautiful and intuitive Flutter app for building and maintaining healthy habits. Track your daily, weekly, and monthly habits with detailed progress analytics and streak tracking.

## ✨ Features

### 🎯 Core Functionality

- **Habit Management**: Create, edit, and delete habits with custom descriptions
- **Flexible Tracking**: Support for daily, weekly, and monthly habit frequencies
- **Goal Setting**: Set custom goal durations for each habit
- **Progress Tracking**: Visual progress charts and completion statistics
- **Streak Tracking**: Monitor your longest and current streaks
- **Smart Reminders**: Optional notification reminders for your habits

### 🎨 User Experience

- **Modern UI**: Clean, intuitive design with smooth animations
- **Dark/Light Theme**: Automatic theme switching based on system preferences
- **Responsive Design**: Optimized for various screen sizes
- **Smooth Animations**: Delightful micro-interactions throughout the app
- **Offline Support**: Works completely offline with local data storage

### 📊 Analytics & Insights

- **Progress Dashboard**: Overview of all your habits and recent activity
- **Detailed Charts**: Visual representation of your habit completion over time
- **Streak Statistics**: Track your consistency and longest streaks
- **Completion Rates**: Monitor your success rate for each habit

## 📦 Repository Status

This repository is currently set up and ready for development. The Flutter habit tracking app is fully functional with:

- ✅ Complete Flutter project structure
- ✅ All dependencies configured
- ✅ Theme system with light/dark mode support
- ✅ Local database integration
- ✅ Notification system
- ✅ Progress tracking and analytics
- ✅ Modern UI with smooth animations

**Ready to push to GitHub!** 🚀

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Android Studio / VS Code with Flutter extensions
- Android device or emulator / iOS simulator

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/BimRochee/HabitTracker.git
   cd HabitTracker
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Building for Production

**Android APK:**

```bash
flutter build apk --release
```

**iOS App:**

```bash
flutter build ios --release
```

## 🏗️ Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── habit.dart           # Habit data model
├── providers/
│   ├── habit_provider.dart  # Habit state management
│   └── theme_provider.dart  # Theme state management
├── screens/
│   ├── splash_screen.dart   # App launch screen
│   ├── main_screen.dart     # Bottom navigation wrapper
│   ├── dashboard_screen.dart # Main dashboard
│   ├── habits_screen.dart   # Habits list view
│   ├── progress_screen.dart # Progress analytics
│   ├── settings_screen.dart # App settings
│   └── add_edit_habit_screen.dart # Habit creation/editing
├── widgets/
│   ├── habit_card.dart      # Individual habit display
│   ├── habit_list_item.dart # List item component
│   ├── progress_chart.dart  # Progress visualization
│   ├── progress_summary.dart # Progress overview
│   └── streak_widget.dart   # Streak display
├── services/
│   ├── database_helper.dart # Local database management
│   ├── log_service.dart     # Logging utilities
│   └── notification_service.dart # Push notifications
└── theme/
    └── app_theme.dart       # App theming and colors
```

## 🛠️ Technologies Used

- **Flutter**: Cross-platform mobile development framework
- **Provider**: State management solution
- **SQLite**: Local database storage (via sqflite)
- **Flutter Staggered Animations**: Smooth list animations
- **Flutter Local Notifications**: Push notification support
- **Flutter Chart**: Data visualization
- **Permission Handler**: Device permission management

## 📱 Screenshots

### Dashboard

- Overview of all habits with completion status
- Quick access to recent activity
- Streak highlights and achievements

### Habits Management

- Clean list view of all habits
- Easy habit creation and editing
- Swipe actions for quick management

### Progress Analytics

- Visual charts showing completion trends
- Detailed statistics and insights
- Time-based progress tracking

### Settings

- Theme customization (Light/Dark)
- Data management options
- App preferences

## 🎨 Customization

### Theming

The app supports both light and dark themes with automatic switching based on system preferences. You can customize colors in `lib/theme/app_theme.dart`:

```dart
// Primary colors
static const Color primaryColor = Color(0xFF0A7075);
static const Color secondaryColor = Color(0xFF0C969C);

// Theme-specific colors
static const Color darkBackgroundColor = Color(0xFF031716);
static const Color lightBackgroundColor = Color(0xFFF8F9FA);
```

### Adding New Habit Frequencies

To add new habit frequencies, modify the `HabitFrequency` enum in `lib/models/habit.dart`:

```dart
enum HabitFrequency {
  daily,
  weekly,
  monthly,
  // Add your custom frequency here
}
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

### Development Setup

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- The open-source community for various packages used
- Design inspiration from modern habit tracking apps

## 📞 Support

If you encounter any issues or have questions, please:

1. Check the [Issues](https://github.com/BimRochee/HabitTracker/issues) page
2. Create a new issue with detailed information
3. Contact the maintainers

---

**Happy Habit Building! 🎯✨**
