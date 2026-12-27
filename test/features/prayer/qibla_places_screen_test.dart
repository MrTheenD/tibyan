import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/ui/look_kit.dart';
import 'package:tibyan/core/sync/cloud/cloud_store.dart';
import 'package:tibyan/features/prayer/data/qibla_photo_sync.dart';
import 'package:tibyan/features/prayer/data/qibla_places_repository.dart';
import 'package:tibyan/features/prayer/domain/qibla.dart';
import 'package:tibyan/features/prayer/domain/qibla_places.dart';
import 'package:tibyan/features/prayer/presentation/qibla_places_screen.dart';

import '../../tasmee/tasmee_test_env.dart';

void main() {
  late TasmeeTestData data;
  setUpAll(() => data = TasmeeTestData.open());
  tearDownAll(() => data.close());

  final shared = <(String, String)>[];

  Future<(ProviderContainer, QiblaPlacesRepository)> pump(
    WidgetTester tester, {
    bool capture = false,
    Future<void> Function(QiblaPlacesRepository repo)? seed,
    Widget? screen,
    List extra = const [],
  }) async {
    tester.view
      ..physicalSize = const Size(390, 1200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    shared.clear();
    final container = await tasmeeContainer(
      tester,
      data,
      overrides: [
        qiblaCanCaptureProvider.overrideWithValue(capture),
        qiblaShareProvider.overrideWithValue(
          (File f, String caption) async => shared.add((f.path, caption)),
        ),
        ...extra,
      ],
    );
    final repo = container.read(qiblaPlacesRepositoryProvider);
    if (seed != null) await tester.runAsync(() => seed(repo));
    await tester.pumpWidget(
      tasmeeApp(
        container,
        LookTheme(child: screen ?? const QiblaPlacesScreen()),
        theme: tasmeeTheme(container),
      ),
    );
    await settle(tester);
    return (container, repo);
  }

  Future<String> home(QiblaPlacesRepository repo) =>
      repo.addPlace(QiblaPlaceKind.home, 'المنزل', lat: 30.044, lon: 31.236);

  testWidgets('no places yet: what they are for', (tester) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('qibla-places-none')), findsOneWidget);
  });

  testWidgets('places with their rooms and marks', (tester) async {
    await pump(
      tester,
      seed: (repo) async {
        final h = await home(repo);
        final room = await repo.addSpot(
          h,
          QiblaRoomKind.living,
          'غرفة المعيشة',
        );
        await repo.editSpot(room, mark: 'القبلة ناحية الشباك');
        await repo.addPlace(QiblaPlaceKind.work, 'العمل');
      },
    );
    expect(find.text('المنزل'), findsOneWidget);
    expect(find.text('العمل'), findsOneWidget);
    expect(find.text('غرفة المعيشة'), findsOneWidget);
    expect(find.text('القبلة ناحية الشباك'), findsOneWidget);
    expect(find.text('غرفة واحدة'), findsOneWidget);
  });

  testWidgets('«أضف غرفة»: kind, name, then the room opens', (tester) async {
    late String h;
    final (_, repo) = await pump(
      tester,
      seed: (repo) async => h = await home(repo),
    );
    await tester.tap(find.byKey(ValueKey('qibla-add-room-$h')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('qibla-kind-kids')));
    await settle(tester);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('qibla-text-field')),
    );
    expect(field.controller!.text, 'غرفة الأطفال');
    await tester.tap(find.byKey(const ValueKey('qibla-text-save')));
    await settle(tester);
    expect(find.byKey(const ValueKey('qibla-room-screen')), findsOneWidget);
    final spot = (await tester.runAsync(repo.places))!.single.spots.single;
    expect(spot.kind, 'kids');
    expect(spot.bearing, closeTo(qiblaBearing(30.044, 31.236), 1e-9));
  });

  testWidgets('the written mark is kept to 80 characters', (tester) async {
    late String room;
    final (_, repo) = await pump(
      tester,
      seed: (repo) async {
        room = await repo.addSpot(
          await home(repo),
          QiblaRoomKind.bedroom,
          'غرفة النوم',
        );
      },
    );
    await tester.tap(find.byKey(ValueKey('qibla-room-$room')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('qibla-room-mark')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('qibla-text-field')),
      'ب' * 79,
    );
    await tester.tap(find.byKey(const ValueKey('qibla-text-save')));
    await settle(tester);
    expect((await tester.runAsync(() => repo.spot(room)))!.mark, 'ب' * 79);
    expect(find.text('ب' * 79), findsOneWidget);
  });

  testWidgets('deleting a place asks first', (tester) async {
    late String h;
    final (_, repo) = await pump(
      tester,
      seed: (repo) async => h = await home(repo),
    );
    await tester.tap(find.byKey(ValueKey('qibla-place-menu-$h')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('qibla-menu-delete')));
    await settle(tester);
    expect(find.text('حذف «المنزل»؟'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('qibla-delete-yes')));
    await settle(tester);
    expect(await tester.runAsync(repo.places), isEmpty);
    expect(find.byKey(const ValueKey('qibla-places-none')), findsOneWidget);
  });

  testWidgets('a room with neither photo nor mark: its bearing; the camera '
      'on a phone; nothing to share', (tester) async {
    late String room;
    await pump(
      tester,
      capture: true,
      seed: (repo) async {
        room = await repo.addSpot(
          await home(repo),
          QiblaRoomKind.hall,
          'الصالة',
          bearing: 136.2,
          accuracy: 9,
        );
      },
    );
    await tester.tap(find.byKey(ValueKey('qibla-room-$room')));
    await settle(tester);
    expect(find.text('الزاوية من الشمال: ١٣٦°'), findsOneWidget);
    expect(find.text('دقة البوصلة ±٩°'), findsOneWidget);
    expect(find.text('التقط صورة'), findsOneWidget);
    expect(find.byKey(const ValueKey('qibla-room-share')), findsNothing);
  });

  testWidgets('a room with a photo shares it with its caption; no camera '
      'on a computer', (tester) async {
    late String room;
    final (_, repo) = await pump(
      tester,
      seed: (repo) async {
        room = await repo.addSpot(
          await home(repo),
          QiblaRoomKind.living,
          'غرفة المعيشة',
        );
        await repo.setPhoto(room, Uint8List.fromList([1, 2, 3]));
      },
    );
    await tester.tap(find.byKey(ValueKey('qibla-room-$room')));
    await settle(tester);
    expect(find.byKey(const ValueKey('qibla-room-capture')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('qibla-room-share')));
    await settle(tester);
    final photo = (await tester.runAsync(() => repo.spot(room)))!.photo;
    expect(shared, [
      (repo.photoFile(photo).path, 'اتجاه القبلة في غرفة المعيشة – المنزل'),
    ]);
  });

  testWidgets('a photo from another device not here yet', (tester) async {
    late String room;
    final (_, repo) = await pump(
      tester,
      seed: (repo) async {
        room = await repo.addSpot(
          await home(repo),
          QiblaRoomKind.office,
          'المكتب',
        );
        await repo.setPhoto(room, Uint8List.fromList([1]));
        final s = await repo.spot(room);
        await repo.photoFile(s!.photo).delete();
      },
    );
    await tester.tap(find.byKey(ValueKey('qibla-room-$room')));
    await settle(tester);
    expect(find.byKey(const ValueKey('qibla-photo-missing')), findsOneWidget);
    expect(find.byKey(const ValueKey('qibla-room-share')), findsNothing);
    expect(repo, isNotNull);
  });

  testWidgets('with sync on, a photo from another device comes on opening '
      'the room', (tester) async {
    final store = MemoryCloudStore();
    late String room;
    await pump(
      tester,
      extra: [
        qiblaPhotoSyncProvider.overrideWith(
          (ref) =>
              QiblaPhotoSync(store, ref.watch(qiblaPlacesRepositoryProvider)),
        ),
      ],
      seed: (repo) async {
        room = await repo.addSpot(
          await home(repo),
          QiblaRoomKind.kids,
          'غرفة الأطفال',
        );
        await repo.setPhoto(room, Uint8List.fromList([4, 2]));
        final id = (await repo.spot(room))!.photo;
        await repo.photoFile(id).delete();
        store.blobs['qibla/$id.jpg'] = Uint8List.fromList([4, 2]);
      },
    );
    await tester.tap(find.byKey(ValueKey('qibla-room-$room')));
    await settle(tester);
    expect(find.byKey(const ValueKey('qibla-photo-missing')), findsNothing);
    // The test's bytes are no picture: the image is there, zero high.
    expect(
      find.byKey(const ValueKey('qibla-room-photo'), skipOffstage: false),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('qibla-room-share')), findsOneWidget);
  });
}
