import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/logout_button.dart';

class PantryScreen extends StatelessWidget {
  const PantryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Despensa'),
        actions: const [LogoutButton()],
      ),
    );
  }
}
