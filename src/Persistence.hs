module Persistence
  ( carregarInventario
  , lerInventario
  , validarInventario
  , guardarInventario
  ) where

import Control.Exception (IOException, bracket, evaluate, try)
import Data.Char (isSpace)
import Inventory (existePeca)
import Model
import System.Directory (doesFileExist, removeFile, renameFile)
import System.FilePath (takeDirectory, takeFileName)
import System.IO (Handle, hClose, hPutStr, openTempFile)
import System.IO.Error (ioeGetErrorString)
import Text.Read (readMaybe)

-- Lê e valida o inventário guardado num ficheiro.
carregarInventario :: FilePath -> [Peca] -> IO (Either String [Peca])
carregarInventario ficheiro inventarioInicial = do
  existe <- doesFileExist ficheiro
  if existe
    then do
      leitura <- try (lerFicheiro ficheiro)
        :: IO (Either IOException (Either String [Peca]))
      case leitura of
        Left erro -> return (Left ("Não foi possível ler o ficheiro: " ++ ioeGetErrorString erro))
        Right resultado -> return resultado
    else do
      gravacao <- guardarInventario ficheiro inventarioInicial
      case gravacao of
        Left erro -> return (Left erro)
        Right () -> return (Right inventarioInicial)

-- Força a leitura do conteúdo para detetar erros de ficheiro nesta operação.
lerFicheiro :: FilePath -> IO (Either String [Peca])
lerFicheiro ficheiro = do
  conteudo <- readFile ficheiro
  _ <- evaluate (length conteudo)
  return (lerInventario conteudo)

-- Converte texto num inventário e verifica todas as peças e variantes.
lerInventario :: String -> Either String [Peca]
lerInventario conteudo
  | all isSpace conteudo = Left "O ficheiro do inventário está vazio."
  | otherwise =
      case readMaybe conteudo of
        Nothing -> Left "O conteúdo do ficheiro do inventário é inválido."
        Just inventario -> validarInventario inventario

-- Valida cada peça e rejeita variantes repetidas.
validarInventario :: [Peca] -> Either String [Peca]
validarInventario [] = Right []
validarInventario (peca:resto) = do
  _ <- validarPeca peca
  if existePeca (codigo peca) (tamanho peca) (cor peca) resto
    then Left "O inventário contém variantes duplicadas."
    else do
      inventarioValidado <- validarInventario resto
      return (peca : inventarioValidado)

-- Guarda apenas inventários válidos.
guardarInventario :: FilePath -> [Peca] -> IO (Either String ())
guardarInventario ficheiro inventario =
  case validarInventario inventario of
    Left erro -> return (Left erro)
    Right inventarioValidado -> do
      gravacao <- try (gravarComTemporario ficheiro (show inventarioValidado))
        :: IO (Either IOException ())
      case gravacao of
        Left erro -> return (Left ("Não foi possível guardar o inventário: " ++ ioeGetErrorString erro))
        Right () -> return (Right ())

-- Escreve primeiro um temporário na mesma pasta e só depois substitui o ficheiro.
gravarComTemporario :: FilePath -> String -> IO ()
gravarComTemporario ficheiro conteudo =
  bracket abrirTemporario limparTemporario $ \(temporario, identificador) -> do
    hPutStr identificador conteudo
    hClose identificador
    renameFile temporario ficheiro
  where
    abrirTemporario :: IO (FilePath, Handle)
    abrirTemporario = openTempFile (takeDirectory ficheiro) (takeFileName ficheiro ++ ".tmp")

limparTemporario :: (FilePath, Handle) -> IO ()
limparTemporario (temporario, identificador) = do
  _ <- try (hClose identificador) :: IO (Either IOException ())
  existe <- doesFileExist temporario
  if existe
    then do
      _ <- try (removeFile temporario) :: IO (Either IOException ())
      return ()
    else return ()