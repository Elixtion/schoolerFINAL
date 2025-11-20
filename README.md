# SchoolerApp

# 📘 Schooler

Schooler is a SwiftUI-based iOS app designed to reimagine the student grade-viewing experience. Built as a modern front-end to the Focus gradebook system, Schooler extracts essential grade data and presents it in a clean, helpful, and user-friendly interface.

---

## ✨ Features

- 🔐 Simple and clean login screen with persistent login using `@AppStorage`
- 📊 Interactive dashboard for quick access to GPA, classes, and transcripts
- 📚 Grade summaries with improved readability
- 👤 Profile view with customizable information
- 🎓 Transcript viewer
- 🔄 Designed for future integration with Focus backend scraping

---

## 🚀 Getting Started

### Prerequisites
- Xcode 15 or later
- iOS 17+ simulator or device

### Run the App
1. Clone the repo or download the ZIP
2. Open `Schooler.xcodeproj` in Xcode
3. Build and run on a simulator or real device

---

## 🧠 Architecture

- `SchoolerApp.swift` — Entry point that routes based on login status
- `ContentView.swift` — Login screen with Terms and Parental Consent requirements
- `DashboardView.swift` — Home page after login, summarizing grade info
- `GradesView.swift`, `TranscriptView.swift`, `ProfileView.swift` — Main app sections
- `Color+Extensions.swift` — Custom color extensions using hex codes

---

## 📌 Notes

- This version is UI-focused; backend integration with Focus is in development.
- Login is currently hardcoded for demo purposes:
  - **Username:** `s12128849`
  - **Password:** `123`

---

## 🛠️ Future Plans

- ✅ Scrape grades from Focus via HTML parsing
- 📈 Add charts for grade trends
- 📬 Push notifications for grade updates
- 🎨 Improved theming and accessibility

---

## 👨‍💻 Contributors

- Rohan Varghese (Backend Main and Aarav Dayal (Frontend Main)

---

## 📄 License

This project is for educational use only.
