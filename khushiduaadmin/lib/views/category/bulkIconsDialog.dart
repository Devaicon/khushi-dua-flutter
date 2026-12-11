import 'dart:html' as html;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/theme.dart';
import '../../controllers/categoryController.dart';
import '../../helpers/bulkIcons.dart';
import '../../helpers/webFiles.dart';
import '../../helpers/zipWriter.dart';
import '../../models/categoryModel.dart';
import '../../models/subCategoryModel.dart';
import '../../models/translatedItem.dart';
import '../../services/categoryService.dart';
import '../../services/storageService.dart';
import '../../widgets/customSnackbar.dart';
import '../../widgets/ui.dart';

/// Downloads every category and section icon as one zip, and uploads many
/// icons at once, each matched to its category or section by file name.
///
/// Every uploaded icon is an ordinary edit, so each can be undone from
/// History.
class BulkIconsDialog extends StatefulWidget {
  const BulkIconsDialog({super.key});

  @override
  State<BulkIconsDialog> createState() => _BulkIconsDialogState();
}

class _BulkIconsDialogState extends State<BulkIconsDialog> {
  List<html.File> _files = [];
  List<IconFileMatch> _matches = [];
  int? _done;
  bool _uploading = false;

  int? _fetched;
  bool _downloading = false;

  CategoryController get _c => Get.find<CategoryController>();

  IconOwner? _ownerOf(String id) {
    if (_c.categoryById(id) != null) return IconOwner.category;
    if (_c.sectionById(id) != null) return IconOwner.section;
    return null;
  }

  TranslatedItem? _item(IconFileMatch m) => m.owner == IconOwner.category
      ? _c.categoryById(m.id!)
      : _c.sectionById(m.id!);

  List<(IconOwner, TranslatedItem)> get _withIcons => [
        for (final cat in _c.allCategories)
          if (cat.imageUrl.isNotEmpty) (IconOwner.category, cat),
        for (final s in _c.allSubCategories)
          if (s.imageUrl.isNotEmpty) (IconOwner.section, s),
      ];

  // ---- Download --------------------------------------------------------------

  Future<void> _download() async {
    final items = _withIcons;
    setState(() {
      _downloading = true;
      _fetched = 0;
    });
    final zip = ZipWriter();
    final failed = <String>[];
    for (final (owner, item) in items) {
      try {
        final file = await fetchBytes(item.imageUrl);
        final name = iconDownloadName(owner, item.id, item.title,
            contentType: file.contentType, url: item.imageUrl);
        final folder = owner == IconOwner.category ? 'categories' : 'sections';
        zip.add('$folder/$name', file.bytes);
      } catch (_) {
        failed.add(item.title);
      }
      if (mounted) setState(() => _fetched = (_fetched ?? 0) + 1);
    }
    if (!zip.isEmpty) {
      final date = DateTime.now().toIso8601String().substring(0, 10);
      downloadBytes('icons-$date.zip', zip.finish(), 'application/zip');
    }
    if (failed.isEmpty) {
      CustomSnackbar.show('Icons downloaded', '${zip.length} icons in one zip.');
    } else {
      CustomSnackbar.show(
        zip.isEmpty ? "Icons couldn't be downloaded" : 'Some icons were left out',
        "${failed.length} couldn't be fetched (${failed.take(3).join(', ')}"
            "${failed.length > 3 ? '…' : ''}). The storage bucket may not allow "
            'this site to read its files.',
        isSuccess: false,
      );
    }
    if (mounted) setState(() => _downloading = false);
  }

  // ---- Upload ----------------------------------------------------------------

  Future<void> _pick() async {
    final files = await pickFiles(accept: 'image/*,.svg', multiple: true);
    if (files.isEmpty) return;
    setState(() {
      _files = files;
      _matches = matchIconFiles([for (final f in files) f.name], _ownerOf);
      _done = null;
    });
  }

  Future<void> _upload() async {
    final items = [
      for (var i = 0; i < _files.length; i++)
        if (_matches[i].ok && _item(_matches[i]) != null)
          (item: _item(_matches[i])!, file: _files[i]),
    ];
    setState(() {
      _uploading = true;
      _done = 0;
    });
    try {
      final service = CategoryService();
      for (final entry in items) {
        final item = entry.item;
        // Save a copy: the live one only changes when Firestore echoes back.
        final draft = item is CategoryModel
            ? item.copy()
            : (item as SubCategoryModel).copy();
        await service.save(draft, image: entry.file);
        if (mounted) setState(() => _done = (_done ?? 0) + 1);
      }
      CustomSnackbar.show('Icons uploaded',
          '${items.length} icons saved. Phones get them on their next launch.');
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      CustomSnackbar.show(
        'Upload stopped',
        '${_done ?? 0} of ${items.length} were saved before: $e',
        isSuccess: false,
      );
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ok = _matches.where((m) => m.ok).length;
    final bad = _matches.length - ok;
    final available = _withIcons.length;
    final busy = _uploading || _downloading;

    return AlertDialog(
      title: const Text('Category & section icons'),
      content: SizedBox(
        width: 760,
        height: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('DOWNLOAD', style: AdminText.label),
            const SizedBox(height: Space.sm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$available of ${_c.allCategories.length + _c.allSubCategories.length} '
                    'categories and sections have an icon. They download as one '
                    'zip, each named so it can go straight back up.',
                    style: AdminText.muted,
                  ),
                ),
                const SizedBox(width: Space.lg),
                AdminButton.secondary(
                  label: _downloading
                      ? 'Fetching ${_fetched ?? 0} of $available…'
                      : 'Download all icons',
                  icon: Icons.download_rounded,
                  busy: _downloading,
                  onPressed: available == 0 || busy ? null : _download,
                ),
              ],
            ),
            const SizedBox(height: Space.lg),
            const Divider(height: 1),
            const SizedBox(height: Space.lg),
            Text('UPLOAD', style: AdminText.label),
            const SizedBox(height: Space.sm),
            Text(
              'Name each file after what it belongs to and its id, e.g. '
              'category_0tgKka3QG4SmpwiCyVfV.png or '
              'section_0tgKka3QG4SmpwiCyVfV_morning.svg. Anything after the id '
              'is ignored, so downloaded files can be edited and uploaded as '
              'they are. Each replaces the current icon.',
              style: AdminText.muted,
            ),
            const SizedBox(height: Space.lg),
            if (_matches.isEmpty)
              Expanded(
                child: Center(
                  child: AdminButton(
                    label: 'Choose icon files',
                    icon: Icons.add_photo_alternate_outlined,
                    onPressed: busy ? null : _pick,
                  ),
                ),
              )
            else ...[
              Wrap(
                spacing: Space.sm,
                children: [
                  StatusChip('$ok ready', tone: Tone.success),
                  if (bad > 0) StatusChip('$bad skipped', tone: Tone.danger),
                  if (_done != null)
                    StatusChip('$_done of $ok uploaded', tone: Tone.info),
                ],
              ),
              const SizedBox(height: Space.md),
              Expanded(
                child: ListView.separated(
                  itemCount: _matches.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final m = _matches[i];
                    final item = m.ok ? _item(m) : null;
                    final replaces = item != null && item.imageUrl.isNotEmpty;
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        m.ok ? Icons.check_circle_rounded : Icons.block_rounded,
                        color: m.ok ? Palette.success : Palette.danger,
                      ),
                      title: Text(m.fileName),
                      subtitle: Text(
                        item != null
                            ? '${m.owner!.label} "${item.title}"'
                                '${replaces ? ' · replaces the current icon' : ''}'
                            : m.problem ?? 'Not found',
                        style: TextStyle(
                          color: item != null
                              ? (replaces ? Palette.warning : Palette.textMuted)
                              : Palette.danger,
                          fontSize: 12,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      actionsPadding:
          const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xl),
      actions: [
        AdminButton.ghost(
          label: 'Close',
          onPressed: busy ? null : () => Navigator.of(context).pop(),
        ),
        if (_matches.isNotEmpty)
          AdminButton.secondary(
            label: 'Choose other files',
            onPressed: busy ? null : _pick,
          ),
        AdminButton(
          label: ok == 0 ? 'Upload' : 'Upload $ok icons',
          icon: Icons.cloud_upload_outlined,
          busy: _uploading,
          onPressed: ok == 0 || busy ? null : _upload,
        ),
      ],
    );
  }
}
