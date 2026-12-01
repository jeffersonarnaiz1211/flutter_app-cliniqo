// Run once, after `flutter create`:
//   dart run tool/configure_android.dart
//
// Adds the internet permission (needed in release builds), sets the app name,
// turns off cloud backup of the saved sign-in, and installs the Cliniqo icon.
// Safe to run more than once.
import 'dart:io';

void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml');
  if (!manifest.existsSync()) {
    stderr.writeln(
      'Android folder not found. Run this first, from the app folder:\n'
      '  flutter create --platforms=android,ios --org com.cliniqo '
      '--project-name cliniqo .',
    );
    exitCode = 1;
    return;
  }

  var xml = manifest.readAsStringSync();
  const internet = 'android.permission.INTERNET';
  if (!xml.contains(internet)) {
    xml = xml.replaceFirst(
      '<application',
      '<uses-permission android:name="$internet"/>\n    <application',
    );
  }
  xml = xml.replaceFirst(
    RegExp('android:label="[^"]*"'),
    'android:label="Cliniqo"',
  );
  if (!xml.contains('android:allowBackup')) {
    xml = xml.replaceFirst(
      '<application',
      '<application\n        android:allowBackup="false"',
    );
  }
  manifest.writeAsStringSync(xml);

  for (final density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
    final target = Directory('android/app/src/main/res/mipmap-$density')
      ..createSync(recursive: true);
    File(
      'assets/launcher/ic_launcher_$density.png',
    ).copySync('${target.path}/ic_launcher.png');
  }
  stdout.writeln('Android project configured for Cliniqo.');
}
