import 'dart:io';

import 'models/movimentacao.dart';
import 'services/gerenciador_service.dart';
import 'utils/entrada.dart';
import 'utils/formatacao.dart';

class MenuApp {
  MenuApp({GerenciadorService? servico})
      : _servico = servico ?? GerenciadorService();

  final GerenciadorService _servico;

  static const String nome = 'SAVE POINT - Gerenciador Financeiro';

  Future<void> executar() async {
    _boasVindas();

    var rodando = true;
    while (rodando) {
      _mostrarMenu();
      final opcao = lerLinha('Escolha uma opção: ');

      try {
        switch (opcao) {
          case '1':
            _cadastrar();
          case '2':
            _listar('Todas as movimentações', _servico.movimentacoes);
          case '3':
            _filtrar();
          case '4':
            _remover();
          case '5':
            await _mostrarResumo();
          case '6':
            rodando = false;
          case '7':
            _carregarExemplos();
          default:
            _erro('Opção inválida: "$opcao". Digite um número de 1 a 7.');
        }
      } on ErroFinanceiro catch (e) {
        _erro(e.mensagem);
      } catch (e) {
        _erro('Ocorreu um erro inesperado: $e');
      }
    }

    stdout.writeln('\nObrigado por usar o $nome. Até a próxima! 👋');
  }

  void _boasVindas() {
    stdout.writeln('');
    stdout.writeln('╔══════════════════════════════════════════════╗');
    stdout.writeln('║  ${nome.padRight(44)}║');
    stdout.writeln('╚══════════════════════════════════════════════╝');
    stdout.writeln('Bem-vindo(a)! Seu progresso financeiro, salvo.');
    stdout.writeln('Controle receitas e despesas direto do terminal.');
  }

  void _mostrarMenu() {
    stdout.writeln('''

──────────────── MENU ────────────────
  1 - Cadastrar movimentação
  2 - Consultar movimentações
  3 - Filtrar movimentações
  4 - Remover movimentação
  5 - Resumo financeiro
  6 - Sair
  7 - Carregar dados de exemplo
──────────────────────────────────────''');
  }

  void _cadastrar() {
    stdout.writeln('\n[ Nova movimentação ]');
    final tipo = _lerTipo();
    if (tipo == null) return;

    final descricao = lerLinha('Descrição: ');
    if (descricao.isEmpty) {
      throw ErroFinanceiro('A descrição não pode ser vazia.');
    }

    final valor = converterValor(lerLinha('Valor (R\$): '));
    if (valor == null) {
      throw ErroFinanceiro(
          'Valor inválido. Use um número positivo, ex.: 150,50.');
    }

    final categoria = lerLinha('Categoria (ex.: Alimentação, Salário): ');
    if (categoria.isEmpty) {
      throw ErroFinanceiro('A categoria não pode ser vazia.');
    }

    final mov = _servico.adicionar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );
    stdout.writeln(
        '✅ ${mov.tipo.rotulo} #${mov.id} cadastrada: ${mov.descricao} - ${formatarReais(mov.valor)}');
  }

  TipoMovimentacao? _lerTipo() {
    final resp = lerLinha('Tipo: 1 - Receita | 2 - Despesa: ');
    switch (resp) {
      case '1':
        return TipoMovimentacao.receita;
      case '2':
        return TipoMovimentacao.despesa;
      default:
        _erro('Tipo inválido. Digite 1 ou 2.');
        return null;
    }
  }

  void _listar(String titulo, List<Movimentacao> lista) {
    stdout.writeln('\n[ $titulo ]');
    if (lista.isEmpty) {
      stdout.writeln('Nenhuma movimentação encontrada.');
      return;
    }

    stdout.writeln(
        '${ajustar('ID', 4)}${ajustar('Tipo', 9)}${ajustar('Descrição', 22)}${ajustar('Categoria', 15)}Valor');
    stdout.writeln('─' * 64);
    for (final m in lista) {
      final sinal = m.ehReceita ? '+' : '-';
      stdout.writeln('${ajustar('${m.id}', 4)}'
          '${ajustar(m.tipo.rotulo, 9)}'
          '${ajustar(m.descricao, 22)}'
          '${ajustar(m.categoria, 15)}'
          '$sinal ${formatarReais(m.valor)}');
    }
    stdout.writeln('Total de registros: ${lista.length}');
  }

  void _filtrar() {
    stdout.writeln('\n[ Filtrar ]');
    final resp = lerLinha('1 - Por tipo | 2 - Por categoria: ');

    if (resp == '1') {
      final tipo = _lerTipo();
      if (tipo == null) return;
      _listar('${tipo.rotulo}s', _servico.filtrarPorTipo(tipo));
    } else if (resp == '2') {
      final categoria = lerLinha('Categoria: ');
      _listar('Categoria: $categoria', _servico.filtrarPorCategoria(categoria));
    } else {
      _erro('Opção de filtro inválida. Digite 1 ou 2.');
    }
  }

  void _remover() {
    stdout.writeln('\n[ Remover movimentação ]');
    if (_servico.vazio) {
      stdout.writeln('Não há movimentações para remover.');
      return;
    }
    _listar('Movimentações', _servico.movimentacoes);

    final id = int.tryParse(lerLinha('\nIdentificador a remover: '));
    if (id == null) {
      throw ErroFinanceiro('Identificador inválido. Digite um número inteiro.');
    }

    final removida = _servico.remover(id);
    stdout.writeln('🗑️  Removida: #${removida.id} ${removida.descricao} '
        '(${formatarReais(removida.valor)})');
    stdout.writeln('Saldo atual: ${formatarReais(_servico.saldo)}');
  }

  Future<void> _mostrarResumo() async {
    stdout.writeln('\n⏳ Calculando resumo financeiro...');
    final resumo = await _servico.gerarResumo();

    stdout.writeln('\n[ Resumo financeiro ]');
    stdout
        .writeln('Total de receitas : ${formatarReais(resumo.totalReceitas)}');
    stdout
        .writeln('Total de despesas : ${formatarReais(resumo.totalDespesas)}');
    final situacao = resumo.saldo < 0 ? '⚠️  (negativo)' : '';
    stdout.writeln(
        'Saldo             : ${formatarReais(resumo.saldo)} $situacao');

    stdout.writeln('\nGastos por categoria:');
    if (resumo.gastosPorCategoria.isEmpty) {
      stdout.writeln('  Nenhuma despesa registrada.');
      return;
    }
    resumo.gastosPorCategoria.forEach((categoria, valor) {
      final pct =
          resumo.totalDespesas == 0 ? 0.0 : valor / resumo.totalDespesas * 100;
      stdout.writeln(
          '  ${ajustar(categoria, 18)}${formatarReais(valor).padLeft(14)}'
          '  (${pct.toStringAsFixed(1)}%)');
    });
  }

  void _carregarExemplos() {
    final dados = <(String, double, TipoMovimentacao, String)>[
      ('Salário', 4500, TipoMovimentacao.receita, 'Salário'),
      ('Freelance de site', 800, TipoMovimentacao.receita, 'Extra'),
      ('Aluguel', 1400, TipoMovimentacao.despesa, 'Moradia'),
      ('Supermercado', 620.75, TipoMovimentacao.despesa, 'Alimentação'),
      ('Pizza com amigos', 85.9, TipoMovimentacao.despesa, 'Alimentação'),
      ('Ônibus e metrô', 220, TipoMovimentacao.despesa, 'Transporte'),
      ('Cinema', 48, TipoMovimentacao.despesa, 'Lazer'),
    ];
    for (final (desc, valor, tipo, cat) in dados) {
      _servico.adicionar(
          descricao: desc, valor: valor, tipo: tipo, categoria: cat);
    }
    stdout.writeln('✅ ${dados.length} movimentações fictícias carregadas.');
  }

  void _erro(String mensagem) => stdout.writeln('❌ $mensagem');
}
