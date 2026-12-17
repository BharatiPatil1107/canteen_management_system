import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/user_model.dart';
import '../controllers/auth_controller.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _auth = Get.find<AuthController>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleEmailLogin() async {
    final res = await _auth.signInWithEmail(_emailController.text);
    if (!res.success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleDemoLogin(UserModel user) async {
    final res = await _auth.signInWithUserId(user.id);
    if (!res.success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = !Responsive.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 880 : 460),
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(isWide ? 32 : 20),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildBrandAndEmail()),
                            const SizedBox(width: 32),
                            const SizedBox(
                              height: 360,
                              child: VerticalDivider(width: 1),
                            ),
                            const SizedBox(width: 32),
                            Expanded(child: _buildDemoAccounts()),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildBrandAndEmail(),
                            const SizedBox(height: 24),
                            const Divider(),
                            const SizedBox(height: 20),
                            _buildDemoAccounts(),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandAndEmail() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.restaurant_menu,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  AppConstants.companyName,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Sign in to reserve meals or manage canteen operations',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Enter your corporate email or select a quick demo account.',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Corporate Email',
            hintText: 'e.g. aarav.sharma@apexcorp.com',
            prefixIcon: Icon(Icons.email_outlined),
          ),
          onSubmitted: (_) => _handleEmailLogin(),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _handleEmailLogin,
            icon: const Icon(Icons.login),
            label: const Text('Sign In'),
          ),
        ),
      ],
    );
  }

  Widget _buildDemoAccounts() {
    return Obx(() {
      final employees = _auth.demoEmployees.where((u) => u.isActive).toList();
      final admins = _auth.demoAdmins.where((u) => u.isActive).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Demo Access',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Shared live state across Employee & Admin portals',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          const Text(
            'ADMIN / CANTEEN STAFF',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          ...admins.map((u) => _DemoUserTile(
                user: u,
                onTap: () => _handleDemoLogin(u),
              )),
          const SizedBox(height: 14),
          const Text(
            'EMPLOYEES',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          ...employees.take(3).map((u) => _DemoUserTile(
                user: u,
                onTap: () => _handleDemoLogin(u),
              )),
        ],
      );
    });
  }
}

class _DemoUserTile extends StatelessWidget {
  final UserModel user;
  final VoidCallback onTap;

  const _DemoUserTile({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isAdmin = user.role == UserRole.admin;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: isAdmin
                      ? AppColors.secondaryLight
                      : AppColors.primaryLight,
                  child: Icon(
                    isAdmin ? Icons.admin_panel_settings : Icons.person,
                    size: 18,
                    color: isAdmin
                        ? AppColors.warning
                        : AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${user.employeeCode} • ${user.department}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: isAdmin ? 'Admin' : 'Employee',
                  backgroundColor: isAdmin
                      ? AppColors.secondaryLight
                      : AppColors.primaryLight,
                  textColor:
                      isAdmin ? AppColors.warning : AppColors.primaryDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
