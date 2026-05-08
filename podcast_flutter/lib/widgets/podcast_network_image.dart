// lib/widgets/podcast_network_image.dart
import 'package:flutter/material.dart';

/// A reusable image widget that loads from a URL and shows a styled
/// placeholder when the image fails to load or the URL is empty.
///
/// Drop-in replacement for [DecorationImage] + [NetworkImage] patterns.
/// Handles [SocketException] and other network errors gracefully.
class PodcastNetworkImage extends StatelessWidget {
  const PodcastNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholderIcon = Icons.podcasts,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) {
    final child = _buildChild();

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _buildChild() {
    if (imageUrl.isEmpty) {
      return _Placeholder(width: width, height: height, icon: placeholderIcon);
    }

    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _LoadingPlaceholder(width: width, height: height);
      },
      errorBuilder: (context, error, stackTrace) {
        return _Placeholder(
          width: width,
          height: height,
          icon: placeholderIcon,
        );
      },
    );
  }
}

class _LoadingPlaceholder extends StatelessWidget {
  const _LoadingPlaceholder({this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF1e293b),
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFF3B82F6),
          ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.width, this.height, required this.icon});

  final double? width;
  final double? height;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF1e293b), const Color(0xFF0f172a)],
        ),
      ),
      child: Center(
        child: Icon(icon, color: const Color(0xFF334155), size: 32),
      ),
    );
  }
}
