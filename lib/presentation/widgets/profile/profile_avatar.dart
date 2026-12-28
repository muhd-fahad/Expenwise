import 'package:material_ui/material_ui.dart';

class ProfileAvatar extends StatelessWidget {
  final String? photoUrl;
  final String displayName;
  final double radius;

  const ProfileAvatar({
    super.key,
    required this.displayName,
    this.photoUrl,
    this.radius = 32,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final url = photoUrl?.trim();

    return CircleAvatar(
      radius: radius,
      backgroundColor: colorScheme.primaryContainer,
      foregroundColor: colorScheme.onPrimaryContainer,
      child: ClipOval(
        child: SizedBox.square(
          dimension: radius * 2,
          child: url != null && url.isNotEmpty
              ? Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _fallback(),
                )
              : _fallback(),
        ),
      ),
    );
  }

  Widget _fallback() {
    final name = displayName.trim();

    return Center(
      child: name.isEmpty
          ? Icon(Icons.person_outline, size: radius)
          : Text(
              name.characters.first.toUpperCase(),
              style: TextStyle(
                fontSize: radius * 0.8,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }
}
