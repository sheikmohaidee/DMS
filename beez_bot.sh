#!/bin/bash

# --- Configuration Defaults ---
BUILD_TYPE="apk"
CONFIG="$1"
# ------------------------------

# Backup pubspec.yaml before modifying
cp pubspec.yaml pubspec.yaml.bak

APP_NAME=$(grep '^name:' pubspec.yaml | awk '{print $2}')

echo "Preparing build for $APP_NAME app..."

BUILD_NAME=$(date +%Y.%m.%d)
CURRENT_VERSION_LINE=$(grep '^version:' pubspec.yaml)
CURRENT_BUILD_NUMBER=$(echo $CURRENT_VERSION_LINE | grep -o '+[0-9]*' | tr -d '+')
if [ -z "$CURRENT_BUILD_NUMBER" ]; then
  CURRENT_BUILD_NUMBER=0
fi
BUILD_NUMBER=$((CURRENT_BUILD_NUMBER + 1))

perl -i -pe "s/^version: .*/version: $BUILD_NAME+$BUILD_NUMBER/" pubspec.yaml

echo "--- Version Update ---"
echo "Build Name: $BUILD_NAME"
echo "Build Number: $BUILD_NUMBER"
grep '^version:' pubspec.yaml
echo "----------------------"

export FLUTTER_ENV="$CONFIG"

echo "Cleaning Flutter project..."
flutter clean

echo "Building APK for $CONFIG environment..."
flutter --version
flutter build apk \
  --build-name=$BUILD_NAME \
  --build-number=$BUILD_NUMBER \
  --split-per-abi \
  --obfuscate \
  --split-debug-info=./debug_info \
  --dart-define=ENV=$CONFIG \
  --release

echo "Flutter build completed."

# Check build status (if flutter build failed)
if [ $? -ne 0 ]; then
  echo "Build failed. Restoring pubspec.yaml and aborting."
  mv pubspec.yaml.bak pubspec.yaml
  exit 1
fi

# Rename arm64 APK
ARM64_APK="build/app/outputs/flutter-apk/app-arm64-v8a-release.apk"
if [ -f "$ARM64_APK" ]; then
  NEW_NAME="build/${APP_NAME}_${CONFIG}_$BUILD_NAME.apk"
  mv "$ARM64_APK" "$NEW_NAME"
  echo "Renamed $ARM64_APK to $NEW_NAME"
else
  echo "APK $ARM64_APK not found!"
fi

# # Upload to Google Drive
# echo "Uploading APK to Google Drive..."
# GOOGLE_DRIVE_APK="$NEW_NAME"
# gdrive upload --file "$GOOGLE_DRIVE_APK" --parent "1pL7aQ9UQHj0xq6jvqj8qZjPQnN" --title "${APP_NAME} ${CONFIG} ${BUILD_NAME}"

# Remove duplicate and unused files
find . -type f -name "*.bak" -delete
find . -type f -name "debug_info*" -delete

# Push to Git
VERSION_LINE=$(grep '^version:' pubspec.yaml)
VERSION=$(echo $VERSION_LINE | awk '{print $2}')
BRANCH_NAME="build-${VERSION//+/-}"
echo -e "--------------------------------------------\n"
echo "Committing version update and pushing branch: $BRANCH_NAME"
git add pubspec.yaml
git commit -m "Update version to $VERSION"
git checkout -b "$BRANCH_NAME"
git push -u origin "$BRANCH_NAME"
echo "Build and push complete."
echo "Opening PR to merge branch: $BRANCH_NAME"
gh pr create --title "Merge version $VERSION" --body "Merging version $VERSION" --base main --head $BRANCH_NAME
echo "PR created successfully."
