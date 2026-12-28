import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/shared/user/data/user_dto.dart';

void main() {
  group('UserDto.fromFirestore', () {
    test('lit un document complet', () {
      final dto = UserDto.fromFirestore('u1', {
        'displayName': 'Camille',
        'avatarUrl': 'https://res.cloudinary.com/x/avatar',
        'bio': 'Chasseuse de cafés',
        'preferences': {
          'localeCode': 'fr',
          'themeMode': 'dark',
          'favoriteCategories': ['cafe', 'park'],
        },
      });

      expect(dto.id, 'u1');
      expect(dto.displayName, 'Camille');
      expect(dto.avatarUrl, 'https://res.cloudinary.com/x/avatar');
      expect(dto.bio, 'Chasseuse de cafés');
      expect(dto.localeCode, 'fr');
      expect(dto.themeMode, 'dark');
      expect(dto.favoriteCategories, ['cafe', 'park']);
    });

    test('champs absents : valeurs par défaut', () {
      final dto = UserDto.fromFirestore('u1', {});

      expect(dto.displayName, '');
      expect(dto.avatarUrl, isNull);
      expect(dto.bio, '');
      expect(dto.localeCode, isNull);
      expect(dto.themeMode, 'system');
      expect(dto.favoriteCategories, isEmpty);
    });
  });

  test('toFirestore : champs exigés par les règles, sans id ni dates', () {
    const dto = UserDto(
      id: 'u1',
      displayName: 'Camille',
      avatarUrl: null,
      bio: '',
      localeCode: null,
      themeMode: 'system',
      favoriteCategories: ['cafe'],
    );

    expect(dto.toFirestore(), {
      'displayName': 'Camille',
      'avatarUrl': null,
      'bio': '',
      'preferences': {
        'localeCode': null,
        'themeMode': 'system',
        'favoriteCategories': ['cafe'],
      },
    });
  });

  test('toJson puis fromJson rend le même DTO (cache local)', () {
    const dto = UserDto(
      id: 'u1',
      displayName: 'Camille',
      avatarUrl: null,
      bio: 'Chasseuse de cafés',
      localeCode: 'en',
      themeMode: 'light',
      favoriteCategories: ['streetArt'],
    );

    final json = dto.toJson();

    expect(json['displayName'], 'Camille');
    expect(UserDto.fromJson(json).toJson(), json);
  });
}
