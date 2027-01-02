import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/shared/location/data/geolocator_location_repository.dart';

class _MockGeolocator extends Mock implements GeolocatorPlatform {}

Position _position(double latitude, double longitude) {
  return Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: DateTime.utc(2026, 12, 4),
    accuracy: 0,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

void main() {
  late _MockGeolocator geolocator;
  late GeolocatorLocationRepository repository;

  setUpAll(() {
    registerFallbackValue(const LocationSettings());
  });

  setUp(() {
    geolocator = _MockGeolocator();
    repository = GeolocatorLocationRepository(geolocator);
    when(() => geolocator.isLocationServiceEnabled())
        .thenAnswer((_) async => true);
    when(() => geolocator.checkPermission())
        .thenAnswer((_) async => LocationPermission.whileInUse);
    when(() => geolocator.getLastKnownPosition()).thenAnswer((_) async => null);
  });

  void stubCurrentPosition(Future<Position> Function() answer) {
    when(
      () => geolocator.getCurrentPosition(
        locationSettings: any(named: 'locationSettings'),
      ),
    ).thenAnswer((_) => answer());
  }

  test('returns the device position when permission is granted', () async {
    stubCurrentPosition(() async => _position(45.76, 4.83));

    expect(await repository.currentPosition(), (
      latitude: 45.76,
      longitude: 4.83,
    ));
  });

  test('asks for permission when not yet decided', () async {
    when(() => geolocator.checkPermission())
        .thenAnswer((_) async => LocationPermission.denied);
    when(() => geolocator.requestPermission())
        .thenAnswer((_) async => LocationPermission.whileInUse);
    stubCurrentPosition(() async => _position(45.76, 4.83));

    expect(await repository.currentPosition(), (
      latitude: 45.76,
      longitude: 4.83,
    ));
    verify(() => geolocator.requestPermission()).called(1);
  });

  test('falls back to the last known position when refused', () async {
    when(() => geolocator.checkPermission())
        .thenAnswer((_) async => LocationPermission.deniedForever);
    when(() => geolocator.getLastKnownPosition())
        .thenAnswer((_) async => _position(43.60, 1.44));

    expect(await repository.currentPosition(), (
      latitude: 43.60,
      longitude: 1.44,
    ));
    verifyNever(() => geolocator.requestPermission());
  });

  test('falls back to the default city without any position', () async {
    when(() => geolocator.isLocationServiceEnabled())
        .thenAnswer((_) async => false);

    expect(
      await repository.currentPosition(),
      GeolocatorLocationRepository.defaultPosition,
    );
  });

  test('falls back when the device position times out', () async {
    stubCurrentPosition(() async => throw TimeoutException('gps'));

    expect(
      await repository.currentPosition(),
      GeolocatorLocationRepository.defaultPosition,
    );
  });
}
