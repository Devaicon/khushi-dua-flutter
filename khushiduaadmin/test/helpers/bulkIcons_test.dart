import 'package:flutter_test/flutter_test.dart';
import 'package:khushiduaadmin/helpers/bulkIcons.dart';

const cat = 'CatAAAAAAAAAAAAAAAAA';
const sec = 'SecBBBBBBBBBBBBBBBBB';
IconOwner? ownerOf(String id) => switch (id) {
      cat => IconOwner.category,
      sec => IconOwner.section,
      _ => null,
    };

void main() {
  test('reads the owner and id, ignoring anything after the id', () {
    final m = matchIconFile('category_${cat}_morning-duas.png', ownerOf);
    expect(m.ok, isTrue);
    expect(m.id, cat);
    expect(m.owner, IconOwner.category);
    expect(matchIconFile('Section-$sec.SVG', ownerOf).owner, IconOwner.section);
    expect(matchIconFile('subcategory $sec.webp', ownerOf).ok, isTrue);
  });

  test('a bare id is looked up in both', () {
    expect(matchIconFile('$sec.jpg', ownerOf).owner, IconOwner.section);
  });

  test('rejects unknown ids, wrong prefixes and non-images', () {
    expect(matchIconFile('category_ZZZZZZZZZZZZZZZZZZZZ.png', ownerOf).ok,
        isFalse);
    expect(matchIconFile('section_$cat.png', ownerOf).ok, isFalse);
    expect(matchIconFile('category_$cat.pdf', ownerOf).ok, isFalse);
    expect(matchIconFile('logo.png', ownerOf).ok, isFalse);
  });

  test('flags a second file for the same item', () {
    final m = matchIconFiles(['$cat.png', 'category_${cat}_new.svg'], ownerOf);
    expect(m[0].ok, isTrue);
    expect(m[1].ok, isFalse);
  });

  test('download names round-trip through matching', () {
    final name = iconDownloadName(IconOwner.section, sec, 'Before Salah!',
        contentType: 'image/svg+xml');
    expect(name, 'section_${sec}_before-salah.svg');
    final m = matchIconFile(name, ownerOf);
    expect(m.ok, isTrue);
    expect(m.id, sec);
  });

  test('a title without latin letters leaves just the id', () {
    expect(
        iconDownloadName(IconOwner.category, cat, 'الصلاة',
            contentType: 'image/png'),
        'category_$cat.png');
  });

  test('falls back to the extension in the url, then png', () {
    expect(
        iconExtension('application/octet-stream',
            'https://x/o/abc%2FsubCategoryImage.svg?alt=media'),
        'svg');
    expect(iconExtension('', 'https://x/o/abc%2FcategoryLogo?alt=media'), 'png');
    expect(iconExtension('image/jpeg'), 'jpg');
  });
}
