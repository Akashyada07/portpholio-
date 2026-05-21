# Akash Kumar Yadav - Professional Developer Portfolio

A premium, high-performance personal developer portfolio built in **Flutter Web** using modern visual aesthetics and state-of-the-art UI/UX patterns. The codebase has been heavily optimized to deliver a smooth 60fps/120fps scrolling and interaction experience across all modern desktop and mobile browsers.

---

## 🚀 Key Features

* **Lag-Free Rendering & Smooth Scrolling:** Optimized rendering pipelines by replacing runtime blurs (`BackdropFilter` and `ImageFiltered`) with native GPU-accelerated gradient layers.
* **Responsive 3D Card Tilt Effects:** Custom hover physics implemented using dynamic transition durations (`100ms` when following cursor and `300ms` on exit). Cards are wrapped in `RepaintBoundary` nodes to prevent layout recalculations and cache drawn layers on the GPU.
* **Animated Background Blobs:** Hardware-accelerated `RadialGradient` shapes animating smoothly in the background, minimizing layout repaints.
* **Dynamic GitHub Integration:** Automatically fetches repositories via the GitHub REST API, filtering out forks. Clicking on any project card displays a detailed, responsive, and animated dialog containing stats (stars, forks, open issues, size, creation date, default branch) and repository topics.
* **Bilingual Contrast Themes:** Dynamic switching between Dark Mode (deep blue/slate palette) and Light Mode (pure white/translucent accents) with accessible high-contrast text ratios.
* **Direct Resume Access:** Direct integration with Google Drive for instant, seamless resume downloading or viewing.

---

## 🛠️ Technology Stack

* **Core Framework:** Flutter Web & Dart
* **Visuals & Layouts:** Material Design 3, custom widgets, CSS custom rules
* **External APIs:** GitHub REST API (v3)
* **Hosting Platforms:** Netlify / GitHub Pages / Firebase Hosting

---

## 📂 Project Architecture

```text
lib/
├── config/
│   └── portfolio_config.dart     # Central configuration for name, email, GitHub username, social links, resume URL
├── sections/
│   ├── about_section.dart        # Professional developer summary card
│   ├── contact_section.dart      # Interactive email and social touchpoints
│   ├── education_section.dart    # Education timeline (TIT Bhopal B.Tech CSE)
│   ├── experience_section.dart   # Internship and Freelance history timeline
│   ├── hero_section.dart         # Intro landing section with resume download & quick stats
│   ├── projects_section.dart     # Dynamic project grid fetching from GitHub API
│   ├── services_section.dart     # Grid layout displaying areas of service/expertise
│   └── skills_section.dart       # Categories of technologies and progress meters
├── widgets/
│   ├── animated_background.dart  # Smooth GPU-accelerated backdrop animation
│   ├── footer.dart               # Modern copyright, social anchors, and tech badges
│   ├── github_project_dialog.dart# Full-featured repository details dialog
│   ├── nav_bar.dart              # Sticky header navbar with theme toggling and page scrolling
│   ├── scroll_reveal.dart        # Custom fade-in animations on scroll
│   ├── section_title.dart        # Standardized typography headers
│   └── tilt_3d_widget.dart       # Optimized 3D cursor tilt container
└── main.dart                     # Main app entry, routes, and theme configurations
```

---

## 💻 Local Setup & Development

### Prerequisites
* [Flutter SDK](https://flutter.dev/docs/get-started/install) (Stable Channel, version 3.11.5 or newer)
* Web Browser (Google Chrome, Microsoft Edge, etc.)

### Run Locally
1. Clone the repository or navigate to the directory:
   ```bash
   cd portpholio
   ```
2. Fetch package dependencies:
   ```bash
   flutter pub get
   ```
3. Run the development server:
   ```bash
   flutter run -d chrome
   ```

### Compile Production Release
To build the fully optimized, tree-shaken, and release-ready bundle for web deployment:
```bash
flutter build web --release
```
The compiled files will be located in the `build/web/` directory.

---

## 🌐 Deployment Guidelines

### 1. Netlify (Drag & Drop - Instant)
1. Go to [Netlify Drop](https://app.netlify.com/drop).
2. Drag and drop the compiled **`build/web`** folder into the upload zone.
3. Once deployed, configure custom site settings and domains in your Netlify dashboard.

### 2. GitHub Pages (Continuous Deployment)
1. Create a repository on GitHub named `portpholio`.
2. Push your project to the repository:
   ```bash
   git init
   git add .
   git commit -m "feat: initial release"
   git remote add origin https://github.com/Akashyada07/portpholio.git
   git branch -M main
   git push -u origin main
   ```
3. Deploy to the `gh-pages` branch using the `peanut` package:
   ```bash
   flutter pub global activate peanut
   peanut
   git push origin gh-pages:gh-pages
   ```

### 3. Firebase Hosting
1. Initialize Firebase Hosting in the root directory:
   ```bash
   firebase init hosting
   ```
2. Set the public directory target to `build/web`.
3. Deploy:
   ```bash
   firebase deploy
   ```
