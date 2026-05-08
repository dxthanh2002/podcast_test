// paste_url_modal.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/youtube_download_service.dart';
import '../../../widgets/podcast_network_image.dart';

// ==================== DOWNLOAD STATE ====================
enum _DownloadState { idle, validating, preview, downloading, done, error }

// ==================== PASTE URL MODAL ====================
class PasteUrlModal extends StatefulWidget {
  final Function(String url)? onCheckLink;
  final Function(String url)? onAddToLibrary;
  final VoidCallback? onDownloadComplete;

  const PasteUrlModal({
    super.key,
    this.onCheckLink,
    this.onAddToLibrary,
    this.onDownloadComplete,
  });

  @override
  State<PasteUrlModal> createState() => _PasteUrlModalState();
}

class _PasteUrlModalState extends State<PasteUrlModal> {
  final TextEditingController _urlController = TextEditingController();
  final _ytService = YoutubeDownloadService();

  _DownloadState _state = _DownloadState.idle;
  YtVideoInfo? _videoInfo;
  double _downloadProgress = 0.0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _urlController.addListener(() => setState(() {}));
  }

  // --- Check Link ---
  Future<void> _onCheckLink() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    if (!YoutubeDownloadService.isValidYoutubeUrl(url)) {
      setState(() {
        _state = _DownloadState.error;
        _errorMessage = 'Invalid YouTube URL. Please paste a valid link.';
      });
      return;
    }

    setState(() {
      _state = _DownloadState.validating;
      _errorMessage = null;
    });

    try {
      final info = await _ytService.getVideoInfo(url);
      setState(() {
        _videoInfo = info;
        _state = _DownloadState.preview;
      });
    } catch (e) {
      setState(() {
        _state = _DownloadState.error;
        _errorMessage = 'Could not fetch video info. Check the URL.';
      });
    }
  }

  // --- Download Audio ---
  Future<void> _onDownloadAudio() async {
    final url = _urlController.text.trim();
    setState(() {
      _state = _DownloadState.downloading;
      _downloadProgress = 0.0;
    });

    try {
      await _ytService.downloadAudio(
        url,
        onProgress: (progress) {
          setState(() => _downloadProgress = progress);
        },
      );
      setState(() => _state = _DownloadState.done);
      widget.onDownloadComplete?.call();
    } catch (e) {
      setState(() {
        _state = _DownloadState.error;
        _errorMessage = 'Download failed: ${e.toString().replaceAll('Exception: ', '')}';
      });
    }
  }

  Future<void> _pasteFromClipboard() async {
    final clipboardData = await Clipboard.getData('text/plain');
    if (clipboardData?.text != null && clipboardData!.text!.isNotEmpty) {
      setState(() {
        _urlController.text = clipboardData.text!;
      });
    }
  }

  void _reset() {
    setState(() {
      _urlController.clear();
      _state = _DownloadState.idle;
      _videoInfo = null;
      _downloadProgress = 0.0;
      _errorMessage = null;
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 30,
                offset: Offset(0, -8),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 48,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFF334155),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      const Text(
                        'Paste YouTube Link',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF1F5F9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Download audio from YouTube videos',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Input Field
                      _buildInputField(),
                      const SizedBox(height: 20),

                      // Error Message
                      if (_state == _DownloadState.error && _errorMessage != null)
                        _buildErrorMessage(),

                      // Validating State
                      if (_state == _DownloadState.validating)
                        _buildValidatingState(),

                      // Check Link Button (only when idle or error)
                      if (_state == _DownloadState.idle ||
                          _state == _DownloadState.error)
                        _buildCheckButton(),

                      // Preview Card
                      if (_state == _DownloadState.preview ||
                          _state == _DownloadState.downloading ||
                          _state == _DownloadState.done) ...[
                        const SizedBox(height: 12),
                        _buildPreviewCard(),
                        const SizedBox(height: 20),
                      ],

                      // Download Button
                      if (_state == _DownloadState.preview)
                        _buildDownloadButton(),

                      // Download Progress
                      if (_state == _DownloadState.downloading)
                        _buildDownloadProgress(),

                      // Done State
                      if (_state == _DownloadState.done) _buildDoneState(),
                    ],
                  ),
                ),
              ),

              // Bottom safe area
              SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInputField() {
    final bool isDisabled = _state == _DownloadState.downloading;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _urlController.text.isNotEmpty
              ? const Color(0x803B82F6)
              : const Color(0x80334155),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _urlController,
              enabled: !isDisabled,
              style: const TextStyle(
                color: Color(0xFFF1F5F9),
                fontSize: 15,
              ),
              decoration: const InputDecoration(
                hintText: 'https://youtube.com/watch?v=...',
                hintStyle: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 14,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 4),
            child: IconButton(
              icon: const Icon(
                Icons.content_paste_rounded,
                color: Color(0xFF3B82F6),
                size: 22,
              ),
              onPressed: isDisabled ? null : _pasteFromClipboard,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFEF4444).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                color: Color(0xFFFCA5A5),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidatingState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: const Center(
        child: Column(
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                color: Color(0xFF3B82F6),
                strokeWidth: 3,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Fetching video info...',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _urlController.text.trim().isEmpty ? null : _onCheckLink,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3B82F6),
          disabledBackgroundColor: const Color(0xFF334155),
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_rounded, size: 20),
            SizedBox(width: 8),
            Text(
              'Check Link',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewCard() {
    if (_videoInfo == null) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF334155).withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(13),
              topRight: Radius.circular(13),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: PodcastNetworkImage(
                imageUrl: _videoInfo!.thumbnailUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Info
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _videoInfo!.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF1F5F9),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      color: Color(0xFF64748B),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _videoInfo!.author,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF94A3B8),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_videoInfo!.duration.isNotEmpty) ...[
                      const Icon(
                        Icons.schedule,
                        color: Color(0xFF64748B),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _videoInfo!.duration,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'VALID YOUTUBE VIDEO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _onDownloadAudio,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF10B981),
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.download_rounded, size: 22),
            SizedBox(width: 8),
            Text(
              'Download Audio',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDownloadProgress() {
    final percent = (_downloadProgress * 100).toInt();
    return Column(
      children: [
        // Progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _downloadProgress,
            minHeight: 8,
            backgroundColor: const Color(0xFF334155),
            valueColor: const AlwaysStoppedAnimation<Color>(
              Color(0xFF3B82F6),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Downloading... $percent%',
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDoneState() {
    return Column(
      children: [
        // Success message
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.3),
            ),
          ),
          child: const Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF10B981), size: 24),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Audio downloaded successfully!\nCheck your Downloads tab in Library.',
                  style: TextStyle(
                    color: Color(0xFF6EE7B7),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _reset,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF94A3B8),
                  side: const BorderSide(color: Color(0xFF334155)),
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Download Another'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ==================== EXTENSION METHOD ====================
extension PasteUrlModalExtension on BuildContext {
  Future<String?> showPasteUrlModal({
    Function(String url)? onCheckLink,
    Function(String url)? onAddToLibrary,
    VoidCallback? onDownloadComplete,
  }) {
    return showModalBottomSheet<String?>(
      context: this,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(this).size.width),
      builder: (context) {
        return PasteUrlModal(
          onCheckLink: onCheckLink,
          onAddToLibrary: onAddToLibrary,
          onDownloadComplete: onDownloadComplete,
        );
      },
    );
  }
}
