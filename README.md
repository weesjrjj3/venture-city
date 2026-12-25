# Venture City — Interactive English Life-Skills Simulator

A complete, gamified **Flutter** mobile app inspired by the 10 real-life themes of *Ventures Basic (2nd Edition)*, featuring original content, interactive simulations, flashcards, a grammar pocket guide, unlockable city themes, and optional Arabic beginner hints (`ع ✓ / EN`).

## All 10 Playable Simulations
1. **Citizen ID Office** — Personal Information (Dialogue + Listening + Live ID Card Builder)
2. **Bright Academy** — At School (Backpack Packing Game + `This/That/Those`)
3. **Oakwood Park** — Friends & Family (Family Photo Album + Possessive Adjectives)
4. **City Clinic** — Health (Symptom Triage + `have / has`)
5. **Metro Square** — Around Town (Interactive 3×3 City Grid Package Delivery)
6. **Central Station** — Time (Custom Analog Clock Reading + `at / on`)
7. **Fresh Market** — Shopping (\$25 Budget Grocery Cart & Checkout)
8. **Shop Smart Plaza** — Work (Match 6 Workers + Rapid Manager Check w/ Combo)
9. **Sunrise Apartment** — Daily Living (Morning Routine Sequencer + Present Continuous)
10. **Community Club** — Free Time (Evening Class Flyers & Hobby Pass Signup)

Plus:
- **Quick Mix Daily Review** (5 randomized cross-unit questions for bonus XP & coins)
- **Study Hub** (46+ flip flashcards filterable by unit + mastery stars + 10-unit Grammar Guide)
- **Citizen Wallet** (Digital ID Card, 12 Badges, and unlockable City Theme Shop)
- **Cross-platform persistence** (`localStorage` on Web, app `Documents` JSON file on iOS/Android)
- **Automated iOS `.ipa` CI/CD** via GitHub Actions (`.github/workflows/build-ios-ipa.yml`)

## Run Locally
```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome   # Best on desktop (includes Web Speech API audio)
```

## Installing the iOS IPA
1. Open the repository's **Releases** page (or **Actions → Build iOS IPA (Unsigned) → Artifacts**) and download **`VentureCity-unsigned.ipa`**.
2. Sideload it onto your iPhone/iPad with **Sideloadly**, **AltStore**, **SideStore**, or **TrollStore**.
