module Main where

import Control.Exception (bracket, evaluate, finally)
import System.Directory
  ( Permissions (writable)
  , getPermissions
  , getTemporaryDirectory
  , removeFile
  , setPermissions
  )
import System.IO (hClose, openTempFile)
import Examples (inventarioExemplo)
import Inventory
import Model
import Persistence

-- Peças pequenas usadas nos testes.
pecaA, pecaB, pecaC :: Peca
pecaA = Peca "CAM-01" "Camisola" M Preta 3 1 4 2
pecaB = Peca "CAM-02" "Camisola" S Branca 1 2 4 6
pecaC = Peca "CAS-03" "Casaco" M Branca 0 1 3 1

inventarioTeste :: [Peca]
inventarioTeste = [pecaA, pecaB, pecaC]

pecaNova :: Peca
pecaNova = Peca "NOV-99" "Saia" L Preta 2 1 3 0

pecaDuplicada :: Peca
pecaDuplicada = Peca "CAM-01" "Outro nome" M Preta 8 1 10 0

pecaMesmoCodigo :: Peca
pecaMesmoCodigo = Peca "CAM-01" "Camisola Especial" L Branca 2 1 4 0

-- Executa todos os testes e falha quando algum resultado é falso.
main :: IO ()
main = do
  mostrarResultado "Pesquisa e consulta" testesPesquisa
  mostrarResultado "Gestão do inventário" testesGestao
  mostrarResultado "Vendas e reposição" testesStock
  mostrarResultado "Filtros e estatísticas" testesEstatisticas
  mostrarResultado "Recomendações" testeRecomendacoes
  mostrarResultado "Validação e erros" testesValidacao
  testeIO <- testesFicheiros
  mostrarResultado "Leitura e gravação de ficheiros" testeIO
  if todosPassaram && testeIO
    then putStrLn "Todos os testes passaram."
    else fail "Um ou mais testes falharam."

-- Apresenta o resultado de um teste com um nome claro.
mostrarResultado :: String -> Bool -> IO ()
mostrarResultado descricao passou =
  putStrLn (if passou then "  PASSOU: " ++ descricao else "  FALHOU: " ++ descricao)

-- Junta os resultados Bool de cada secção.
testesPesquisa, testesGestao, testesStock, testesEstatisticas, testesValidacao :: Bool
testesPesquisa = testePesquisaCodigo && testePesquisaSemResultados
testesGestao = testeAdicionarPeca && testeChaveDaVariante
  && testeRemoverPeca && testeRemoverInexistente
testesStock = testeVendaAtualizaDados && testeVendaSemStock && testeVendaQuantidadeInvalida
  && testeReposicao
testesEstatisticas = testeFiltroTamanho && testeFiltroAbaixoMinimo
  && testeEstatisticas && testeEstatisticasExemplo
  && testeInventarioVazio
testesValidacao = testeConversoesValidas && testeConversoesInvalidas
  && testePecaValida && testeDadosInvalidos && testesParsing

-- Confirma que todas as secções de testes passaram.
todosPassaram :: Bool
todosPassaram = testesPesquisa && testesGestao && testesStock
  && testesEstatisticas && testeRecomendacoes && testesValidacao

-- Confirma que a pesquisa por código devolve a peça certa.
testePesquisaCodigo :: Bool
testePesquisaCodigo = procurarPecas "CAM-01" inventarioTeste == [pecaA]

-- Confirma que uma pesquisa sem correspondências devolve uma lista vazia.
testePesquisaSemResultados :: Bool
testePesquisaSemResultados = procurarPecas "XXX" inventarioTeste == []

-- Confirma que uma peça válida é acrescentada ao inventário.
testeAdicionarPeca :: Bool
testeAdicionarPeca =
  adicionarPeca pecaNova inventarioTeste == Right (inventarioTeste ++ [pecaNova])

-- Confirma a identidade da variante e aceita outro tamanho com o mesmo código.
testeChaveDaVariante :: Bool
testeChaveDaVariante =
  adicionarPeca pecaDuplicada inventarioTeste == Left "Essa variante já existe."
    && adicionarPeca pecaMesmoCodigo inventarioTeste
      == Right (inventarioTeste ++ [pecaMesmoCodigo])

-- Confirma que é removida a variante indicada.
testeRemoverPeca :: Bool
testeRemoverPeca =
  removerPeca "CAM-01" M Preta inventarioTeste == Right [pecaB, pecaC]

-- Confirma que uma peça inexistente não pode ser removida.
testeRemoverInexistente :: Bool
testeRemoverInexistente =
  removerPeca "XXX" M Preta inventarioTeste
    == Left "A peça não existe no inventário."

-- Confirma que uma venda reduz o stock e aumenta as vendas.
testeVendaAtualizaDados :: Bool
testeVendaAtualizaDados =
  alterarStock (-1) "CAM-01" M Preta 2 inventarioTeste
    == Right [pecaA { stockDisponivel = 1, vendas = 4 }, pecaB, pecaC]

-- Confirma que não se vende mais unidades do que as disponíveis.
testeVendaSemStock :: Bool
testeVendaSemStock =
  alterarStock (-1) "CAS-03" M Branca 1 inventarioTeste
    == Left "Stock insuficiente."

-- Confirma que uma venda rejeita quantidades nulas e negativas.
testeVendaQuantidadeInvalida :: Bool
testeVendaQuantidadeInvalida =
  alterarStock (-1) "CAM-01" M Preta 0 inventarioTeste
    == Left "A quantidade tem de ser positiva."
    && alterarStock (-1) "CAM-01" M Preta (-1) inventarioTeste
      == Left "A quantidade tem de ser positiva."

-- Confirma reposições válidas e rejeita quantidades nulas ou negativas.
testeReposicao :: Bool
testeReposicao =
  alterarStock 1 "CAM-01" M Preta 2 inventarioTeste
    == Right [pecaA { stockDisponivel = 5 }, pecaB, pecaC]
    && alterarStock 1 "CAM-01" M Preta 0 inventarioTeste
      == Left "A quantidade tem de ser positiva."
    && alterarStock 1 "CAM-01" M Preta (-1) inventarioTeste
      == Left "A quantidade tem de ser positiva."

-- Confirma que o filtro escolhe peças do tamanho indicado.
testeFiltroTamanho :: Bool
testeFiltroTamanho = filtrarTamanho M inventarioTeste == [pecaA, pecaC]

-- Confirma que o filtro encontra peças abaixo do stock mínimo.
testeFiltroAbaixoMinimo :: Bool
testeFiltroAbaixoMinimo = abaixoMinimo inventarioTeste == [pecaB, pecaC]

-- Confirma as estatísticas e o primeiro resultado quando há empate sem vendas.
testeEstatisticas :: Bool
testeEstatisticas =
  (stockTotal inventarioTeste, numeroVariantes inventarioTeste, vendasLoja inventarioTeste,
   maisVendida inventarioTeste)
    == (4, 3, 9, Just pecaB)
    && maisVendida [pecaA { vendas = 0 }, pecaB { vendas = 0 }]
      == Just (pecaA { vendas = 0 })

-- Confirma os valores principais dos dados de demonstração.
testeEstatisticasExemplo :: Bool
testeEstatisticasExemplo =
  (numeroVariantes inventarioExemplo, stockTotal inventarioExemplo, vendasLoja inventarioExemplo,
   length (semStock inventarioExemplo), length (abaixoMinimo inventarioExemplo),
   quantidadeTotalRepor inventarioExemplo)
    == (12, 36, 151, 2, 4, 20)

-- Confirma que as estatísticas de uma lista vazia têm valores neutros.
testeInventarioVazio :: Bool
testeInventarioVazio =
  (stockTotal [], numeroVariantes [], vendasLoja [], maisVendida [], recomendacoes [])
    == (0, 0, 0, Nothing, [])

-- Confirma as peças recomendadas e as quantidades a repor.
testeRecomendacoes :: Bool
testeRecomendacoes =
  (recomendacoes inventarioTeste, quantidadeTotalRepor inventarioTeste)
    == ([(pecaB, 3), (pecaC, 3)], 6)

-- Confirma a conversão de um tamanho e uma cor conhecidos.
testeConversoesValidas :: Bool
testeConversoesValidas =
  (lerTamanho "M", lerCor "Preta") == (Just M, Just Preta)

-- Confirma que valores desconhecidos não são convertidos.
testeConversoesInvalidas :: Bool
testeConversoesInvalidas =
  (lerTamanho "XL", lerCor "Roxa") == (Nothing, Nothing)

-- Confirma que os dados de uma peça válida são aceites.
testePecaValida :: Bool
testePecaValida = validarPeca pecaA == Right pecaA

-- Confirma que a validação rejeita campos e quantidades inválidas.
testeDadosInvalidos :: Bool
testeDadosInvalidos =
  map validarPeca pecasInvalidas == errosEsperados
  where
    pecasInvalidas =
      [ pecaA { codigo = " " }
      , pecaA { nome = "" }
      , pecaA { stockDisponivel = -1 }
      , pecaA { stockMinimo = -1 }
      , pecaA { stockMinimo = 5, stockAlvo = 4 }
      , pecaA { vendas = -1 }
      ]
    errosEsperados =
      [ Left "O código não pode estar vazio."
      , Left "O nome não pode estar vazio."
      , Left "O stock não pode ser negativo."
      , Left "O stock mínimo não pode ser negativo."
      , Left "O stock alvo não pode ser inferior ao mínimo."
      , Left "As vendas não podem ser negativas."
      ]

-- Confirma a leitura do formato guardado e a rejeição de dados inválidos.
testesParsing :: Bool
testesParsing =
  lerInventario (show inventarioTeste) == Right inventarioTeste
    && lerInventario "[]" == Right []
    && case lerInventario "" of
      Left _ -> True
      Right _ -> False
    && case lerInventario "  \n\t" of
      Left _ -> True
      Right _ -> False
    && case lerInventario "texto inválido" of
      Left _ -> True
      Right _ -> False
    && case lerInventario (show [pecaA { stockDisponivel = -1 }]) of
      Left _ -> True
      Right _ -> False
    && case lerInventario (show [pecaA, pecaA]) of
      Left _ -> True
      Right _ -> False

-- Confirma a inicialização, gravação, leitura e rejeição de ficheiros inválidos.
testesFicheiros :: IO Bool
testesFicheiros = bracket criarFicheiro removerFicheiro testar
  where
    criarFicheiro :: IO FilePath
    criarFicheiro = do
      pasta <- getTemporaryDirectory
      (ficheiro, identificador) <- openTempFile pasta "ponto-certo-teste.txt"
      hClose identificador
      removeFile ficheiro
      return ficheiro

    removerFicheiro :: FilePath -> IO ()
    removerFicheiro ficheiro = do
      permissoes <- getPermissions ficheiro
      setPermissions ficheiro (permissoes { writable = True })
      removeFile ficheiro

    testar :: FilePath -> IO Bool
    testar ficheiro = do
      inicial <- carregarInventario ficheiro inventarioTeste
      case inicial of
        Left _ -> return False
        Right inventarioInicial -> do
          conteudoInicial <- lerTexto ficheiro
          gravaInvalido <- guardarInventario ficheiro [pecaA { stockDisponivel = -1 }]
          conteudoAposGravacaoInvalida <- lerTexto ficheiro
          gravacao <- guardarInventario ficheiro (inventarioInicial ++ [pecaNova])
          leitura <- carregarInventario ficheiro inventarioTeste
          writeFile ficheiro ""
          vazio <- carregarInventario ficheiro inventarioTeste
          conteudoVazio <- lerTexto ficheiro
          writeFile ficheiro "texto inválido"
          danificado <- carregarInventario ficheiro inventarioTeste
          conteudoDanificado <- lerTexto ficheiro
          _ <- guardarInventario ficheiro inventarioTeste
          substituicaoFalhada <- testarFalhaDeSubstituicao ficheiro
          return (conteudoInicial == show inventarioTeste
            && isLeft gravaInvalido
            && conteudoAposGravacaoInvalida == conteudoInicial
            && gravacao == Right ()
            && leitura == Right (inventarioTeste ++ [pecaNova])
            && isLeft vazio
            && isLeft danificado
            && conteudoVazio == ""
            && conteudoDanificado == "texto inválido"
            && substituicaoFalhada)

    testarFalhaDeSubstituicao :: FilePath -> IO Bool
    testarFalhaDeSubstituicao ficheiro = do
      permissoes <- getPermissions ficheiro
      let restaurar = setPermissions ficheiro permissoes
      setPermissions ficheiro (permissoes { writable = False })
      (do
        resultado <- guardarInventario ficheiro (inventarioTeste ++ [pecaNova])
        conteudo <- lerTexto ficheiro
        return (isLeft resultado && conteudo == show inventarioTeste))
        `finally` restaurar

    lerTexto :: FilePath -> IO String
    lerTexto ficheiro = do
      conteudo <- readFile ficheiro
      _ <- evaluate (length conteudo)
      return conteudo

    isLeft :: Either a b -> Bool
    isLeft (Left _) = True
    isLeft (Right _) = False