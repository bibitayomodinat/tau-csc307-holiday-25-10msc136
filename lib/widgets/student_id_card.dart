import 'package:material_ui/material_ui.dart';

import '../models/student_profile.dart';

class StudentIdCard extends StatelessWidget {
  const StudentIdCard({
    super.key,
    required this.profile,
    required this.isDarkMode,
  });

  final StudentProfile profile;
  final bool isDarkMode;

  static const _ink = Color(0xFF123A35);

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF197965), Color(0xFF0D4C45), _ink],
        ),
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: isDarkMode ? .12 : .2),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -54,
            top: -82,
            child: _DecorativeOrb(size: 210),
          ),
          const Positioned(
            right: 58,
            bottom: -120,
            child: _DecorativeOrb(size: 220, opacity: .07),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _UniversityHeader(),
                const SizedBox(height: 28),
                _StudentIdentity(profile: profile),
                const SizedBox(height: 27),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: .18),
                ),
                const SizedBox(height: 17),
                Row(
                  children: [
                    Expanded(
                      child: _IdentityDetail(
                        label: 'MATRIC NUMBER',
                        value: profile.matricNumber,
                      ),
                    ),
                    Expanded(
                      child: _IdentityDetail(
                        label: 'CURRENT LEVEL',
                        value: profile.level,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                const _VerificationLabel(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UniversityHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(11),
        ),
        child: const Icon(Icons.school_rounded, size: 19, color: Colors.white),
      ),
      const SizedBox(width: 10),
      const Expanded(
        child: Text(
          'THOMAS ADEWUMI UNIVERSITY',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.15,
            fontSize: 10,
          ),
        ),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFBDE8D9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'ACTIVE',
          style: TextStyle(
            color: Color(0xFF124C40),
            fontSize: 9,
            letterSpacing: .8,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );
}

class _StudentIdentity extends StatelessWidget {
  const _StudentIdentity({required this.profile});

  final StudentProfile profile;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: .55),
            width: 1.5,
          ),
        ),
        child: CircleAvatar(
          radius: 37,
          backgroundColor: const Color(0xFFDCEFE8),
          child: Text(
            profile.initials,
            style: const TextStyle(
              color: Color(0xFF123A35),
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'STUDENT PROFILE',
              style: TextStyle(
                color: Color(0xFFB8DED2),
                fontSize: 9,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              profile.fullName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 21,
                height: 1.12,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              profile.department,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    ],
  );
}

class _IdentityDetail extends StatelessWidget {
  const _IdentityDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: Color(0xFFB8DED2),
          fontSize: 9,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

class _VerificationLabel extends StatelessWidget {
  const _VerificationLabel();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Icon(Icons.verified_user_outlined, color: Color(0xFFB8DED2), size: 14),
      SizedBox(width: 6),
      Text(
        'OFFICIAL STUDENT IDENTIFICATION',
        style: TextStyle(
          color: Color(0xFFB8DED2),
          fontSize: 9,
          letterSpacing: 1,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

class _DecorativeOrb extends StatelessWidget {
  const _DecorativeOrb({required this.size, this.opacity = .08});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: Colors.white.withValues(alpha: opacity),
        width: 35,
      ),
    ),
  );
}
