import '../entities/mesa.dart';

abstract class MesaRepository {
  Future<void> criarMesa(Mesa mesa);
  Future<Mesa?> obterMesa(int numero);
  Future<Mesa?> obterMesaPorToken(String token);
  Future<List<Mesa>> listarMesas();
  Future<void> atualizarMesa(Mesa mesa);
  Future<void> deletarMesa(int numero);
  Stream<List<Mesa>> observarMesas();
}
