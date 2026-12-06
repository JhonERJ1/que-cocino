import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/logout_button.dart';

class SuggestionsScreen extends StatelessWidget {
  const SuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('¿Qué cocino?'),
        actions: const [LogoutButton()],
      ),
    );
  }
}
