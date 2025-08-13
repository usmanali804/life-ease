# Life Ease

![Life Ease Banner](assets/images/app_banner.png)

A comprehensive productivity and wellness application built with Flutter, featuring AI-powered OCR, task management, water tracking, and more. Life Ease helps you manage daily tasks, track hydration, and maintain a healthy lifestyle—all with a modern, cross-platform experience.

---

## 🌟 Features

### Task Management
- Create, edit, and organize tasks with priorities
- Set due dates and reminders
- Categorize tasks with custom contexts
- Track task completion

### Water Intake Tracker
- Log daily water consumption
- Set hydration goals
- View hydration history

### User Profile
- Personalized dashboard
- Profile customization
- Settings and preferences

### Additional Features
- OCR for quick task creation (AI-powered)
- Notifications and reminders
- Dark/Light theme support

### AI & ML Integration
- AI-powered text analysis for OCR scans (OpenAI GPT)
- Text recognition using Tesseract and Google ML Kit
- Summarization, key point extraction, and more

---

## 🖥️ Tech Stack

- **Frontend:** Flutter (Dart)
- **Backend:** Node.js (Express), Python (OCR/ML)
- **Database:** (Specify if used, e.g., MongoDB, SQLite, etc.)
- **AI/ML:** OpenAI API, Tesseract OCR, Google ML Kit
- **State Management:** Provider
- **Local Storage:** Hive
- **Notifications:** Flutter Local Notifications

---

## 🏗️ Project Structure

```
lib/                # Flutter app source
  models/           # Data models
  providers/        # State management
  screens/          # UI screens
  services/         # Business logic and API calls
  theme/            # App theming
  widgets/          # Reusable UI components

backend/            # Backend server (Node.js + Python)
  main.py           # Python OCR/ML service
  server.js         # Node.js API server
  config/           # Configuration files (e.g., db.js)
  controllers/      # API controllers
  middleware/       # Express middleware
  models/           # Mongoose/ORM models
  routes/           # API routes
  public/           # Static/public files
  install-deps.cmd  # Windows dependency installer

assets/             # Images, fonts, etc.
docs/               # Documentation
test/               # Flutter/Dart tests
```

---

## ✨ AI Integration

Life Ease includes AI-powered text analysis for your OCR scans!

### How to Set Up AI Features

1. **Get an OpenAI API Key**
   - Visit [OpenAI's API Keys page](https://platform.openai.com/api-keys)
   - Create a new secret key and copy it

2. **Set up your environment**
   - Copy `.env.example` to `.env` in the project root
   - Replace `your_openai_api_key_here` with your actual OpenAI API key
   - Keep your `.env` file secure and never commit it to version control

3. **Start using AI features**
   - After setup, you'll see an "Analyze with AI" button in the OCR screen
   - The AI can summarize text, extract key points, and more!

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (latest stable)
- Dart SDK (latest stable)
- Node.js (LTS version)
- Python 3.x (for OCR/ML backend)
- Android Studio / Xcode (for mobile development)
- VS Code (recommended) or Android Studio with Flutter plugins

### Installation

#### 1. Clone the repository

```bash
git clone https://github.com/yourusername/life-ease.git
cd life-ease
```

#### 2. Install Flutter dependencies

```bash
flutter pub get
```

#### 3. Set up environment variables

- Create a `.env` file in the root directory
- Add your API keys and configurations (refer to `.env.example`)

#### 4. Set up the backend

- Go to the `backend/` directory:

  ```bash
  cd backend
  ```

- Install Node.js dependencies:

  ```bash
  npm install
  ```

- (Windows) Install Python dependencies:

  ```bash
  ./install-deps.cmd
  ```

- (Or manually) Install Python requirements:

  ```bash
  pip install -r requirements.txt
  ```

- Start the backend server:

  ```bash
  node server.js
  ```

- Start the Python OCR/ML service (if not auto-started):

  ```bash
  python main.py
  ```

#### 5. Run the Flutter app

```bash
flutter run
```

---

## 🧪 Testing

- Flutter/Dart tests: `test/` directory
- Run tests with:

  ```bash
  flutter test
  ```

- Backend/API tests: (add instructions if available)

---

## 🛠️ Built With

- [Flutter](https://flutter.dev/) - UI Toolkit
- [Provider](https://pub.dev/packages/provider) - State Management
- [Hive](https://pub.dev/packages/hive) - Local Database
- [Dio](https://pub.dev/packages/dio) - HTTP Client
- [GetIt](https://pub.dev/packages/get_it) - Service Locator
- [Flutter Local Notifications](https://pub.dev/packages/flutter_local_notifications) - Local Notifications
- [Express](https://expressjs.com/) - Node.js Web Framework
- [Tesseract OCR](https://github.com/tesseract-ocr/tesseract) - OCR Engine
- [OpenAI GPT](https://platform.openai.com/) - AI Text Analysis

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- [Flutter Community](https://flutter.dev/community)
- [Pub.dev](https://pub.dev/) for awesome packages
- All contributors who helped shape this project

---

## 📬 Contact

For any queries or suggestions, please open an issue or contact the project maintainers.

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
