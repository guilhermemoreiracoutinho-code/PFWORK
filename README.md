# Ponto Certo
## Sistema de Gestão de Inventário de uma Loja de Roupa — Fase 2

Trabalho desenvolvido em Haskell no âmbito da unidade curricular de Programação Funcional.

O Ponto Certo permite gerir o inventário de uma loja de roupa, controlar o stock disponível, registar vendas e reposições, consultar estatísticas e identificar peças que necessitam de reposição.

---

## Funcionalidades

* Consultar todas as peças do inventário.
* Pesquisar artigos pelo código.
* Adicionar e remover variantes de artigos.
* Registar vendas e reposições de stock.
* Filtrar peças por tamanho ou abaixo do stock mínimo.
* Consultar estatísticas do inventário.
* Obter recomendações de reposição.

---

## Estrutura do Projeto

```text
inventario-loja/
├── app/
│   └── Main.hs
├── src/
│   ├── Model.hs
│   ├── Inventory.hs
│   └── Examples.hs
├── test/
│   └── test.hs
├── cabal.project
├── inventario-loja.cabal
└── README.md
```

| Ficheiro | Descrição |
|---|---|
| `Main.hs` | Menu e interação com o utilizador. |
| `Model.hs` | Definição e validação dos dados. |
| `Inventory.hs` | Funções responsáveis pela gestão do inventário. |
| `Examples.hs` | Dados iniciais para demonstração do programa. |
| `test.hs` | Testes das funções implementadas. |
| `inventario-loja.cabal` | Configuração da compilação, execução e testes. |

---

## Como Compilar e Executar

Os seguintes comandos devem ser executados na pasta principal do projeto.

### 1. Compilar o projeto

```bash
cabal build
```

### 2. Executar o programa

```bash
cabal run inventario-loja
```

### 3. Executar os testes

```bash
cabal test
```

### 4. Abrir com ghci

```bash
cabal repl
```

---

## Menu do Programa

```text
=== PONTO CERTO | INVENTÁRIO DA LOJA ===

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

| Opção | Funcionamento |
|---|---|
| `1` | Apresenta todas as variantes existentes. |
| `2` | Procura as variantes associadas a um código. |
| `3` | Adiciona uma nova variante ao inventário. |
| `4` | Remove uma variante existente. |
| `5` | Reduz o stock e aumenta o total de vendas. |
| `6` | Aumenta o stock disponível. |
| `7` | Filtra peças por tamanho ou abaixo do mínimo. |
| `8` | Apresenta as estatísticas do inventário. |
| `9` | Apresenta as peças que necessitam de reposição. |
| `0` | Termina a execução do programa. |

---

## Demonstração do Funcionamento

O programa inicia com 12 variantes distribuídas por quatro artigos:

| Código | Artigo |
|---|---|
| `CAM-01` | Camisola Básica |
| `TSH-02` | T-shirt Clássica |
| `CAL-03` | Calças de Ganga |
| `CAS-04` | Casaco Leve |

Cada variante é identificada pela combinação do **código, tamanho e cor**.

### Exemplo de uma Venda

```text
Opção:
5
Código do artigo:
CAM-01
Tamanho (XS, S, M ou L):
M
Cor (Preta ou Branca):
Preta
Quantidade:
2
Operação concluída.
```

| Informação | Antes | Depois |
|---|---:|---:|
| Stock disponível | 8 | 6 |
| Vendas | 3 | 5 |

Caso a quantidade seja superior ao stock disponível, a venda é recusada.

### Relatório Inicial

| Estatística | Resultado |
|---|---:|
| Número de variantes | 12 |
| Stock total | 36 |
| Vendas totais | 151 |
| Variantes sem stock | 2 |
| Variantes abaixo do mínimo | 4 |
| Quantidade total a repor | 20 |

A peça mais vendida é a **T-shirt Clássica**, tamanho S, cor Branca, com 54 unidades vendidas.

### Recomendações de Reposição

O programa identifica as peças cujo stock disponível é inferior ao stock mínimo e calcula a quantidade necessária para atingir o stock alvo.

| Artigo | Tamanho | Cor | Quantidade a repor |
|---|---|---|---:|
| Camisola Básica | XS | Preta | 6 |
| T-shirt Clássica | S | Branca | 6 |
| Calças de Ganga | S | Branca | 4 |
| Casaco Leve | XS | Preta | 4 |
| **Total** | | | **20** |

---

## Testes

O ficheiro `test.hs` contém testes organizados por áreas de funcionamento:

* Pesquisa e consulta de peças.
* Adição e remoção de variantes.
* Vendas e reposições.
* Filtros e estatísticas.
* Recomendações de reposição.
* Validação de dados.

Os testes incluem casos normais, casos limite e situações de erro, sem recorrer a bibliotecas externas de testes.

---

## Limitações

* A interação com o utilizador é realizada através do terminal.
* Os dados são mantidos em memória durante a execução.
* As alterações ao inventário não são guardadas após terminar o programa.
* As vendas são acumuladas por variante, sem histórico por data.

---

## Elementos do Grupo

| Nome | Número de aluno |
|---|---|
| Guilherme Coutinho | 2025156931 |
| David Silva | 2025167813 |
| Tomás Moura | 2025157192 |

---
