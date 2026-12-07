String formatarReais(double valor) {
  final negativo = valor < 0;
  final partes = valor.abs().toStringAsFixed(2).split('.');
  final inteiro = partes[0];

  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    final restantes = inteiro.length - i;
    buffer.write(inteiro[i]);
    if (restantes > 1 && restantes % 3 == 1) buffer.write('.');
  }

  return '${negativo ? '-' : ''}R\$ $buffer,${partes[1]}';
}

String ajustar(String texto, int largura) {
  if (texto.length > largura) return '${texto.substring(0, largura - 1)}…';
  return texto.padRight(largura);
}
