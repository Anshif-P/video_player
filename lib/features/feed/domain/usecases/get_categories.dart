import '../../../../common/usecase/usecase.dart';
import '../entities/category.dart';
import '../repository/feed_repository.dart';

class GetCategoriesUseCase implements UseCase<Future<List<Category>>, NoParams> {
  final FeedRepository repository;
  const GetCategoriesUseCase(this.repository);

  @override
  Future<List<Category>> call(NoParams params) {
    return repository.fetchCategories();
  }
}

