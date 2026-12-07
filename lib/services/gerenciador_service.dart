import '../models/movimentacao.dart';

class ErroFinanceiro implements Exception {
  ErroFinanceiro(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

class ResumoFinanceiro {
  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.gastosPorCategoria,
  });

  final double totalReceitas;
  final double totalDespesas;

  final Map<String, double> gastosPorCategoria;

  double get saldo => totalReceitas - totalDespesas;
}

class GerenciadorService {
  static const double valorMaximo = 1e12;

  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  bool get vazio => _movimentacoes.isEmpty;

  Movimentacao adicionar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    final desc = descricao.trim();
    final cat = categoria.trim();

    if (desc.isEmpty) throw ErroFinanceiro('A descrição não pode ser vazia.');
    if (cat.isEmpty) throw ErroFinanceiro('A categoria não pode ser vazia.');
    if (!valor.isFinite || valor <= 0 || valor > valorMaximo) {
      throw ErroFinanceiro('O valor deve ser numérico, positivo e finito.');
    }

    final mov = Movimentacao(
      id: _proximoId++,
      descricao: desc,
      valor: (valor * 100).round() / 100,
      tipo: tipo,
      categoria: cat,
    );
    _movimentacoes.add(mov);
    return mov;
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final alvo = categoria.trim().toLowerCase();
    if (alvo.isEmpty) throw ErroFinanceiro('A categoria não pode ser vazia.');
    return _movimentacoes
        .where((m) => m.categoria.toLowerCase() == alvo)
        .toList();
  }

  Movimentacao remover(int id) {
    final indice = _movimentacoes.indexWhere((m) => m.id == id);
    if (indice == -1) {
      throw ErroFinanceiro('Nenhuma movimentação com o identificador $id.');
    }
    return _movimentacoes.removeAt(indice);
  }

  double get totalReceitas => _soma(TipoMovimentacao.receita);
  double get totalDespesas => _soma(TipoMovimentacao.despesa);
  double get saldo => totalReceitas - totalDespesas;

  double _soma(TipoMovimentacao tipo) => _movimentacoes
      .where((m) => m.tipo == tipo)
      .fold(0.0, (total, m) => total + m.valor);

  Map<String, double> gastosPorCategoria() {
    final mapa = <String, double>{};
    final nomes = <String, String>{};
    for (final m in _movimentacoes.where((m) => m.ehDespesa)) {
      final chave = m.categoria.toLowerCase();
      final nome = nomes.putIfAbsent(chave, () => m.categoria);
      mapa[nome] = (mapa[nome] ?? 0) + m.valor;
    }
    return mapa;
  }

  Future<ResumoFinanceiro> gerarResumo({
    Duration atraso = const Duration(seconds: 2),
  }) async {
    await Future.delayed(atraso);
    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      gastosPorCategoria: gastosPorCategoria(),
    );
  }
}
