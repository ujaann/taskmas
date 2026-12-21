# taskmas

A Flutter task management app. Tasks are saved locally with SQLite.

## Features

- Add, edit and delete tasks
- Mark tasks complete
- See upcoming and overdue tasks
- Tasks have a due date and priority
- Dark mode

## Project structure

- `presentation` has the screens, widgets, Bloc and Cubit
- `domain` has the task and repository
- `data` has the SQLite datasource and task model

## Setup

Run `flutter pub get`, then `flutter run`.

## Tests

Run tests with `flutter test`.

Tests cover the task Bloc and Cubit, local storage, and task list screen.
