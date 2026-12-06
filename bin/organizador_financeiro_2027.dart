import 'dart:io';

import 'package:organizador_financeiro_2027/models/movimentacao.dart';
import 'package:organizador_financeiro_2027/services/financeiro_service.dart';

final FinanceiroService financeiro = FinanceiroService();

Future<void> main() async {
  print('\n================================================');
  print('          ORGANIZADOR FINANCEIRO 2027');
  print('================================================');
  print(' Bem-vindo! Organize suas finanças de forma simples.');
  print('================================================');

  while (true) {
    try {
      exibirMenu();
      stdout.write('Escolha uma opção: ');
      final opcao = stdin.readLineSync()?.trim();

      switch (opcao) {
        case '1':
          cadastrarMovimentacao(TipoMovimentacao.receita);
          break;
        case '2':
          cadastrarMovimentacao(TipoMovimentacao.despesa);
          break;
        case '3':
          consultarMovimentacoes();
          break;
        case '4':
          filtrarMovimentacoes();
          break;
        case '5':
          removerMovimentacao();
          break;
        case '6':
          await consultarResumo();
          break;
        case '7':
          await sugestaoAoMeuPerfil();
          break;
        case '0':
          print('\nObrigado por utilizar o Organizador Financeiro 2027!');
          return;
        default:
          print('\nOpção inválida. Digite uma opção do menu.\n');
      }
    } catch (erro) {
      print('\nNão foi possível concluir a operação: $erro\n');
    }
  }
}

void exibirMenu() {
  print('\n================================================');
  print('             MENU PRINCIPAL');
  print('================================================');
  print('[1] Cadastrar Receita');
  print('[2] Cadastrar Despesa');
  print('[3] Consultar Movimentações');
  print('[4] Filtrar Movimentações');
  print('[5] Remover Movimentação');
  print('[6] Resumo Financeiro');
  print('[7] Sugestão ao Meu Perfil');
  print('[0] Sair');
  print('================================================');
}

void cadastrarMovimentacao(TipoMovimentacao tipo) {
  final nomeTipo = tipo == TipoMovimentacao.receita ? 'RECEITA' : 'DESPESA';
  print('\n========== CADASTRAR $nomeTipo ==========');

  final valor = solicitarValor();
  final descricao = solicitarTexto(
    tipo == TipoMovimentacao.receita
        ? 'Descrição da receita: '
        : 'Descrição da despesa: ',
  );

  final categoria = selecionarCategoria(tipo);
  if (categoria == null) {
    print('Cadastro cancelado.');
    return;
  }

  final movimentacao = financeiro.cadastrar(
    valor: valor,
    descricao: descricao,
    tipo: tipo,
    categoria: categoria,
  );

  print('\n$nomeTipo cadastrada com sucesso!');
  print('Identificador: ${movimentacao.id}');
  print('Valor: ${formatarReais(movimentacao.valor)}');
  print('Descrição: ${movimentacao.descricao}');
  print('Categoria: ${movimentacao.categoria}');
}

double solicitarValor() {
  while (true) {
    stdout.write('Valor (R\$): ');
    final entrada = stdin.readLineSync()?.trim();

    if (entrada == null || entrada.isEmpty) {
      print('O valor não pode ficar vazio.');
      continue;
    }

    final semSimbolo = entrada.replaceAll('R\$', '').replaceAll(' ', '');
    final normalizado = semSimbolo.contains(',')
        ? semSimbolo.replaceAll('.', '').replaceAll(',', '.')
        : semSimbolo;

    try {
      final valor = double.parse(normalizado);
      if (valor.isFinite && valor > 0) return valor;
      print('Digite um valor numérico, positivo e finito.');
    } on FormatException {
      print('Valor inválido. Exemplo de entrada: 125,50');
    }
  }
}

String solicitarTexto(String mensagem) {
  while (true) {
    stdout.write(mensagem);
    final texto = stdin.readLineSync()?.trim();
    if (texto != null && texto.isNotEmpty) return texto;
    print('Este campo não pode ficar vazio.');
  }
}

String? selecionarCategoria(TipoMovimentacao tipo) {
  while (true) {
    final categorias = financeiro.categoriasDe(tipo);
    print('\nSelecione a categoria:');
    for (var i = 0; i < categorias.length; i++) {
      print('[${i + 1}] ${categorias[i]}');
    }
    print('[${categorias.length + 1}] Adicionar Categoria');
    print('[0] Voltar ao menu');

    stdout.write('Escolha uma opção: ');
    final entrada = stdin.readLineSync()?.trim();
    final opcao = int.tryParse(entrada ?? '');

    if (opcao == 0) return null;

    if (opcao == categorias.length + 1) {
      final novaCategoria = solicitarTexto('Nome da nova categoria: ');
      final adicionada = financeiro.adicionarCategoria(tipo, novaCategoria);
      if (adicionada) {
        print('Categoria "$novaCategoria" adicionada com sucesso!');
      } else {
        print('Essa categoria já existe.');
      }
      continue;
    }

    if (opcao != null && opcao >= 1 && opcao <= categorias.length) {
      return categorias[opcao - 1];
    }

    print('Opção inválida. Tente novamente.');
  }
}

void consultarMovimentacoes() {
  print('\n========== MOVIMENTAÇÕES CADASTRADAS ==========');
  final movimentacoes = financeiro.listar();

  if (movimentacoes.isEmpty) {
    print('Nenhuma movimentação cadastrada.');
    return;
  }

  for (final item in movimentacoes) {
    imprimirMovimentacaoCompleta(item);
  }
}

void imprimirMovimentacaoCompleta(Movimentacao item) {
  final tipo = item.tipo == TipoMovimentacao.receita ? 'RECEITA' : 'DESPESA';
  print('------------------------------------------------');
  print('ID: ${item.id} | $tipo');
  print('Valor: ${formatarReais(item.valor)}');
  print('Descrição: ${item.descricao}');
  print('Categoria: ${item.categoria}');
}

void imprimirMovimentacaoResumida(Movimentacao item) {
  final tipo = item.tipo == TipoMovimentacao.receita ? 'RECEITA' : 'DESPESA';
  print('------------------------------------------------');
  print('ID: ${item.id} | $tipo');
  print('Valor: ${formatarReais(item.valor)}');
  print('Categoria: ${item.categoria}');
}

void filtrarMovimentacoes() {
  print('\n========== FILTRAR MOVIMENTAÇÕES ==========');
  print('[1] Por Receita');
  print('[2] Por Despesa');
  print('[0] Voltar');
  stdout.write('Escolha uma opção: ');
  final opcao = stdin.readLineSync()?.trim();

  if (opcao == '0') return;

  late final TipoMovimentacao tipo;
  if (opcao == '1') {
    tipo = TipoMovimentacao.receita;
  } else if (opcao == '2') {
    tipo = TipoMovimentacao.despesa;
  } else {
    print('Opção inválida.');
    return;
  }

  final categorias = financeiro.categoriasDe(tipo);
  final registrosDoTipo = financeiro.filtrarPorTipo(tipo);

  print('\n========== FILTRAR POR CATEGORIA ==========');
  for (var i = 0; i < categorias.length; i++) {
    print('[${i + 1}] ${categorias[i]}');
  }
  final opcaoCompleta = categorias.length + 1;
  print('[$opcaoCompleta] Movimentação Completa');
  print('[0] Voltar');
  stdout.write('Escolha uma opção: ');

  final escolha = int.tryParse(stdin.readLineSync()?.trim() ?? '');
  if (escolha == 0) return;

  if (escolha == opcaoCompleta) {
    if (registrosDoTipo.isEmpty) {
      print('Nenhuma movimentação desse tipo foi cadastrada.');
    } else {
      print('\nTodas as movimentações do tipo selecionado:');
      for (final item in registrosDoTipo) {
        imprimirMovimentacaoCompleta(item);
      }
    }
    return;
  }

  if (escolha == null || escolha < 1 || escolha > categorias.length) {
    print('Opção inválida.');
    return;
  }

  final categoriaEscolhida = categorias[escolha - 1];
  final resultado = financeiro.filtrarPorCategoria(categoriaEscolhida)
      .where((item) => item.tipo == tipo)
      .toList();

  if (resultado.isEmpty) {
    print('Nenhuma movimentação encontrada na categoria "$categoriaEscolhida".');
  } else {
    print('\nMovimentações da categoria "$categoriaEscolhida":');
    for (final item in resultado) {
      imprimirMovimentacaoCompleta(item);
    }
  }
}

void removerMovimentacao() {
  print('\n========== REMOVER MOVIMENTAÇÃO ==========');
  print('[1] Remover Receita');
  print('[2] Remover Despesa');
  print('[0] Voltar');
  stdout.write('Escolha uma opção: ');
  final opcao = stdin.readLineSync()?.trim();

  if (opcao == '0') return;

  late final TipoMovimentacao tipo;
  if (opcao == '1') {
    tipo = TipoMovimentacao.receita;
  } else if (opcao == '2') {
    tipo = TipoMovimentacao.despesa;
  } else {
    print('Opção inválida.');
    return;
  }

  final movimentacoes = financeiro.filtrarPorTipo(tipo);
  if (movimentacoes.isEmpty) {
    print('Não existem movimentações desse tipo para remover.');
    return;
  }

  print('\nMovimentações disponíveis para remoção:');
  for (final item in movimentacoes) {
    imprimirMovimentacaoResumida(item);
  }

  stdout.write('\nDigite o ID da movimentação que deseja remover: ');
  final id = int.tryParse(stdin.readLineSync()?.trim() ?? '');

  if (id == null || id <= 0) {
    print('Identificador inválido.');
    return;
  }

  final pertenceAoTipo = movimentacoes.any((item) => item.id == id);
  if (!pertenceAoTipo) {
    print('Esse ID não corresponde a uma movimentação do tipo escolhido.');
    return;
  }

  if (financeiro.remover(id)) {
    print('Movimentação $id removida com sucesso. Os totais foram atualizados.');
  } else {
    print('Não existe movimentação com o ID $id.');
  }
}

Future<ResumoFinanceiro> carregarResumo() async {
  print('Carregando informações financeiras...');
  await Future.delayed(const Duration(seconds: 3));
  return financeiro.calcularResumo();
}

Future<void> consultarResumo() async {
  print('\n========== RESUMO FINANCEIRO 2027 ==========');
  final resumo = await carregarResumo();

  print('\nTotal de Receita: ${formatarReais(resumo.totalReceitas)}');
  print('Total de Despesa: ${formatarReais(resumo.totalDespesas)}');
  print('------------------------------------------------');
  print('VALOR FINAL ESPERADO: ${formatarReais(resumo.saldo)}');

  if (resumo.despesasPorCategoria.isEmpty) {
    print('Nenhuma despesa cadastrada.');
  } else {
    resumo.despesasPorCategoria.forEach((categoria, total) {
      print('$categoria: ${formatarReais(total)}');
    });
  }
  print('================================================');
}

Future<void> sugestaoAoMeuPerfil() async {
  print('\n========== SUGESTÃO AO MEU PERFIL ==========');
  final resumo = await carregarResumo();

  print('\nTotal de Receita: ${formatarReais(resumo.totalReceitas)}');
  print('Total de Despesa: ${formatarReais(resumo.totalDespesas)}');
  print('VALOR FINAL ESPERADO: ${formatarReais(resumo.saldo)}');
  print('\nGASTOS POR CATEGORIA');
  if (resumo.despesasPorCategoria.isEmpty) {
    print('Nenhuma despesa cadastrada.');
  } else {
    resumo.despesasPorCategoria.forEach((categoria, total) {
      print('$categoria: ${formatarReais(total)}');
    });
  }
  print('------------------------------------------------');
  print('SUGESTÃO PARA SUA ORGANIZAÇÃO FINANCEIRA');

  if (resumo.saldo >= 100) {
    final investimento = resumo.saldo * 0.30;
    final reserva = resumo.saldo * 0.20;
    print('Seu saldo é de pelo menos R\$ 100,00. Parabéns!');
    print('• Considere destinar 30% do saldo para investimentos: ${formatarReais(investimento)}');
    print('• Considere destinar 20% para a reserva de emergência: ${formatarReais(reserva)}');
    print('• Os 50% restantes ficam disponíveis para outros objetivos. Use com sabedoria!');
  } else if (resumo.saldo >= 0) {
    print('Tente economizar e separe uma Reserva de Emegência. Evite gastos extremos.');
    print('Se possível, busque obter uma renda extra para aumentar seu saldo.');
  } else {
    print('Seu saldo está negativo.');
    print('Procure economizar, revisar seus gastos e evitar novas despesas não essenciais para sair do endividamento.');
  }
  print('================================================');
}

String formatarReais(double valor) {
  final partes = valor.abs().toStringAsFixed(2).split('.');
  final inteiro = partes[0];
  final buffer = StringBuffer();

  for (var i = 0; i < inteiro.length; i++) {
    buffer.write(inteiro[i]);
    final restantes = inteiro.length - i - 1;
    if (restantes > 0 && restantes % 3 == 0) buffer.write('.');
  }

  final sinal = valor < 0 ? '-' : '';
  return '${sinal}R\$ ${buffer.toString()},${partes[1]}';
}
