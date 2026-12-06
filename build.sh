set -e
rm -rf android www package.json package-lock.json capacitor.config.json
mkdir -p www
echo "<h1>LogiTrack Maps</h1>" > www/index.html
​cat << 'EOF' > package.json
{
"name": "logitrack-maps",
"version": "1.0.0",
"private": true,
"dependencies": {
"@capacitor-community/background-geolocation": "1.2.26",
"@capacitor/android": "5.7.8",
"@capacitor/cli": "5.7.8",
"@capacitor/core": "5.7.8"
}
}
EOF
​cat << 'EOF' > capacitor.config.json
{
"appId": "com.trsbdg.logitrack",
"appName": "LogiTrack Maps",
"webDir": "www",
"server": {
"url": "https://trsbdg-ct.rf.gd/",
"cleartext": true
},
"android": {
"useLegacyBridge": true
},
"plugins": {
"BackgroundGeolocation": {
"requestPermissions": true
}
}
}
EOF
​npm install --no-audit --no-fund
npx cap add android
​node << 'EOF'
const fs = require('fs');
const manifestPath = 'android/app/src/main/AndroidManifest.xml';
let xml = fs.readFileSync(manifestPath, 'utf8');
const perms = [
'android.permission.ACCESS_FINE_LOCATION',
'android.permission.ACCESS_COARSE_LOCATION',
'android.permission.ACCESS_BACKGROUND_LOCATION',
'android.permission.FOREGROUND_SERVICE',
'android.permission.FOREGROUND_SERVICE_LOCATION'
].map(p => <uses-permission android:name="${p}" />).join('\n');
xml = xml.replace('<application', perms + '\n<application');
fs.writeFileSync(manifestPath, xml, 'utf8');
EOF
​npx cap sync android
cd android
chmod +x gradlew
./gradlew assembleDebug
