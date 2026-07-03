import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hunarlink/core/constants/app_colors.dart';

class WorkerProfileSetupScreen extends ConsumerStatefulWidget {
  const WorkerProfileSetupScreen({super.key});

  @override
  ConsumerState<WorkerProfileSetupScreen> createState() =>
      _WorkerProfileSetupScreenState();
}

class _WorkerProfileSetupScreenState
    extends ConsumerState<WorkerProfileSetupScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _cnicController = TextEditingController();
  final _experienceController = TextEditingController();

  final List<String> _allSkills = [
    'Plumber', 'Electrician', 'Carpenter', 'Painter',
    'AC Repair', 'Cleaner', 'Mason', 'Welder',
    'Mechanic', 'Gardener',
  ];

  final List<String> _selectedSkills = [];
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _cityController.text.trim().isEmpty ||
        _cnicController.text.trim().isEmpty ||
        _experienceController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields');
      return;
    }

    if (_selectedSkills.isEmpty) {
      setState(() => _errorMessage = 'Please select at least one skill');
      return;
    }

    if (_cnicController.text.trim().length != 13) {
      setState(() => _errorMessage = 'CNIC must be 13 digits');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance
          .collection('workers')
          .doc(uid)
          .set({
        'uid': uid,
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'city': _cityController.text.trim(),
        'cnicNumber': _cnicController.text.trim(),
        'experience': int.parse(_experienceController.text.trim()),
        'skills': _selectedSkills,
        'trustScore': 50,
        'totalJobs': 0,
        'cancelRate': 0,
        'avgRating': 0.0,
        'isVerified': false,
        'isAvailable': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Update user role
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'role': 'worker'});

      if (mounted) context.go('/worker');
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = 'Failed to save profile. Try again.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _cnicController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textDark),
          // Correct ✅
            onPressed: () => context.go('/worker'),
        ),
        title: const Text(
          'Setup Your Profile',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.charcoal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.charcoal.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.info_outline_rounded,
                        color: AppColors.charcoal, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Complete your profile to start receiving job requests.',
                        style: TextStyle(
                          color: AppColors.charcoal,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Full Name
              _buildLabel('Full Name'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _nameController,
                hint: 'Enter your full name',
                icon: Icons.person_outline_rounded,
              ),

              const SizedBox(height: 16),

              // Phone
              _buildLabel('Phone Number'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _phoneController,
                hint: '03XX XXXXXXX',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 16),

              // City
              _buildLabel('City'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _cityController,
                hint: 'e.g. Gujrat, Lahore, Karachi',
                icon: Icons.location_city_rounded,
              ),

              const SizedBox(height: 16),

              // CNIC
              _buildLabel('CNIC Number (without dashes)'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _cnicController,
                hint: '3610012345678',
                icon: Icons.credit_card_rounded,
                keyboardType: TextInputType.number,
                maxLength: 13,
              ),

              const SizedBox(height: 16),

              // Experience
              _buildLabel('Years of Experience'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _experienceController,
                hint: 'e.g. 3',
                icon: Icons.work_outline_rounded,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 24),

              // Skills
              _buildLabel('Select Your Skills'),
              const SizedBox(height: 4),
              const Text(
                'Select all that apply',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _allSkills.map((skill) {
                  final selected = _selectedSkills.contains(skill);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (selected) {
                          _selectedSkills.remove(skill);
                        } else {
                          _selectedSkills.add(skill);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selected) ...[
                            const Icon(Icons.check_rounded,
                                color: Colors.white, size: 14),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            skill,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              // Error
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppColors.danger, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.charcoal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Save & Continue',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFFCBD5E1)),
          prefixIcon: Icon(icon, color: AppColors.textLight),
          border: InputBorder.none,
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}