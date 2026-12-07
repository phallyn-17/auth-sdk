/// Drop-in authentication UI SDK.
///
/// Host apps provide an [AuthRepository] (their backend), optionally an
/// [AuthConfig], [AuthStrings] and [AuthTheme], then mount [AuthGate] or
/// [AuthFlow]. Everything under `src/` that is not exported here is private.
library;

export 'src/core/auth_sdk.dart';
export 'src/core/auth_config.dart';
export 'src/core/auth_strings.dart';
export 'src/core/auth_event.dart';
export 'src/domain/auth_user.dart';
export 'src/domain/auth_exception.dart';
export 'src/domain/auth_repository.dart';
export 'src/data/in_memory_auth_repository.dart';
export 'src/state/auth_controller.dart';
export 'src/state/auth_state.dart';
export 'src/theme/auth_theme.dart';
export 'src/ui/auth_flow.dart';
export 'src/ui/auth_gate.dart';
export 'src/ui/screens/sign_in_screen.dart';
export 'src/ui/screens/sign_up_screen.dart';
export 'src/ui/screens/forgot_password_screen.dart';
export 'src/utils/validators.dart';
