import 'package:flutter/material.dart';
import '../../core/design_system/design_system.dart';
import '../../shared/widgets/feedback/empty_state.dart';
import '../../shared/widgets/feedback/error_widget.dart';
import '../../shared/widgets/feedback/loading_widgets.dart';

class ComponentGalleryPage extends StatefulWidget {
  const ComponentGalleryPage({super.key, this.section});

  final String? section;

  @override
  State<ComponentGalleryPage> createState() => _ComponentGalleryPageState();
}

class _ComponentGalleryPageState extends State<ComponentGalleryPage> {
  final _searchController = TextEditingController();
  final _successController = TextEditingController(text: 'Verified input');

  @override
  void dispose() {
    _searchController.dispose();
    _successController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final text = _copy(context);
    if (_searchController.text != text.searchValue) {
      _searchController.text = text.searchValue;
    }
    if (_successController.text != text.successValue) {
      _successController.text = text.successValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final text = _copy(context);
    final section = widget.section;

    return Scaffold(
      appBar: AppBar(title: const Text('Component Gallery')),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Text(
            text.title,
            style: AppTypography.display.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            text.subtitle,
            style: AppTypography.storySummary.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (section == 'buttons') ...[
            ..._buttons(context, text),
            const SizedBox(height: AppSpacing.xl),
          ] else if (section == 'selection') ...[
            ..._selection(context, text),
            const SizedBox(height: AppSpacing.xl),
          ] else if (section == 'fields') ...[
            ..._fields(context, text),
            const SizedBox(height: AppSpacing.xl),
          ] else if (section == 'banners') ...[
            ..._banners(context, text),
            const SizedBox(height: AppSpacing.xl),
          ] else if (section == 'icons') ...[
            ..._iconButtons(text),
            const SizedBox(height: AppSpacing.xl),
          ] else if (section == 'feedback') ...[
            ..._feedbackCompact(text),
            const SizedBox(height: AppSpacing.xl),
          ] else if (section == 'feedbackFull') ...[
            ..._feedbackFull(text),
            const SizedBox(height: AppSpacing.xl),
          ],
          ..._tokens(context),
          const SizedBox(height: AppSpacing.xl),
          ..._typography(context, text),
          const SizedBox(height: AppSpacing.xl),
          ..._buttons(context, text),
          const SizedBox(height: AppSpacing.xl),
          ..._selection(context, text),
          const SizedBox(height: AppSpacing.xl),
          ..._fieldsAndBanners(context, text),
          const SizedBox(height: AppSpacing.xl),
          ..._iconButtons(text),
          const SizedBox(height: AppSpacing.xl),
          ..._feedback(context, text),
        ],
      ),
    );
  }

  List<Widget> _tokens(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return [
      const SectionHeader(
        title: 'Semantic Tokens',
        subtitle: 'Raw hex values are centralized in AppColors only',
      ),
      LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth < 330
              ? constraints.maxWidth
              : (constraints.maxWidth - AppSpacing.sm) / 2;
          return Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _Swatch(label: 'primary', color: colors.primary, width: width),
              _Swatch(
                label: 'onPrimary',
                color: colors.onPrimary,
                width: width,
              ),
              _Swatch(
                label: 'primaryPressed',
                color: colors.primaryPressed,
                width: width,
              ),
              _Swatch(
                label: 'primaryContainer',
                color: colors.primaryContainer,
                width: width,
              ),
              _Swatch(
                label: 'brandForeground',
                color: colors.brandForeground,
                width: width,
              ),
              _Swatch(label: 'accent', color: colors.accent, width: width),
              _Swatch(
                label: 'accentContainer',
                color: colors.accentContainer,
                width: width,
              ),
              _Swatch(label: 'surface', color: colors.surface, width: width),
              _Swatch(
                label: 'surfaceSubtle',
                color: colors.surfaceSubtle,
                width: width,
              ),
              _Swatch(
                label: 'surfaceElevated',
                color: colors.surfaceElevated,
                width: width,
              ),
              _Swatch(
                label: 'textPrimary',
                color: colors.textPrimary,
                width: width,
              ),
              _Swatch(
                label: 'textSecondary',
                color: colors.textSecondary,
                width: width,
              ),
              _Swatch(label: 'divider', color: colors.divider, width: width),
              _Swatch(
                label: 'breakingNews',
                color: colors.breakingNews,
                width: width,
              ),
              _Swatch(label: 'error', color: colors.error, width: width),
              _Swatch(label: 'success', color: colors.success, width: width),
              _Swatch(
                label: 'information',
                color: colors.information,
                width: width,
              ),
            ],
          );
        },
      ),
    ];
  }

  List<Widget> _typography(BuildContext context, _GalleryCopy text) {
    return [
      const SectionHeader(
        title: 'Typography',
        subtitle: 'Bundled Inter and Noto Sans Telugu with system fallbacks',
      ),
      _TypeSample(
          label: 'display', text: text.display, style: AppTypography.display),
      _TypeSample(
        label: 'storyHeadline',
        text: text.headline,
        style: AppTypography.storyHeadline,
      ),
      _TypeSample(
        label: 'storySummary',
        text: text.summary,
        style: AppTypography.storySummary,
      ),
      _TypeSample(
        label: 'metadata',
        text: text.metadata,
        style: AppTypography.metadata,
      ),
    ];
  }

  List<Widget> _buttons(BuildContext context, _GalleryCopy text) {
    return [
      const SectionHeader(
        title: 'Buttons',
        subtitle:
            'Default, pressed, focused, disabled, loading, and long labels',
      ),
      _ButtonStateGroup(
        title: 'Primary button',
        builder: (label, state) => AppButton.primary(
          label: label,
          icon: Icons.arrow_forward_rounded,
          expand: true,
          visualState: state.visualState,
          isLoading: state.loading,
          onPressed: state.disabled ? null : () {},
        ),
        labels: text,
      ),
      _ButtonStateGroup(
        title: 'Secondary button',
        builder: (label, state) => AppButton.secondary(
          label: label,
          expand: true,
          visualState: state.visualState,
          isLoading: state.loading,
          onPressed: state.disabled ? null : () {},
        ),
        labels: text,
      ),
      _ButtonStateGroup(
        title: 'Destructive button',
        builder: (label, state) => AppButton(
          label: label,
          variant: AppButtonVariant.destructive,
          expand: true,
          visualState: state.visualState,
          isLoading: state.loading,
          onPressed: state.disabled ? null : () {},
        ),
        labels: text,
      ),
    ];
  }

  List<Widget> _selection(BuildContext context, _GalleryCopy text) {
    return [
      const SectionHeader(
        title: 'Chips and Badges',
        subtitle:
            'Selected, unselected, status, success, error, and long labels',
      ),
      _SamplePanel(
        title: 'Chips',
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppChip(label: text.selected, selected: true, onSelected: (_) {}),
            AppChip(
                label: text.unselected, selected: false, onSelected: (_) {}),
            AppChip(
              label: text.pressed,
              selected: true,
              visualState: AppControlState.pressed,
              onSelected: (_) {},
            ),
            AppChip(
              label: text.focused,
              selected: false,
              visualState: AppControlState.focused,
              onSelected: (_) {},
            ),
            AppChip(label: text.disabled, selected: false, onSelected: null),
            AppChip(
              label: text.longEnglish,
              selected: true,
              onSelected: (_) {},
            ),
            AppChip(
              label: text.longTelugu,
              selected: false,
              variant: AppChipVariant.category,
              color: AppColors.semanticOf(context).information,
              icon: Icons.cloud_outlined,
              onSelected: (_) {},
            ),
          ],
        ),
      ),
      _SamplePanel(
        title: 'Badges',
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppBadge(label: text.defaultLabel),
            AppBadge(label: text.selected, tone: AppBadgeTone.primary),
            AppBadge(label: text.accent, tone: AppBadgeTone.accent),
            AppBadge(
              label: text.breaking,
              tone: AppBadgeTone.breaking,
              icon: Icons.bolt_rounded,
            ),
            AppBadge(
              label: text.validationError,
              tone: AppBadgeTone.error,
              icon: Icons.error_outline_rounded,
            ),
            AppBadge(
              label: text.success,
              tone: AppBadgeTone.success,
              icon: Icons.verified_outlined,
            ),
            AppBadge(
              label: text.information,
              tone: AppBadgeTone.info,
              icon: Icons.info_outline_rounded,
            ),
            AppBadge(label: text.longEnglish, tone: AppBadgeTone.primary),
            AppBadge(label: text.longTelugu, tone: AppBadgeTone.success),
          ],
        ),
      ),
    ];
  }

  List<Widget> _fieldsAndBanners(BuildContext context, _GalleryCopy text) {
    return [
      ..._fields(context, text),
      ..._banners(context, text),
    ];
  }

  List<Widget> _fields(BuildContext context, _GalleryCopy text) {
    return [
      const SectionHeader(
        title: 'Text Fields',
        subtitle: 'Default, focused, disabled, validation error, and success',
      ),
      _SamplePanel(
        title: 'Text fields',
        child: Column(
          children: [
            AppTextField(
              controller: _searchController,
              label: text.search,
              hint: text.searchHint,
              helperText: text.helper,
              prefixIcon: Icons.search_rounded,
              semanticLabel: text.search,
            ),
            const SizedBox(height: AppSpacing.base),
            AppTextField(
              label: text.focused,
              hint: text.searchHint,
              autofocus: true,
              prefixIcon: Icons.edit_outlined,
              semanticLabel: text.focused,
            ),
            const SizedBox(height: AppSpacing.base),
            AppTextField(
              label: text.validationError,
              hint: text.searchHint,
              errorText: text.errorMessage,
              prefixIcon: Icons.error_outline_rounded,
              semanticLabel: text.validationError,
            ),
            const SizedBox(height: AppSpacing.base),
            AppTextField(
              controller: _successController,
              label: text.success,
              hint: text.searchHint,
              successText: text.successMessage,
              prefixIcon: Icons.check_circle_outline_rounded,
              semanticLabel: text.success,
            ),
            const SizedBox(height: AppSpacing.base),
            AppTextField(
              label: text.longTelugu,
              hint: text.longEnglish,
              enabled: false,
              prefixIcon: Icons.lock_outline,
              semanticLabel: text.disabled,
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _banners(BuildContext context, _GalleryCopy text) {
    return [
      const SectionHeader(
        title: 'Banners',
        subtitle: 'Offline, information, success, error, and breaking states',
      ),
      _SamplePanel(
        title: 'Banners',
        child: Column(
          children: [
            OfflineBanner(
              message: text.offline,
              semanticLabel: text.offline,
              actionLabel: text.retry,
              onAction: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            AppBanner(
              message: text.informationMessage,
              semanticLabel: text.information,
              tone: AppBannerTone.information,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppBanner(
              message: text.successMessage,
              semanticLabel: text.success,
              tone: AppBannerTone.success,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppBanner(
              message: text.errorMessage,
              semanticLabel: text.validationError,
              tone: AppBannerTone.error,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppBanner(
              message: text.breakingMessage,
              semanticLabel: text.breaking,
              tone: AppBannerTone.breaking,
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _iconButtons(_GalleryCopy text) {
    return [
      const SectionHeader(
        title: 'Icon Buttons',
        subtitle:
            'Default, pressed, focused, disabled, selected, and destructive',
      ),
      _SamplePanel(
        title: 'Icon button states',
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppIconButton(
              icon: Icons.bookmark_border_rounded,
              semanticLabel: text.defaultLabel,
              onPressed: () {},
            ),
            AppIconButton(
              icon: Icons.bookmark_border_rounded,
              semanticLabel: text.pressed,
              visualState: AppControlState.pressed,
              onPressed: () {},
            ),
            AppIconButton(
              icon: Icons.bookmark_border_rounded,
              semanticLabel: text.focused,
              visualState: AppControlState.focused,
              onPressed: () {},
            ),
            AppIconButton(
              icon: Icons.bookmark_rounded,
              semanticLabel: text.selected,
              tone: AppIconButtonTone.primary,
              selected: true,
              onPressed: () {},
            ),
            AppIconButton(
              icon: Icons.bookmark_border_rounded,
              semanticLabel: text.disabled,
              onPressed: null,
            ),
            AppIconButton(
              icon: Icons.delete_outline_rounded,
              semanticLabel: text.validationError,
              tone: AppIconButtonTone.destructive,
              onPressed: () {},
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _feedback(BuildContext context, _GalleryCopy text) {
    return [
      const SectionHeader(
        title: 'Feedback Variants',
        subtitle:
            'Compact panel states and destination-level full-screen states',
      ),
      ..._feedbackCompact(text),
      ..._feedbackFull(text),
    ];
  }

  List<Widget> _feedbackCompact(_GalleryCopy text) {
    return [
      _SamplePanel(
        title: 'Compact loading, empty, and error',
        child: Column(
          children: [
            AppLoadingView(
              message: text.loading,
              variant: AppFeedbackVariant.compact,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppEmptyState(
              title: text.emptyTitle,
              message: text.emptyMessage,
              actionLabel: text.refresh,
              onAction: () {},
              variant: AppFeedbackVariant.compact,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppErrorView(
              title: text.errorTitle,
              message: text.errorMessage,
              retryLabel: text.retry,
              onRetry: () {},
              variant: AppFeedbackVariant.compact,
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _feedbackFull(_GalleryCopy text) {
    return [
      const SectionHeader(
        title: 'Full-Screen Feedback',
        subtitle: 'Destination-level loading, empty, and error balance',
      ),
      _SamplePanel(
        title: 'Full-screen loading',
        child: SizedBox(
          height: 260,
          child: AppLoadingView(message: text.loading),
        ),
      ),
      _SamplePanel(
        title: 'Full-screen empty',
        child: SizedBox(
          height: 360,
          child: AppEmptyState(
            title: text.emptyTitle,
            message: text.emptyMessage,
            actionLabel: text.refresh,
            onAction: () {},
          ),
        ),
      ),
      _SamplePanel(
        title: 'Full-screen error',
        child: SizedBox(
          height: 360,
          child: AppErrorView(
            title: text.errorTitle,
            message: text.errorMessage,
            retryLabel: text.retry,
            onRetry: () {},
          ),
        ),
      ),
    ];
  }
}

class _ButtonStateGroup extends StatelessWidget {
  const _ButtonStateGroup({
    required this.title,
    required this.builder,
    required this.labels,
  });

  final String title;
  final Widget Function(String label, _ButtonPreviewState state) builder;
  final _GalleryCopy labels;

  @override
  Widget build(BuildContext context) {
    final states = [
      _ButtonPreviewState(labels.defaultLabel),
      _ButtonPreviewState(labels.pressed, visualState: AppControlState.pressed),
      _ButtonPreviewState(labels.focused, visualState: AppControlState.focused),
      _ButtonPreviewState(labels.disabled, disabled: true),
      _ButtonPreviewState(labels.loading, loading: true),
      _ButtonPreviewState(labels.longEnglish),
      _ButtonPreviewState(labels.longTelugu),
    ];

    return _SamplePanel(
      title: title,
      child: Column(
        children: [
          for (final state in states) ...[
            builder(state.label, state),
            if (state != states.last) const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _ButtonPreviewState {
  const _ButtonPreviewState(
    this.label, {
    this.visualState = AppControlState.normal,
    this.disabled = false,
    this.loading = false,
  });

  final String label;
  final AppControlState visualState;
  final bool disabled;
  final bool loading;
}

class _SamplePanel extends StatelessWidget {
  const _SamplePanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: colors.divider),
        ),
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.metadata.copyWith(
                  color: colors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.color,
    required this.width,
  });

  final String label;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: AppRadius.chip,
              border: Border.all(color: colors.divider),
            ),
            child: const SizedBox(height: 52, width: double.infinity),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.metadata.copyWith(color: colors.textSecondary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _TypeSample extends StatelessWidget {
  const _TypeSample({
    required this.label,
    required this.text,
    required this.style,
  });

  final String label;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.metadata.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            text,
            style: AppTypography.forLocale(
              Localizations.localeOf(context),
              style.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

_GalleryCopy _copy(BuildContext context) {
  final telugu = Localizations.localeOf(context).languageCode == 'te';
  if (telugu) return _GalleryCopy.telugu();
  return _GalleryCopy.english();
}

class _GalleryCopy {
  const _GalleryCopy({
    required this.title,
    required this.subtitle,
    required this.display,
    required this.headline,
    required this.summary,
    required this.metadata,
    required this.defaultLabel,
    required this.pressed,
    required this.focused,
    required this.disabled,
    required this.loading,
    required this.selected,
    required this.unselected,
    required this.validationError,
    required this.success,
    required this.information,
    required this.breaking,
    required this.accent,
    required this.longEnglish,
    required this.longTelugu,
    required this.search,
    required this.searchHint,
    required this.searchValue,
    required this.helper,
    required this.successValue,
    required this.successMessage,
    required this.errorTitle,
    required this.errorMessage,
    required this.offline,
    required this.informationMessage,
    required this.breakingMessage,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.retry,
    required this.refresh,
  });

  factory _GalleryCopy.english() => const _GalleryCopy(
        title: 'Design system',
        subtitle: 'Tokens, typography, and component states.',
        display: 'Regional news matters',
        headline: 'Fixture story confirms live feed loading',
        summary: 'A clear summary supports quick scanning before reading.',
        metadata: 'Source | Verified | 2 min',
        defaultLabel: 'Default',
        pressed: 'Pressed',
        focused: 'Focused',
        disabled: 'Disabled',
        loading: 'Loading',
        selected: 'Selected',
        unselected: 'Unselected',
        validationError: 'Validation error',
        success: 'Success',
        information: 'Information',
        breaking: 'Breaking',
        accent: 'Accent',
        longEnglish:
            'Long English label that should truncate cleanly on narrow phones',
        longTelugu: 'చిన్న ఫోన్ వెడల్పులో సరిగ్గా కుదిరే పొడవైన తెలుగు లేబుల్',
        search: 'Search',
        searchHint: 'Search news',
        searchValue: 'Guntur updates',
        helper: 'Helper text remains readable.',
        successValue: 'Verified input',
        successMessage: 'Input saved successfully.',
        errorTitle: 'Could not load',
        errorMessage: 'The request failed. Try again with a stable connection.',
        offline: 'No connection. Saved stories remain available.',
        informationMessage: 'This update is informational, not decorative.',
        breakingMessage: 'Breaking tone is reserved for urgent news.',
        emptyTitle: 'No stories yet',
        emptyMessage: 'Check back soon or refresh the feed.',
        retry: 'Retry',
        refresh: 'Refresh',
      );

  factory _GalleryCopy.telugu() => const _GalleryCopy(
        title: 'డిజైన్ వ్యవస్థ',
        subtitle: 'టోకెన్లు, టైపోగ్రఫీ మరియు భాగాల స్థితులు.',
        display: 'తాజా జిల్లా వార్తలు',
        headline: 'రైతులకు నీటి విడుదలపై తాజా సమాచారం',
        summary: 'సంక్షిప్తంగా చదవడానికి సులభమైన వార్తల సారాంశం.',
        metadata: 'మూలం | ధృవీకరించబడింది | 2 నిమి',
        defaultLabel: 'డిఫాల్ట్',
        pressed: 'నొక్కినది',
        focused: 'ఫోకస్',
        disabled: 'నిలిపివేసింది',
        loading: 'లోడ్ అవుతోంది',
        selected: 'ఎంచుకుంది',
        unselected: 'ఎంచుకోలేదు',
        validationError: 'ధృవీకరణ లోపం',
        success: 'విజయం',
        information: 'సమాచారం',
        breaking: 'బ్రేకింగ్',
        accent: 'యాక్సెంట్',
        longEnglish:
            'Long English label that should truncate cleanly on narrow phones',
        longTelugu: 'చిన్న ఫోన్ వెడల్పులో సరిగ్గా కుదిరే పొడవైన తెలుగు లేబుల్',
        search: 'శోధన',
        searchHint: 'వార్తలు వెతుకు',
        searchValue: 'గుంటూరు వార్తలు',
        helper: 'స్పష్టమైన సహాయక వచనం',
        successValue: 'ధృవీకరించిన ఇన్‌పుట్',
        successMessage: 'ఇన్‌పుట్ విజయవంతంగా సేవ్ అయింది.',
        errorTitle: 'లోడ్ కాలేదు',
        errorMessage: 'సమస్యను పరిష్కరించి మళ్ళీ ప్రయత్నించండి.',
        offline: 'కనెక్షన్ లేదు. సేవ్ చేసిన కథనాలు అందుబాటులో ఉన్నాయి.',
        informationMessage: 'ఈ సమాచారం అలంకరణ కోసం కాదు.',
        breakingMessage: 'బ్రేకింగ్ రంగు అత్యవసర వార్తలకే.',
        emptyTitle: 'ఇంకా కథనాలు లేవు',
        emptyMessage: 'కొద్దిసేపటి తర్వాత మళ్ళీ ప్రయత్నించండి.',
        retry: 'మళ్ళీ ప్రయత్నించు',
        refresh: 'రిఫ్రెష్',
      );

  final String title;
  final String subtitle;
  final String display;
  final String headline;
  final String summary;
  final String metadata;
  final String defaultLabel;
  final String pressed;
  final String focused;
  final String disabled;
  final String loading;
  final String selected;
  final String unselected;
  final String validationError;
  final String success;
  final String information;
  final String breaking;
  final String accent;
  final String longEnglish;
  final String longTelugu;
  final String search;
  final String searchHint;
  final String searchValue;
  final String helper;
  final String successValue;
  final String successMessage;
  final String errorTitle;
  final String errorMessage;
  final String offline;
  final String informationMessage;
  final String breakingMessage;
  final String emptyTitle;
  final String emptyMessage;
  final String retry;
  final String refresh;
}
