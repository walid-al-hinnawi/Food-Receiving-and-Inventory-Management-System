import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/errors/app_exception.dart';
import '../../auth/application/auth_controller.dart';
import '../data/receipt.dart';
import '../data/receipt_repository.dart';
import '../../../l10n/app_localizations_context.dart';

class AttachmentGallery extends ConsumerStatefulWidget {
  const AttachmentGallery({
    required this.itemId,
    required this.receiptOwnerId,
    required this.canUpload,
    required this.canDelete,
    super.key,
  });

  final String itemId;
  final String receiptOwnerId;
  final bool canUpload;
  final bool canDelete;

  @override
  ConsumerState<AttachmentGallery> createState() => _AttachmentGalleryState();
}

class _AttachmentGalleryState extends ConsumerState<AttachmentGallery> {
  final _picker = ImagePicker();
  final List<_PendingImage> _pending = [];
  bool _isUploading = false;
  String? _selectionError;

  bool get _hasCamera =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _chooseImages() async {
    setState(() => _selectionError = null);
    try {
      final picked = await _selectFiles();
      if (picked.isEmpty) return;
      final prepared = <_PendingImage>[];
      for (final image in picked) {
        final value = await _prepare(image);
        if (value != null) prepared.add(value);
      }
      if (mounted && prepared.isNotEmpty) {
        setState(() => _pending.addAll(prepared));
      }
    } catch (error) {
      if (mounted) {
        setState(() => _selectionError = _errorMessage(context, error));
      }
    }
  }

  Future<void> _takePhoto() async {
    setState(() => _selectionError = null);
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (picked == null) return;
      final image = await _prepare(picked);
      if (image != null && mounted) setState(() => _pending.add(image));
    } catch (error) {
      if (mounted) {
        setState(() => _selectionError = _errorMessage(context, error));
      }
    }
  }

  Future<List<XFile>> _selectFiles() async {
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      return _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
    }

    final files = await FilePicker.pickFiles(type: FileType.image);
    return files.map((file) => file.xFile).toList(growable: false);
  }

  Future<_PendingImage?> _prepare(XFile picked) async {
    final extension = _extension(picked.name);
    if (extension != 'jpg' && extension != 'jpeg' && extension != 'png') {
      throw const FormatException('Choose a JPEG or PNG image.');
    }

    var bytes = await picked.readAsBytes();
    var filename = picked.name;
    var contentType = extension == 'png' ? 'image/png' : 'image/jpeg';
    if (bytes.isEmpty) {
      throw const FormatException('The selected image is empty.');
    }

    final isMobileCompressor =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS);
    if (isMobileCompressor && (extension == 'jpg' || extension == 'jpeg')) {
      final compressed = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 1920,
        minHeight: 1920,
        quality: 82,
        format: CompressFormat.jpeg,
      );
      if (compressed.isNotEmpty && compressed.length < bytes.length) {
        bytes = Uint8List.fromList(compressed);
      }
    }

    if (bytes.length > 10 * 1024 * 1024) {
      throw const FormatException(
        'Each image must be 10 MB or smaller. Try a smaller image.',
      );
    }

    if (extension == 'jpg' || extension == 'jpeg') {
      contentType = 'image/jpeg';
    }
    if (filename.trim().isEmpty) {
      filename = 'receipt-image.$extension';
    }
    return _PendingImage(
      filename: filename,
      contentType: contentType,
      bytes: bytes,
    );
  }

  Future<void> _uploadPending() async {
    if (_isUploading || _pending.isEmpty) return;
    setState(() => _isUploading = true);
    var succeeded = 0;
    var failed = 0;
    for (final image in List<_PendingImage>.of(_pending)) {
      if (!mounted) break;
      try {
        await _uploadImage(image);
        succeeded++;
      } catch (_) {
        failed++;
      }
    }
    if (mounted) {
      setState(() => _isUploading = false);
      final messages = [
        if (succeeded > 0) context.l10n.imagesUploaded(succeeded),
        if (failed > 0) context.l10n.imageUploadsFailed(failed),
      ];
      final message = messages.join('. ');
      if (message.isNotEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$message.')));
      }
    }
  }

  Future<void> _uploadImage(_PendingImage image) async {
    setState(() {
      image.progress = 0;
      image.error = null;
    });
    try {
      await ref
          .read(receiptRepositoryProvider)
          .uploadAttachment(
            itemId: widget.itemId,
            filename: image.filename,
            contentType: image.contentType,
            bytes: image.bytes,
            onSendProgress: (sent, total) {
              if (!mounted || total <= 0) return;
              setState(() => image.progress = sent / total);
            },
          );
      if (mounted) {
        setState(() => _pending.remove(image));
        ref.invalidate(receiptAttachmentsProvider(widget.itemId));
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          image.progress = null;
          image.error = _errorMessage(context, error);
        });
      }
      rethrow;
    }
  }

  Future<void> _retryUpload(_PendingImage image) async {
    try {
      await _uploadImage(image);
    } catch (_) {
      // The failed image retains its inline error so the user can retry again.
    }
  }

  Future<void> _delete(ReceiptAttachment attachment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deletePhotographConfirm),
        content: Text(attachment.originalFilename),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.keep),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(receiptRepositoryProvider).deleteAttachment(attachment.id);
      ref.invalidate(receiptAttachmentsProvider(widget.itemId));
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.photographDeleted)));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_errorMessage(context, error))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).valueOrNull?.user;
    final roles = user?.roles ?? const <String>{};
    final attachments = ref.watch(receiptAttachmentsProvider(widget.itemId));
    final canUpload =
        widget.canUpload &&
        (roles.contains('ADMIN') ||
            (roles.contains('RECEIVER') && user?.id == widget.receiptOwnerId) ||
            roles.contains('QUALITY_INSPECTOR'));
    final canDelete =
        widget.canDelete &&
        (roles.contains('ADMIN') ||
            (roles.contains('RECEIVER') && user?.id == widget.receiptOwnerId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canUpload)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_hasCamera)
                OutlinedButton.icon(
                  onPressed: _isUploading ? null : _takePhoto,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: Text(context.l10n.addPhotograph),
                ),
              OutlinedButton.icon(
                onPressed: _isUploading ? null : _chooseImages,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  _hasCamera
                      ? context.l10n.chooseFromGallery
                      : context.l10n.chooseImages,
                ),
              ),
            ],
          ),
        if (_selectionError != null) ...[
          const SizedBox(height: 8),
          Text(
            _selectionError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        if (_pending.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            context.l10n.uploadReady,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          _PendingImageGallery(
            images: _pending,
            isUploading: _isUploading,
            onRemove: (image) => setState(() => _pending.remove(image)),
            onRetry: _retryUpload,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.icon(
              onPressed: _isUploading ? null : _uploadPending,
              icon: _isUploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              label: Text(
                _isUploading
                    ? context.l10n.uploading
                    : context.l10n.uploadImages,
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        attachments.when(
          loading: () => const LinearProgressIndicator(),
          error: (error, stackTrace) => Row(
            children: [
              Expanded(child: Text(_errorMessage(context, error))),
              IconButton(
                tooltip: context.l10n.retryLoadingImages,
                onPressed: () =>
                    ref.invalidate(receiptAttachmentsProvider(widget.itemId)),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          data: (files) => files.isEmpty
              ? Text(context.l10n.noPhotographs)
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth < 500 ? 132.0 : 176.0;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final file in files)
                          _AttachmentTile(
                            attachment: file,
                            width: width,
                            canDelete: canDelete,
                            onDelete: () => _delete(file),
                          ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _PendingImageGallery extends StatelessWidget {
  const _PendingImageGallery({
    required this.images,
    required this.isUploading,
    required this.onRemove,
    required this.onRetry,
  });

  final List<_PendingImage> images;
  final bool isUploading;
  final ValueChanged<_PendingImage> onRemove;
  final Future<void> Function(_PendingImage) onRetry;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth < 500 ? 132.0 : 176.0;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final image in images)
            SizedBox(
              width: width,
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(
                      aspectRatio: 1.25,
                      child: Image.memory(image.bytes, fit: BoxFit.cover),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        image.filename,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (image.progress != null)
                      LinearProgressIndicator(value: image.progress),
                    if (image.error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          image.error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: image.error == null
                            ? context.l10n.removeImage
                            : context.l10n.retryUpload,
                        onPressed: isUploading
                            ? null
                            : image.error == null
                            ? () => onRemove(image)
                            : () => onRetry(image),
                        icon: Icon(
                          image.error == null ? Icons.close : Icons.refresh,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _AttachmentTile extends ConsumerStatefulWidget {
  const _AttachmentTile({
    required this.attachment,
    required this.width,
    required this.canDelete,
    required this.onDelete,
  });

  final ReceiptAttachment attachment;
  final double width;
  final bool canDelete;
  final VoidCallback onDelete;

  @override
  ConsumerState<_AttachmentTile> createState() => _AttachmentTileState();
}

class _AttachmentTileState extends ConsumerState<_AttachmentTile> {
  late Future<Uint8List> _image;

  @override
  void initState() {
    super.initState();
    _image = _loadImage();
  }

  Future<Uint8List> _loadImage() => ref
      .read(receiptRepositoryProvider)
      .downloadAttachment(widget.attachment.id);

  void _retryLoad() => setState(() => _image = _loadImage());

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => _viewImage(context),
            child: AspectRatio(
              aspectRatio: 1.25,
              child: FutureBuilder(
                future: _image,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: IconButton(
                        tooltip: context.l10n.retryImageDownload,
                        onPressed: _retryLoad,
                        icon: const Icon(Icons.broken_image_outlined),
                      ),
                    );
                  }
                  return Image.memory(
                    snapshot.data!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image_outlined),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 0),
            child: Text(
              widget.attachment.originalFilename,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => _viewImage(context),
                  child: Text(context.l10n.view),
                ),
              ),
              if (widget.canDelete)
                IconButton(
                  tooltip: context.l10n.deletePhotograph,
                  onPressed: widget.onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),
        ],
      ),
    ),
  );

  Future<void> _viewImage(BuildContext context) async {
    try {
      final bytes = await _image;
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            widget.attachment.originalFilename,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          content: SizedBox(
            width: 760,
            height: 520,
            child: InteractiveViewer(
              child: Center(child: Image.memory(bytes, fit: BoxFit.contain)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.close),
            ),
          ],
        ),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_errorMessage(context, error))));
      }
    }
  }
}

class _PendingImage {
  _PendingImage({
    required this.filename,
    required this.contentType,
    required this.bytes,
  });

  final String filename;
  final String contentType;
  final Uint8List bytes;
  double? progress;
  String? error;
}

String _extension(String filename) {
  final index = filename.lastIndexOf('.');
  return index < 0 ? '' : filename.substring(index + 1).toLowerCase();
}

String _errorMessage(BuildContext context, Object error) {
  if (error is FormatException) {
    return switch (error.message) {
      'Choose a JPEG or PNG image.' => context.l10n.chooseJpegPng,
      'The selected image is empty.' => context.l10n.emptyImage,
      'Each image must be 10 MB or smaller. Try a smaller image.' =>
        context.l10n.imageSizeLimit,
      _ => context.l10n.imageOperationFailed,
    };
  }
  return localizedErrorMessage(
    context,
    error,
    fallback: context.l10n.imageOperationFailed,
  );
}
