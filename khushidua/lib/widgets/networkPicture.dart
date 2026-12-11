import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/theme.dart';
import '../services/pictureCache.dart';

/// A picture uploaded in the admin panel: PNG/JPG through [Image], SVG
/// through flutter_svg. The panel saves SVGs under a `.svg` name, so the
/// download URL's path tells the two apart.
///
/// Pictures come from [PictureCache]: one already on disk is drawn in the
/// first frame; one that isn't is downloaded once, kept, and faded in.
class NetworkPicture extends StatefulWidget {
  const NetworkPicture(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    required this.fallback,
    this.loading,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Shown when the picture can't be fetched or decoded.
  final WidgetBuilder fallback;

  /// Shown while the picture downloads; nothing by default.
  final WidgetBuilder? loading;

  static bool isSvg(String url) =>
      Uri.tryParse(url)?.path.toLowerCase().endsWith('.svg') ?? false;

  @override
  State<NetworkPicture> createState() => _NetworkPictureState();
}

class _NetworkPictureState extends State<NetworkPicture> {
  File? _file;
  Future<File>? _download;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(NetworkPicture old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) _resolve();
  }

  void _resolve() {
    _file = PictureCache.fileFor(widget.url);
    _download = _file == null && widget.url.isNotEmpty
        ? PictureCache.fetch(widget.url)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.url.isEmpty) return _box(widget.fallback(context));
    final file = _file;
    if (file != null) return _fromFile(file, fadeIn: false);
    return FutureBuilder<File>(
      future: _download,
      builder: (context, snap) {
        if (snap.hasData) return _fromFile(snap.data!, fadeIn: true);
        if (snap.hasError) return _box(widget.fallback(context));
        return _box(widget.loading?.call(context) ?? const SizedBox.shrink());
      },
    );
  }

  Widget _box(Widget child) =>
      SizedBox(width: widget.width, height: widget.height, child: child);

  Widget _fromFile(File file, {required bool fadeIn}) {
    final Widget picture = NetworkPicture.isSvg(widget.url)
        ? SvgPicture.file(
            file,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
            placeholderBuilder: (_) => _box(const SizedBox.shrink()),
            errorBuilder: (context, _, __) => _box(widget.fallback(context)),
          )
        : Image.file(
            file,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
            errorBuilder: (context, _, __) => _box(widget.fallback(context)),
          );
    if (!fadeIn) return picture;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.base,
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: 0.9 + 0.1 * t, child: child),
      ),
      child: picture,
    );
  }
}
