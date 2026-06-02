import 'package:flutter/material.dart';

import '../../data/datasources/profile_local_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../../../core/theme/app_colors.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

const String _defaultName = 'Nguyễn Văn A';
const String _defaultEmail = '62xxxxx@stu.ctu.edu.vn';
const String _defaultAboutMe = 'Tell me about you.';
const List<String> _defaultSkills = [
  'Leadership',
  'Teamwork',
  'Visioner',
  'Target oriented',
  'Consistent',
  'Good communication skills',
  'English',
  'Responsibility',
];
const Map<String, String> _defaultSectionContent = {
  'Work experience': 'Add your work experience details.',
  'Education': 'Add your education details.',
  'Language': 'Add languages you speak.',
  'Appreciation': 'Add awards or appreciation notes.',
};

class _ProfilePageState extends State<ProfilePage> {
  final ProfileRepository _profileRepository = ProfileRepositoryImpl(ProfileLocalDataSource());
  final List<String> _skills = <String>[..._defaultSkills];

  int? _profileId;
  DateTime _createdAt = DateTime.now();
  bool _isLoading = true;
  bool _isSaving = false;
  String _fullName = _defaultName;
  String _email = _defaultEmail;
  String _aboutMe = _defaultAboutMe;
  String _activeSection = 'About me';
  final Map<String, String> _sectionContent = Map<String, String>.from(_defaultSectionContent);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    try {
      final profile = await _profileRepository.getProfile();

      if (!mounted) {
        return;
      }

      if (profile != null) {
        setState(() {
          _profileId = profile.id;
          _createdAt = profile.createdAt;
          _fullName = profile.fullName;
          _email = profile.email;
          _aboutMe = profile.aboutMe;
          _skills
            ..clear()
            ..addAll(profile.skills);
          _sectionContent['Work experience'] = profile.workExperience;
          _sectionContent['Education'] = profile.education;
          _sectionContent['Language'] = profile.language;
          _sectionContent['Appreciation'] = profile.appreciation;
        });
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Không thể đọc dữ liệu Profile từ SQLite.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  ProfileEntity _buildProfileEntity() {
    final now = DateTime.now();
    return ProfileEntity(
      id: _profileId,
      fullName: _fullName,
      email: _email,
      aboutMe: _aboutMe,
      workExperience: _sectionContent['Work experience'] ?? _defaultSectionContent['Work experience']!,
      education: _sectionContent['Education'] ?? _defaultSectionContent['Education']!,
      language: _sectionContent['Language'] ?? _defaultSectionContent['Language']!,
      appreciation: _sectionContent['Appreciation'] ?? _defaultSectionContent['Appreciation']!,
      skills: List<String>.from(_skills),
      createdAt: _profileId == null ? now : _createdAt,
      updatedAt: now,
    );
  }

  Future<void> _saveProfile() async {
    if (_isSaving) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      final isCreate = _profileId == null;
      final savedProfile = await _profileRepository.upsertProfile(_buildProfileEntity());

      if (!mounted) {
        return;
      }

      setState(() {
        _profileId = savedProfile.id;
        _createdAt = savedProfile.createdAt;
      });

      _showMessage(isCreate ? 'Tạo Profile thành công.' : 'Cập nhật Profile thành công.');
    } catch (_) {
      if (mounted) {
        _showMessage('Lưu Profile thất bại.');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteProfile() async {
    final profileId = _profileId;
    if (profileId == null || _isSaving) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Profile?'),
          content: const Text('Thao tác này sẽ xóa profile đã lưu trong SQLite.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _profileRepository.deleteProfile(profileId);

      if (!mounted) {
        return;
      }

      setState(_resetProfileState);
      _showMessage('Đã xóa Profile khỏi SQLite.');
    } catch (_) {
      if (mounted) {
        _showMessage('Xóa Profile thất bại.');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _resetProfileState() {
    _profileId = null;
    _createdAt = DateTime.now();
    _fullName = _defaultName;
    _email = _defaultEmail;
    _aboutMe = _defaultAboutMe;
    _skills
      ..clear()
      ..addAll(_defaultSkills);
    _sectionContent
      ..clear()
      ..addAll(_defaultSectionContent);
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openAboutMeSheet() async {
    final initial = _aboutMe == _defaultAboutMe ? '' : _aboutMe;

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _RoundedSheet(
          title: 'About me',
          child: _TextSheetBody(
            initialText: initial,
            hintText: 'Tell me about you.',
          ),
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() => _aboutMe = result.isEmpty ? _defaultAboutMe : result);
  }

  Future<void> _openSkillSheet() async {
    final selectedSkills = _skills.toSet();
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _RoundedSheet(
          title: 'Add Skill',
          child: _SkillSheetBody(
            selectedSkills: selectedSkills,
          ),
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      _skills
        ..clear()
        ..addAll(result);
    });
  }

  Future<void> _openGenericSheet(String title) async {
    final initial = _sectionContent[title] ?? '';
    final isDefault = initial == _defaultSectionContent[title];
    final initialText = isDefault ? '' : initial;

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _RoundedSheet(
          title: title,
          child: _TextSheetBody(
            initialText: initialText,
            hintText: _defaultSectionContent[title] ?? 'Enter $title details...',
          ),
        );
      },
    );

    if (!mounted || result == null) return;
    setState(() {
      _sectionContent[title] = result.isEmpty ? _defaultSectionContent[title]! : result;
    });
  }

  Future<void> _openNameEmailSheet() async {
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _RoundedSheet(
          title: 'Edit Personal Info',
          child: _NameEmailSheetBody(
            initialName: _fullName == _defaultName ? '' : _fullName,
            initialEmail: _email == _defaultEmail ? '' : _email,
          ),
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      _fullName = result['name']!.isEmpty ? _defaultName : result['name']!;
      _email = result['email']!.isEmpty ? _defaultEmail : result['email']!;
    });
  }

  Widget _buildSectionBlock(_SectionData section) {
    final isSelected = _activeSection == section.title;
    final shouldShowInlineDetail = isSelected; // show inline for all selected sections

    return Column(
      children: [
        _ProfileSectionTile(
          icon: section.icon,
          title: section.title,
          selected: isSelected,
          onTap: () => setState(() => _activeSection = section.title),
          onAddTap: () {
            setState(() => _activeSection = section.title);
            if (section.title == 'About me') {
              _openAboutMeSheet();
            } else if (section.title == 'Skill') {
              _openSkillSheet();
            } else {
              _openGenericSheet(section.title);
            }
          },
        ),
        if (shouldShowInlineDetail) ...[
          const SizedBox(height: 10),
          if (section.title == 'About me')
            _AboutMeDetailCard(
              aboutMe: _aboutMe,
              onEditTap: _openAboutMeSheet,
            )
          else if (section.title == 'Skill')
            _SkillDetailCard(skills: _skills, onEditTap: _openSkillSheet)
          else
            _GenericDetailCard(
              title: section.title,
              content: _sectionContent[section.title] ?? 'No information yet.',
              onEditTap: () => _openGenericSheet(section.title),
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final canDelete = _profileId != null && !_isSaving;

    return Scaffold(
      backgroundColor: const Color(0xFFE9E9EC),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE9E9EC), Color(0xFFF3F3F6)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Profile',
                    style: TextStyle(
                      color: Color(0xFFC1C1C6),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _CircleIconButton(
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: () => Navigator.maybePop(context),
                            ),
                            const Expanded(
                              child: Center(
                                child: Text(
                                  'Profile',
                                  style: TextStyle(
                                    color: Color(0xFF1C1B3A),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 36),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            children: [
                              Container(
                                width: 92,
                                height: 92,
                                padding: const EdgeInsets.all(10),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFFF9F7FF),
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              InkWell(
                                onTap: _openNameEmailSheet,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            _fullName,
                                            style: const TextStyle(
                                              color: Color(0xFF151433),
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.edit_rounded,
                                            size: 15,
                                            color: Color(0xFFFF8A2A),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _email,
                                        style: const TextStyle(
                                          color: Color(0xFF5F6273),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: ListView.separated(
                            padding: EdgeInsets.zero,
                            itemCount: _sections.length + 1,
                            separatorBuilder: (context, index) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              if (index == _sections.length) {
                                return const SizedBox(height: 2);
                              }

                              return _buildSectionBlock(_sections[index]);
                            },
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 50,
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _saveProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              _isSaving ? 'UPDATING...' : 'UPDATE',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _profileId == null
                              ? 'Chưa có bản ghi trong SQLite. Bấm UPDATE để lưu mới.'
                              : 'Bản ghi đã được lưu trong SQLite. Bấm UPDATE để cập nhật.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF6B6E80),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            const ColoredBox(
              color: Color(0x88000000),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionData {
  final IconData icon;
  final String title;

  const _SectionData({required this.icon, required this.title});
}

const List<_SectionData> _sections = [
  _SectionData(icon: Icons.person_outline_rounded, title: 'About me'),
  _SectionData(icon: Icons.work_outline_rounded, title: 'Work experience'),
  _SectionData(icon: Icons.school_outlined, title: 'Education'),
  _SectionData(icon: Icons.auto_awesome_outlined, title: 'Skill'),
  _SectionData(icon: Icons.language_outlined, title: 'Language'),
  _SectionData(icon: Icons.emoji_events_outlined, title: 'Appreciation'),
];

class _ProfileSectionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onAddTap;

  const _ProfileSectionTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFF8F1) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? const Color(0xFFFFC79E) : Colors.transparent,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x07000000),
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFFF1E7),
                ),
                child: Icon(icon, color: const Color(0xFFFF8A2A), size: 14),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1E1C3B),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Material(
                color: const Color(0xFFFFE8D7),
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onAddTap,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 20,
                    height: 20,
                    child: Icon(Icons.add, color: Color(0xFFFF8A2A), size: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          child: Icon(icon, size: 17, color: const Color(0xFF1A1836)),
        ),
      ),
    );
  }
}

class _RoundedSheet extends StatelessWidget {
  final String title;
  final Widget child;

  const _RoundedSheet({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: FractionallySizedBox(
          heightFactor: 0.62,
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F4F6),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF3B2D82),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TextSheetBody extends StatefulWidget {
  final String initialText;
  final String hintText;

  const _TextSheetBody({
    required this.initialText,
    required this.hintText,
  });

  @override
  State<_TextSheetBody> createState() => _TextSheetBodyState();
}

class _TextSheetBodyState extends State<_TextSheetBody> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: TextField(
              controller: _controller,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: widget.hintText,
                hintStyle: const TextStyle(
                  color: Color(0xFFC3C4CE),
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, _controller.text.trim()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'SAVE',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF3B2D82),
                    side: const BorderSide(color: Color(0xFF3B2D82), width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'CLOSE',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NameEmailSheetBody extends StatefulWidget {
  final String initialName;
  final String initialEmail;

  const _NameEmailSheetBody({
    required this.initialName,
    required this.initialEmail,
  });

  @override
  State<_NameEmailSheetBody> createState() => _NameEmailSheetBodyState();
}

class _NameEmailSheetBodyState extends State<_NameEmailSheetBody> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Full Name',
                    style: TextStyle(
                      color: Color(0xFF1E1C3B),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF4F4F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      hintText: 'Enter your full name',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Email Address',
                    style: TextStyle(
                      color: Color(0xFF1E1C3B),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF4F4F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      hintText: 'Enter your email',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    final name = _nameController.text.trim();
                    final email = _emailController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tên không được để trống.')),
                      );
                      return;
                    }
                    if (email.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Email không được để trống.')),
                      );
                      return;
                    }
                    Navigator.pop(context, {'name': name, 'email': email});
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'SAVE',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF3B2D82),
                    side: const BorderSide(color: Color(0xFF3B2D82), width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'CLOSE',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SkillSheetBody extends StatefulWidget {
  final Set<String> selectedSkills;

  static const List<String> allSkills = _defaultSkills;

  const _SkillSheetBody({required this.selectedSkills});

  @override
  State<_SkillSheetBody> createState() => _SkillSheetBodyState();
}

class _SkillSheetBodyState extends State<_SkillSheetBody> {
  late final Set<String> _selectedSkills = {...widget.selectedSkills};

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _SkillSheetBody.allSkills.map((skill) {
                  final selected = _selectedSkills.contains(skill);
                  return FilterChip(
                    label: Text(skill),
                    selected: selected,
                    onSelected: (value) {
                      setState(() {
                        if (value) {
                          _selectedSkills.add(skill);
                        } else {
                          _selectedSkills.remove(skill);
                        }
                      });
                    },
                    backgroundColor: const Color(0xFFF4F2F7),
                    selectedColor: const Color(0xFFFF8A2A),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF6E6A83),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, _selectedSkills.toList()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'SAVE',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF3B2D82),
                    side: const BorderSide(color: Color(0xFF3B2D82), width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'CLOSE',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GenericDetailCard extends StatelessWidget {
  final String title;
  final String content;
  final VoidCallback onEditTap;

  const _GenericDetailCard({required this.title, required this.content, required this.onEditTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_iconForTitle(title), color: const Color(0xFFFF8A2A), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1E1C3B),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _EditIconButton(onTap: onEditTap),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEDEDF2)),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              color: Color(0xFF676A7B),
              fontSize: 13.5,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForTitle(String t) {
    switch (t) {
      case 'Work experience':
        return Icons.work_outline_rounded;
      case 'Education':
        return Icons.school_outlined;
      case 'Language':
        return Icons.language_outlined;
      case 'Appreciation':
        return Icons.emoji_events_outlined;
      default:
        return Icons.info_outline;
    }
  }
}

class _AboutMeDetailCard extends StatelessWidget {
  final String aboutMe;
  final VoidCallback onEditTap;

  const _AboutMeDetailCard({required this.aboutMe, required this.onEditTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('about-detail'),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person_outline_rounded, color: Color(0xFFFF8A2A), size: 20),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'About me',
                  style: TextStyle(
                    color: Color(0xFF1E1C3B),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _EditIconButton(onTap: onEditTap),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEDEDF2)),
          const SizedBox(height: 12),
          Text(
            aboutMe,
            style: const TextStyle(
              color: Color(0xFF676A7B),
              fontSize: 13.5,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillDetailCard extends StatelessWidget {
  final List<String> skills;
  final VoidCallback onEditTap;

  const _SkillDetailCard({required this.skills, required this.onEditTap});

  @override
  Widget build(BuildContext context) {
    final visibleSkills = skills.take(5).toList();
    final hiddenCount = skills.length - visibleSkills.length;

    return Container(
      key: const ValueKey('skill-detail'),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_outlined, color: Color(0xFFFF8A2A), size: 20),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Skill',
                  style: TextStyle(
                    color: Color(0xFF1E1C3B),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _EditIconButton(onTap: onEditTap),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEDEDF2)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final skill in visibleSkills)
                _SkillChip(label: skill),
              if (hiddenCount > 0)
                _SkillChip(label: '+$hiddenCount more'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkillChip extends StatelessWidget {
  final String label;

  const _SkillChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final isMore = label.startsWith('+');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F4F8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isMore ? const Color(0xFF7B6EB8) : const Color(0xFF777386),
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EditIconButton extends StatelessWidget {
  final VoidCallback onTap;

  const _EditIconButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: const Padding(
          padding: EdgeInsets.all(2),
          child: Icon(Icons.edit_outlined, color: Color(0xFFFF8A2A), size: 18),
        ),
      ),
    );
  }
}
