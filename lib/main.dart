import 'package:auth_ui_sdk/auth_ui_sdk.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inject your backend. Swap InMemoryAuthRepository for your own
  //    AuthRepository implementation (REST, Firebase, Supabase, ...).
  final authSdk = AuthSdk(
    repository: InMemoryAuthRepository(seedUsers: {'demo@example.com': 'password1'}),
    config: const AuthConfig(
      appName: 'App SDK Demo',
      requireDisplayName: true,
      minPasswordLength: 8,
    ),
    // 2. Observe auth events for analytics / logging.
    onEvent: (event) => debugPrint('[auth] $event'),
  );

  // 3. Restore any persisted session before the first frame.
  await authSdk.initialize();

  runApp(AuthSdkScope(sdk: authSdk, child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App SDK Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.indigo),
        // 4. Optional: brand the auth screens through the host theme.
        extensions: const [AuthTheme(cornerRadius: 20, fieldRadius: 14)],
      ),
      darkTheme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.indigo, brightness: .dark)),
      // 5. AuthGate switches between the auth flow and your app automatically.
      home: AuthGate(authenticatedBuilder: (context, user) => HomePage(user: user)),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final controller = AuthSdk.of(context).controller;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: controller.signOut,
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_user_outlined, size: 64),
            const SizedBox(height: 16),
            Text('Hello, ${user.displayName ?? user.email}', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(user.email),
          ],
        ),
      ),
    );
  }
}
