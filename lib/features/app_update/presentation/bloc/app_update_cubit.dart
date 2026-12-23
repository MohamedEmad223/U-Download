import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubit/safe_emit.dart';
import '../../data/app_update_data_source.dart';
import '../../domain/app_update_info.dart';

/// Holds a newer release when one exists, otherwise null.
class AppUpdateCubit extends Cubit<AppUpdateInfo?> with SafeEmit {
  AppUpdateCubit(this._source) : super(null);

  final AppUpdateDataSource _source;

  Future<void> check() async {
    safeEmit(await _source.latestIfNewer());
  }
}
