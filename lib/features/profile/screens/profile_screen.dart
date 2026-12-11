import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_config.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/image_picker_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/message_banner.dart';
import '../../../core/widgets/picker_field.dart';
import '../../../core/widgets/settings_group.dart';
import '../../../data/auth/auth_repository.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/settings_cubit.dart';
import '../widgets/photo_picker_sheet.dart';

/// M8 · Профіль (FR-02, FR-04, FR-10).
///
/// Дані профілю та стан збереження — у [ProfileBloc], мова — у
/// [SettingsCubit], вихід — подія [AuthLogoutRequested] для [AuthBloc].
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      // Форму створюємо заново лише для іншого користувача,
      // щоб не стерти те, що вводиться зараз.
      buildWhen: (a, b) => a.user?.uid != b.user?.uid,
      builder: (context, state) {
        final user = state.user;
        if (user == null) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        return _ProfileForm(key: ValueKey(user.uid), initial: state);
      },
    );
  }
}

class _ProfileForm extends StatefulWidget {
  final ProfileState initial;

  const _ProfileForm({super.key, required this.initial});

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial.user!.name);
  late final _city = TextEditingController(text: widget.initial.city);
  bool _nameEdited = false;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ProfileBloc>().add(
      ProfileSubmitted(name: _name.text.trim(), city: _city.text.trim()),
    );
  }

  Future<void> _changePhoto(AppUser user) async {
    final bloc = context.read<ProfileBloc>();
    final url = await PhotoPickerSheet.show(context, currentUrl: user.photoUrl);
    if (url == null) return;
    if (url == PhotoPickerSheet.uploadFromDevice) {
      // Фото з пристрою (image_picker) → хмарне сховище → профіль.
      final image = await ImagePickerService().pick(fromCamera: false);
      if (image != null) bloc.add(ProfileAvatarUploadRequested(image));
    } else {
      bloc.add(ProfilePhotoChanged(url));
    }
  }

  Future<void> _openChangePassword() async {
    final messenger = ScaffoldMessenger.of(context);
    final changed = await Navigator.pushNamed(
      context,
      AppRoutes.changePassword,
    );
    if (changed == true) {
      messenger.showSnackBar(const SnackBar(content: Text('Пароль змінено.')));
    }
  }

  Future<void> _pickLanguage() async {
    final settings = context.read<SettingsCubit>();
    final language = await showOptionsSheet<AppLanguage>(
      context,
      title: 'Мова',
      options: AppLanguage.values,
      labelOf: (l) => l.label,
      selected: settings.state,
    );
    if (language != null) await settings.setLanguage(language);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      // Ім'я може прийти із запізненням (одразу після реєстрації):
      // підставляємо його, поки користувач не почав редагувати поле.
      listenWhen: (a, b) => a.user?.name != b.user?.name,
      listener: (context, state) {
        if (!_nameEdited) _name.text = state.user?.name ?? '';
      },
      builder: (context, state) {
        final user = state.user!;
        final saving = state.isSaving;
        final message = state.message;

        return SafeArea(
          bottom: false,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                const Text('Профіль', style: AppText.title),
                const SizedBox(height: 16),
                Center(
                  child: _Avatar(
                    user: user,
                    onChangePhoto: saving ? null : () => _changePhoto(user),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  user.name.isEmpty ? 'Без імені' : user.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Ім’я',
                  controller: _name,
                  validator: Validators.name,
                  enabled: !saving,
                  onChanged: (_) => _nameEdited = true,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Місто',
                  controller: _city,
                  hint: 'Львів',
                  enabled: !saving,
                ),
                const SizedBox(height: 16),
                if (message != null) ...[
                  message.isError
                      ? MessageBanner.error(message.text)
                      : MessageBanner.success(message.text),
                  const SizedBox(height: 16),
                ],
                AppButton(
                  text: 'Зберегти зміни',
                  isLoading: saving,
                  onPressed: _save,
                ),
                const SizedBox(height: 16),
                SettingsGroup(
                  children: [
                    SettingsTile(
                      title: 'Змінити пароль',
                      onTap: _openChangePassword,
                    ),
                    SettingsTile(
                      title: 'Середовище',
                      value: AppConfig.environment.name,
                    ),
                    SettingsTile(
                      title: 'Мова',
                      value: context.watch<SettingsCubit>().state.label,
                      onTap: _pickLanguage,
                    ),
                    // Лише для налагодження: перевірка звітів про помилки.
                    // У релізній збірці вмикається прапорцем
                    // --dart-define=ENABLE_TEST_ERROR=true.
                    if (kDebugMode ||
                        const bool.fromEnvironment('ENABLE_TEST_ERROR'))
                      SettingsTile(
                        title: 'Тестова помилка (Sentry)',
                        onTap: () => throw StateError(
                          'PlaceLog: тестова помилка для перевірки Sentry',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                BlocSelector<AuthBloc, AuthState, String?>(
                  selector: (state) => state.error,
                  builder: (context, error) => error == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: MessageBanner.error(error),
                        ),
                ),
                AppButton.outlined(
                  text: 'Вийти з акаунта',
                  icon: Icons.logout,
                  onPressed: () =>
                      context.read<AuthBloc>().add(const AuthLogoutRequested()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Аватар: фото профілю або перша літера імені, зі значком камери.
class _Avatar extends StatelessWidget {
  final AppUser user;
  final VoidCallback? onChangePhoto;

  const _Avatar({required this.user, required this.onChangePhoto});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        children: [
          ProfilePhoto(
            url: user.photoUrl,
            size: 96,
            fallback: Text(
              user.initial,
              style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: Material(
              color: AppColors.primary,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onChangePhoto,
                child: const SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(
                    Icons.photo_camera_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
