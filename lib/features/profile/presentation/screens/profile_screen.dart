// lib/features/profile/presentation/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibana/core/theme/vibana_theme.dart';
import 'package:vibana/core/widgets/primary_button.dart';
import 'package:vibana/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibana/features/auth/domain/entities/user_profile.dart';

class ProfileScreen extends ConsumerStatefulWidget { // Changed to StatefulWidget
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _fullNameController;
  // late TextEditingController _bioController; // For later

  bool _isEditing = false;
  bool _isLoadingUpdateRequest = false;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController();
    // _bioController = TextEditingController();

    // Initialize controllers with current profile data when the widget is built
    // We need to do this after the first frame, or when data is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProfile = ref.read(userProfileProvider).asData?.value;
      if (userProfile != null) {
        _fullNameController.text = userProfile.fullName ?? '';
        // _bioController.text = userProfile.bio ?? '';
      }
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    // _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfileChanges() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoadingUpdateRequest = true;
      });

      final success = await ref.read(userProfileProvider.notifier).updateProfileData(
        fullName: _fullNameController.text.trim(),
        // bio: _bioController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _isLoadingUpdateRequest = false;
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: VibanaColors.success),
        );
        setState(() {
          _isEditing = false; // Exit editing mode
        });
      } else {
        // Error is handled by the provider setting state to AsyncError
        // We can show a generic message or get specific error from provider state
        final error = ref.read(userProfileProvider).error;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: ${error ?? "Unknown error"}'), backgroundColor: VibanaColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProfileState = ref.watch(userProfileProvider);
    final textTheme = Theme.of(context).textTheme;

    // This ensures controllers are updated if profile data changes from elsewhere
    ref.listen<AsyncValue<UserProfile?>>(userProfileProvider, (previous, next) {
      final userProfile = next.asData?.value;
      if (userProfile != null && mounted) { // Ensure widget is still mounted
        if (_fullNameController.text != (userProfile.fullName ?? '')) {
          _fullNameController.text = userProfile.fullName ?? '';
        }
        // if (_bioController.text != (userProfile.bio ?? '')) {
        //   _bioController.text = userProfile.bio ?? '';
        // }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Profile' : 'My Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (userProfileState.hasValue && userProfileState.value != null) // Only show edit if profile loaded
            _isEditing
                ? IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                // Reset fields to original values from provider and exit editing
                final userProfile = ref.read(userProfileProvider).asData?.value;
                if (userProfile != null) {
                  _fullNameController.text = userProfile.fullName ?? '';
                }
                setState(() => _isEditing = false);
              },
            )
                : IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                // Populate controllers before entering editing mode
                final userProfile = userProfileState.asData?.value;
                if (userProfile != null) {
                  _fullNameController.text = userProfile.fullName ?? '';
                }
                setState(() => _isEditing = true);
              },
            ),
        ],
      ),
      body: userProfileState.when(
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text('Profile not found.'));
          }
          // If not editing, ensure controllers reflect current profile data
          // This handles cases where data might have been refreshed.
          if (!_isEditing && _fullNameController.text != (profile.fullName ?? '')) {
            WidgetsBinding.instance.addPostFrameCallback((_) { // Update after build
              if(mounted) _fullNameController.text = profile.fullName ?? '';
            });
          }


          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  GestureDetector(
                    onTap: () {
                      // TODO: Implement image picker for avatar
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profile picture upload coming soon!')),
                      );
                    },
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey.shade300,
                      // TODO: Display actual profile.avatarUrl if available
                      // backgroundImage: profile.avatarUrl != null ? NetworkImage(profile.avatarUrl!) : null,
                      child: profile.avatarUrl == null
                          ? Text(
                        profile.fullName?.isNotEmpty == true
                            ? profile.fullName![0].toUpperCase()
                            : 'U',
                        style: const TextStyle(fontSize: 50, color: Colors.white70),
                      )
                          : null, // Handled by backgroundImage
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (_isEditing) ...[
                    TextFormField(
                      controller: _fullNameController,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                      style: textTheme.titleLarge,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Full name cannot be empty';
                        }
                        if (value.trim().length < 3) {
                          return 'Full name must be at least 3 characters';
                        }
                        return null;
                      },
                    ),
                    // Add more editable fields here (e.g., Bio)
                    // TextFormField(
                    //   controller: _bioController,
                    //   decoration: const InputDecoration(labelText: 'Bio'),
                    //   maxLines: 3,
                    // ),
                    const SizedBox(height: 30),
                    PrimaryButton(
                      text: 'Save Changes',
                      onPressed: _saveProfileChanges,
                      isLoading: _isLoadingUpdateRequest,
                    ),
                  ] else ...[
                    Text(
                      profile.fullName ?? 'N/A',
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      profile.email ?? 'No email provided',
                      style: textTheme.titleMedium?.copyWith(color: Colors.grey.shade700),
                    ),
                    // const SizedBox(height: 16),
                    // Text(
                    //   profile.bio ?? 'No bio yet.',
                    //   style: textTheme.bodyLarge,
                    //   textAlign: TextAlign.center,
                    // ),
                  ],
                  const SizedBox(height: 30),
                  if (userProfileState is AsyncError) // Show error from provider if any
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: Text(
                        'Error: ${userProfileState.error.toString()}',
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: VibanaColors.primary)),
        error: (error, stack) => Center(child: Text('Could not load profile: ${error.toString()}')),
      ),
    );
  }
}
