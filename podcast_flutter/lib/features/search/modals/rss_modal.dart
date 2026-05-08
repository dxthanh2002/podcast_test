import 'dart:async';
import 'package:flutter/material.dart';

import '../../../widgets/podcast_network_image.dart';
import '../../../services/rss_service.dart';
import '../../../services/api_service.dart';
import '../../../services/local_storage_service.dart';
import '../../../widgets/status_modals.dart';

// ==================== ADD PODCAST MODAL ====================
class ImportRSSModal extends StatefulWidget {
  final String? initialRssUrl;
  final Function(PodcastPreview)? onSubscribe;
  final VoidCallback? onCancel;

  const ImportRSSModal({
    super.key,
    this.initialRssUrl,
    this.onSubscribe,
    this.onCancel,
  });

  @override
  State<ImportRSSModal> createState() => _ImportRSSModalState();
}

class _ImportRSSModalState extends State<ImportRSSModal> {
  late TextEditingController _rssController;
  bool _isDetecting = false;
  bool _isSubscribing = false;
  PodcastPreview? _previewData;
  Timer? _debounceTimer;
  String? _statusMessage;
  int _detectRequestId = 0;

  bool get _hasValidPreview =>
      _previewData != null && _rssController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _rssController = TextEditingController(text: widget.initialRssUrl);

    // Add listener for debounce
    _rssController.addListener(_onUrlChanged);

    // Initial check if URL is provided
    if (widget.initialRssUrl != null && widget.initialRssUrl!.isNotEmpty) {
      _detectRss(widget.initialRssUrl!);
    }
  }

  void _onUrlChanged() {
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer!.cancel();
    }
    _debounceTimer = Timer(const Duration(seconds: 1), () {
      final url = _rssController.text.trim();
      if (url.isEmpty) {
        setState(() {
          _previewData = null;
          _statusMessage = null;
          _isDetecting = false;
        });
        return;
      }
      _detectRss(url);
    });
  }

  Future<void> _detectRss(String url) async {
    final requestId = ++_detectRequestId;
    if (!mounted) return;
    setState(() {
      _isDetecting = true;
      _previewData = null;
      _statusMessage = 'Checking feed...';
    });

    final preview = await RssService().fetchAndParseFeed(url);

    if (!mounted || requestId != _detectRequestId) return;
    setState(() {
      _isDetecting = false;
      if (preview != null) {
        _previewData = preview;
        _statusMessage = 'Feed detected. Ready to follow.';
      } else {
        _statusMessage = 'No valid RSS feed detected yet.';
      }
    });
  }

  Future<void> _handleSubscribe() async {
    if (_previewData == null || _rssController.text.isEmpty) return;

    setState(() {
      _isSubscribing = true;
    });

    final podcastId = await ApiService().addPodcast(_rssController.text.trim());

    if (!mounted) return;
    setState(() {
      _isSubscribing = false;
    });

    if (podcastId != null) {
      await LocalStorageService().addImportedPodcastId(podcastId);

      if (mounted) {
        // Close the import modal first
        Navigator.pop(context);

        // Show success modal
        StatusModal.show(
          context,
          type: StatusType.success,
          title: 'Import Successful',
          message:
              'The podcast "${_previewData!.title}" has been added to your library.',
          buttonText: 'Awesome',
          onButtonPressed: () {
            widget.onSubscribe?.call(_previewData!);
          },
        );
      }
    } else {
      StatusModal.show(
        context,
        type: StatusType.error,
        title: 'Follow Error',
        message:
            'There was a problem adding this podcast to your library. Please try again later.',
        buttonText: 'Close',
      );
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _rssController.removeListener(_onUrlChanged);
    _rssController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A), // slate-900
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(40),
              topRight: Radius.circular(40),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 20,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF334155), // slate-700
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: const Text(
                  'Add Podcast',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF1F5F9), // slate-100
                  ),
                ),
              ),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // RSS Input Field
                      _RssInputField(
                        controller: _rssController,
                        isDetecting: _isDetecting,
                        statusMessage: _statusMessage,
                        hasValidPreview: _hasValidPreview,
                      ),

                      const SizedBox(height: 32),

                      // Preview Section
                      if (_previewData != null) ...[
                        const _PreviewHeader(),
                        const SizedBox(height: 16),
                        _PodcastPreviewCard(preview: _previewData!),
                      ],
                    ],
                  ),
                ),
              ),

              // Footer Buttons
              _FooterButtons(
                isSubscribing: _isSubscribing,
                canSubmit: _hasValidPreview,
                onSubscribe: _handleSubscribe,
                onCancel: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==================== RSS INPUT FIELD ====================
class _RssInputField extends StatelessWidget {
  final TextEditingController controller;
  final bool isDetecting;
  final String? statusMessage;
  final bool hasValidPreview;

  const _RssInputField({
    required this.controller,
    required this.isDetecting,
    required this.statusMessage,
    required this.hasValidPreview,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Input with paste button
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B), // slate-800
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  style: const TextStyle(color: Color(0xFFF1F5F9)),
                  decoration: InputDecoration(
                    hintText: 'RSS Feed URL',
                    hintStyle: const TextStyle(
                      color: Color(0xFF64748B),
                    ), // slate-500
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                ),
              ),
              Container(
                width: 48,
                height: 40,
                margin: const EdgeInsets.only(right: 8),
                child: IconButton(
                  icon: const Icon(
                    Icons.content_paste,
                    color: Color(0xFF3B82F6), // primary-blue
                    size: 20,
                  ),
                  onPressed: () {
                    // Handle paste
                  },
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Auto-detecting indicator
        Row(
          children: [
            Icon(
              Icons.sync,
              size: 14,
              color: isDetecting
                  ? const Color(0xFF3B82F6)
                  : hasValidPreview
                  ? const Color(0xFF60A5FA)
                  : const Color(0xFF94A3B8),
            ),
            const SizedBox(width: 8),
            Text(
              statusMessage ??
                  (isDetecting
                      ? 'Auto-detecting...'
                      : 'Paste a feed URL to preview'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDetecting
                    ? const Color(0xFF3B82F6)
                    : hasValidPreview
                    ? const Color(0xFF60A5FA)
                    : const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ==================== PREVIEW HEADER ====================
class _PreviewHeader extends StatelessWidget {
  const _PreviewHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Text(
          'PREVIEW',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            color: Color(0xFF64748B), // slate-500
          ),
        ),
      ],
    );
  }
}

// ==================== PODCAST PREVIEW CARD ====================
class _PodcastPreviewCard extends StatelessWidget {
  final PodcastPreview preview;

  const _PodcastPreviewCard({required this.preview});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B), // slate-800
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0x80334155), // slate-700 with 50% opacity
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Title and artwork row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Artwork
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: PodcastNetworkImage(
                    imageUrl: preview.artworkUrl,
                    width: 80,
                    height: 80,
                  ),
                ),
                const SizedBox(width: 16),

                // Title and creator
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preview.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF1F5F9), // slate-100
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'by ${preview.creator}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF3B82F6), // primary-blue
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Description
            Text(
              preview.description,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF94A3B8), // slate-400
              ),
            ),

            const SizedBox(height: 12),

            // Metadata
            Row(
              children: [
                _MetadataItem(
                  icon: Icons.rss_feed,
                  label: '${preview.episodeCount} Episodes',
                ),
                const SizedBox(width: 16),
                _MetadataItem(icon: Icons.update, label: preview.frequency),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== METADATA ITEM ====================
class _MetadataItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetadataItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: const Color(0xFF64748B), // slate-500
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B), // slate-500
          ),
        ),
      ],
    );
  }
}

// ==================== FOOTER BUTTONS ====================
class _FooterButtons extends StatelessWidget {
  final bool isSubscribing;
  final bool canSubmit;
  final VoidCallback onSubscribe;
  final VoidCallback onCancel;

  const _FooterButtons({
    required this.isSubscribing,
    required this.canSubmit,
    required this.onSubscribe,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A), // slate-900
      ),
      child: Column(
        children: [
          if (canSubmit)
            ElevatedButton(
              onPressed: isSubscribing ? null : onSubscribe,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 8,
                shadowColor: const Color(0x333B82F6),
              ),
              child: isSubscribing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Follow Podcast',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Valid feed preview required before following.',
                style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              ),
            ),

          // Cancel button
          TextButton(
            onPressed: onCancel,
            style: TextButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF94A3B8), // slate-400
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== PODCAST PREVIEW MODEL ====================
class PodcastPreview {
  final String title;
  final String creator;
  final String description;
  final int episodeCount;
  final String frequency;
  final String artworkUrl;

  PodcastPreview({
    required this.title,
    required this.creator,
    required this.description,
    required this.episodeCount,
    required this.frequency,
    required this.artworkUrl,
  });
}

// ==================== EXTENSION METHOD TO SHOW MODAL ====================
extension AddPodcastModalExtension on BuildContext {
  Future<PodcastPreview?> showAddPodcastModal({
    String? initialRssUrl,
    Function(PodcastPreview)? onSubscribe,
  }) {
    return showModalBottomSheet<PodcastPreview?>(
      context: this,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ImportRSSModal(
          initialRssUrl: initialRssUrl,
          onSubscribe: (preview) {
            onSubscribe?.call(preview);
            // The modal handles its own closing internally.
          },
          onCancel: () {
            Navigator.pop(context, null);
          },
        );
      },
    );
  }
}
