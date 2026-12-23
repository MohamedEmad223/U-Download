import '../repos/main_shell_repository.dart';

class WatchSharedLinksUseCase {
  final MainShellRepository _repository;
  WatchSharedLinksUseCase(this._repository);

  Stream<String> call() => _repository.watchSharedLinks();
}
