#!/bin/sh
# Butuh: aapt, dalvik-exchange, zipalign, apksigner, JDK 17, android.jar
# Pakai: KEYSTORE=file.jks PASS=password ./build.sh
set -e
JAR=${ANDROID_JAR:-/usr/lib/android-sdk/platforms/android-23/android.jar}
rm -rf out && mkdir -p out/classes out/assets out/res/drawable
cp index.html out/assets/ && cp icon.xml out/res/drawable/
javac -source 8 -target 8 -bootclasspath "$JAR" -d out/classes MainActivity.java
dalvik-exchange --dex --min-sdk-version=24 --output=out/classes.dex out/classes
aapt package -f -0 arsc -M AndroidManifest.xml -S out/res -A out/assets -I "$JAR" -F out/app.apk
(cd out && aapt add app.apk classes.dex >/dev/null)
zipalign -f -p 4 out/app.apk out/aligned.apk
apksigner sign --ks "$KEYSTORE" --ks-pass "pass:$PASS" --out out/JurnalPKL.apk out/aligned.apk
