import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/env.dart';
import '../theme/app_colors.dart';

/// Displays a person/driver/license image coming from DVLD.API's `imagePath`
/// field, resolving it against the static-files base URL (see SOP 0.5).
///
/// Fallback order when there is no image: a colored **monogram** built from
/// [name] (initials on a deterministic gradient) if a name is given, otherwise
/// a neutral placeholder icon. Pass a [heroTag] to animate the avatar between
/// a list row and its detail screen.
class NetworkImageWidget extends StatelessWidget {
  final String? imagePath;
  final double size;
  final BoxShape shape;
  final IconData placeholderIcon;
  final String? name;
  final Object? heroTag;

  const NetworkImageWidget({
    super.key,
    required this.imagePath,
    this.size = 56,
    this.shape = BoxShape.circle,
    this.placeholderIcon = Icons.person,
    this.name,
    this.heroTag,
  });

  String? get _fullUrl {
    if (imagePath == null || imagePath!.trim().isEmpty) return null;
    final base = Env.staticFilesBaseUrl.endsWith('/')
        ? Env.staticFilesBaseUrl
        : '${Env.staticFilesBaseUrl}/';
    final path = imagePath!.startsWith('/') ? imagePath!.substring(1) : imagePath!;
    return '$base$path';
  }

  BorderRadius? get _radius =>
      shape == BoxShape.circle ? null : BorderRadius.circular(14);

  @override
  Widget build(BuildContext context) {
    final url = _fullUrl;

    final Widget fallback = (name != null && name!.trim().isNotEmpty)
        ? _monogram(name!.trim())
        : _iconPlaceholder();

    Widget image;
    if (url == null) {
      image = fallback;
    } else {
      image = ClipRRect(
        borderRadius: shape == BoxShape.circle
            ? BorderRadius.circular(size)
            : (_radius ?? BorderRadius.zero),
        child: CachedNetworkImage(
          imageUrl: url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (context, _) => fallback,
          errorWidget: (context, _, __) => fallback,
        ),
      );
    }

    if (heroTag != null) {
      image = Hero(tag: heroTag!, child: image);
    }
    // Avatars are decorative: the entity's name is always shown as adjacent
    // text, so excluding them from the semantics tree avoids duplicate
    // screen-reader announcements.
    return ExcludeSemantics(child: image);
  }

  Widget _iconPlaceholder() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        shape: shape,
        borderRadius: _radius,
      ),
      child:
          Icon(placeholderIcon, color: AppColors.textTertiary, size: size * 0.5),
    );
  }

  Widget _monogram(String value) {
    final colors = AppColors.monogramFor(value);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: colors,
        ),
        shape: shape,
        borderRadius: _radius,
      ),
      child: Text(
        _initials(value),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }

  String _initials(String value) {
    final parts =
        value.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '؟';
    if (parts.length == 1) {
      final w = parts.first;
      return w.length >= 2 ? w.substring(0, 2) : w.substring(0, 1);
    }
    return parts.first.substring(0, 1) + parts[1].substring(0, 1);
  }
}
