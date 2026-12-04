import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/blurred_background_blobs.dart';
import '../../../widgets/frosted_glass.dart';
import '../../../widgets/persistent_shell.dart';
import '../../worker_admin/data/job_dispatch_service.dart';
import '../../worker_admin/presentation/worker_admin_screen.dart';
import '../data/auth_service.dart';
import '../domain/models/auth_user.dart';

/// Entry Login Screen for igotuu.
/// Features:
/// 1. Dual login modes: User / Customer and Worker / Admin
/// 2. Mock authentication with Gmail and Password (no external database required)
/// 3. Worker profession selector: "Who you are" (Plumber, Electrician, Carpenter, Mechanic)
/// 4. 1-tap quick demo credentials for seamless two-phone testing
class LoginScreen extends StatefulWidget {
  final UserRole initialRole;

  const LoginScreen({
    super.key,
    this.initialRole = UserRole.customer,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late UserRole _selectedRole;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  bool _obscurePassword = true;
  String _selectedTrade = 'Plumber';
  String? _errorMessage;
  bool _isLoading = false;

  static const List<Map<String, dynamic>> _tradeOptions = [
    {
      'name': 'Plumber',
      'icon': Icons.plumbing_rounded,
      'subtitle': 'Pipes & leaks',
    },
    {
      'name': 'Electrician',
      'icon': Icons.bolt_rounded,
      'subtitle': 'Wiring & power',
    },
    {
      'name': 'Carpenter',
      'icon': Icons.carpenter_rounded,
      'subtitle': 'Wood & furniture',
    },
    {
      'name': 'Mechanic',
      'icon': Icons.build_rounded,
      'subtitle': 'Motors & auto',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
    _emailController = TextEditingController(
      text: _selectedRole == UserRole.worker ? 'murugan.worker@gmail.com' : 'priya.user@gmail.com',
    );
    _passwordController = TextEditingController(text: 'password123');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _switchRole(UserRole role) {
    setState(() {
      _selectedRole = role;
      _errorMessage = null;
      if (role == UserRole.worker) {
        _emailController.text = 'murugan.worker@gmail.com';
      } else {
        _emailController.text = 'priya.user@gmail.com';
      }
    });
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty) {
      setState(() => _errorMessage = 'Please enter your Gmail address');
      return;
    }
    if (!email.contains('@')) {
      setState(() => _errorMessage = 'Please enter a valid Gmail address (e.g. name@gmail.com)');
      return;
    }
    if (password.isEmpty) {
      setState(() => _errorMessage = 'Please enter your password');
      return;
    }

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 300)); // Smooth entry feel

    final success = await AuthService.instance.login(
      email: email,
      password: password,
      role: _selectedRole,
      trade: _selectedTrade,
    );

    if (!mounted) return;

    if (success) {
      if (_selectedRole == UserRole.worker) {
        JobDispatchService.instance.setWorkerTrade(_selectedTrade);
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const WorkerAdminScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const PersistentShell()),
        );
      }
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Invalid credentials. Please enter a valid Gmail.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlurredBackgroundBlobs(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 1. Logo
                  _buildBrandHeader(),

                  const SizedBox(height: 24),

                  // 2. Main Login Card
                  FrostedGlass(
                    borderRadius: 32,
                    blurSigma: 24,
                    padding: const EdgeInsets.all(24),
                    fillColor: Colors.white.withValues(alpha: 0.65),
                    borderColor: Colors.white.withValues(alpha: 0.90),
                    shadows: const [
                      BoxShadow(
                        color: Color(0x1826332A),
                        blurRadius: 28,
                        offset: Offset(0, 8),
                      ),
                    ],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Segmented Role Toggle (User vs Worker)
                        _buildRoleSegmentToggle(),

                        const SizedBox(height: 20),

                        // Error message if any
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: AppColors.recordingRed.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.recordingRed.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: AppColors.recordingRed,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.recordingRed,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // Input 1: Gmail
                        Text(
                          'Gmail Address',
                          style: AppTypography.label(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildInputField(
                          controller: _emailController,
                          hintText: 'e.g. user@gmail.com',
                          prefixIcon: Icons.alternate_email_rounded,
                          keyboardType: TextInputType.emailAddress,
                        ),

                        const SizedBox(height: 16),

                        // Input 2: Password
                        Text(
                          'Password',
                          style: AppTypography.label(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildInputField(
                          controller: _passwordController,
                          hintText: 'Enter your password',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),

                        // Section 3: Worker Trade Selection ("Who you are" 4 options)
                        if (_selectedRole == UserRole.worker) ...[
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Who you are? (Select your trade)',
                                style: AppTypography.label(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.sageDark,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _selectedTrade,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _buildTradeSelectorGrid(),
                        ],

                        const SizedBox(height: 22),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.sageDark,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              shadowColor: AppColors.sageDark.withValues(alpha: 0.4),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _selectedRole == UserRole.worker
                                            ? 'Enter as $_selectedTrade'
                                            : 'Enter as Customer',
                                        style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Quick 1-tap demo credentials
                        _buildQuickFillButtons(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Footer note
                  Text(
                    'Mock Authentication Mode Active\nNo external database required. Enter any Gmail & password.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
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

  // --- Brand Header ---
  Widget _buildBrandHeader() {
    return Column(
      children: [
        Text(
          'igotuu',
          style: AppTypography.logoScript(
            fontSize: 48,
            color: AppColors.sageDark,
          ).copyWith(
            shadows: const [
              Shadow(
                color: Color(0x353F5A3E),
                blurRadius: 14,
                offset: Offset(0, 3),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Instant home services & on-demand workers',
          style: AppTypography.bodySmall(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  // --- Role Segment Toggle ---
  Widget _buildRoleSegmentToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Customer Login option
          Expanded(
            child: _buildRoleSegmentButton(
              role: UserRole.customer,
              title: 'User / Client',
              icon: Icons.person_rounded,
            ),
          ),
          // Worker Login option
          Expanded(
            child: _buildRoleSegmentButton(
              role: UserRole.worker,
              title: 'Worker / Admin',
              icon: Icons.handyman_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSegmentButton({
    required UserRole role,
    required String title,
    required IconData icon,
  }) {
    final isSelected = _selectedRole == role;
    return InkWell(
      onTap: () => _switchRole(role),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.sageDark : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.sageDark.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.textDark,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Input Field ---
  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.70),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: 1.2,
        ),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: const TextStyle(
          color: AppColors.textDark,
          fontWeight: FontWeight.w600,
          fontSize: 14.5,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: AppColors.textLight.withValues(alpha: 0.8),
            fontWeight: FontWeight.w400,
            fontSize: 14,
          ),
          prefixIcon: Icon(
            prefixIcon,
            color: AppColors.sageDark,
            size: 20,
          ),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  // --- Trade Selector 2x2 Grid ---
  Widget _buildTradeSelectorGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _tradeOptions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 2.4,
      ),
      itemBuilder: (context, index) {
        final trade = _tradeOptions[index];
        final isSelected = trade['name'] == _selectedTrade;

        return InkWell(
          onTap: () {
            setState(() {
              _selectedTrade = trade['name'] as String;
            });
          },
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.sageDark
                  : Colors.white.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? AppColors.sageDark
                    : Colors.white.withValues(alpha: 0.8),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  trade['icon'] as IconData,
                  size: 18,
                  color: isSelected ? Colors.white : AppColors.sageDark,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    trade['name'] as String,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.textDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Quick Fill Demo Buttons ---
  Widget _buildQuickFillButtons() {
    return Center(
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: [
          const Text(
            'Quick fill:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          _buildQuickChip(
            label: 'Customer Demo',
            email: 'customer@gmail.com',
            role: UserRole.customer,
          ),
          _buildQuickChip(
            label: 'Plumber Worker',
            email: 'murugan.plumber@gmail.com',
            role: UserRole.worker,
            trade: 'Plumber',
          ),
          _buildQuickChip(
            label: 'Electrician Worker',
            email: 'rajesh.electric@gmail.com',
            role: UserRole.worker,
            trade: 'Electrician',
          ),
        ],
      ),
    );
  }

  Widget _buildQuickChip({
    required String label,
    required String email,
    required UserRole role,
    String trade = 'Plumber',
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedRole = role;
          _emailController.text = email;
          _passwordController.text = 'pass123';
          _selectedTrade = trade;
          _errorMessage = null;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.sage.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.sageDark.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: AppColors.sageDark,
          ),
        ),
      ),
    );
  }
}
