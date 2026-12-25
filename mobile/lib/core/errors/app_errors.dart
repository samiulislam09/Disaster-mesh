/// Error types shown to users live next to the code that raises them:
/// `MeshException` / `MeshFailure` (mesh/routing/mesh_state.dart),
/// `DmpReject` (mesh/protocol/reject.dart), `TransportError`
/// (mesh/transport/mesh_transport.dart) and `LocationFailure`
/// (core/services/platform_services.dart). This library re-exports them so
/// UI code has a single import.
library;

export '../../mesh/protocol/reject.dart';
export '../../mesh/routing/mesh_state.dart' show MeshException, MeshFailure;
export '../../mesh/transport/mesh_transport.dart' show TransportError, TransportErrorKind;
export '../services/platform_services.dart' show LocationFailure;
