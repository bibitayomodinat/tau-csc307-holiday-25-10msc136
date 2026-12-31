class StudentProfile {
  const StudentProfile({
    required this.fullName,
    required this.initials,
    required this.matricNumber,
    required this.department,
    required this.level,
    required this.bio,
    required this.email,
    required this.phone,
    required this.githubHandle,
  });

  final String fullName;
  final String initials;
  final String matricNumber;
  final String department;
  final String level;
  final String bio;
  final String email;
  final String phone;
  final String githubHandle;

  static const sample = StudentProfile(
    fullName: 'Ayinla Modinat Bibitayo',
    initials: 'A',
    matricNumber: '25/10MSC126',
    department: 'Computer Science',
    level: '300 Level',
    bio: 'Curious, driven, and always learning. I enjoy building useful digital experiences and collaborating on ideas that make a difference.',
    email: 'ayinla.modinat.2604@st.tau.edu.ng',
    phone: '+234 7074552018',
    githubHandle: 'bibitayomodinat',
  );
}
