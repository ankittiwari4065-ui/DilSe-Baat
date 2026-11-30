DilSe Baat — Flutter Android App

A Flutter Android demo application with a rich purple and pink gradient theme.

Demo Mode: This app currently uses simulated features. Real OTP SMS, payments, withdrawals, audio/video calling, and live messaging servers are not connected.

Referral and ₹25 Bonus: The referral system and all related bonus features have been removed from the app.

Included Screens

1. Login Screen ("lib/screens/login_screen.dart"): Demo phone login with simulated OTP and role selection (User, Host, Admin).
2. Home / Discover Screen ("lib/screens/home_screen.dart"): Host discovery, search, topic and language filters, and Audio Call, Video Call, and Chat actions.
3. Audio Call Screen ("lib/screens/audio_call_screen.dart"): Demo audio-call interface, timer, simulated wallet deduction, and call summary.
4. Video Call Screen ("lib/screens/video_call_screen.dart"): Simulated video-call interface, controls, demo gifts, and billing meter.
5. Chats & Chat Thread ("lib/screens/chats_list_screen.dart", "lib/screens/chat_screen.dart"): Conversation list, chat bubbles, simulated replies, and virtual gifts.
6. Wallet Screen ("lib/screens/wallet_screen.dart"): Demo wallet balance, simulated top-ups, demo payout request, and transaction history.
7. Profile Screen ("lib/screens/profile_screen.dart"): Editable demo profile, settings, Admin Dashboard access, and demo data reset.
8. Admin Dashboard ("lib/screens/admin_dashboard_screen.dart"): Demo host management, moderation reports, payout approvals, and platform settings.

Build APK Locally

Run these commands:

flutter pub get
flutter analyze
flutter build apk --release

The release APK will be generated at:

"build/app/outputs/flutter-apk/app-release.apk"

Build APK Using GitHub and Codemagic

1. Push the complete Flutter project to your GitHub repository.
2. Connect the repository to Codemagic.
3. Select the "dilse-baat-android-apk" workflow.
4. Start the build.
5. Download the generated APK from the build artifacts.
