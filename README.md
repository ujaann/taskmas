# Taskmas

Taskmas is a Flutter task management application with local SQLite persistence. It supports creating, editing, deleting, and completing tasks, plus separate Upcoming and Overdue task views with cursor-based pagination.

## Features

- Create tasks with a title, optional description, due date, and priority
- Edit or delete tasks from the task bottom sheet
- Mark tasks complete or incomplete
- View upcoming tasks and overdue tasks
- Load additional tasks automatically while scrolling
- Persist tasks locally with SQLite
- Uses light and dark themes

## Screenshots

### Light Theme

| Upcoming tasks | Overdue tasks |
| --- | --- |
| ![Upcoming tasks in light theme](screenshots/Screenshot_l.png) | ![Overdue tasks in light theme](screenshots/Screenshot_l1.png) |

| Add task | Edit task |
| --- | --- |
| ![Add task sheet in light theme](screenshots/Screenshot_l2.png) | ![Edit task sheet in light theme](screenshots/Screenshot_l3.png) |

### Dark Theme

| Upcoming tasks | Delete confirmation |
| --- | --- |
| ![Upcoming tasks in dark theme](screenshots/Screenshot_d.png) | ![Delete confirmation in dark theme](screenshots/Screenshot_d1.png) |

| Edit task | Date picker |
| --- | --- |
| ![Edit task sheet in dark theme](screenshots/Screenshot_d2.png) | ![Date picker in dark theme](screenshots/Screenshot_d3.png) |

## Priorities

Tasks have one of three priorities:

- High
- Medium
- Low

## Project Architecture

The project separates responsibilities into presentation, domain, and data layers.

### Presentation

- `Bloc` manages the task list, filtering, pagination, completion, and deletion
- `Cubit` manages add and edit form state
- Screens and widgets render the UI and dispatch events or cubit actions

### Domain

- `Task` is the core application entity
- `TaskPriority` defines the available task priorities
- `TaskRepository` defines the task data contract
- `TaskMapper` converts persistence models into domain entities

### Data

- `TaskLocalDatasource` implements `TaskRepository`
- `TaskTableModel` represents task rows stored in SQLite
- The `Tasks` table is created and managed by `core/database/database.dart`

Repository dependencies are injected through Flutter's `RepositoryProvider`; no additional dependency-injection package is used.

## Technologies

- Flutter and Dart
- `flutter_bloc` for `Bloc` and `Cubit` state management
- `sqflite` for local SQLite storage
- `equatable` for value equality
- `intl` for date formatting
- `path` for database path construction

## Requirements

- Flutter SDK compatible with Dart `^3.12.2`
- Android Studio or VS Code with the Flutter and Dart extensions
- An Android emulator, iOS simulator, desktop target, or physical device

## Setup

From the project root:

```
flutter pub get
flutter run
```

On first launch, the app creates `app.db` in the platform database directory and initializes the `Tasks` table.

## Testing

The test suite covers the datasource, Bloc, Cubit, and task list widget behavior.

Run all tests:

```
flutter test
```

Run a focused test file:

```
flutter test test/presentation/view/task_list_screen_test.dart
```

Format and analyze the project:

```
dart format .
flutter analyze
```

## Database Schema

The local `Tasks` table contains:

| Column | Type | Description |
| --- | --- | --- |
| `id` | INTEGER | Primary key |
| `title` | TEXT | Required task title |
| `description` | TEXT | Optional task description |
| `due_date` | INTEGER | Due date stored as milliseconds since epoch |
| `priority` | INTEGER | 0 (High), 1 (Medium), or 2 (Low) |
| `done` | INTEGER | Completion state |
