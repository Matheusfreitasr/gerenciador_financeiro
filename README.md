# SAVE POINT — Gerenciador Financeiro

**Projeto:** Desafio 3 — Meu Gerenciador Financeiro
**Integrante:** Matheus Rabelo de Freitas
**Trilha:** Desenvolvimento de Jogos

## Descrição

Gerenciador financeiro que roda no terminal, feito em Dart. Permite registrar receitas e despesas, consultá-las, filtrá-las, removê-las e acompanhar o saldo, com um resumo dos gastos por categoria. Os dados ficam apenas em memória durante a execução (sem Flutter, banco de dados ou APIs).

## Funcionalidades

- Mensagem de boas-vindas e menu interativo que continua até o usuário sair.
- **Cadastrar** receitas e despesas (id único, descrição, valor, tipo e categoria).
- **Consultar** todas as movimentações com seus identificadores.
- **Filtrar** por tipo (receita/despesa) ou por categoria.
- **Remover** uma movimentação pelo identificador.
- **Resumo financeiro** (assíncrono, com mensagem de carregamento): total de receitas, total de despesas, saldo (pode ser negativo) e gastos por categoria.
- Opção extra **7**: carrega dados fictícios para testes e demonstração.
- Valores exibidos em reais com duas casas decimais (ex.: `R$ 1.234,50`).

### Validações

- Valor aceito apenas se numérico, positivo e finito (aceita `150.5`, `150,50`, `22.000` e `1.500,50`).
- Valores com mais de duas casas decimais (ex.: `1,560`) são recusados, para evitar cadastro errado.
- Descrição e categoria vazias são recusadas.
- Opções inválidas e identificadores inexistentes mostram mensagem de erro sem encerrar o programa.

## Estrutura

```
bin/gerenciador_financeiro.dart   # ponto de entrada
lib/menu.dart                     # interface de terminal (menu)
lib/models/movimentacao.dart      # classe Movimentacao e enum TipoMovimentacao
lib/services/gerenciador_service.dart  # regras financeiras (List, Map, Future)
lib/utils/                        # leitura de entrada e formatação
```

## Como executar

Requer o [Dart SDK](https://dart.dev/get-dart) 3.0 ou superior.

```bash
dart pub get
dart run
```

## Uso de IA

Usei o Claude (IA da Anthropic) como apoio no desenvolvimento.

- **Como ajudou:** sugeriu a organização em `bin` e `lib` e escreveu a primeira versão das classes, do serviço financeiro e do menu.
- **O que adaptei:** nome do projeto, textos, categorias, mensagens do menu e dados fictícios, além de revisar o código para entender cada parte e conseguir explicá-la no vídeo.
- **Como verifiquei:** executei o programa com `dart run` testando cadastro, listagem, filtros, remoção, resumo e entradas inválidas, e conferi à mão os valores do resumo.