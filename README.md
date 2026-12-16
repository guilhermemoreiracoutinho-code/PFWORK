# Ponto Certo

## Sistema de Gestão de Inventário de uma Loja de Roupa

Projeto em Haskell para a unidade curricular de Programação Funcional. A aplicação gere o inventário de uma loja de roupa através de um menu de terminal.

Cada variante é identificada pela combinação do código do artigo, tamanho e cor. O sistema acompanha o stock disponível, o stock mínimo e alvo, e as unidades vendidas.

## Funcionalidades

- Consultar o inventário e pesquisar artigos pelo código.
- Adicionar e remover variantes.
- Registar vendas e reposições.
- Filtrar por tamanho ou por stock abaixo do mínimo.
- Consultar estatísticas e recomendações de reposição.
- Carregar o inventário ao iniciar e guardar alterações aceites.
- Validar dados e apresentar erros para operações ou ficheiros inválidos.

## Requisitos

- GHC (compilador de Haskell).
- Cabal.

As dependências declaradas no projeto são `base`, `directory` e `filepath`. Os testes não usam uma biblioteca externa de testes.

## Compilar, executar e testar

Abra um terminal na pasta `PFWORK-master` e execute:

```bash
cabal build
cabal run inventario-loja
```

Para executar os testes:

```bash
cabal test
```

## Menu

```text
1. Consultar inventário
2. Pesquisar por código
3. Adicionar
4. Remover
5. Vender
6. Repor
7. Filtrar
8. Relatório
9. Recomendar
0. Sair
```

O relatório apresenta o número de variantes, stock total, vendas totais, variantes sem stock, variantes abaixo do mínimo, quantidade total a repor e peça mais vendida. A opção de filtro permite escolher um tamanho ou ver as peças abaixo do mínimo.

## Dados e persistência

O inventário inicial tem 12 variantes de quatro artigos: Camisola Básica (`CAM-01`), T-shirt Clássica (`TSH-02`), Calças de Ganga (`CAL-03`) e Casaco Leve (`CAS-04`). Os tamanhos são `XS`, `S`, `M` e `L`; as cores são `Preta` e `Branca`.

O programa usa `inventario.txt` na pasta de execução. Na primeira execução, cria esse ficheiro com os dados de demonstração. Nas seguintes, carrega os dados guardados. As alterações aceites são guardadas automaticamente.

O ficheiro contém a representação textual Haskell do inventário, produzida por `Show` e interpretada por `Read`. Na leitura, as peças são validadas e não podem existir variantes repetidas com o mesmo código, tamanho e cor. Um ficheiro vazio, ilegível ou inválido dá origem a uma mensagem de erro e o programa não o substitui pelos dados de demonstração. A representação `[]` corresponde a um inventário vazio válido.

Ao guardar, a aplicação valida o inventário e escreve primeiro num ficheiro temporário na mesma pasta. Depois de o fechar, tenta substituir o ficheiro de inventário. Se uma operação de gravação falhar, o menu mantém o inventário anterior em memória.

## Estrutura do projeto

```text
PFWORK-master/
├── app/
│   └── Main.hs
├── src/
│   ├── Examples.hs
│   ├── Inventory.hs
│   ├── Model.hs
│   └── Persistence.hs
├── test/
│   └── test.hs
|── docs/
|   ├── Relatorio_Final
├── cabal.project
├── inventario-loja.cabal
└── README.md
```

| Ficheiro | Responsabilidade |
|---|---|
| `app/Main.hs` | Menu, entrada do utilizador e interação com o terminal. |
| `src/Model.hs` | Tipos `Tamanho`, `Cor` e `Peca`, conversões, validação e formatação. |
| `src/Inventory.hs` | Pesquisa, gestão de variantes e stock, filtros, estatísticas e recomendações. |
| `src/Persistence.hs` | Leitura, parsing, validação e gravação do inventário. |
| `src/Examples.hs` | Dados iniciais para demonstração. |
| `test/test.hs` | Testes das funções, dos casos limite e da persistência. |
| `inventario-loja.cabal` | Configuração da compilação, execução e testes. |

`Model` e `Inventory` contêm o núcleo funcional e não fazem entrada ou saída de dados. `Main` trata da interação com o utilizador; `Persistence` trata dos ficheiros. O código utiliza tipos próprios, pattern matching, recursão, `map`, `filter`, folds e composição. `Maybe` representa resultados que podem não existir; `Either` permite devolver um resultado ou uma mensagem de erro.

## Testes

Os testes cobrem pesquisa, gestão de variantes, vendas e reposições, filtros, estatísticas, recomendações, validação e erros, parsing e operações com ficheiros. Incluem entradas inválidas, inventários vazios e verificações de que uma gravação inválida ou falhada não substitui os dados existentes.

## Grupo

O trabalho foi desenvolvido em grupo, com participação e colaboração dos três elementos:

| Elemento | Número de aluno |
|---|---|
| Guilherme Coutinho | 2025156931 |
| David Silva | 2025167813 |
| Tomás Moura | 2025157192 |
