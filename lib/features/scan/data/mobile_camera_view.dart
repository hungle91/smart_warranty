import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';

/// Camera preview with a flash toggle, which is hidden when the phone has no
/// flash. Calls [onCode] for each detection; the caller decides when to stop.
class MobileCameraView extends StatefulWidget {
  const MobileCameraView({super.key, required this.onCode});

  final ValueChanged<String> onCode;

  @override
  State<MobileCameraView> createState() => _MobileCameraViewState();
}

class _MobileCameraViewState extends State<MobileCameraView> {
  // noDuplicates would not fire again for the same code after its sheet closes.
  final _controller = MobileScannerController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          errorBuilder: (context, _) => ColoredBox(
            color: Colors.black,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(Space.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      AppIcons.warningCircle,
                      size: 40,
                      color: Colors.white,
                    ),
                    const SizedBox(height: Space.md),
                    Text(
                      l.codeCameraError,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          onDetect: (capture) {
            for (final barcode in capture.barcodes) {
              final value = barcode.rawValue;
              if (value != null && value.isNotEmpty) {
                widget.onCode(value);
                return;
              }
            }
          },
        ),
        // The scaffold's top padding includes the transparent AppBar, which
        // would otherwise cover and swallow taps on the button.
        SafeArea(
          child: Align(
            alignment: AlignmentDirectional.topEnd,
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, state, _) {
                  if (state.torchState == TorchState.unavailable) {
                    return const SizedBox.shrink();
                  }
                  return IconButton.filledTonal(
                    tooltip: l.codeFlashTooltip,
                    isSelected: state.torchState == TorchState.on,
                    icon: const Icon(AppIcons.flashlight),
                    onPressed: () => _controller.toggleTorch(),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
