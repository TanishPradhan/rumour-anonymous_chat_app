# Rumour – Anonymous Room-Code Chat App

Rumour is an anonymous, room-code–based chat app built with **Flutter**, **Firebase Cloud Firestore**, and **Hive**.  
Each device gets a random identity per room (via `randomuser.me`) that is stored locally and reused whenever you rejoin the same room. Messages are real-time, paginated, and remain visible offline thanks to Firestore’s local cache.

---

## Features

- 🔐 **Anonymous rooms** joined by a 6-digit code
- 🎭 **Random identity per room** (generated via `https://randomuser.me/api/`)
- ♻️ **Identity persistence** per room on device (Hive)
- 💬 **Realtime chat** using Firestore `snapshots()`
- 📅 **Date separators** between chat days
- 📜 **Pagination** – load older messages on scroll
- 📶 **Offline support**
      - Firestore persistence enabled
      - Previously loaded messages available offline
- ✅ **Clean Architecture-ish layout**
      - `domain` (models + repositories + use cases)
      - `data` (Firebase + local DB implementation)
      - `presentation` (BLoC + UI)
      - `injection` (GetIt DI)

---

## Tech Stack

- **Flutter**
- **BLoC** (`flutter_bloc`) for state management
- **Firebase**
    - `firebase_core`
    - `cloud_firestore`
- **Local DB**: **Hive**
- **Dependency Injection**: `get_it`
- **Random identities**: `https://randomuser.me/api/`

---

## Project Structure

The project is organized in a Clean Architecture–style layout:

```text
lib/
  data/
    dao/
      get_random_user.dart
      user_identity_data_source.dart
    model/
      message_model.dart
      room_model.dart
      user_identity_model.dart
      user_model_local.dart
      user_model_local.g.dart
    repository/
      chat_repository_impl.dart
      room_repository_impl.dart

  domain/
    model/
      message_fetch_model.dart
    repository/
      chat_repository.dart
      room_repository.dart
    usecase/
      room_setup_use_case.dart

  injection/
    injection.dart

  presentation/
    chat/
      bloc/
        chat_bloc.dart
        chat_event.dart
        chat_state.dart
      view/
        chat_view.dart
        date_separator.dart
        message_bubble.dart

    entry/
      bloc/
        entry_bloc.dart
        entry_event.dart
        entry_state.dart
      view/
        entry_view.dart

  utils/
    colors.dart

  firebase_options.dart
  main.dart
```

---

## Firebase Cloud Firestore Data Structure

Rumour uses two top-level Firestore collections:

- **`rooms`** — Stores metadata for each chat room created or joined.
- **`messages`** — Stores all chat messages for all rooms, filtered by `room_id` (which currently equals the room code).

---

rooms (collection)<br>
└── {roomId}<br>
├── room_id: string (UUID)<br>
├── room_code: string (6-digit)<br>
├── room_name: string<br>
├── user_id: string<br>
├── created_at: Timestamp<br>
└── last_message_at: Timestamp<br>

messages (collection)<br>
└── {messageId}<br>
├── room_id: string (roomCode)<br>
├── user_id: string<br>
├── user_name: string<br>
├── text: string<br>
└── created_at: Timestamp<br>

---

## 📱 App Download (APK)

You can download the latest APK here:

👉 **[Download Rumour APK](https://drive.google.com/file/d/1htdqRajlFy6lwb42U9e2KlsRpTZDxcCC/view?usp=sharing)**  