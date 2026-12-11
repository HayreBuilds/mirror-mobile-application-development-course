import 'dart:io';

import 'package:campus_companion/core/device/location_service.dart';
import 'package:campus_companion/core/device/permission_service.dart';
import 'package:campus_companion/core/device/photo_service.dart';
import 'package:campus_companion/core/network/app_exception.dart';
import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/lost_found/data/lost_found_repository.dart';
import 'package:campus_companion/features/lost_found/domain/lost_item.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../helpers.dart';

/// Device services are replaced with fakes: no camera, no GPS, no upload.
class FakePhotoService implements PhotoService {
  FakePhotoService({this.file, this.uploadUrl = 'https://example.test/p.jpg'});

  final File? file;
  final String uploadUrl;
  final List<String> uploadedFor = [];

  @override
  Future<File?> pick({required bool fromCamera}) async => file;

  @override
  Future<String> upload(File file, {required String uid}) async {
    uploadedFor.add(uid);
    return uploadUrl;
  }
}

class FakeLocationService implements LocationService {
  FakeLocationService(this.place);
  final Place place;

  @override
  Future<Place> current() async => place;
}

/// Records whether the app asked to open the system settings.
class FakePermissionService implements PermissionService {
  int settingsOpened = 0;

  @override
  Future<PermissionOutcome> request(Permission permission) async =>
      PermissionOutcome.granted;

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

void main() {
  test('Place formats its coordinates and prefers a label', () {
    const plain = Place(latitude: 9.0359, longitude: 38.7526);
    expect(plain.coordinates, '9.035900, 38.752600');
    expect(plain.toString(), '9.035900, 38.752600');

    const labelled = Place(
      latitude: 9.0359,
      longitude: 38.7526,
      label: 'Sidist Kilo',
    );
    expect(labelled.toString(), 'Sidist Kilo');
  });

  testWidgets('a post can carry a location', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await pumpApp(
      tester,
      initialLocation: Routes.newLostItem,
      overrides: [
        ...signedInOverrides(firestore: firestore),
        locationServiceProvider.overrideWithValue(
          FakeLocationService(
            const Place(latitude: 9.03, longitude: 38.75, label: 'Sidist Kilo'),
          ),
        ),
      ],
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'What is it?'),
      'Umbrella',
    );
    await tester.tap(find.text('Use my location'));
    await tester.pumpAndSettle();
    expect(find.text('Sidist Kilo'), findsOneWidget);

    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();

    final doc = (await firestore.collection('lost_found').get()).docs.single
        .data();
    expect(doc['placeLabel'], 'Sidist Kilo');
    expect(doc['latitude'], 9.03);
  });

  testWidgets(
    'a refused location shows the reason and does not block the post',
    (tester) async {
      final firestore = FakeFirebaseFirestore();
      await pumpApp(
        tester,
        initialLocation: Routes.newLostItem,
        overrides: [
          ...signedInOverrides(firestore: firestore),
          locationServiceProvider.overrideWithValue(_RefusingLocationService()),
        ],
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'What is it?'),
        'Umbrella',
      );
      await tester.tap(find.text('Use my location'));
      await tester.pumpAndSettle();

      expect(find.text('Location permission was refused'), findsOneWidget);

      await tester.tap(find.byTooltip('Save'));
      await tester.pumpAndSettle();

      final doc = (await firestore.collection('lost_found').get()).docs.single
          .data();
      expect(doc['placeLabel'], isNull);
      expect(doc['title'], 'Umbrella');
    },
  );

  testWidgets('a blocked location offers Open settings, which opens them', (
    tester,
  ) async {
    final permissions = FakePermissionService();
    await pumpApp(
      tester,
      initialLocation: Routes.newLostItem,
      overrides: [
        ...signedInOverrides(),
        locationServiceProvider.overrideWithValue(_BlockedLocationService()),
        permissionServiceProvider.overrideWithValue(permissions),
      ],
    );

    await tester.tap(find.text('Use my location'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Location is blocked for this app. Allow it in the system settings.',
      ),
      findsOneWidget,
    );
    expect(permissions.settingsOpened, 0); // nothing opens by itself

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();

    expect(permissions.settingsOpened, 1);
  });

  test('the photo is uploaded under the signed-in user', () async {
    final photos = FakePhotoService();
    final firestore = FakeFirebaseFirestore();
    final container = signedInContainer(
      firestore: firestore,
      extra: [photoServiceProvider.overrideWithValue(photos)],
    );

    await container
        .read(lostFoundActionsProvider.notifier)
        .post(
          title: 'Wallet',
          description: '',
          status: ItemStatus.found,
          photo: File('does-not-need-to-exist.jpg'),
          now: DateTime(2026, 10, 1),
        );

    expect(photos.uploadedFor, ['sara']);
    final doc = (await firestore.collection('lost_found').get()).docs.single
        .data();
    expect(doc['photoUrl'], 'https://example.test/p.jpg');
  });
}

class _RefusingLocationService implements LocationService {
  @override
  Future<Place> current() async =>
      throw const ValidationException('Location permission was refused');
}

class _BlockedLocationService implements LocationService {
  @override
  Future<Place> current() async => throw const PermissionBlockedException(
    'Location is blocked for this app. Allow it in the system settings.',
  );
}
