import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/crash/crash_consent.dart';
import '../../core/crash/crash_reporting.dart';
import '../../core/privacy/store_privacy_prompt.dart';
import '../../core/router/app_router.dart' show linkArrivedProvider;
import '../../core/router/cover_observer.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/ui/on_screen.dart';
import '../prayer/presentation/prayed_card.dart';
import '../prayer/services/adhan_presenter.dart';
import 'whats_new.dart';

/// How long home is left alone before the notes open over it: longer than a
/// link takes to put its own screen on top.
@visibleForTesting
const whatsNewDelay = Duration(milliseconds: 900);

/// A link or a notification this recent is what the app was opened for.
const _linkFresh = Duration(seconds: 5);

/// «هل صليت؟» this recent is the prayer being asked about now; an older
/// card the reader leaves on home does not hold the notes back for good.
const _askFresh = Duration(minutes: 30);

/// Opens «what's new» over home, once after an update, on a calm visit:
/// home is on screen with nothing over it, and nothing else had to be
/// answered or opened since the reader came to it. A visit begins when home
/// opens, when the screen over it is left, and when the app returns from the
/// background. A visit that was not calm is let go; the next one is tried.
class WhatsNewHost extends ConsumerStatefulWidget {
  const WhatsNewHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<WhatsNewHost> createState() => _WhatsNewHostState();
}

class _WhatsNewHostState extends ConsumerState<WhatsNewHost>
    with WidgetsBindingObserver {
  late final ValueNotifier<DateTime?> _link = ref.read(linkArrivedProvider);
  ModalRoute<Object?>? _route;
  Timer? _wait;

  /// Nothing has claimed this visit yet.
  bool _calm = true;
  bool _open = false;
  bool _away = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _link.addListener(_claimed);
    final link = _link.value;
    if (link != null && DateTime.now().difference(link) < _linkFresh) {
      _calm = false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      if (_route != null) coverObserver.unsubscribe(_route!);
      if (route != null) coverObserver.subscribe(route, _onCover);
      _route = route;
    }
    // Any dialog or sheet over home takes the visit, and closing it does
    // not give it back: the notes never follow on the heels of another.
    if (_onTop) {
      _arm();
    } else {
      _claimed();
    }
  }

  bool get _onTop => _route?.isCurrent ?? true;

  void _onCover(bool covered) {
    if (covered) return _claimed();
    _calm = true;
    _arm();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_away && _onTop) _calm = true;
      _away = false;
      _arm();
    } else if (state != AppLifecycleState.inactive) {
      _away = true;
    }
  }

  void _claimed() {
    _calm = false;
    _wait?.cancel();
  }

  void _arm() {
    if (!_calm || _open || (_wait?.isActive ?? false)) return;
    if (!shouldShowWhatsNew(ref.read(sharedPreferencesProvider))) return;
    _wait = Timer(whatsNewDelay, _offer);
  }

  Future<void> _offer() async {
    // Off screen, the return arms it again.
    if (!appOnScreen) return;
    // A tap or a link of this very moment is taken in first.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_calm || !_onTop || _wait!.isActive) return;
    if (_somethingElse()) return _claimed();
    final prefs = ref.read(sharedPreferencesProvider);
    // Seen meanwhile, from the settings.
    if (!shouldShowWhatsNew(prefs)) return;
    _open = true;
    await showWhatsNew(
      context,
      onShown: () => unawaited(markWhatsNewSeen(prefs)),
    );
    _open = false;
  }

  /// What comes before the notes, on screen or about to be.
  bool _somethingElse() {
    if (storePrivacyPending(ref)) return true;
    if (CrashConsent.shouldAsk(
      ref.read(sharedPreferencesProvider),
      available: CrashReporting.isAvailable,
    )) {
      return true;
    }
    if (AdhanPresenter.instance?.showing ?? false) return true;
    if (!ref.read(settingsProvider).homePrayed) return false;
    final now = ref.read(prayedPromptClockProvider)();
    return (ref.read(dueAsksProvider).asData?.value ?? const []).any(
      (ask) => now.difference(ask.at) < _askFresh,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _link.removeListener(_claimed);
    if (_route != null) coverObserver.unsubscribe(_route!);
    _wait?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
