import '../../domain/repositories/client_repository.dart';
import '../datasources/client_local_datasource.dart';
import '../models/client_model.dart';

class ClientRepositoryImpl implements ClientRepository {
  final ClientLocalDataSource _dataSource;

  ClientRepositoryImpl(this._dataSource);

  @override
  Future<List<ClientModel>> getClients() => _dataSource.fetchClients();
}