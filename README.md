# Todo App 📝

A modern, elegant Flutter Todo application built with BLoC state management and local persistence. This app demonstrates clean architecture, smooth animations, and Material Design 3 principles.

## ✨ Features

### Core Functionality
- ✅ **Add Todos**: Create new tasks with an intuitive form interface
- 🔄 **Toggle Completion**: Mark todos as complete/incomplete with smooth animations
- 🗑️ **Delete Todos**: Remove tasks with swipe-to-delete or tap-to-delete
- 💾 **Local Persistence**: All data is stored locally using Hive database
- 🔍 **Smart Filtering**: View all, active, or completed todos

### UI/UX Highlights
- 🎨 **Material Design 3**: Modern, clean interface following Google's latest design system
- 🌈 **Dynamic Theming**: Supports both light and dark themes
- ✨ **Smooth Animations**: Hero animations, fade transitions, and micro-interactions
- 📱 **Responsive Design**: Optimized for different screen sizes
- 📊 **Progress Tracking**: Visual stats card showing completion progress

### Technical Features
- 🏗️ **BLoC Architecture**: Clean separation of business logic and UI
- 🔄 **State Management**: Reactive state updates with flutter_bloc
- 🗄️ **Local Storage**: Efficient data persistence with Hive
- 🧪 **Unit Tests**: Comprehensive test coverage for BLoC logic
- 📦 **Clean Code**: Well-structured, maintainable codebase

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code with Flutter extensions
- iOS Simulator / Android Emulator or physical device

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd todo_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code (for Hive adapters)**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Running Tests
```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/bloc/todo_bloc_test.dart
```

## 📱 How to Use

### Adding a New Todo
1. Tap the **"Add Todo"** floating action button
2. Enter your task in the text field (minimum 3 characters)
3. Tap **"Add Todo"** or press Enter to save
4. The todo will appear in your list with a "Pending" status

### Managing Todos
- **Mark as Complete**: Tap on any todo item to toggle its completion status
- **Delete Todo**: 
  - Swipe left on a todo item and confirm deletion
  - Or tap the delete icon and confirm in the dialog
- **Undo Delete**: Use the "Undo" action in the snackbar immediately after deletion

### Filtering Todos
Use the filter chips at the top to view:
- **All**: Shows all todos regardless of status
- **Active**: Shows only incomplete todos
- **Completed**: Shows only completed todos

### Understanding the Stats Card
The progress card at the top shows:
- **Completion Percentage**: Visual progress bar and percentage
- **Total Count**: Total number of todos
- **Active Count**: Number of pending todos
- **Done Count**: Number of completed todos

## 🏗️ Architecture

### Project Structure
```
lib/
├── data/
│   ├── models/          # Data models (Todo)
│   └── repositories/    # Data access layer
├── presentation/
│   ├── bloc/           # BLoC state management
│   ├── screens/        # UI screens
│   └── widgets/        # Reusable UI components
└── main.dart           # App entry point
```

### State Management Flow
1. **UI Events** → User interactions trigger events
2. **BLoC Layer** → Events are processed and state is updated
3. **Repository** → Data operations are performed
4. **UI Updates** → State changes trigger UI rebuilds

### Data Persistence
- **Hive Database**: Lightweight, fast NoSQL database
- **Type Adapters**: Custom serialization for Todo objects
- **Automatic Sync**: Changes are immediately persisted

## 🧪 Testing

The app includes comprehensive unit tests for:
- **BLoC Logic**: All events and state transitions
- **Repository Methods**: Data operations and error handling
- **Model Classes**: Data integrity and serialization

Test coverage focuses on business logic and critical user flows.

## 🎨 Design Decisions

### Material Design 3
- Modern color schemes with dynamic theming
- Elevated surfaces and improved contrast
- Rounded corners and smooth shadows

### Animation Strategy
- **Hero Animations**: Smooth transitions between screens
- **Micro-interactions**: Feedback for user actions
- **Staggered Animations**: Progressive loading of list items

### Performance Optimizations
- Efficient list rendering with ListView.builder
- Minimal rebuilds with BlocBuilder
- Optimized animations with SingleTickerProviderStateMixin

## 🔧 Dependencies

### Core Dependencies
- `flutter_bloc`: State management
- `hive` & `hive_flutter`: Local database
- `equatable`: Value equality for models

### Development Dependencies
- `bloc_test`: Testing BLoC logic
- `mocktail`: Mocking for unit tests
- `build_runner`: Code generation

## 📄 License

This project is created for demonstration purposes as part of a coding challenge.

---

**Built with ❤️ using Flutter and Dart**
