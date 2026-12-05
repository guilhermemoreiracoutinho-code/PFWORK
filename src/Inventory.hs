module Inventory where

import Model

-- ==========================================
-- 1. PESQUISA POR CÓDIGO
-- ==========================================

-- Procura peças que tenham o código indicado.
procurarPecas :: String -> [Peca] -> [Peca]
procurarPecas codigoProcurado = filter ((== codigoProcurado) . codigo)

-- Verifica se a variante indicada já existe no inventário.
existePeca :: String -> Tamanho -> Cor -> [Peca] -> Bool
existePeca _ _ _ [] = False
existePeca codigoProcurado tam corEscolhida (peca:resto)
  | mesmaVariante codigoProcurado tam corEscolhida peca = True
  | otherwise = existePeca codigoProcurado tam corEscolhida resto

-- Compara o código, o tamanho e a cor de uma peça.
mesmaVariante :: String -> Tamanho -> Cor -> Peca -> Bool
mesmaVariante codigoProcurado tam corEscolhida p =
  codigoProcurado == codigo p
    && tam == tamanho p && corEscolhida == cor p

-- ==========================================
-- 2. GESTÃO DE ARTIGOS
-- ==========================================

-- Adiciona uma peça válida se a variante ainda não existir.
adicionarPeca :: Peca -> [Peca] -> Either String [Peca]
adicionarPeca nova inventario =
  case validarPeca nova of
    Left erro -> Left erro
    Right _
      | existePeca (codigo nova) (tamanho nova) (cor nova) inventario ->
          Left "Essa variante já existe."
      | otherwise -> Right (inventario ++ [nova])

-- Remove do inventário a variante indicada.
removerPeca :: String -> Tamanho -> Cor -> [Peca] -> Either String [Peca]
removerPeca codigoProcurado tam corEscolhida inventario =
  case break (mesmaVariante codigoProcurado tam corEscolhida) inventario of
    (_, []) -> Left "A peça não existe no inventário."
    (antes, _:depois) -> Right (antes ++ depois)

-- ==========================================
-- 3. GESTÃO DE STOCK
-- ==========================================

-- Atualiza o stock através de uma venda ou reposição.
alterarStock :: Int -> String -> Tamanho -> Cor -> Int -> [Peca]
             -> Either String [Peca]
alterarStock sinal codigoProcurado tam corEscolhida unidades inventario
  | sinal /= -1 && sinal /= 1 = Left "Operação de stock inválida."
  | unidades <= 0 = Left "A quantidade tem de ser positiva."
  | otherwise =
      case break (mesmaVariante codigoProcurado tam corEscolhida) inventario of
        (_, []) -> Left "A peça não existe no inventário."
        (antes, p:depois)
          | novoStock p < 0 -> Left "Stock insuficiente."
          | otherwise -> Right (antes ++ (atualizarPeca p : depois))
  where
    -- Calcula o stock depois da operação.
    novoStock :: Peca -> Int
    novoStock p = stockDisponivel p + sinal * unidades

    -- Atualiza o stock e soma as unidades vendidas.
    atualizarPeca :: Peca -> Peca
    atualizarPeca p
      | sinal == -1 = p
          { stockDisponivel = novoStock p
          , vendas = vendas p + unidades
          }
      | otherwise = p { stockDisponivel = novoStock p }

-- ==========================================
-- 4. FILTROS
-- ==========================================

-- Seleciona peças com o tamanho indicado.
filtrarTamanho :: Tamanho -> [Peca] -> [Peca]
filtrarTamanho tam = filter ((== tam) . tamanho)

-- Seleciona peças cujo stock é zero.
semStock :: [Peca] -> [Peca]
semStock = filter ((== 0) . stockDisponivel)

-- Seleciona peças com stock inferior ao mínimo definido.
abaixoMinimo :: [Peca] -> [Peca]
abaixoMinimo = filter (\p -> stockDisponivel p < stockMinimo p)

-- ==========================================
-- 5. ESTATÍSTICAS
-- ==========================================

-- Calcula o stock total de todas as peças.
stockTotal :: [Peca] -> Int
stockTotal = foldl (\acumulado p -> acumulado + stockDisponivel p) 0

-- Conta as variantes existentes no inventário.
numeroVariantes :: [Peca] -> Int
numeroVariantes = length

-- Calcula o total de unidades vendidas na loja.
vendasLoja :: [Peca] -> Int
vendasLoja = sum . map vendas

-- Devolve a peça com mais vendas, se o inventário não estiver vazio.
maisVendida :: [Peca] -> Maybe Peca
maisVendida = foldl escolher Nothing
  where
    -- Mantém a peça mais vendida entre as já percorridas.
    escolher :: Maybe Peca -> Peca -> Maybe Peca
    escolher Nothing p = Just p
    escolher (Just atual) p
      | vendas p > vendas atual = Just p
      | otherwise = Just atual

-- ==========================================
-- 6. RECOMENDAÇÕES DE REPOSIÇÃO
-- ==========================================

-- Calcula quantas unidades faltam para atingir o stock alvo.
quantidadeRepor :: Peca -> Int
quantidadeRepor peca = max 0 (stockAlvo peca - stockDisponivel peca)

-- Cria recomendações para as peças abaixo do stock mínimo.
recomendacoes :: [Peca] -> [(Peca, Int)]
recomendacoes = map comQuantidade . abaixoMinimo
  where
    -- Junta cada peça à quantidade que deve ser reposta.
    comQuantidade :: Peca -> (Peca, Int)
    comQuantidade p = (p, quantidadeRepor p)

-- Soma as quantidades indicadas em todas as recomendações.
quantidadeTotalRepor :: [Peca] -> Int
quantidadeTotalRepor = sum . map snd . recomendacoes

