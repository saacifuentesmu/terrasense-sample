// Auth providers now live in the backend composition root
// (core/backend/backend_providers.dart) behind the AuthProvider port.
// This file re-exports them so feature code keeps a stable import path.
export 'package:terrasense/core/backend/backend_providers.dart'
    show authProvider, authStateProvider;
