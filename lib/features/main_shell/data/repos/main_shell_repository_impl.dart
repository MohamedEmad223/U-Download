import '../../../../core/utils/link_finder.dart';
import '../../domain/repos/main_shell_repository.dart';
import '../datasources/main_shell_data_source.dart';

class MainShellRepositoryImpl implements MainShellRepository {
  final MainShellDataSource _dataSource;
  MainShellRepositoryImpl(this._dataSource);

  @override
  Stream<String> watchSharedLinks() async* {
    await for (final text in _dataSource.watchSharedTexts()) {
      final link = LinkFinder.firstLink(text);
      if (link != null) yield link;
    }
  }
}
