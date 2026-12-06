import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/logout_button.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
        actions: const [LogoutButton()],
      ),
    );
  }
}
