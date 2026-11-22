import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/files/pdf_rasterizer.dart';
import '../domain/attachment.dart';
import '../providers.dart';
import 'attachment_labels.dart';

const pdfPageLimit = 100;
const _lightText = Color(0xFFFFFFFF);

class AttachmentPage extends ConsumerWidget {
  const AttachmentPage({
    super.key,
    required this.attachment,
    required this.index,
    required this.total,
    required this.onZoomChanged,
  });

  final Attachment attachment;
  final int index;
  final int total;
  final ValueChanged<bool> onZoomChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final bytes = ref.watch(attachmentBytesProvider(attachment.id));
    return bytes.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const UnreadableFile(),
      data: (data) {
        if (data == null) return const UnreadableFile();
        if (attachment.isPdf) return PdfPages(bytes: data);
        return Semantics(
          image: true,
          label: l.viewerPageSemantics(
            attachmentKindLabel(l, attachment.kind),
            attachment.fileName,
            index + 1,
            total,
          ),
          child: ZoomableImage(bytes: data, onZoomChanged: onZoomChanged),
        );
      },
    );
  }
}

class UnreadableFile extends StatelessWidget {
  const UnreadableFile({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.warningCircle, color: _lightText, size: 40),
          const SizedBox(height: Space.sm),
          Text(
            l.attachErrCorrupt,
            style: const TextStyle(color: _lightText),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class ZoomableImage extends StatefulWidget {
  const ZoomableImage({
    super.key,
    required this.bytes,
    required this.onZoomChanged,
  });

  final Uint8List bytes;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<ZoomableImage> {
  final _transform = TransformationController();
  var _zoomed = false;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _check() {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed == _zoomed) return;
    _zoomed = zoomed;
    widget.onZoomChanged(zoomed);
  }

  @override
  Widget build(BuildContext context) => InteractiveViewer(
    transformationController: _transform,
    minScale: 1,
    maxScale: 5,
    onInteractionUpdate: (_) => _check(),
    onInteractionEnd: (_) => _check(),
    child: Center(
      child: Image.memory(
        widget.bytes,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const UnreadableFile(),
      ),
    ),
  );
}

class PdfPages extends ConsumerStatefulWidget {
  const PdfPages({super.key, required this.bytes});

  final Uint8List bytes;

  @override
  ConsumerState<PdfPages> createState() => _PdfPagesState();
}

class _PdfPagesState extends ConsumerState<PdfPages> {
  static const _gap = 8.0;

  final _pages = <PdfPageImage>[];
  final _scroll = ScrollController();
  StreamSubscription<PdfPageImage>? _sub;
  var _done = false;
  var _truncated = false;
  var _failed = false;
  var _current = 0;
  var _width = 0.0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_trackPage);
    _sub = ref
        .read(pdfRasterizerProvider)
        .pages(widget.bytes, limit: pdfPageLimit)
        .listen(
          (page) {
            if (!mounted) return;
            setState(() {
              if (_pages.length < pdfPageLimit) {
                _pages.add(page);
              } else {
                _truncated = true;
              }
            });
          },
          onDone: () {
            if (mounted) setState(() => _done = true);
          },
          onError: (Object _) {
            if (mounted) {
              setState(() {
                _failed = true;
                _done = true;
              });
            }
          },
        );
  }

  @override
  void dispose() {
    _sub?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  double _heightOf(PdfPageImage p) => _width * p.height / p.width + _gap;

  void _trackPage() {
    if (_width == 0 || _pages.isEmpty) return;
    final probe = _scroll.offset + _gap + 48;
    var bottom = _gap;
    var page = _pages.length - 1;
    for (var i = 0; i < _pages.length; i++) {
      bottom += _heightOf(_pages[i]);
      if (probe < bottom) {
        page = i;
        break;
      }
    }
    if (page != _current) setState(() => _current = page);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_failed && _pages.isEmpty) return const UnreadableFile();
    if (_pages.isEmpty) return const Center(child: CircularProgressIndicator());
    final total = _done ? _pages.length : null;
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth - _gap * 2;
        return Stack(
          children: [
            ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(_gap),
              itemCount: _pages.length + 1,
              itemBuilder: (context, i) {
                if (i == _pages.length) return _tail(l);
                final p = _pages[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: _gap),
                  child: Semantics(
                    image: true,
                    label: total == null
                        ? l.viewerPdfPageOpen(i + 1)
                        : l.viewerPdfPageSemantics(i + 1, total),
                    child: AspectRatio(
                      aspectRatio: p.width / p.height,
                      child: Image.memory(p.png, fit: BoxFit.fill),
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: Space.sm,
              left: 0,
              right: 0,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xCC000000),
                    borderRadius: BorderRadius.circular(Radii.full),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.md,
                      vertical: Space.xs,
                    ),
                    child: Text(
                      total == null
                          ? l.viewerPdfPageOpen(_current + 1)
                          : l.viewerPdfPageOf(_current + 1, total),
                      style: const TextStyle(color: _lightText),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _tail(AppLocalizations l) {
    if (_truncated) {
      return Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Text(
          l.viewerPdfTruncated(pdfPageLimit),
          textAlign: TextAlign.center,
          style: const TextStyle(color: _lightText),
        ),
      );
    }
    if (_failed) {
      return Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Text(
          l.attachErrCorrupt,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _lightText),
        ),
      );
    }
    if (_done) return const SizedBox.shrink();
    return const Padding(
      padding: EdgeInsets.all(Space.lg),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
