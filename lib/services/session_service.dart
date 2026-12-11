import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

/// Persists authentication cookies and session state across app restarts/kills
/// so users stay permanently logged in on both Android and iOS.
class SessionService {
  SessionService._();

  static final SessionService instance = SessionService._();

  static const String _cookiesStorageKey = 'hb_persisted_cookies_v1';
  static const String _lastUrlStorageKey = 'hb_last_url_v1';

  final CookieManager _cookieManager = CookieManager.instance();

  /// Restores saved cookies into the native WebView cookie jar before initial load.
  Future<void> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(_cookiesStorageKey);
      if (rawJson == null || rawJson.isEmpty) return;

      final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final fallbackExpiryMs =
          DateTime.now().add(const Duration(days: 365)).millisecondsSinceEpoch;

      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;
        final name = item['name'] as String?;
        final value = item['value'] as String?;
        if (name == null || value == null) continue;

        final int? storedExpiry = item['expiresDate'] as int?;
        // Skip cookies that are already explicitly expired.
        if (storedExpiry != null && storedExpiry > 0 && storedExpiry < nowMs) {
          continue;
        }

        // Upgrade volatile session cookies (null expiry) to 365 days so login
        // survives full OS process termination.
        final int effectiveExpiry =
            (storedExpiry != null && storedExpiry > nowMs)
                ? storedExpiry
                : fallbackExpiryMs;

        final String domain =
            (item['domain'] as String?) ?? AppConfig.primaryHost;
        final String path = (item['path'] as String?) ?? '/';
        final bool isSecure = (item['isSecure'] as bool?) ?? true;
        final bool isHttpOnly = (item['isHttpOnly'] as bool?) ?? false;
        final WebUri cookieUrl = WebUri(
          'https://${domain.startsWith('.') ? domain.substring(1) : domain}',
        );

        await _cookieManager.setCookie(
          url: cookieUrl,
          name: name,
          value: value,
          domain: domain,
          path: path,
          expiresDate: effectiveExpiry,
          isSecure: isSecure,
          isHttpOnly: isHttpOnly,
          sameSite: _parseSameSite(item['sameSite'] as String?),
        );
      }
    } catch (e) {
      debugPrint('SessionService.restoreSession error: $e');
    }
  }

  /// Reads all cookies for the current/primary domain and backs them up cleanly.
  Future<void> persistSession({WebUri? currentUrl}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final targets = <WebUri>{
        WebUri(AppConfig.baseUrl),
        if (currentUrl != null &&
            currentUrl.host.contains(AppConfig.primaryHost))
          WebUri('${currentUrl.scheme}://${currentUrl.host}'),
      };

      final Map<String, Map<String, dynamic>> merged = {};
      final longExpiryMs =
          DateTime.now().add(const Duration(days: 365)).millisecondsSinceEpoch;

      for (final target in targets) {
        final cookies = await _cookieManager.getCookies(url: target);
        for (final cookie in cookies) {
          final key = '${cookie.domain ?? AppConfig.primaryHost}|${cookie.name}';
          final int? existingExpiry = cookie.expiresDate;
          // Ensure session cookies get persisted with a long expiry in CookieManager too.
          if (existingExpiry == null || existingExpiry <= 0) {
            await _cookieManager.setCookie(
              url: target,
              name: cookie.name,
              value: cookie.value?.toString() ?? '',
              domain: cookie.domain,
              path: cookie.path ?? '/',
              expiresDate: longExpiryMs,
              isSecure: cookie.isSecure ?? target.scheme == 'https',
              isHttpOnly: cookie.isHttpOnly ?? false,
              sameSite: cookie.sameSite,
            );
          }

          merged[key] = <String, dynamic>{
            'name': cookie.name,
            'value': cookie.value?.toString() ?? '',
            'domain': cookie.domain ?? AppConfig.primaryHost,
            'path': cookie.path ?? '/',
            'expiresDate': existingExpiry ?? longExpiryMs,
            'isSecure': cookie.isSecure ?? true,
            'isHttpOnly': cookie.isHttpOnly ?? false,
            'sameSite': cookie.sameSite?.toNativeValue(),
          };
        }
      }

      if (merged.isNotEmpty) {
        await prefs.setString(
          _cookiesStorageKey,
          jsonEncode(merged.values.toList()),
        );
      }

      if (currentUrl != null &&
          currentUrl.scheme.startsWith('http') &&
          currentUrl.host.contains(AppConfig.primaryHost)) {
        await prefs.setString(_lastUrlStorageKey, currentUrl.toString());
      }
    } catch (e) {
      debugPrint('SessionService.persistSession error: $e');
    }
  }

  Future<String> getInitialUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_lastUrlStorageKey);
      if (saved != null &&
          saved.startsWith('https://') &&
          saved.contains(AppConfig.primaryHost)) {
        return saved;
      }
    } catch (_) {}
    return AppConfig.baseUrl;
  }

  HTTPCookieSameSitePolicy? _parseSameSite(String? value) {
    if (value == null) return null;
    switch (value.toUpperCase()) {
      case 'STRICT':
        return HTTPCookieSameSitePolicy.STRICT;
      case 'LAX':
        return HTTPCookieSameSitePolicy.LAX;
      case 'NONE':
        return HTTPCookieSameSitePolicy.NONE;
      default:
        return null;
    }
  }
}

