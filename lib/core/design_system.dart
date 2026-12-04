import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';

/// Central design system for Makasna Remote.
///
/// Single source of truth for spacing, radius, typography and the reusable
/// presentation widgets every screen is built from. Business logic lives
/// elsewhere — this file only decides how things look and feel.
///
/// Rules enforced here (and nowhere else, inline):
/// * spacing is always one of [MakasnaSpacing] steps
/// * corner radius is always one of [MakasnaRadius] steps
/// * body text is >= 12 sp, labels >= 11 sp, nothing below 10 sp
/// * interactive targets are >= 44 px tall (see [MakasnaButton])
/// * status is always expressed with [StatusChip] / [MakasnaBanner],
///   never with an ad-hoc coloured container
// ---------------------------------------------------------------------------
// Tokens
// ---------------------------------------------------------------------------

abstract class MakasnaSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Standard screen padding.
  static const EdgeInsets screen = EdgeInsets.all(lg);

  /// Standard gap between stacked sections.
  static const double sectionGap = lg;

  /// Standard gap between a field label and its input.
  static const double labelGap = 6;

  /// Standard gap between form fields.
  static const double fieldGap = 14;
}

abstract class MakasnaRadius {
  static const double sm = 6;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double pill = 999;
}

abstract class MakasnaText {
  static const TextStyle display = TextStyle(
    color: MakasnaTheme.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.4,
  );
  static const TextStyle title = TextStyle(
    color: MakasnaTheme.textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
  );
  static const TextStyle subtitle = TextStyle(
    color: MakasnaTheme.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle body = TextStyle(
    color: MakasnaTheme.textPrimary,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.45,
  );
  static const TextStyle bodySecondary = TextStyle(
    color: MakasnaTheme.textSecondary,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );
  static const TextStyle caption = TextStyle(
    color: MakasnaTheme.textSecondary,
    fontSize: 11.5,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
  static const TextStyle overline = TextStyle(
    color: MakasnaTheme.textDim,
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
  );
  static const TextStyle fieldLabel = TextStyle(
    color: MakasnaTheme.cyan,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
  );
  static const TextStyle mono = TextStyle(
    color: MakasnaTheme.textPrimary,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    fontFamily: 'monospace',
  );
  static const TextStyle monoSmall = TextStyle(
    color: MakasnaTheme.textSecondary,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    fontFamily: 'monospace',
  );
  static const TextStyle button = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.6,
  );
}

/// Semantic tone used by chips, banners and dots. Never pass a raw colour
/// for a status — pick a tone and let the system map it.
enum MakasnaTone { success, warning, danger, info, neutral }

extension MakasnaToneColors on MakasnaTone {
  Color get color {
    switch (this) {
      case MakasnaTone.success:
        return MakasnaTheme.green;
      case MakasnaTone.warning:
        return MakasnaTheme.amber;
      case MakasnaTone.danger:
        return MakasnaTheme.red;
      case MakasnaTone.info:
        return MakasnaTheme.cyan;
      case MakasnaTone.neutral:
        return MakasnaTheme.textDim;
    }
  }

  Color get softBackground {
    switch (this) {
      case MakasnaTone.success:
        return MakasnaTheme.greenDim;
      case MakasnaTone.warning:
        return MakasnaTheme.amberDim;
      case MakasnaTone.danger:
        return MakasnaTheme.redDim;
      case MakasnaTone.info:
        return MakasnaTheme.cyanDim;
      case MakasnaTone.neutral:
        return const Color(0x1A71717A);
    }
  }

  IconData get icon {
    switch (this) {
      case MakasnaTone.success:
        return Icons.check_circle_outline;
      case MakasnaTone.warning:
        return Icons.warning_amber_rounded;
      case MakasnaTone.danger:
        return Icons.error_outline;
      case MakasnaTone.info:
        return Icons.info_outline;
      case MakasnaTone.neutral:
        return Icons.circle_outlined;
    }
  }
}

// ---------------------------------------------------------------------------
// Validation helpers (presentation-layer only; no API / model changes)
// ---------------------------------------------------------------------------

String? validateHost(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Server IP / hostname wajib diisi';
  if (v.contains(' ')) return 'Alamat server tidak boleh mengandung spasi';
  if (v.startsWith('http://') || v.startsWith('https://')) {
    return 'Isi alamat saja, tanpa http:// atau https://';
  }
  return null;
}

String? validatePort(String? value, {int fallback = 8080}) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return null; // empty falls back to the default port
  final port = int.tryParse(v);
  if (port == null) return 'Port harus berupa angka';
  if (port < 1 || port > 65535) return 'Port harus 1–65535';
  return null;
}

String? validateRequired(String? value, String label) {
  if (value == null || value.trim().isEmpty) return '$label wajib diisi';
  return null;
}

/// Human-readable connection errors. The raw exception string is never
/// shown to the user.
String humanConnectionError(String? raw, String host) {
  final r = (raw ?? '').toLowerCase();
  if (r.contains('timeout') || r.contains('timed out')) {
    return 'Tidak ada jawaban dari $host. Periksa server sudah menyala dan port terbuka.';
  }
  if (r.contains('connection refused') || r.contains('refused')) {
    return 'Koneksi ditolak oleh $host. Periksa nomor port dan firewall server.';
  }
  if (r.contains('failed host lookup') ||
      r.contains('no address associated') ||
      r.contains('unknown host')) {
    return 'Alamat "$host" tidak ditemukan. Periksa ejaan IP / hostname.';
  }
  if (r.contains('401') || r.contains('unauthorized')) {
    return 'Username atau password ditolak server. Periksa kredensial.';
  }
  if (r.isEmpty) return 'Tidak dapat terhubung ke $host. Periksa IP dan port.';
  return 'Tidak dapat terhubung ke $host. Periksa IP, port, dan jaringan.';
}

// ---------------------------------------------------------------------------
// Cards, sections, chips
// ---------------------------------------------------------------------------

/// The one card every screen uses: elevated panel, 1 px border, 12 px radius.
class MakasnaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  const MakasnaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(MakasnaSpacing.lg),
    this.color,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? MakasnaTheme.panel,
        borderRadius: BorderRadius.circular(MakasnaRadius.lg),
        border: Border.all(color: borderColor ?? MakasnaTheme.border),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MakasnaRadius.lg),
      child: card,
    );
  }
}

/// Uppercase section heading with an optional trailing action.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final IconData? icon;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: MakasnaSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: MakasnaTheme.cyan),
            const SizedBox(width: MakasnaSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title.toUpperCase(), style: MakasnaText.fieldLabel),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: MakasnaText.caption),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Compact action button used inside cards (routes, signal, …): 40 px tall,
/// consistent outline style; [filled] renders the primary blue variant.
class MakasnaCardAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool filled;
  final VoidCallback onPressed;

  const MakasnaCardAction({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    this.filled = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      minimumSize: WidgetStateProperty.all(const Size(0, 40)),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: MakasnaSpacing.md),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MakasnaRadius.md),
        ),
      ),
    );
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      ],
    );
    if (filled) {
      return ElevatedButton(
        style: style.copyWith(
          backgroundColor: WidgetStateProperty.all(MakasnaTheme.blue),
          foregroundColor: WidgetStateProperty.all(Colors.white),
        ),
        onPressed: onPressed,
        child: child,
      );
    }
    return OutlinedButton(
      style: style.copyWith(
        foregroundColor: WidgetStateProperty.all(color),
        side: WidgetStateProperty.all(BorderSide(color: color)),
      ),
      onPressed: onPressed,
      child: child,
    );
  }
}

/// Small pill status label, optionally with a glowing dot.
class StatusChip extends StatelessWidget {
  final String label;
  final MakasnaTone tone;
  final bool showDot;

  const StatusChip({
    super.key,
    required this.label,
    required this.tone,
    this.showDot = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tone.softBackground,
        borderRadius: BorderRadius.circular(MakasnaRadius.pill),
        border: Border.all(color: tone.color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot)
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: tone.color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: tone.color.withOpacity(0.6), blurRadius: 4),
                ],
              ),
            ),
          if (showDot) const SizedBox(width: 6),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: tone.color,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Number badge used on the bottom navigation (publishers / routes).
class NavBadge extends StatelessWidget {
  final int count;
  final Color color;

  const NavBadge(
      {super.key, required this.count, this.color = MakasnaTheme.cyan});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Full-width coloured feedback banner (success / warning / error / info).
class MakasnaBanner extends StatelessWidget {
  final String message;
  final MakasnaTone tone;
  final VoidCallback? onDismiss;

  const MakasnaBanner({
    super.key,
    required this.message,
    required this.tone,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MakasnaSpacing.md,
        vertical: MakasnaSpacing.md,
      ),
      decoration: BoxDecoration(
        color: tone.softBackground,
        borderRadius: BorderRadius.circular(MakasnaRadius.md),
        border: Border.all(color: tone.color.withOpacity(0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(tone.icon, size: 18, color: tone.color),
          const SizedBox(width: MakasnaSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: MakasnaText.body.copyWith(
                fontSize: 12.5,
                color: tone == MakasnaTone.danger
                    ? const Color(0xFFFFC9C9)
                    : MakasnaTheme.textPrimary,
              ),
            ),
          ),
          if (onDismiss != null) ...[
            const SizedBox(width: MakasnaSpacing.sm),
            InkWell(
              onTap: onDismiss,
              borderRadius: BorderRadius.circular(MakasnaRadius.sm),
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(Icons.close, size: 16, color: MakasnaTheme.textDim),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Thin connection banner shown at the top of a screen when the gateway
/// is unreachable, with a retry action.
class ConnectionBanner extends StatelessWidget {
  final bool isConnected;
  final bool isConnecting;
  final String? lastError;
  final VoidCallback onRetry;

  const ConnectionBanner({
    super.key,
    required this.isConnected,
    required this.isConnecting,
    this.lastError,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isConnected) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: MakasnaSpacing.lg,
        vertical: MakasnaSpacing.md,
      ),
      color: MakasnaTheme.amberDim,
      child: Row(
        children: [
          Icon(
            isConnecting ? Icons.sync : Icons.cloud_off_outlined,
            size: 18,
            color: MakasnaTheme.amber,
          ),
          const SizedBox(width: MakasnaSpacing.sm),
          Expanded(
            child: Text(
              isConnecting
                  ? 'Menghubungkan ulang ke gateway…'
                  : 'Terputus dari gateway${lastError == null ? '' : ' — data mungkin sudah usang'}.',
              style: MakasnaText.body.copyWith(
                fontSize: 12.5,
                color: MakasnaTheme.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 36),
              padding:
                  const EdgeInsets.symmetric(horizontal: MakasnaSpacing.md),
            ),
            child: const Text(
              'COBA LAGI',
              style: TextStyle(
                  color: MakasnaTheme.amber, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

enum MakasnaButtonKind { primary, outline, danger, ghost }

/// Every button in the app. Minimum height is 48 px (primary actions 52 px)
/// so touch targets are never below the 44 px accessibility floor.
class MakasnaButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final MakasnaButtonKind kind;
  final IconData? icon;
  final bool isLoading;
  final String? loadingLabel;
  final double height;

  const MakasnaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = MakasnaButtonKind.primary,
    this.icon,
    this.isLoading = false,
    this.loadingLabel,
    this.height = 48,
  });

  const MakasnaButton.primary({
    Key? key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.loadingLabel,
  })  : kind = MakasnaButtonKind.primary,
        height = 52,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: kind == MakasnaButtonKind.primary
                      ? Colors.black
                      : MakasnaTheme.cyan,
                ),
              ),
              const SizedBox(width: MakasnaSpacing.sm),
              Flexible(
                child: Text(
                  (loadingLabel ?? label).toUpperCase(),
                  style: MakasnaText.button,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: MakasnaSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  style: MakasnaText.button,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final style = ButtonStyle(
      minimumSize: WidgetStateProperty.all(Size(0, height)),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: MakasnaSpacing.lg),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MakasnaRadius.md),
        ),
      ),
    );

    switch (kind) {
      case MakasnaButtonKind.primary:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: style,
            child: child,
          ),
        );
      case MakasnaButtonKind.outline:
        return SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: style,
            child: child,
          ),
        );
      case MakasnaButtonKind.danger:
        return SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: style.copyWith(
              foregroundColor: WidgetStateProperty.all(MakasnaTheme.red),
              side: WidgetStateProperty.all(
                const BorderSide(color: MakasnaTheme.red),
              ),
            ),
            child: child,
          ),
        );
      case MakasnaButtonKind.ghost:
        return TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: MakasnaSpacing.md),
          ),
          child: child,
        );
    }
  }
}

// ---------------------------------------------------------------------------
// Fields
// ---------------------------------------------------------------------------

/// Labelled form field — the only way screens render a text input.
/// [obscureToggle] adds the show/hide password eye automatically.
class MakasnaField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? prefixIcon;
  final Color? prefixIconColor;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool obscureToggle;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final void Function(String)? onChanged;
  final Widget? suffix;

  const MakasnaField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.prefixIcon,
    this.prefixIconColor,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.obscureToggle = false,
    this.validator,
    this.inputFormatters,
    this.textInputAction,
    this.onChanged,
    this.suffix,
  });

  @override
  State<MakasnaField> createState() => _MakasnaFieldState();
}

class _MakasnaFieldState extends State<MakasnaField> {
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label.toUpperCase(), style: MakasnaText.fieldLabel),
        const SizedBox(height: MakasnaSpacing.labelGap),
        TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: _obscured,
          validator: widget.validator,
          inputFormatters: widget.inputFormatters,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          style: MakasnaText.mono,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.prefixIcon == null
                ? null
                : Icon(
                    widget.prefixIcon,
                    size: 18,
                    color: widget.prefixIconColor ?? MakasnaTheme.textDim,
                  ),
            suffixIcon: widget.obscureToggle
                ? IconButton(
                    icon: Icon(
                      _obscured ? Icons.visibility_off : Icons.visibility,
                      size: 18,
                      color: MakasnaTheme.textDim,
                    ),
                    tooltip: _obscured
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    onPressed: () => setState(() => _obscured = !_obscured),
                  )
                : widget.suffix,
          ),
        ),
      ],
    );
  }
}

/// Label + description + switch row used for settings toggles.
class MakasnaSwitchRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const MakasnaSwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(MakasnaRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: MakasnaSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: MakasnaText.body),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: MakasnaText.caption),
                  ],
                ],
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// States: loading / empty / error
// ---------------------------------------------------------------------------

class LoadingState extends StatelessWidget {
  final String message;

  const LoadingState({super.key, this.message = 'Memuat…'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(MakasnaSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: MakasnaTheme.cyan,
              ),
            ),
            const SizedBox(height: MakasnaSpacing.lg),
            Text(message,
                style: MakasnaText.bodySecondary, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(MakasnaSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: MakasnaTheme.panelElevated,
                shape: BoxShape.circle,
                border: Border.all(color: MakasnaTheme.border),
              ),
              child: Icon(icon, size: 28, color: MakasnaTheme.textDim),
            ),
            const SizedBox(height: MakasnaSpacing.lg),
            Text(title,
                style: MakasnaText.subtitle, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: MakasnaSpacing.sm),
              Text(
                subtitle!,
                style: MakasnaText.bodySecondary,
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: MakasnaSpacing.xl),
              SizedBox(
                width: 260,
                child: MakasnaButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  icon: Icons.videocam,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared chrome: app bar, snackbars, dialogs
// ---------------------------------------------------------------------------

/// Standard app bar used by every screen: logo + uppercase title + actions.
AppBar makasnaAppBar({
  required String title,
  List<Widget>? actions,
  bool showLogo = true,
  Widget? leading,
}) {
  return AppBar(
    leading: leading,
    title: Row(
      children: [
        if (showLogo) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(MakasnaRadius.sm),
            child: Image.asset(
              'assets/images/logo.png',
              width: 26,
              height: 26,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.live_tv,
                size: 22,
                color: MakasnaTheme.cyan,
              ),
            ),
          ),
          const SizedBox(width: MakasnaSpacing.sm),
        ],
        Expanded(
          child: Text(
            title.toUpperCase(),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
    actions: actions,
  );
}

void showMakasnaSnackBar(
  BuildContext context,
  String message, {
  MakasnaTone tone = MakasnaTone.info,
  Duration duration = const Duration(seconds: 3),
}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: tone == MakasnaTone.success
          ? MakasnaTheme.green
          : tone == MakasnaTone.danger
              ? MakasnaTheme.red
              : tone == MakasnaTone.warning
                  ? MakasnaTheme.amber
                  : MakasnaTheme.panelElevated,
      content: Text(
        message,
        style: TextStyle(
          color: tone == MakasnaTone.info
              ? MakasnaTheme.textPrimary
              : Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MakasnaRadius.md),
      ),
      duration: duration,
    ),
  );
}

/// Standard destructive-confirm dialog. Returns true when confirmed.
Future<bool> showMakasnaConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ya, lanjutkan',
  String cancelLabel = 'Batal',
  MakasnaTone tone = MakasnaTone.danger,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          Icon(tone.icon, color: tone.color, size: 20),
          const SizedBox(width: MakasnaSpacing.sm),
          Expanded(
            child: Text(title, style: MakasnaText.title.copyWith(fontSize: 15)),
          ),
        ],
      ),
      content: Text(message, style: MakasnaText.bodySecondary),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel,
              style: const TextStyle(color: MakasnaTheme.textSecondary)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: tone.color,
            foregroundColor: Colors.white,
            minimumSize: const Size(44, 44),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result == true;
}
