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
Operação concluída e inventário guardado.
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

O ficheiro `test/test.hs` contém testes organizados por áreas de funcionamento:

* Pesquisa e consulta de peças.
* Adição e remoção de variantes.
* Vendas e reposições.
* Filtros e estatísticas.
* Recomendações de reposição.
* Validação de dados.
* Parsing, validação e persistência de ficheiros.

Os testes incluem casos normais, casos limite e situações de erro, sem recorrer a bibliotecas externas de testes.

---

## Leitura e gravação de dados

O ficheiro `inventario.txt` fica na pasta a partir da qual o programa é executado. Os dados são escritos no formato textual produzido pelo Haskell (`Show`) e lidos com `Read`. O programa verifica o conteúdo antes de o aceitar: cada peça tem de cumprir as regras do modelo e não pode haver variantes repetidas (mesmo código, tamanho e cor). Para guardar, escreve e fecha primeiro um ficheiro temporário na mesma pasta e só depois tenta substituir o inventário; uma falha antes dessa substituição deixa o ficheiro atual intacto.

Se o ficheiro estiver vazio, danificado ou contiver dados inválidos, o programa mostra um erro e termina sem o substituir. Corrige ou remove o ficheiro para iniciar novamente com os dados de demonstração.

## Limitações

* A interação com o utilizador é realizada através do terminal.
* As vendas são acumuladas por variante, sem histórico por data.
* O relatório estatístico é apresentado no terminal e não é exportado para outro ficheiro.

---

## Relatório e apoio à apresentação

Os documentos finais são `docs/Relatorio_Final_Ponto_Certo.pdf` e `docs/Guia_Apresentacao_Ponto_Certo.pdf`. Os ficheiros `relatorio.pdf` e `guia_apresentacao.md` são versões anteriores, mantidas para referência. O relatório final identifica os elementos do grupo, mas a divisão das contribuições individuais deve ser confirmada e preenchida pelos próprios elementos antes da entrega final.

---

## Elementos do Grupo

| Nome | Número de aluno |
|---|---|
| Guilherme Coutinho | 2025156931 |
| David Silva | 2025167813 |
| Tomás Moura | 2025157192 |

---
