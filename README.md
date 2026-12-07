<div align="center">

<img src="assets/images/logo.png" alt="Preply Logo" width="110" />

# Preply

**AI-Powered Career & Interview Preparation Companion**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-%5E3.5.3-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-FCM-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com/)
[![Backend Repo](https://img.shields.io/badge/Backend-GitHub-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Supratim158/preply_backend.git)

*Prepare smarter for your next role with AI mock interviews, ATS resume analysis, an AI resume builder, GitHub project insights, and job application reminders — all in one Flutter app.*

---

</div>

## 🔗 Related Repository

- **Backend Repository:** [Supratim158/preply_backend](https://github.com/Supratim158/preply_backend.git) (`https://github.com/Supratim158/preply_backend.git`)

---

## ✨ Features

### 🎙️ AI Mock Interviews
- Practice realistic interviews with **voice recording** (`record`) and **text-to-speech** (`flutter_tts`) support.
- Receive structured evaluation, scores, and detailed feedback.
- Review past sessions anytime from the **Interview History** and **Results** views.

### 📄 ATS Resume Checker
- Upload your resume (`file_picker`) and run automated **ATS compatibility analysis**.
- View your ATS match score and actionable suggestions to improve keyword alignment and formatting.

### 🛠️ AI Resume Builder
- Generate tailored, ATS-friendly resumes powered by AI.
- Track generation progress, inspect rendered PDFs in-app (`pdfrx`), share/export PDFs (`share_plus`), and browse your resume history.

### 🤖 AI Career Chatbot
- Interactive in-app AI assistant with rich Markdown responses (`flutter_markdown`) to help with career questions, interview prep, and resume tips.

### 🐙 GitHub Integration
- Connect your GitHub account securely via OAuth & deep linking (`app_links`).
- Sync repositories and generate AI-driven project insights to strengthen your portfolio and resume.

### ⏰ Application Reminders & Notifications
- Track job applications and set follow-up reminders with dedicated history tracking.
- Stay updated with **Firebase Cloud Messaging (FCM)** push notifications and **local/in-app notifications**.

### 📊 Progress Dashboard & Theming
- Visual dashboard cards tracking **Resume Score**, **Interview Score**, **Applications Tracked**, and **Interviews Done**.
- Smooth **Light & Dark mode** switching with glassmorphic UI components and Lottie animations.

### 🔐 Authentication & Onboarding
- Email/password registration and login with **OTP email verification** and password management.
- One-tap **Google Sign-In** and persistent JWT-based sessions.

---

## 🧰 Tech Stack

| Category | Packages & Tools |
| :--- | :--- |
| **Framework** | Flutter (Dart SDK `^3.5.3`) |
| **Networking** | `http`, `dio` |
| **Auth & Security** | `google_sign_in`, `jwt_decoder`, `crypto`, `shared_preferences` |
| **Notifications** | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` |
| **AI & Media** | `flutter_tts`, `record`, `flutter_markdown`, `lottie`, `shimmer` |
| **Files & PDFs** | `file_picker`, `image_picker`, `pdfrx`, `path_provider`, `share_plus` |
| **Config & Links** | `flutter_dotenv`, `url_launcher`, `app_links`, `flutter_svg` |

---

## 📁 Project Structure

```text
preply/
├── assets/
│   ├── animations/          # Lottie JSON animations
│   └── images/              # App logo & image assets
├── lib/
│   ├── constants/           # API endpoints & app constants (links.dart)
│   ├── features/
│   │   └── ai_resume/       # AI Resume Builder (controllers, models, screens, services, widgets)
│   ├── screens/
│   │   ├── Interview/       # Mock interview flow, history & results
│   │   ├── auth/            # Login, Register & OTP verification
│   │   ├── home/            # Home dashboard, progress cards & AI chatbot
│   │   ├── onboarding/      # Onboarding walkthrough pages
│   │   ├── profile/         # User profile & dashboard stats
│   │   ├── reminders/       # Application reminders & history
│   │   ├── resume/          # ATS Resume Checker
│   │   ├── splash/          # Loading / splash screen
│   │   └── entry_screen.dart
│   ├── services/            # ATS, Chat, GitHub, Interview & Notification services
│   ├── settings/            # App settings screen
│   ├── theme/               # Light/Dark themes, colors & ThemeController
│   ├── utils/               # Validators, Google Auth helper & snackbars
│   ├── widgets/             # Reusable UI components
│   ├── firebase_options.dart
│   └── main.dart
└── pubspec.yaml
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.5.3`)
- Android Studio / Xcode / VS Code
- Firebase project configured (`firebase_options.dart`)
- Running instance of the Preply backend ([preply_backend](https://github.com/Supratim158/preply_backend.git)) or the hosted API

### Installation

1. **Clone the frontend repository**
   ```bash
   git clone <your-frontend-repo-url>
   cd preply
   ```

2. **Set up the backend** (optional if using the hosted backend)
   ```bash
   git clone https://github.com/Supratim158/preply_backend.git
   ```
   Follow the instructions in the [backend repository](https://github.com/Supratim158/preply_backend.git) to run the server locally, and update `appBaseUrl` in [`lib/constants/links.dart`](lib/constants/links.dart) if needed.

3. **Configure environment variables**
   Create a `.env` file in the project root (required by `pubspec.yaml` assets) and add your environment keys.

4. **Install dependencies**
   ```bash
   flutter pub get
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

---

<div align="center">

Built with ❤️ using **Flutter** • Powered by [preply_backend](https://github.com/Supratim158/preply_backend.git)

</div>
