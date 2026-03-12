```sh
brew install openjdk@17

mkdir -p $HOME/Android/sdk
cd $HOME/Android

curl -o commandlinetools.zip https://dl.google.com/android/repository/commandlinetools-mac-11076708_latest.zip

unzip commandlinetools.zip

mkdir -p sdk/cmdline-tools/latest
mv cmdline-tools/* sdk/cmdline-tools/latest

sdkmanager "platform-tools"
sdkmanager "platforms;android-36"
sdkmanager "build-tools;36.0.0"
sdkmanager "emulator"
sdkmanager "system-images;android-36;google_apis;arm64-v8a"

flutter doctor --android-licenses
```

In your shell (zshrc)
```sh
export ANDROID_HOME=$HOME/Android/sdk
export ANDROID_SDK_ROOT=$ANDROID_HOME
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"
```

Use the emulator
```sh
avdmanager create avd -n Pixel_7 -k "system-images;android-34;google_apis;arm64-v8a"
emulator -avd Pixel_7
```
