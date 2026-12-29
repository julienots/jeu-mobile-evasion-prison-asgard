#!/bin/bash
# apk.sh : exporte et vérifie l'APK signé
cd "$(dirname "$0")/.."; R=$(cd .. && pwd); CLE=${CLE:-$R/cle}; [ -f "$CLE/LISEZMOI-cle.txt" ] || { echo "clé absente : CLE=dossier bash tools/apk.sh"; exit 1; }; P=$(grep motdepasse $CLE/LISEZMOI-cle.txt | cut -d= -f2)
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=$CLE/hiver.keystore GODOT_ANDROID_KEYSTORE_RELEASE_USER=hiver GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=$P
godot --headless --export-release Android $R/MillioniemeHiver.apk > /tmp/apk.log 2>&1; grep -E "ERROR|WARN" -A2 /tmp/apk.log | grep -v leaked | head -20
B=/opt/tk/sdk/build-tools/35.0.0; ls -la $R/MillioniemeHiver.apk; $B/apksigner verify --verbose $R/MillioniemeHiver.apk | head -5; $B/aapt2 dump badging $R/MillioniemeHiver.apk | grep -E "package|sdk|target|label|permission|native|screen" | head; $B/zipalign -c -P 16 4 $R/MillioniemeHiver.apk && echo "aligné 16 Ko"
