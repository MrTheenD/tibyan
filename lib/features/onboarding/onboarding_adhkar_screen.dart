import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/interface_style.dart';
import '../../l10n/app_localizations.dart';
import '../adhkar/adhkar_providers.dart';
import '../adhkar/domain/adhkar_health.dart' show salawatSupported;
import '../adhkar/presentation/adhkar_enable.dart';
import '../khatma/khatma_providers.dart' show reminderSchedulerProvider;
import 'onboarding_frame.dart';

/// First launch, after prayer times (before the recitation check): the
/// adhkar reminders. A page introducing the morning and evening adhkar
/// and the repeated «الصلاة على النبي», with the switches; «فعّل
/// التذكيرات» turns them on with the same steps as the settings
/// (notification permission, the reciter's clip download, on Android the
/// exact-alarm permission). «تخطَّ» leaves them off.
class OnboardingAdhkarScreen extends ConsumerStatefulWidget {
  const OnboardingAdhkarScreen({super.key});

  @override
  ConsumerState<OnboardingAdhkarScreen> createState() =>
      _OnboardingAdhkarScreenState();
}

class _OnboardingAdhkarScreenState
    extends ConsumerState<OnboardingAdhkarScreen> {
  /// The notification permission was already asked for in this step (the
  /// switches share it).
  bool _permitted = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final s = ref.watch(adhkarSettingsProvider);
    final ctrl = ref.read(adhkarSettingsProvider.notifier);
    final scheduler = ref.read(reminderSchedulerProvider);
    final showSalawat = salawatSupported;
    final anyOn = s.morningOn || s.eveningOn || (showSalawat && s.salawatOn);

    void next() => context.go(OnboardingStep.adhkar.next!.location);

    Future<void> enable() async {
      await enableAdhkar(context, ref, salawat: showSalawat);
      if (context.mounted) next();
    }

    Future<bool> permit(bool v) async {
      if (v && !_permitted) {
        final ok = await scheduler.requestPermission();
        if (!ok) return false;
        _permitted = true;
      }
      return true;
    }

    Widget switchTile({
      required String key,
      required String title,
      required bool on,
      required Future<void> Function(bool) set,
    }) => SwitchListTile(
      key: ValueKey('onb-adhkar-$key'),
      title: Text(title),
      value: on,
      onChanged: (v) async {
        if (!await permit(v)) return;
        await set(v);
      },
    );

    return OnboardingFrame(
      step: OnboardingStep.adhkar,
      title: l.onbAdhkarTitle,
      hint: l.onbAdhkarBody,
      nextLabel: anyOn ? null : l.onbAdhkarEnable,
      onNext: anyOn ? next : enable,
      secondary: anyOn
          ? null
          : TextButton(
              key: const ValueKey('onboarding-skip-step'),
              onPressed: next,
              child: Text(l.onbSkip),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Column(
              children: [
                switchTile(
                  key: 'morning',
                  title: l.onbAdhkarMorning,
                  on: s.morningOn,
                  set: (v) async =>
                      ctrl.update((x) => x.copyWith(morningOn: v)),
                ),
                switchTile(
                  key: 'evening',
                  title: l.onbAdhkarEvening,
                  on: s.eveningOn,
                  set: (v) async =>
                      ctrl.update((x) => x.copyWith(eveningOn: v)),
                ),
                if (showSalawat)
                  switchTile(
                    key: 'salawat',
                    title: l.onbAdhkarSalawat,
                    on: s.salawatOn,
                    set: (v) async =>
                        ctrl.update((x) => x.copyWith(salawatOn: v)),
                  ),
              ],
            ),
          ),
          if (anyOn) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 18, color: look.goldText),
                const SizedBox(width: 6),
                Text(l.onbAdhkarOn, style: TextStyle(color: look.sub)),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Text(
            l.onbAdhkarSettings,
            textAlign: TextAlign.center,
            style: TextStyle(color: look.sub, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
