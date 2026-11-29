# DilSe Baat (Demo Mode) — Flutter Android App

A complete **Flutter Android** project for **DilSe Baat**, styled with a rich **purple and pink** gradient theme and built exclusively in **DEMO MODE** (no real payments, withdrawals, OTP SMS, WebRTC calling, or live messaging servers).

> **Note:** All referral features (screens, buttons, links, promo/referral codes, and bonus types) have been completely removed.

## Included Screens

1. **Login Screen** (`lib/screens/login_screen.dart`): Demo phone + simulated OTP flow with quick role switcher (User, Host, Admin).
2. **Home / Discover Screen** (`lib/screens/home_screen.dart`): Purple-pink hero banner, search bar, topic/language filters, verified host cards, and direct Audio Call, Video Call, and Chat actions.
3. **Audio Call Screen** (`lib/screens/audio_call_screen.dart`): Immersive deep plum/pink gradient call UI with pulsing animation, live timer, simulated per-minute wallet deduction, mute/speaker/keypad controls, and post-call summary.
4. **Video Call Screen** (`lib/screens/video_call_screen.dart`): Simulated HD video viewport, toggleable PiP self-camera preview, beauty glow filter, virtual demo gifts, and live billing meter.
5. **Chats & Chat Thread** (`lib/screens/chats_list_screen.dart`, `lib/screens/chat_screen.dart`): Recent conversations list, gradient chat bubbles, typing indicator, virtual gifts, and simulated host replies.
6. **Wallet Screen** (`lib/screens/wallet_screen.dart`): Simulated Demo Coin/INR balance, instant demo top-up packs, demo payout request form, and filterable transaction history.
7. **Profile Screen** (`lib/screens/profile_screen.dart`): Editable demo profile, preferences, quick access to Admin Dashboard, and demo data reset.
8. **Admin Dashboard** (`lib/screens/admin_dashboard_screen.dart`): Platform KPIs, host approval/verification/rate management, moderation reports queue, demo payout approvals, and platform settings.

## Build APK Locally or via Codemagic

### Local Build
```bash
flutter pub get
flutter analyze
flutter build apk --release
```
The release APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

### GitHub + Codemagic
1. Push this entire directory (`lib/`, `android/`, `assets/`, `pubspec.yaml`, `codemagic.yaml`, etc.) to your GitHub repository.
2. Connect the repository in **Codemagic**.
3. Run the `dilse-baat-android-apk` workflow defined in `codemagic.yaml`.
4. Download the generated `.apk` from the Codemagic build artifacts.
