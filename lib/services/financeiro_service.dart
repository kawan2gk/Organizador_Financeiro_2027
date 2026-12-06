import '../models/movimentacao.dart';

class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final double saldo;
  final Map<String, double> despesasPorCategoria;

  const ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.saldo,
    required this.despesasPorCategoria,
  });
}

class FinanceiroService {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  final List<String> _categoriasReceitas = [
    'Salário',
    'Extra',
    'Doação',
    'Outro',
  ];

  final List<String> _categoriasDespesas = [
    'Alimentação',
    'Transporte',
    'Saúde',
    'Lazer',
    'Outros',
    'Cartão de Crédito',
  ];

  List<String> categoriasDe(TipoMovimentacao tipo) {
    final lista = tipo == TipoMovimentacao.receita
        ? _categoriasReceitas
        : _categoriasDespesas;
    return List.unmodifiable(lista);
  }

  bool adicionarCategoria(TipoMovimentacao tipo, String nome) {
    final categoria = nome.trim();
    if (categoria.isEmpty) return false;

    final lista = tipo == TipoMovimentacao.receita
        ? _categoriasReceitas
        : _categoriasDespesas;

    final jaExiste = lista.any(
      (item) => item.toLowerCase() == categoria.toLowerCase(),
    );
    if (jaExiste) return false;

    lista.add(categoria);
    return true;
  }

  Movimentacao cadastrar({
    required double valor,
    required String descricao,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    if (!valor.isFinite || valor <= 0) {
      throw ArgumentError('O valor deve ser positivo e finito.');
    }
    if (descricao.trim().isEmpty || categoria.trim().isEmpty) {
      throw ArgumentError('Descrição e categoria são obrigatórias.');
    }

    final movimentacao = Movimentacao(
      id: _proximoId++,
      descricao: descricao.trim(),
      valor: valor,
      tipo: tipo,
      categoria: categoria.trim(),
    );

    _movimentacoes.add(movimentacao);
    return movimentacao;
  }

  List<Movimentacao> listar() => List.unmodifiable(_movimentacoes);

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) {
    return _movimentacoes.where((item) => item.tipo == tipo).toList();
  }

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    return _movimentacoes
        .where((item) => item.categoria.toLowerCase() == categoria.trim().toLowerCase())
        .toList();
  }

  bool remover(int id) {
    final indice = _movimentacoes.indexWhere((item) => item.id == id);
    if (indice == -1) return false;
    _movimentacoes.removeAt(indice);
    return true;
  }

  ResumoFinanceiro calcularResumo() {
    var receitas = 0.0;
    var despesas = 0.0;
    final Map<String, double> porCategoria = {};

    for (final item in _movimentacoes) {
      if (item.tipo == TipoMovimentacao.receita) {
        receitas += item.valor;
      } else {
        despesas += item.valor;
        porCategoria.update(
          item.categoria,
          (atual) => atual + item.valor,
          ifAbsent: () => item.valor,
        );
      }
    }

    return ResumoFinanceiro(
      totalReceitas: receitas,
      totalDespesas: despesas,
      saldo: receitas - despesas,
      despesasPorCategoria: porCategoria,
    );
  }
}
