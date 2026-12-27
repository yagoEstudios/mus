#!/usr/bin/env bash
# Genera ../mus.apk a partir de ../index.html (sin Gradle). Uso: bash android/build.sh
set -euo pipefail
cd "$(dirname "$0")"
SDK="$(cygpath -m "$LOCALAPPDATA")/Android/Sdk"
BT="$SDK/build-tools/36.0.0"; JAR="$SDK/platforms/android-36/android.jar"
KEY="$(cygpath -m "$USERPROFILE")/.android/debug.keystore"
rm -rf build; mkdir -p build/{assets,gen,classes}
cp ../index.html build/assets/
"$BT/aapt2" compile --dir res -o build/res.zip
"$BT/aapt2" link -o build/base.apk -I "$JAR" --manifest AndroidManifest.xml -A build/assets --java build/gen build/res.zip
javac -nowarn --release 11 -encoding UTF-8 -cp "$JAR" -d build/classes $(find src build/gen -name '*.java')
java -cp "$BT/lib/d8.jar" com.android.tools.r8.D8 --release --min-api 26 --lib "$JAR" --output build $(find build/classes -name '*.class')
(cd build && python -c "import zipfile;zipfile.ZipFile('base.apk','a',zipfile.ZIP_DEFLATED).write('classes.dex')")
"$BT/zipalign" -f 4 build/base.apk build/aligned.apk
java -jar "$BT/lib/apksigner.jar" sign --ks "$KEY" --ks-pass pass:android --out ../mus.apk build/aligned.apk
rm -f ../mus.apk.idsig
java -jar "$BT/lib/apksigner.jar" verify ../mus.apk
ls -l ../mus.apk
