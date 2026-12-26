# Task Manager

A collaborative project management mobile application built with **Flutter** and **Firebase**. Task Manager helps teams organize their work in workspaces, manage projects and tasks, and collaborate through task comments and replies.

## Features

- **Authentication** — user registration, login, email verification, and authentication session handling.
- **Workspaces** — create workspaces and view workspaces you belong to.
- **Team collaboration** — invite members and manage workspace invitations and membership.
- **Projects** — create and organize projects inside workspaces.
- **Task management** — create tasks, set priorities and due dates, and track task status (To Do, In Progress, and Done).
- **Task discussions** — add comments and replies to tasks.
- **Dashboard** — view project/task statistics, completion rate, workspaces, and recent activity.

## Screenshots

### Authentication

| Login | Create Account |
|:---:|:---:|
| ![Login](screenshots/login.jpg) | ![Create Account](screenshots/register.jpg) |

### Dashboard and Workspaces

| Dashboard | Dashboard with Workspaces |
|:---:|:---:|
| ![Dashboard](screenshots/dashboard-activities.jpg) | ![Dashboard Workspaces](screenshots/dashboard-workspaces.jpg) |

### Projects and Tasks

| Projects | Tasks Board |
|:---:|:---:|
| ![Projects](screenshots/projects.jpg) | ![Tasks Board](screenshots/tasks-board.jpg) |

### Task Details and Collaboration

| Task Details | Comments and Replies |
|:---:|:---:|
| ![Task Details](screenshots/task-details.jpg) | ![Task Comments](screenshots/task-details-comments.jpg) |

### Team

![Team Members](screenshots/team-members.jpg)

## Tech Stack

- **Flutter**
- **Dart**
- **Firebase Authentication**
- **Cloud Firestore**
- **flutter_bloc** — state management with Cubit/BLoC
- **get_it** — dependency injection
- **go_router** — navigation
- **equatable** — value equality

## Architecture

The application is structured around **Clean Architecture** with a feature-first organization. Features are separated into presentation, domain, and data layers:

- **Presentation:** screens, widgets, Cubits, and states.
- **Domain:** entities, repository contracts, and use cases.
- **Data:** models, remote data sources, and repository implementations.

## Getting Started

### Prerequisites

- Flutter SDK (compatible with the Dart SDK constraint in `pubspec.yaml`).
- Android Studio or Visual Studio Code with the Flutter and Dart extensions.
- A Firebase project.

### Setup

1. Clone the repository:

   ```bash
   git clone https://github.com/ahmedalfy140-jpg/management-app-.git
   ```

2. Open the project directory:

   ```bash
   cd management-app-
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Configure Firebase for your own Firebase project using the [FlutterFire CLI setup guide](https://firebase.google.com/docs/flutter/setup).
5. Enable **Email/Password** authentication in Firebase Authentication.
6. Create/configure Cloud Firestore and apply security rules and any required indexes for the app's queries.
7. Run the app:

   ```bash
   flutter run
   ```

> **Note:** Firebase configuration files and project credentials are not included. Use your own Firebase project configuration. Do not commit private credentials or service-account keys.

## Project Structure

The `lib` directory follows a feature-first structure. Each feature is organized into layers such as `data`, `domain`, and `presentation`, alongside shared core functionality (for example, dependency injection and app-wide configuration).

## Author

**Ahmed Esmat Abdelstar Elalfy**

- GitHub: [@ahmedalfy140-jpg](https://github.com/ahmedalfy140-jpg)
- Repository: [management-app-](https://github.com/ahmedalfy140-jpg/management-app-)

---

If you find this project useful, feel free to explore the repository and share feedback.
