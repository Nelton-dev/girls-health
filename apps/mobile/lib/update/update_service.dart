import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/navigator.dart';
import '../onboarding/onboarding_logic.dart';

/// Updater simples baseado em GitHub Releases públicas.
///
/// - Consulta a release mais recente e compara a versão com a instalada.
/// - Descarrega o APK da ABI correta e valida o SHA-256 publicado.
/// - Abre o instalador Android via canal nativo (FileProvider).
class UpdateService {
  UpdateService._();

  static const _owner = 'Nelton-dev';
  static const _repo = 'girls-health-releases';
  static const _assetPrefix = 'girls-health';
  static const _lastCheckKey = 'update_last_check_ms';
  static const _channel = MethodChannel('mz.girlshealth/updater');

  /// Agenda uma verificação silenciosa 5 s após o arranque (1x/dia).
  static void scheduleAutoCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        Future<void>.delayed(const Duration(seconds: 5), () async {
          final context = rootNavigatorKey.currentContext;
          if (context == null || !context.mounted) return;
          try {
            await _check(context, manual: false);
          } catch (_) {
            // Verificação automática nunca incomoda a utilizadora.
          }
        }),
      );
    });
  }

  /// Verificação pedida no Perfil; comunica sempre o resultado.
  static Future<void> checkManually(BuildContext context) =>
      _check(context, manual: true);

  static Future<void> _check(BuildContext context, {required bool manual}) async {
    final prefs = await SharedPreferences.getInstance();

    if (!manual) {
      final completed =
          prefs.getBool(ProfileKeys.onboardingCompleted) ?? false;
      if (!completed) return;
      final last = prefs.getInt(_lastCheckKey) ?? 0;
      final elapsed = DateTime.now().millisecondsSinceEpoch - last;
      if (elapsed < const Duration(hours: 24).inMilliseconds) return;
      await prefs.setInt(_lastCheckKey, DateTime.now().millisecondsSinceEpoch);
    }

    UpdateInfo? info;
    try {
      info = await _fetchLatest();
    } catch (_) {
      if (manual && context.mounted) {
        _snack(context, 'Não foi possível verificar atualizações. Tenta mais tarde.');
      }
      return;
    }

    final current = await _currentVersion();
    if (current == null) return;

    if (info == null || !isNewerVersion(info.version, current)) {
      if (manual && context.mounted) {
        _snack(context, 'Já tens a versão mais recente.');
      }
      return;
    }

    if (!context.mounted) return;
    await _promptUpdate(context, info);
  }

  static Future<void> _promptUpdate(
      BuildContext context, UpdateInfo info) async {
    final wantsUpdate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Atualização disponível'),
        content: Text(
          'Há uma versão nova do Girls Health (${info.version}). '
          'A transferência é feita agora e depois abres o instalador.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Agora não'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Atualizar'),
          ),
        ],
      ),
    );
    if (wantsUpdate != true || !context.mounted) return;

    final file = await showDialog<File>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DownloadDialog(info: info),
    );
    if (file == null || !context.mounted) return;

    String result;
    try {
      result = await _channel.invokeMethod<String>(
            'install',
            <String, dynamic>{'path': file.path},
          ) ??
          'unknown';
    } on PlatformException {
      if (context.mounted) {
        _snack(context, 'Não foi possível abrir o instalador.');
      }
      return;
    }

    if (!context.mounted) return;
    if (result == 'permission_required') {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Autoriza a instalação'),
          content: const Text(
            'O Android pediu autorização para instalar apps desconhecidas. '
            'Ativa a opção para o Girls Health e volta a tocar em Atualizar.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Entendi'),
            ),
          ],
        ),
      );
      return;
    }

    if (result != 'started') {
      _snack(context, 'Não foi possível abrir o instalador.');
    }
  }

  static Future<ParsedVersion?> _currentVersion() async {
    final name = await _channel.invokeMethod<String>('versionName') ?? '';
    final code = await _channel.invokeMethod<int>('versionCode') ?? 0;
    // Builds split-per-abi somam 1000*índice ao versionCode; o build base
    // é o resto da divisão por 1000.
    return parseVersion('$name+${code % 1000}');
  }

  static Future<UpdateInfo?> _fetchLatest() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final request = await client.getUrl(
        Uri.parse('https://api.github.com/repos/$_owner/$_repo/releases/latest'),
      );
      request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      request.headers.set(HttpHeaders.userAgentHeader, 'GirlsHealth-Updater');
      final response = await request.close();

      if (response.statusCode == HttpStatus.notFound) return null;
      if (response.statusCode != HttpStatus.ok) {
        throw UpdateException('Servidor respondeu ${response.statusCode}.');
      }

      final body = await utf8.decoder.bind(response).join();
      final release = jsonDecode(body) as Map<String, dynamic>;
      final version = parseVersion(release['tag_name'] as String? ?? '');
      if (version == null) return null;

      final abi = await _channel.invokeMethod<String>('abi') ?? '';
      final assetName = '$_assetPrefix-$abi.apk';
      final assets = (release['assets'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();

      Map<String, dynamic>? apkAsset;
      Map<String, dynamic>? shaAsset;
      for (final asset in assets) {
        if (asset['name'] == assetName) apkAsset = asset;
        if (asset['name'] == '$assetName.sha256') shaAsset = asset;
      }
      if (apkAsset == null) return null;

      final apkUrl = apkAsset['browser_download_url'] as String?;
      if (apkUrl == null || apkUrl.isEmpty) return null;

      String? sha256;
      final shaUrl = shaAsset?['browser_download_url'] as String?;
      if (shaUrl != null && shaUrl.isNotEmpty) {
        final text = await _downloadText(client, shaUrl);
        sha256 = text.split(RegExp(r'\s+')).first.toLowerCase();
      }

      return UpdateInfo(
        version: version,
        abi: abi,
        apkUrl: apkUrl,
        sha256: sha256,
        sizeBytes: (apkAsset['size'] as num?)?.toInt() ?? 0,
      );
    } finally {
      client.close(force: true);
    }
  }

  static Future<String> _downloadText(HttpClient client, String url) async {
    final request = await client.getUrl(Uri.parse(url));
    request.headers.set(HttpHeaders.userAgentHeader, 'GirlsHealth-Updater');
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      throw UpdateException('Checksum indisponível (${response.statusCode}).');
    }
    return utf8.decoder.bind(response).join();
  }

  static void _snack(BuildContext context, String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Versão semântica + build (`1.0.2+3` ou `v1.0.2+3`).
class ParsedVersion implements Comparable<ParsedVersion> {
  const ParsedVersion(this.major, this.minor, this.patch, this.build);

  final int major;
  final int minor;
  final int patch;
  final int build;

  String get versionName => '$major.$minor.$patch';

  @override
  String toString() => build > 0 ? '$versionName+$build' : versionName;

  @override
  int compareTo(ParsedVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    if (patch != other.patch) return patch.compareTo(other.patch);
    return build.compareTo(other.build);
  }
}

ParsedVersion? parseVersion(String raw) {
  final match = RegExp(r'(\d+)\.(\d+)\.(\d+)(?:\+(\d+))?').firstMatch(raw);
  if (match == null) return null;
  return ParsedVersion(
    int.parse(match.group(1)!),
    int.parse(match.group(2)!),
    int.parse(match.group(3)!),
    int.tryParse(match.group(4) ?? '') ?? 0,
  );
}

bool isNewerVersion(ParsedVersion remote, ParsedVersion current) =>
    remote.compareTo(current) > 0;

class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.abi,
    required this.apkUrl,
    required this.sizeBytes,
    this.sha256,
  });

  final ParsedVersion version;
  final String abi;
  final String apkUrl;
  final int sizeBytes;
  final String? sha256;
}

class UpdateException implements Exception {
  const UpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _DownloadDialog extends StatefulWidget {
  const _DownloadDialog({required this.info});

  final UpdateInfo info;

  @override
  State<_DownloadDialog> createState() => _DownloadDialogState();
}

class _DownloadDialogState extends State<_DownloadDialog> {
  double? _progress;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    try {
      final file = await _download(widget.info, (value) {
        if (mounted) setState(() => _progress = value);
      });
      if (mounted) Navigator.of(context).pop(file);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is UpdateException
            ? error.message
            : 'A transferência falhou. Verifica a ligação.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return AlertDialog(
      title: Text(error == null ? 'A transferir atualização' : 'Transferência falhou'),
      content: error != null
          ? Text(error)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(value: _progress),
                const SizedBox(height: 14),
                Text(
                  _progress == null
                      ? 'A preparar...'
                      : '${(_progress! * 100).round()}%',
                  style: const TextStyle(fontFamily: 'PlusJakartaSans'),
                ),
                const SizedBox(height: 6),
                Text(
                  'Versão ${widget.info.version}',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                  ),
                ),
              ],
            ),
      actions: error == null
          ? null
          : [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Fechar'),
              ),
            ],
    );
  }
}

Future<File> _download(
  UpdateInfo info,
  ValueChanged<double> onProgress,
) async {
  final temp = await getTemporaryDirectory();
  final dir = Directory('${temp.path}/updates');
  await dir.create(recursive: true);
  final file = File('${dir.path}/girls-health-${info.version.versionName}.apk');
  if (await file.exists()) await file.delete();

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  IOSink? sink;
  try {
    final request = await client.getUrl(Uri.parse(info.apkUrl));
    request.headers.set(HttpHeaders.userAgentHeader, 'GirlsHealth-Updater');
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      throw UpdateException('Download falhou (${response.statusCode}).');
    }

    final total = response.contentLength > 0
        ? response.contentLength
        : info.sizeBytes;
    final digestSink = _DigestSink();
    final digestInput = sha256.startChunkedConversion(digestSink);

    sink = file.openWrite();
    var received = 0;
    await for (final chunk in response) {
      sink.add(chunk);
      digestInput.add(chunk);
      received += chunk.length;
      if (total > 0) onProgress(received / total);
    }
    await sink.flush();
    await sink.close();
    sink = null;
    digestInput.close();

    final expected = info.sha256;
    if (expected != null &&
        expected.isNotEmpty &&
        digestSink.value.toString() != expected) {
      await file.delete();
      throw const UpdateException('O ficheiro transferido está corrompido.');
    }
    return file;
  } finally {
    await sink?.close();
    client.close(force: true);
  }
}

class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
