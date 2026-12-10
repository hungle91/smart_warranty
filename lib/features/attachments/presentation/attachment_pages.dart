import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/viewer_colors.dart';
import '../../../core/files/pdf_rasterizer.dart';
import '../domain/attachment.dart';
import '../providers.dart';
import 'attachment_labels.dart';

const pdfPageLimit = 100;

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
        if (attachment.isPdf) {
          return PdfPages(bytes: data, onZoomChanged: onZoomChanged);
        }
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
          const Icon(
            AppIcons.warningCircle,
            color: ViewerColors.text,
            size: 40,
          ),
          const SizedBox(height: Space.sm),
          Text(
            l.attachErrCorrupt,
            style: const TextStyle(color: ViewerColors.text),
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

class _ZoomableImageState extends State<ZoomableImage>
    with SingleTickerProviderStateMixin {
  static const _doubleTapScale = 2.5;

  final _transform = TransformationController();
  late final _animation = AnimationController(vsync: this)..addListener(_step);
  var _tween = Matrix4Tween();
  var _tapAt = Offset.zero;
  var _zoomed = false;

  @override
  void dispose() {
    _animation.dispose();
    _transform.dispose();
    super.dispose();
  }

  void _step() {
    _transform.value = _tween.transform(
      Motion.curve.transform(_animation.value),
    );
    _check();
  }

  void _toggle() {
    const s = _doubleTapScale;
    // Inside the viewport -p·(s-1) is always within the boundary, so no clamp.
    final end = _zoomed
        ? Matrix4.identity()
        : (Matrix4.diagonal3Values(s, s, 1)
            ..setTranslationRaw(-_tapAt.dx * (s - 1), -_tapAt.dy * (s - 1), 0));
    _tween = Matrix4Tween(begin: _transform.value.clone(), end: end);
    _animation
      ..duration = motionDuration(context, Motion.base)
      ..forward(from: 0);
  }

  void _check() {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed == _zoomed) return;
    _zoomed = zoomed;
    widget.onZoomChanged(zoomed);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onDoubleTapDown: (d) => _tapAt = d.localPosition,
    onDoubleTap: _toggle,
    child: InteractiveViewer(
      transformationController: _transform,
      minScale: 1,
      maxScale: 5,
      onInteractionStart: (_) => _animation.stop(),
      onInteractionUpdate: (_) => _check(),
      onInteractionEnd: (_) => _check(),
      child: Center(
        child: Image.memory(
          widget.bytes,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const UnreadableFile(),
        ),
      ),
    ),
  );
}

class _PdfPage {
  _PdfPage(this.width, this.height, this.png);

  final int width;
  final int height;

  /// Dropped for pages far from the one on screen, rendered again on demand.
  Uint8List? png;
}

class PdfPages extends ConsumerStatefulWidget {
  const PdfPages({super.key, required this.bytes, this.onZoomChanged});

  final Uint8List bytes;
  final ValueChanged<bool>? onZoomChanged;

  @override
  ConsumerState<PdfPages> createState() => _PdfPagesState();
}

class _PdfPagesState extends ConsumerState<PdfPages>
    with SingleTickerProviderStateMixin {
  static const _gap = 8.0;
  static const _maxZoom = 3.0;
  static const _doubleTapZoom = 2.0;
  static const _lookahead = 4;
  static const _keepBehind = 2;

  final _pages = <_PdfPage>[];
  final _reloading = <int>{};
  final _scroll = ScrollController();
  final _hScroll = ScrollController();
  final _pointers = <int, Offset>{};
  StreamSubscription<PdfPageImage>? _sub;
  var _done = false;
  var _truncated = false;
  var _failed = false;
  var _current = 0;
  var _viewport = Size.zero;
  var _zoom = 1.0;
  var _pinchDistance = 0.0;
  var _pinchZoom = 1.0;
  late final _zoomAnimation = AnimationController(vsync: this)
    ..addListener(_zoomStep);
  var _zoomFrom = 1.0;
  var _zoomTo = 1.0;
  var _tapAt = Offset.zero;

  bool get _pinching => _pointers.length >= 2;
  double get _pageWidth => _viewport.width * _zoom - _gap * 2;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_trackPage);
    _sub = ref
        .read(pdfRasterizerProvider)
        .pages(widget.bytes, limit: pdfPageLimit)
        .listen(
          _onPage,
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
    _zoomAnimation.dispose();
    _scroll.dispose();
    _hScroll.dispose();
    super.dispose();
  }

  void _onPage(PdfPageImage page) {
    if (!mounted) return;
    setState(() {
      if (_pages.length < pdfPageLimit) {
        _pages.add(_PdfPage(page.width, page.height, page.png));
      } else {
        _truncated = true;
      }
      _balance();
    });
  }

  /// Keeps a few pages around the current one decoded and pauses rasterizing
  /// once enough pages are ready ahead of the reader.
  void _balance() {
    final sub = _sub;
    if (sub != null) {
      final ahead = _pages.length - 1 - _current;
      if (ahead >= _lookahead && !sub.isPaused) sub.pause();
      if (ahead < _lookahead && sub.isPaused) sub.resume();
    }
    for (var i = 0; i < _pages.length; i++) {
      final inWindow =
          i >= _current - _keepBehind && i <= _current + _lookahead + 2;
      if (!inWindow) _pages[i].png = null;
    }
  }

  Future<void> _reload(int index) async {
    if (!_reloading.add(index)) return;
    final page = await ref
        .read(pdfRasterizerProvider)
        .page(widget.bytes, index: index);
    _reloading.remove(index);
    if (!mounted || page == null || index >= _pages.length) return;
    setState(() => _pages[index].png = page.png);
  }

  double _heightOf(_PdfPage p) => _pageWidth * p.height / p.width + _gap;

  void _trackPage() {
    if (_viewport.width == 0 || _pages.isEmpty) return;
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
    if (page == _current) return;
    setState(() {
      _current = page;
      _balance();
    });
  }

  void _pointerDown(PointerDownEvent e) {
    _zoomAnimation.stop();
    _pointers[e.pointer] = e.position;
    if (_pointers.length == 2) {
      _pinchDistance = _spread();
      _pinchZoom = _zoom;
      setState(() {});
    }
  }

  void _pointerMove(PointerMoveEvent e) {
    if (!_pointers.containsKey(e.pointer)) return;
    _pointers[e.pointer] = e.position;
    if (!_pinching || _pinchDistance == 0) return;
    final next = (_pinchZoom * _spread() / _pinchDistance).clamp(1.0, _maxZoom);
    if (next != _zoom) _setZoom(next);
  }

  void _pointerEnd(PointerEvent e) {
    if (_pointers.remove(e.pointer) != null && _pointers.length < 2) {
      setState(() {});
    }
  }

  double _spread() {
    final points = _pointers.values.take(2).toList();
    return (points[0] - points[1]).distance;
  }

  void _toggleZoom() {
    _zoomFrom = _zoom;
    _zoomTo = _zoom > 1.01 ? 1.0 : _doubleTapZoom;
    _zoomAnimation
      ..duration = motionDuration(context, Motion.base)
      ..forward(from: 0);
  }

  void _zoomStep() {
    final t = Motion.curve.transform(_zoomAnimation.value);
    _setZoom(_zoomFrom + (_zoomTo - _zoomFrom) * t, focal: _tapAt);
  }

  /// Keeps [focal] (in viewport coordinates) still; without it, pinch keeps
  /// the top edge and the horizontal centre.
  void _setZoom(double zoom, {Offset? focal}) {
    final ratio = zoom / _zoom;
    final wasZoomed = _zoom > 1.01;
    final fx = focal?.dx ?? _viewport.width / 2;
    final fy = focal?.dy ?? 0.0;
    final vOffset = _scroll.hasClients
        ? (_scroll.offset + fy) * ratio - fy
        : 0.0;
    final hCenter = _hScroll.hasClients
        ? (_hScroll.offset + fx) * ratio - fx
        : 0.0;
    setState(() => _zoom = zoom);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scroll.hasClients) {
        _scroll.jumpTo(
          vOffset.clamp(0.0, _scroll.position.maxScrollExtent).toDouble(),
        );
      }
      if (_hScroll.hasClients) {
        _hScroll.jumpTo(
          hCenter.clamp(0.0, _hScroll.position.maxScrollExtent).toDouble(),
        );
      }
    });
    final zoomed = zoom > 1.01;
    if (zoomed != wasZoomed) widget.onZoomChanged?.call(zoomed);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_failed && _pages.isEmpty) return const UnreadableFile();
    if (_pages.isEmpty) return const Center(child: CircularProgressIndicator());
    final total = _done ? _pages.length : null;
    return LayoutBuilder(
      builder: (context, constraints) {
        _viewport = constraints.biggest;
        return Stack(
          children: [
            GestureDetector(
              onDoubleTapDown: (d) => _tapAt = d.localPosition,
              onDoubleTap: _toggleZoom,
              child: Listener(
                onPointerDown: _pointerDown,
                onPointerMove: _pointerMove,
                onPointerUp: _pointerEnd,
                onPointerCancel: _pointerEnd,
                child: SingleChildScrollView(
                  controller: _hScroll,
                  scrollDirection: Axis.horizontal,
                  physics: _pinching
                      ? const NeverScrollableScrollPhysics()
                      : const ClampingScrollPhysics(),
                  child: SizedBox(
                    width: _viewport.width * _zoom,
                    height: _viewport.height,
                    child: ListView.builder(
                      controller: _scroll,
                      physics: _pinching
                          ? const NeverScrollableScrollPhysics()
                          : null,
                      padding: const EdgeInsets.all(_gap),
                      itemCount: _pages.length + 1,
                      itemBuilder: (context, i) => i == _pages.length
                          ? _tail(l)
                          : _pageTile(l, i, total),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: Space.sm,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ViewerColors.background.withValues(alpha: 0.8),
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
                        style: const TextStyle(color: ViewerColors.text),
                      ),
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

  Widget _pageTile(AppLocalizations l, int i, int? total) {
    final p = _pages[i];
    final png = p.png;
    if (png == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reload(i));
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: _gap),
      child: Semantics(
        image: true,
        label: total == null
            ? l.viewerPdfPageOpen(i + 1)
            : l.viewerPdfPageSemantics(i + 1, total),
        child: ColoredBox(
          color: ViewerColors.paper,
          child: AspectRatio(
            aspectRatio: p.width / p.height,
            child: png == null
                ? null
                : Image.memory(png, fit: BoxFit.fill, gaplessPlayback: true),
          ),
        ),
      ),
    );
  }

  Widget _tail(AppLocalizations l) {
    if (_truncated) {
      return Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Text(
          l.viewerPdfTruncated(pdfPageLimit),
          textAlign: TextAlign.center,
          style: const TextStyle(color: ViewerColors.text),
        ),
      );
    }
    if (_failed) {
      return Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Text(
          l.attachErrCorrupt,
          textAlign: TextAlign.center,
          style: const TextStyle(color: ViewerColors.text),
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
