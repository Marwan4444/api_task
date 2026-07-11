import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import '../dio/dio_factor.dart';
import '../dio/restful_api_handler.dart';
import '../dio/restful_api_handler_dio_impl.dart';
import '../services/database_helper.dart';
import '../services/internet_state/internet_state_service.dart';
import '../services/internet_state/internet_state_service_internet_plus_implementation.dart';
import '../../../features/repos/data/sources/local/repo_local_data_source.dart';
import '../../../features/repos/data/sources/remote/repo_remote_data_source.dart';
import '../../../features/repos/data/repositories/repo_repository.dart';
import '../../../features/repos/presentation/cubit/repo_cubit.dart';

final getIt = GetIt.instance;

void initDI() {
  // Initialize DioFactory synchronously
  DioFactory.instance.init();

  // MARK: - Core Services
  getIt.registerLazySingleton<Dio>(() => DioFactory.instance.dio);

  getIt.registerLazySingleton<RestfulApiHandler>(
    () => RestfulApiHandlerDioImpl(),
  );

  getIt.registerFactory<InternetStateService>(
    () => InternetStateServiceInternetPlusImplementation(),
  );

  getIt.registerLazySingleton<DatabaseHelper>(
    () => DatabaseHelper.instance,
  );

  // MARK: - Features - Repos Data Layer
  getIt.registerLazySingleton<RepoLocalDataSource>(
    () => RepoLocalDataSourceImpl(databaseHelper: getIt()),
  );

  getIt.registerLazySingleton<RepoRemoteDataSource>(
    () => RepoRemoteDataSourceImpl(apiHandler: getIt()),
  );

  getIt.registerLazySingleton<RepoRepository>(
    () => RepoRepository(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
    ),
  );

  // MARK: - Features - Repos Presentation Layer
  getIt.registerFactory<RepoCubit>(
    () => RepoCubit(repoRepository: getIt()),
  );
}
