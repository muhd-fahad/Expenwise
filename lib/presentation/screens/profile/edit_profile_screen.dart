import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_currencies.dart';

import '../../providers/profile_provider.dart';
import '../../widgets/profile/profile_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  late String _currencyCode;

  @override
  void initState() {
    super.initState();

    final profile = context.read<ProfileProvider>().profile;

    _nameController = TextEditingController(text: profile?.displayName ?? '');

    _currencyCode = profile?.currencyCode ?? AppCurrencies.defaultCurrency;
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final provider = context.read<ProfileProvider>();
    final profile = provider.profile;
    if (profile == null) return;

    final success = await provider.updateProfile(
      displayName: _nameController.text.trim(),
      currencyCode: profile.currencyLocked
          ? profile.currencyCode
          : _currencyCode,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Unable to update profile.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.select(
      (ProfileProvider provider) => provider.profile,
    );

    final isUpdating = context.select(
      (ProfileProvider provider) => provider.isUpdating,
    );

    if (profile == null) {
      return const Scaffold(body: Center(child: Text('Profile unavailable')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: ProfileAvatar(
                  displayName: profile.displayName,
                  photoUrl: profile.photoUrl,
                  radius: 44,
                ),
              ),

              const SizedBox(height: 32),

              TextFormField(
                controller: _nameController,
                enabled: !isUpdating,
                maxLength: 60,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Display name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final name = value?.trim() ?? '';

                  if (name.isEmpty) {
                    return 'Display name is required';
                  }

                  if (name.length > 60) {
                    return 'Display name is too long';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  border: OutlineInputBorder(),
                  enabled: false,
                ),
                child: Text(profile.email ?? 'Unavailable'),
              ),

              const SizedBox(height: 24),

              DropdownButtonFormField<String>(
                initialValue: _currencyCode,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Base currency',
                  border: OutlineInputBorder(),
                ),
                items: AppCurrencies.supported.entries
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text('${entry.key} — ${entry.value}'),
                      ),
                    )
                    .toList(),
                onChanged: isUpdating || profile.currencyLocked
                    ? null
                    : (value) {
                        if (value == null) return;

                        setState(() {
                          _currencyCode = value;
                        });
                      },
              ),
              if (profile.currencyLocked) ...[
                const SizedBox(height: 8),

                Text(
                  'Currency cannot be changed after recording '
                  'your first transaction.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],

              const SizedBox(height: 32),

              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: isUpdating ? null : _saveChanges,
                  child: isUpdating
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
