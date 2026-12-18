import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// Metadata describing a newer TITI release published on GitHub Releases.
class AppUpdateInfo {
  /// Creates an [AppUpdateInfo].
  const AppUpdateInfo({
    required this.latestVersion,
    required this.releaseNotes,
    required this.releaseUrl,
    this.androidApkUrl,
    this.windowsZipUrl,
  });

  /// Semantic version string without leading `v` (e.g. `"1.3.0"`).
  final String latestVersion;

  /// Human-readable release notes shown inside the update dialog.
  final String releaseNotes;

  /// Browser URL for the GitHub release page.
  final String releaseUrl;

  /// Direct download URL for `TITI-Android.apk`, if attached.
  final String? androidApkUrl;

  /// Direct download URL for `TITI-Windows.zip`, if attached.
  final String? windowsZipUrl;
}

/// Checks GitHub Releases for newer app versions while staying safe offline.
class AppUpdateService {
  /// Creates an [AppUpdateService].
  AppUpdateService({
    this.currentVersion = appCurrentVersion,
    this.repositorySlug = 'jhomac2/estudia-con-titi',
  });

  /// Embedded version matching `pubspec.yaml`.
  static const String appCurrentVersion = '1.2.0';

  static const MethodChannel _platformChannel =
      MethodChannel('com.estudiacontiti.app/launcher');

  /// Currently running app version.
  final String currentVersion;

  /// GitHub `owner/repo` slug hosting releases.
  final String repositorySlug;

  /// Returns `true` when [remote] is strictly newer than [local] (`x.y.z`).
  static bool isNewerVersion(String remote, String local) {
    final r = _parseVersion(remote);
    final l = _parseVersion(local);
    for (var i = 0; i < 3; i++) {
      if (r[i] > l[i]) return true;
      if (r[i] < l[i]) return false;
    }
    return false;
  }

  static List<int> _parseVersion(String raw) {
    final clean = raw.trim().replaceFirst(RegExp(r'^[vV]'), '').split('+').first;
    final parts = clean.split('.');
    return List<int>.generate(
      3,
      (i) => i < parts.length ? (int.tryParse(parts[i]) ?? 0) : 0,
    );
  }

  /// Queries GitHub Releases API; returns `null` when offline or up to date.
  Future<AppUpdateInfo?> checkForUpdate() async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
      final uri = Uri.parse(
        'https://api.github.com/repos/$repositorySlug/releases/latest',
      );
      final request = await client.getUrl(uri).timeout(
            const Duration(seconds: 6),
          );
      request.headers.set(HttpHeaders.userAgentHeader, 'EstudiaConTITI-App');
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );

      final response = await request.close().timeout(
            const Duration(seconds: 6),
          );
      if (response.statusCode != 200) return null;

      final body = await utf8.decodeStream(response);
      final json = jsonDecode(body) as Map<String, dynamic>;
      final tagName = (json['tag_name'] as String?) ?? '';
      if (!isNewerVersion(tagName, currentVersion)) return null;

      String? apkUrl;
      String? winUrl;
      final assets = (json['assets'] as List<dynamic>?) ?? const [];
      for (final asset in assets) {
        if (asset is! Map<String, dynamic>) continue;
        final name = ((asset['name'] as String?) ?? '').toLowerCase();
        final url = asset['browser_download_url'] as String?;
        if (name.endsWith('.apk')) apkUrl = url;
        if (name.contains('windows') && name.endsWith('.zip')) winUrl = url;
      }

      final notes = ((json['body'] as String?) ?? '').trim();
      return AppUpdateInfo(
        latestVersion: tagName.replaceFirst(RegExp(r'^[vV]'), ''),
        releaseNotes: notes.isEmpty
            ? 'Incluye nuevas lecciones, mejoras de diseño y correcciones.'
            : notes,
        releaseUrl: (json['html_url'] as String?) ??
            'https://github.com/$repositorySlug/releases/latest',
        androidApkUrl: apkUrl,
        windowsZipUrl: winUrl,
      );
    } catch (_) {
      // Offline mode or network timeout — silently continue using local app.
      return null;
    } finally {
      client?.close(force: true);
    }
  }

  /// Launches an external browser/installer URL on Android or Windows.
  Future<bool> openExternalUrl(String url) async {
    try {
      if (Platform.isWindows) {
        await Process.start('cmd', ['/c', 'start', '', url]);
        return true;
      }
      if (Platform.isAndroid) {
        final ok = await _platformChannel.invokeMethod<bool>(
          'openUrl',
          {'url': url},
        );
        return ok ?? false;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  /// Downloads `TITI-Windows.zip` and swaps binaries cleanly preserving user data.
  Future<bool> downloadAndInstallWindowsUpdate(
    AppUpdateInfo info, {
    void Function(double progress)? onProgress,
  }) async {
    if (!Platform.isWindows || info.windowsZipUrl == null) return false;
    HttpClient? client;
    try {
      final tempDir = Directory.systemTemp.createTempSync('titi_update_');
      final zipFile = File('${tempDir.path}\\TITI-Windows.zip');

      client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
      final req = await client.getUrl(Uri.parse(info.windowsZipUrl!));
      req.headers.set(HttpHeaders.userAgentHeader, 'EstudiaConTITI-App');
      final res = await req.close();
      if (res.statusCode != 200) return false;

      final total = res.contentLength;
      var received = 0;
      final sink = zipFile.openWrite();
      await for (final chunk in res) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0 && onProgress != null) {
          onProgress(received / total);
        }
      }
      await sink.close();

      final exePath = Platform.resolvedExecutable;
      final appDir = File(exePath).parent.path;
      final currentPid = pid;
      final scriptFile = File('${tempDir.path}\\apply_update.ps1');
      final script = '''
\$ErrorActionPreference = 'Stop'
Start-Sleep -Milliseconds 800
while (Get-Process -Id $currentPid -ErrorAction SilentlyContinue) { Start-Sleep -Milliseconds 300 }
\$stage = '${tempDir.path}\\stage'
if (Test-Path \$stage) { Remove-Item -Recurse -Force \$stage }
Expand-Archive -Path '${zipFile.path}' -DestinationPath \$stage -Force
\$exe = Get-ChildItem -Path \$stage -Recurse -Filter 'app_titi.exe' | Select-Object -First 1
\$srcDir = if (\$exe) { \$exe.DirectoryName } else { \$stage }
Copy-Item -Path "\$srcDir\\*" -Destination '$appDir' -Recurse -Force
Start-Process -FilePath '$exePath'
Start-Sleep -Seconds 2
Remove-Item -Recurse -Force '${tempDir.path}' -ErrorAction SilentlyContinue
''';
      await scriptFile.writeAsString(script);
      await Process.start(
        'powershell.exe',
        [
          '-NoProfile',
          '-ExecutionPolicy',
          'Bypass',
          '-WindowStyle',
          'Hidden',
          '-File',
          scriptFile.path,
        ],
        mode: ProcessStartMode.detached,
      );
      exit(0);
    } catch (_) {
      return false;
    } finally {
      client?.close(force: true);
    }
  }
}
