enum TipoMovimentacao {
  receita('Receita'),
  despesa('Despesa');

  const TipoMovimentacao(this.rotulo);

  final String rotulo;
}

class Movimentacao {
  Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
  });

  final int id;
  final String descricao;
  final double valor;
  final TipoMovimentacao tipo;
  final String categoria;

  bool get ehReceita => tipo == TipoMovimentacao.receita;
  bool get ehDespesa => tipo == TipoMovimentacao.despesa;
}
