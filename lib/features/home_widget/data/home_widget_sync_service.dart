import 'package:flexgpa/features/home_widget/domain/home_widget_snapshot.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

/// Platform wrapper around `package:home_widget` safely handling Android Home Screen
/// synchronization, 1-tap widget pinning (API 26+), and deep-link click streams.
class HomeWidgetSyncService {
  const HomeWidgetSyncService();

  bool get _isAndroidSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Persists all [snapshot] keys and triggers an immediate Android AppWidget refresh.
  Future<void> syncSnapshot(HomeWidgetSnapshot snapshot) async {
    if (!_isAndroidSupported) return;
    try {
      final Map<String, Object?> entries = snapshot.toStorageMap();
      for (final MapEntry<String, Object?> entry in entries.entries) {
        await HomeWidget.saveWidgetData<Object?>(entry.key, entry.value);
      }
      await HomeWidget.updateWidget(
        androidName: HomeWidgetKeys.androidProviderName,
        qualifiedAndroidName: HomeWidgetKeys.qualifiedAndroidProviderName,
      );
    } on MissingPluginException {
      // Safe no-op in widget tests or platforms without home_widget registration.
    } on PlatformException catch (e) {
      debugPrint('HomeWidgetSyncService.syncSnapshot error: $e');
    } catch (e) {
      debugPrint('HomeWidgetSyncService.syncSnapshot unexpected error: $e');
    }
  }

  /// Returns `true` when the current Android launcher supports in-app widget pinning.
  Future<bool> isPinSupported() async {
    if (!_isAndroidSupported) return false;
    try {
      final bool? supported = await HomeWidget.isRequestPinWidgetSupported();
      return supported == true;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      debugPrint('HomeWidgetSyncService.isPinSupported error: $e');
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Requests the system launcher to pin FlexGPA's countdown widget onto the Home Screen.
  Future<bool> requestPinWidget() async {
    if (!_isAndroidSupported) return false;
    try {
      await HomeWidget.requestPinWidget(
        androidName: HomeWidgetKeys.androidProviderName,
        qualifiedAndroidName: HomeWidgetKeys.qualifiedAndroidProviderName,
      );
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      debugPrint('HomeWidgetSyncService.requestPinWidget error: $e');
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Checks if the app was cold-launched by tapping the Home Screen Widget.
  Future<Uri?> getInitialLaunchUri() async {
    if (!_isAndroidSupported) return null;
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Emits URIs when the user taps the Home Screen Widget while the app is alive.
  Stream<Uri?> get widgetClickedStream {
    if (!_isAndroidSupported) return const Stream<Uri?>.empty();
    try {
      return HomeWidget.widgetClicked;
    } catch (_) {
      return const Stream<Uri?>.empty();
    }
  }
}

final homeWidgetSyncServiceProvider = Provider<HomeWidgetSyncService>((Ref ref) {
  return const HomeWidgetSyncService();
});

final isPinWidgetSupportedProvider = FutureProvider<bool>((Ref ref) {
  return ref.watch(homeWidgetSyncServiceProvider).isPinSupported();
});
