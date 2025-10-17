import 'package:flutter/material.dart';
import 'package:noviindus_machine_task/features/auth/presentation/provider/auth_provider.dart';
import 'package:provider/provider.dart';

import '../../../../common/style/app_colors.dart';

import '../../../../common/routes/app_router.dart';
import '../../../../common/widgets/slide_pill_action.dart';
import '../../../../common/data/countries.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _countryCtrl = TextEditingController(text: '+91');
  final _phoneCtrl = TextEditingController(text: '8129466718');

  @override
  void dispose() {
    _countryCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isLoggedIn) {
      Future.microtask(
        () => Navigator.pushReplacementNamed(context, AppRoutes.home),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                const Text(
                  'Enter Your',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
                ),
                const Text(
                  'Mobile Number',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Lorem ipsum dolor sit amet consectetur. Porta at id hac\nvitae. Et tortor at vehicula euismod mi viverra.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: InkWell(
                        onTap: () async {
                          final selected = await showModalBottomSheet<String>(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) => const _CountryPickerSheet(),
                          );
                          if (selected != null) {
                            _countryCtrl.text = selected;
                            setState(() {});
                          }
                        },
                        child: IgnorePointer(
                          child: TextFormField(
                            controller: _countryCtrl,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              hintText: '+91',
                              suffixIcon: Icon(
                                Icons.arrow_drop_down,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            validator: (v) =>
                                v == null || v.isEmpty ? ' ' : null,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: 'Enter Mobile Number',
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 240),
                    child: SlidePillAction(
                      label: '       Continue',
                      enabled: !auth.loading,
                      onSubmit: () async {
                        if (!_formKey.currentState!.validate()) return;
                        final ok = await auth.login(
                          countryCode: _countryCtrl.text.trim(),
                          phone: _phoneCtrl.text.trim(),
                        );
                        if (ok && mounted) {
                          Navigator.pushReplacementNamed(
                            context,
                            AppRoutes.home,
                          );
                        } else if (mounted && auth.error != null) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(auth.error!)));
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (auth.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      auth.error!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountryPickerSheet extends StatelessWidget {
  const _CountryPickerSheet();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, controller) {
        return Material(
          color: const Color(0xFF1C1C1C),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Select Country Code',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  itemCount: countries.length,
                  itemBuilder: (context, i) {
                    final c = countries[i];
                    return ListTile(
                      title: Text('${c.name}'),
                      trailing: Text(
                        c.dialCode,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onTap: () => Navigator.pop(context, c.dialCode),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
