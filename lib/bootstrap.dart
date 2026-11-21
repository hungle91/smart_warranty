import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

/// Init order (design section 10): DB/settings first; RevenueCat, Firebase, scheduler after first frame.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: SmartWarrantyApp()));
}
