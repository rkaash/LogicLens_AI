@echo off
echo ====================================================
echo Starting LogicLens AI Backend Server on Port 5000...
echo ====================================================
start cmd /k "cd backend && npm run dev"

echo.
echo ====================================================
echo Starting LogicLens AI Flutter Web App on Chrome...
echo ====================================================
flutter run -d chrome
