# Mini Strike (Godot 4.3+)

Offline 3D first-person shooter for Android. Touch controls: left side = move joystick,
right side = look, red circle = fire, white circle = reload.
Desktop test: WASD + Space, mouse drag to look (emulated touch), click red circle to fire.

## Run
1. Install Godot 4.3+ (standard version) from godotengine.org.
2. Project Manager > Import > select project.godot > Run (F5).

## Export APK / AAB
1. Install Android Studio (for Android SDK + JDK 17) and run it once.
2. Godot: Editor > Editor Settings > Export > Android: set the SDK path and JDK path.
3. Editor > Manage Export Templates > Download.
4. Project > Install Android Build Template.
5. Project > Export > Add > Android.
   - APK: untick "Use Gradle Build", export as .apk (debug keystore is fine for testing).
   - AAB: tick "Use Gradle Build", set Export Format to "Export AAB", add your release keystore.

## No install needed: build in the cloud with GitHub
1. Make a free account at github.com and create a new repository (any name).
2. Upload everything in this folder, including the hidden .github folder
   (if it is missed: Add file > Create new file, name it .github/workflows/build.yml and paste the contents).
3. Open the Actions tab > "Build Android" > Run workflow. Wait about 5-10 minutes.
4. Open the finished run and download the "MiniStrike-android" artifact: it holds MiniStrike.apk and MiniStrike.aab.
5. Copy the APK to your phone and install it (allow "install unknown apps").
Note: the AAB is signed with a throwaway key. For the Play Store, replace it with your own release keystore.
