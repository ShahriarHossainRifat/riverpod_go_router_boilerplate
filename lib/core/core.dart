/// Core module exports.
/// Import this file to access shared, feature-agnostic foundations.
library;

// Config & Feature Flags
export 'config/app_flags.dart';
// Constants
export 'constants/api_endpoints.dart';
export 'constants/app_constants.dart';
export 'constants/assets.dart';
export 'constants/storage_keys.dart';
// Deep Linking
export 'deep_link/deep_link.dart';
// Extensions
export 'extensions/extensions.dart';
// Feedback (Dialogs, Snackbars)
export 'feedback/feedback.dart';
// Hooks
export 'hooks/hooks.dart';
// Localization
export 'localization/localization.dart';
// Network
export 'network/api_client.dart';
export 'network/api_error_envelope.dart';
export 'network/dio_provider.dart';
export 'network/error_converter.dart';
export 'network/idempotency_key_store.dart';
export 'network/interceptors.dart';
export 'network/media_url_resolver.dart';
export 'network/paginated_result.dart';
// Observability
export 'observability/app_observability.dart';
// Result
export 'result/result.dart';
// Session
export 'session/session.dart';
// Storage
export 'storage/secure_storage.dart';
export 'storage/shared_preferences_provider.dart';
// Theme
export 'theme/app_colors.dart';
export 'theme/app_theme.dart';
export 'theme/app_tokens.dart';
export 'theme/app_typography.dart';
export 'theme/theme_notifier.dart';
// Utils
export 'utils/utils.dart';
// Widgets
export 'widgets/async_value_widget.dart';
export 'widgets/buttons.dart';
export 'widgets/cached_image.dart';
export 'widgets/connectivity_wrapper.dart';
export 'widgets/dialogs.dart';
export 'widgets/inputs.dart';
export 'widgets/responsive_builder.dart';
export 'widgets/shimmer_loading.dart';
export 'widgets/spacing.dart';
