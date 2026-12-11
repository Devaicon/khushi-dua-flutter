/// Names category and section (subcategory) icons for bulk download, and
/// matches picked files back to them for bulk upload.
///
/// A file is named after what it belongs to and its id, optionally followed
/// by anything readable: `category_<id>.png`, `section_<id>_morning.svg`. A
/// hyphen or space works in place of the underscore. Pure Dart, so it can be
/// unit tested.
library;

enum IconOwner {
  category('category', 'Category'),
  section('section', 'Section');

  const IconOwner(this.prefix, this.label);

  /// The first word of the file name.
  final String prefix;
  final String label;
}

/// Image types the app can show, by extension.
const Set<String> kIconExtensions = {'png', 'jpg', 'jpeg', 'webp', 'gif', 'svg'};

final RegExp _fileName = RegExp(
  r'^(?:(category|section|subcategory|subsection)[ _-]+)?'
  r'([A-Za-z0-9]{20})'
  r'(?:[ _-][^/\\]*)?'
  r'\.([A-Za-z]+)$',
  caseSensitive: false,
);

/// What a file name says, or why it says nothing usable.
class IconFileMatch {
  const IconFileMatch._(this.fileName, this.id, this.owner, this.problem);

  final String fileName;
  final String? id;
  final IconOwner? owner;

  /// Why the file cannot be used; null when it can.
  final String? problem;

  bool get ok => problem == null;
}

/// Reads [fileName]. [ownerOf] says whether an id is a category's or a
/// section's, or null when it is neither.
IconFileMatch matchIconFile(
  String fileName,
  IconOwner? Function(String id) ownerOf,
) {
  final m = _fileName.firstMatch(fileName.trim());
  if (m == null) {
    return IconFileMatch._(fileName, null, null,
        'Name it category_<id>.png or section_<id>.png');
  }
  final ext = m.group(3)!.toLowerCase();
  final id = m.group(2)!;
  if (!kIconExtensions.contains(ext)) {
    return IconFileMatch._(fileName, id, null,
        '.$ext is not an image the app shows: use png, jpg, webp, gif or svg');
  }
  final owner = ownerOf(id);
  if (owner == null) {
    return IconFileMatch._(
        fileName, id, null, 'No category or section has the id $id');
  }
  final prefix = m.group(1)?.toLowerCase();
  final named = prefix == null
      ? null
      : (prefix == 'category' ? IconOwner.category : IconOwner.section);
  if (named != null && named != owner) {
    return IconFileMatch._(fileName, id, owner,
        'Named as a ${named.prefix}, but $id is a ${owner.prefix}');
  }
  return IconFileMatch._(fileName, id, owner, null);
}

/// Reads every name, and flags a second file for the same item so one does
/// not silently overwrite the other.
List<IconFileMatch> matchIconFiles(
  List<String> fileNames,
  IconOwner? Function(String id) ownerOf,
) {
  final seen = <String>{};
  return [
    for (final name in fileNames)
      () {
        final match = matchIconFile(name, ownerOf);
        if (!match.ok) return match;
        if (!seen.add(match.id!)) {
          return IconFileMatch._(name, match.id, match.owner,
              'Another file is already going to this ${match.owner!.prefix}');
        }
        return match;
      }(),
  ];
}

/// The name an icon is downloaded as: the form [matchIconFile] reads, with
/// the item's title after the id so people can tell the files apart.
/// [contentType] picks the extension, falling back to the [url]'s, since
/// Storage objects are mostly named without one.
String iconDownloadName(
  IconOwner owner,
  String id,
  String title, {
  required String contentType,
  String url = '',
}) {
  final slug = title
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final readable = slug.isEmpty
      ? ''
      : '_${slug.length > 40 ? slug.substring(0, 40).replaceAll(RegExp(r'-+$'), '') : slug}';
  return '${owner.prefix}_$id$readable.${iconExtension(contentType, url)}';
}

/// The file extension for an image of [contentType] stored at [url].
String iconExtension(String contentType, [String url = '']) {
  final fromType = switch (contentType.split(';').first.trim().toLowerCase()) {
    'image/svg+xml' => 'svg',
    'image/png' => 'png',
    'image/jpeg' || 'image/jpg' => 'jpg',
    'image/webp' => 'webp',
    'image/gif' => 'gif',
    _ => null,
  };
  if (fromType != null) return fromType;
  final path = Uri.tryParse(url)?.path ?? '';
  final decoded = Uri.decodeComponent(path).toLowerCase();
  final m = RegExp(r'\.([a-z]+)$').firstMatch(decoded);
  final ext = m?.group(1);
  if (ext != null && kIconExtensions.contains(ext)) {
    return ext == 'jpeg' ? 'jpg' : ext;
  }
  return 'png';
}
