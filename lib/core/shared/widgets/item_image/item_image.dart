import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../theming/theming_colors.dart';

class ItemImage extends StatelessWidget {
  final String bucket;
  final String id;
  final double iconSize;
  final int cacheSize;

  static final Map<String, String> _urls = {};
  static final Set<String> _missing = {};

  const ItemImage({
    required this.bucket,
    required this.id,
    this.iconSize = 15,
    this.cacheSize = 75,
    super.key,
  });

  static void invalidate(String bucket, String id) {
    _missing.remove('$bucket/$id');
  }

  Widget _fallback(BuildContext context) {
    return Icon(
      Icons.camera_alt,
      size: iconSize,
      color: context.isDark
          ? ThemingColors.white.withAlpha((0.3 * 255).toInt())
          : ThemingColors.black.withAlpha((0.25 * 255).toInt()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String key = '$bucket/$id';
    if (id.isEmpty || _missing.contains(key)) return _fallback(context);
    final String url = _urls.putIfAbsent(
      key,
          () => Supabase.instance.client.storage
          .from(bucket)
          .getPublicUrl('$id.jpg'),
    );
    return SizedBox.expand(
      child: CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        memCacheWidth: cacheSize,
        memCacheHeight: cacheSize,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        placeholder: (_, _) => const SizedBox.shrink(),
        errorWidget: (ctx, _, _) {
          _missing.add(key);
          return _fallback(ctx);
        },
      ),
    );
  }
}