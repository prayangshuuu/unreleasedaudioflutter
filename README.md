# UnreleasedAudio — Mobile & Desktop

The official cross-platform client for [UnreleasedAudio](https://unreleasedaudio.com) — music distribution & label management.

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-%5E3.12-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Platforms-iOS%20%7C%20Android%20%7C%20macOS%20%7C%20Windows%20%7C%20Web-555?style=flat-square" alt="Platforms" />
</p>

---

## 📸 Screenshots

<div align="center">

| Welcome | Dashboard | Stream Analytics |
|:---:|:---:|:---:|
| <img src="Flutter_Screenshot/06-welcome.png" width="260" alt="Welcome" /> | <img src="Flutter_Screenshot/01-dashboard-1.png" width="260" alt="Dashboard" /> | <img src="Flutter_Screenshot/02-dashboard-2.png" width="260" alt="Analytics" /> |

| Releases | Financials | Notifications |
|:---:|:---:|:---:|
| <img src="Flutter_Screenshot/03-releases.png" width="260" alt="Releases" /> | <img src="Flutter_Screenshot/04-financial.png" width="260" alt="Financials" /> | <img src="Flutter_Screenshot/05-notifications.png" width="260" alt="Notifications" /> |

</div>

> 🎬 **Walkthrough Video:** [`Flutter_Screenshot/preview.mp4`](Flutter_Screenshot/preview.mp4)

---

## ⚡ Quick Start

```bash
flutter pub get
flutter run
```

### Local API Configuration

Point to your local Laravel instance:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

---

## 🛠️ Tech Stack

- **Framework:** Flutter 3 (Dart 3)
- **State & DI:** Riverpod 2
- **Routing:** GoRouter 14
- **Network & Auth:** Dio + Laravel Sanctum + Secure Storage
- **Charts & UI:** FL Chart, CachedNetworkImage

---

## 📁 Project Structure

```
lib/
├── core/         # API client, auth, routing, theme, shared widgets
└── features/     # Feature modules (releases, financial, dashboard, catalog, etc.)
```

---

## 📄 License

Proprietary. © Prayangshu Biswas Hritwick & Dwimik Softwares.
