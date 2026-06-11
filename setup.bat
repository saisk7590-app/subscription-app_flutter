@echo off
echo =========================================
echo  Subscription Analytics - Flutter Setup
echo =========================================
echo.
echo Step 1: Creating platform support...
flutter create --platforms=android,web,windows .

echo.
echo Step 2: Installing packages...
flutter pub get

echo.
echo Done! Run the app with:
echo   flutter run -d chrome      (browser)
echo   flutter run -d windows     (Windows desktop)
echo   flutter run                (Android emulator)
echo.
pause
