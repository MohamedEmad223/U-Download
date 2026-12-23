import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:u_download/features/choose_format/data/datasources/choose_format_data_source.dart';
import 'package:u_download/features/choose_format/data/models/media_info_model.dart';
import 'package:u_download/features/choose_format/data/repos/choose_format_repository_impl.dart';
import 'package:u_download/features/choose_format/domain/usecases/lookup_link_usecase.dart';
import 'package:u_download/features/choose_format/domain/usecases/start_download_usecase.dart';
import 'package:u_download/features/choose_format/presentation/bloc/choose_format_cubit.dart';
import 'package:u_download/features/choose_format/presentation/bloc/choose_format_state.dart';

import '../../support/fake_download_engine.dart';

class _SlowEngine extends FakeDownloadEngine {
  final Completer<void> gate = Completer<void>();

  @override
  Future<Map<String, dynamic>> lookup(String url) async {
    await gate.future;
    return super.lookup(url);
  }
}

ChooseFormatCubit _cubit(FakeDownloadEngine engine) {
  final repository = ChooseFormatRepositoryImpl(ChooseFormatDataSource(engine));
  return ChooseFormatCubit(
    LookupLinkUseCase(repository),
    StartDownloadUseCase(repository),
  );
}

void main() {
  test('reads the link, then lets the person pick a quality', () async {
    final cubit = _cubit(FakeDownloadEngine());
    await cubit.load('https://example.com/a');

    final state = cubit.state as ChooseFormatLoaded;
    expect(state.isAudio, isFalse);
    expect(state.option.label, '720p');
    cubit.selectOption(0);
    expect((cubit.state as ChooseFormatLoaded).option.label, '1080p');
    cubit.selectKind(isAudio: true);
    expect((cubit.state as ChooseFormatLoaded).option.label, 'MP3');
    await cubit.close();
  });

  test('hides a size that is not known', () {
    final info = MediaInfoModel.fromJson(
      'https://example.com/a',
      FakeDownloadEngine.audioOnlyInfo()..['duration'] = 0,
    );
    expect(info.hasVideo, isFalse);
    expect(info.audioOptions.first.sizeLabel, isNull);
  });

  test('does not emit after it was closed', () async {
    final engine = _SlowEngine();
    final cubit = _cubit(engine);
    final loading = cubit.load('https://example.com/a');
    await cubit.close();
    engine.gate.complete();

    // Emitting on a closed cubit would throw here.
    await loading;
    expect(cubit.isClosed, isTrue);
  });
}
