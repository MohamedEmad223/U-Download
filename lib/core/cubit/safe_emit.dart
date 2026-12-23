import 'package:flutter_bloc/flutter_bloc.dart';

/// Lets a cubit report a result that arrives after it was closed,
/// without throwing.
mixin SafeEmit<S> on Cubit<S> {
  void safeEmit(S state) {
    if (!isClosed) emit(state);
  }
}
