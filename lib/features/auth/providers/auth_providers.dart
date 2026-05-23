// Re-export of the auth providers under a feature-local import path.
// The actual providers are defined in the backend composition root.
export 'package:terrasense/core/backend/backend_providers.dart'
    show authProvider, authStateProvider;
