import 'dart:convert';
import 'dart:io';

String lerLinha(String pergunta) {
  stdout.write(pergunta);
  final linha = stdin.readLineSync(encoding: utf8);
  if (linha == null) {
    stdout.writeln('\nEntrada encerrada. Até logo!');
    exit(0);
  }
  return linha.trim();
}

double? converterValor(String texto) {
  var t = texto.trim().replaceAll('R\$', '').replaceAll(' ', '');
  if (t.isEmpty) return null;

  if (t.contains(',')) {
    t = t.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(t)) {
    t = t.replaceAll('.', '');
  }

  final valor = double.tryParse(t);
  if (valor == null || !valor.isFinite || valor <= 0) return null;
  return valor;
}