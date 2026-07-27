import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../design_tokens.dart';

/// Text field with 48dp height, validation states, and accessibility.
///
/// M2/M14: adds `autocorrect`, named constructors for common input
/// shapes (phone / otp / password), and an explicit errorText prop so
/// callers can drive the error from controller listeners rather than
/// only via `Form` validation.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.successText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.validator,
    this.autofocus = false,
    this.enabled = true,
    this.maxLines = 1,
    this.inputFormatters,
    this.semanticLabel,
    this.autocorrect,
    this.maxLength,
    this.autofillHints,
  });

  /// Phone-number input: numeric keyboard, no autocorrect, 10-digit
  /// limit by default. Caller passes [controller].
  factory AppTextField.phone({
    Key? key,
    TextEditingController? controller,
    String? label = 'Phone number',
    String? hint = '10-digit mobile number',
    String? errorText,
    String? successText,
    ValueChanged<String>? onChanged,
    FormFieldValidator<String>? validator,
    bool autofocus = false,
  }) {
    return AppTextField(
      key: key,
      controller: controller,
      label: label,
      hint: hint,
      errorText: errorText,
      successText: successText,
      prefixIcon: Icons.phone_outlined,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      onChanged: onChanged,
      validator: validator,
      autofocus: autofocus,
      autocorrect: false,
      maxLength: 10,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      autofillHints: const [AutofillHints.telephoneNumber],
    );
  }

  /// OTP / one-time-code input. Uses `number` keyboard so users get a
  /// numeric keypad with the OTP autofill prompt. `obscureText` is
  /// false so screen-readers / paste work naturally.
  factory AppTextField.otp({
    Key? key,
    TextEditingController? controller,
    String? label = 'Verification code',
    String? hint = '6-digit OTP',
    String? errorText,
    String? successText,
    ValueChanged<String>? onSubmitted,
    bool autofocus = false,
  }) {
    return AppTextField(
      key: key,
      controller: controller,
      label: label,
      hint: hint,
      errorText: errorText,
      successText: successText,
      prefixIcon: Icons.lock_clock_outlined,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      autocorrect: false,
      autofillHints: const [AutofillHints.oneTimeCode],
      maxLength: 6,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
  }

  /// Password input: always obscured with a tap-to-reveal toggle,
  /// autocorrect disabled, no text suggestions exposed via the system
  /// keyboard.
  factory AppTextField.password({
    Key? key,
    TextEditingController? controller,
    String? label = 'Password',
    String? hint = 'Enter your password',
    String? errorText,
    String? successText,
    ValueChanged<String>? onSubmitted,
    ValueChanged<String>? onChanged,
    FormFieldValidator<String>? validator,
    bool autofocus = false,
  }) {
    return AppTextField(
      key: key,
      controller: controller,
      label: label,
      hint: hint,
      errorText: errorText,
      successText: successText,
      prefixIcon: Icons.lock_outline,
      obscureText: true,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      onSubmitted: onSubmitted,
      onChanged: onChanged,
      validator: validator,
      autofocus: autofocus,
      autocorrect: false,
    );
  }

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final String? successText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool autofocus;
  final bool enabled;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final String? semanticLabel;
  final bool? autocorrect;
  final int? maxLength;
  final Iterable<String>? autofillHints;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final hasSuccess = !hasError &&
        widget.successText != null &&
        widget.successText!.isNotEmpty;

    return Semantics(
      textField: true,
      label: widget.semanticLabel ?? widget.label,
      enabled: widget.enabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null) ...[
            Text(
              widget.label!,
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.onSurfaceOf(context),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          TextFormField(
            controller: widget.controller,
            obscureText: _obscured,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            onFieldSubmitted: widget.onSubmitted,
            onChanged: widget.onChanged,
            validator: widget.validator,
            autofocus: widget.autofocus,
            enabled: widget.enabled,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            autofillHints: widget.autofillHints,
            inputFormatters: widget.inputFormatters,
            autocorrect: widget.autocorrect ?? true,
            enableSuggestions: widget.autocorrect ?? true,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceOf(context),
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: colors.textMuted,
              ),
              filled: true,
              fillColor: widget.enabled ? colors.surfaceSubtle : colors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.base,
                vertical: AppSpacing.md,
              ),
              prefixIcon: widget.prefixIcon != null
                  ? Icon(widget.prefixIcon, size: 20)
                  : null,
              suffixIcon: _buildSuffix(),
              border: OutlineInputBorder(
                borderRadius: AppRadius.input,
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.input,
                borderSide: BorderSide(
                  color: hasSuccess ? colors.success : colors.divider,
                  width: hasSuccess ? 1.5 : 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.input,
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: AppRadius.input,
                borderSide: BorderSide(color: colors.error, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: AppRadius.input,
                borderSide: BorderSide(color: colors.error, width: 2),
              ),
              errorText: hasError ? widget.errorText : null,
              // L8: drop the "X / 10" counter when [maxLength] is set —
              // the buildCounter is only shown by TextField by default
              // and looks awkward for a 4-line field or a phone input.
              counterText: '',
            ),
          ),
          if (hasSuccess) ...[
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              liveRegion: true,
              label: widget.successText,
              child: ExcludeSemantics(
                child: Text(
                  widget.successText!,
                  style: AppTextStyles.caption.copyWith(
                    color: colors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ] else if (widget.helperText != null && !hasError) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.helperText!,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget? _buildSuffix() {
    if (widget.obscureText) {
      return IconButton(
        icon: Icon(_obscured
            ? Icons.visibility_off_outlined
            : Icons.visibility_outlined),
        onPressed: () => setState(() => _obscured = !_obscured),
        tooltip: _obscured ? 'Show' : 'Hide',
      );
    }
    if (widget.suffixIcon != null) {
      return IconButton(
        tooltip: widget.semanticLabel,
        icon: Icon(widget.suffixIcon),
        onPressed: widget.onSuffixTap,
      );
    }
    return null;
  }
}
