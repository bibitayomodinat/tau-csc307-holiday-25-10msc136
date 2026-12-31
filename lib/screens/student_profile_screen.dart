import 'package:material_ui/material_ui.dart';

import '../models/student_profile.dart';
import '../widgets/profile_section.dart';
import '../widgets/student_id_card.dart';

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
    this.profile = StudentProfile.sample,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final StudentProfile profile;

  static const _brandGreen = Color(0xFF146B5B);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 22,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'STUDENT SERVICES',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Digital identity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          Icon(
            isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            size: 19,
          ),
          Switch.adaptive(
            value: isDarkMode,
            onChanged: onThemeChanged,
            activeThumbColor: _brandGreen,
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StudentIdCard(profile: profile, isDarkMode: isDarkMode),
                  const SizedBox(height: 26),
                  const ProfileSectionHeading(
                    title: 'ABOUT ME',
                    trailing: 'PROFILE',
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        profile.bio,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          height: 1.65,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  const ProfileSectionHeading(
                    title: 'CONTACT',
                    trailing: 'GET IN TOUCH',
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        ProfileContactTile(
                          icon: Icons.email_outlined,
                          label: 'EMAIL',
                          value: profile.email,
                        ),
                        _ContactDivider(color: colors.outlineVariant),
                        ProfileContactTile(
                          icon: Icons.phone_outlined,
                          label: 'PHONE',
                          value: profile.phone,
                        ),
                        _ContactDivider(color: colors.outlineVariant),
                        ProfileContactTile(
                          icon: Icons.code_rounded,
                          label: 'GITHUB',
                          value: profile.githubHandle,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Center(
                    child: Text(
                      'TAU  ·  LEARN • BUILD • GROW',
                      style: TextStyle(
                        color: colors.onSurfaceVariant.withValues(alpha: .7),
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactDivider extends StatelessWidget {
  const _ContactDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, indent: 68, color: color.withValues(alpha: .55));
}
