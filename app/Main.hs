module Main where

import Inventory
import Examples (inventarioExemplo)
import Model
import Text.Read (readMaybe)

-- Inicia o programa com o inventário de demonstração.
main :: IO ()
main = do
  putStrLn "=== PONTO CERTO | INVENTÁRIO DA LOJA ==="
  executar inventarioExemplo

-- Apresenta o menu e continua com o inventário atualizado.
executar :: [Peca] -> IO ()
executar inventario = do
  putStrLn "\n1. Consultar inventário"
  putStrLn "2. Pesquisar por código"
  putStrLn "3. Adicionar"
  putStrLn "4. Remover"
  putStrLn "5. Vender"
  putStrLn "6. Repor"
  putStrLn "7. Filtrar"
  putStrLn "8. Relatório"
  putStrLn "9. Recomendar"
  putStrLn "0. Sair"
  putStrLn "Opção:"
  opcao <- getLine
  case opcao of
    "1" -> mostrarPecas inventario >> executar inventario
    "2" -> pesquisarMenu inventario >> executar inventario
    "3" -> adicionarMenu inventario >>= executar
    "4" -> removerMenu inventario >>= executar
    "5" -> pedirOperacao (-1) inventario >>= executar
    "6" -> pedirOperacao 1 inventario >>= executar
    "7" -> filtrarMenu inventario >> executar inventario
    "8" -> mostrarRelatorio inventario >> executar inventario
    "9" -> mostrarRecomendacoes (recomendacoes inventario) >> executar inventario
    "0" -> putStrLn "Programa terminado."
    _ -> putStrLn "Opção inválida." >> executar inventario

-- Mostra as peças ou uma mensagem se a lista estiver vazia.
mostrarPecas :: [Peca] -> IO ()
mostrarPecas [] = putStrLn "Não foram encontradas peças."
mostrarPecas [peca] = putStrLn (formatarPeca peca)
mostrarPecas (peca:pecas) = do
  putStrLn (formatarPeca peca)
  mostrarPecas pecas

-- Mostra cada peça e a quantidade recomendada para reposição.
mostrarRecomendacoes :: [(Peca, Int)] -> IO ()
mostrarRecomendacoes [] = putStrLn "Não há reposições necessárias."
mostrarRecomendacoes [(peca, quantidade)] =
  putStrLn (formatarPeca peca ++ " | Repor: " ++ show quantidade)
mostrarRecomendacoes ((peca, quantidade):resto) = do
  putStrLn (formatarPeca peca ++ " | Repor: " ++ show quantidade)
  mostrarRecomendacoes resto

-- Lê o código e apresenta as variantes encontradas.
pesquisarMenu :: [Peca] -> IO ()
pesquisarMenu inventario = do
  putStrLn "Código do artigo:"
  codigoProcurado <- getLine
  mostrarPecas (procurarPecas codigoProcurado inventario)

-- Lê os dados e tenta adicionar uma nova variante.
adicionarMenu :: [Peca] -> IO [Peca]
adicionarMenu inventario = do
  putStrLn "Código do artigo:"
  codigoIntroduzido <- getLine
  putStrLn "Nome do artigo:"
  nomeIntroduzido <- getLine
  chave <- pedirTamanhoECor
  putStrLn "Stock inicial:"
  textoStock <- getLine
  putStrLn "Stock mínimo:"
  textoMinimo <- getLine
  putStrLn "Stock alvo:"
  textoAlvo <- getLine
  case (chave, readMaybe textoStock, readMaybe textoMinimo, readMaybe textoAlvo) of
    (Just (tam, corEscolhida), Just stock, Just minimo, Just alvo) ->
      aplicarResultado inventario (adicionarPeca
        (Peca codigoIntroduzido nomeIntroduzido tam corEscolhida stock minimo alvo 0) inventario)
    _ -> falha "Tamanho, cor ou stock inválido." inventario

-- Lê os dados necessários para remover uma variante.
removerMenu :: [Peca] -> IO [Peca]
removerMenu inventario = do
  putStrLn "Código do artigo:"
  codigoIntroduzido <- getLine
  chave <- pedirTamanhoECor
  case chave of
    Nothing -> falha "Tamanho ou cor inválidos." inventario
    Just (tam, corEscolhida) ->
      aplicarResultado inventario (removerPeca codigoIntroduzido tam corEscolhida inventario)

-- Lê os dados para vender ou repor uma quantidade.
pedirOperacao :: Int -> [Peca] -> IO [Peca]
pedirOperacao sinal inventario = do
  putStrLn "Código do artigo:"
  codigoIntroduzido <- getLine
  chave <- pedirTamanhoECor
  putStrLn "Quantidade:"
  textoUnidades <- getLine
  case (chave, readMaybe textoUnidades) of
    (Just (tam, corEscolhida), Just unidades) ->
      aplicarResultado inventario (alterarStock sinal codigoIntroduzido tam corEscolhida unidades inventario)
    _ -> falha "Tamanho, cor ou quantidade inválidos." inventario

-- Lê e converte o tamanho e a cor escolhidos.
pedirTamanhoECor :: IO (Maybe (Tamanho, Cor))
pedirTamanhoECor = do
  putStrLn "Tamanho (XS, S, M ou L):"
  textoTamanho <- getLine
  putStrLn "Cor (Preta ou Branca):"
  textoCor <- getLine
  case lerTamanho textoTamanho of
    Nothing -> return Nothing
    Just tam ->
      case lerCor textoCor of
        Nothing -> return Nothing
        Just corEscolhida -> return (Just (tam, corEscolhida))

-- Aplica o resultado da operação ou mantém o inventário original em caso de erro.
aplicarResultado :: [Peca] -> Either String [Peca] -> IO [Peca]
aplicarResultado original resultado =
  case resultado of
    Left erro -> putStrLn erro >> return original
    Right inventario -> putStrLn "Operação concluída." >> return inventario

-- Mostra uma mensagem de falha e devolve o inventário sem alterações.
falha :: String -> [Peca] -> IO [Peca]
falha mensagem inventario = putStrLn mensagem >> return inventario

-- Lê o tipo de filtro e apresenta as peças correspondentes.
filtrarMenu :: [Peca] -> IO ()
filtrarMenu inventario = do
  putStrLn "\n=== FILTRAR INVENTÁRIO ==="
  putStrLn "1. Filtrar por tamanho"
  putStrLn "2. Filtrar peças abaixo do mínimo"
  opcao <- getLine
  case opcao of
    "1" -> do
      putStrLn "Tamanho (XS, S, M ou L):"
      texto <- getLine
      case lerTamanho texto of
        Just tam -> mostrarPecas (filtrarTamanho tam inventario)
        Nothing -> putStrLn "Tamanho inválido."
    "2" -> mostrarPecas (abaixoMinimo inventario)
    _ -> putStrLn "Opção de filtro inválida."

-- Apresenta as estatísticas atuais do inventário.
mostrarRelatorio :: [Peca] -> IO ()
mostrarRelatorio inventario = do
  putStrLn ("Variantes: " ++ show (numeroVariantes inventario))
  putStrLn ("Stock total: " ++ show (stockTotal inventario))
  putStrLn ("Vendas totais: " ++ show (vendasLoja inventario))
  putStrLn ("Sem stock: " ++ show (length (semStock inventario)))
  putStrLn ("Abaixo do mínimo: " ++ show (length (abaixoMinimo inventario)))
  putStrLn ("Quantidade a repor: " ++ show (quantidadeTotalRepor inventario))
  case maisVendida inventario of
    Nothing -> putStrLn "Peça mais vendida: sem peças"
    Just peca -> putStrLn ("Peça mais vendida: " ++ formatarPeca peca
      ++ " | Vendas: " ++ show (vendas peca))

