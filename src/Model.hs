module Model where

import Data.Char (isSpace)

data Tamanho = XS | S | M | L
  deriving (Show, Read, Eq)

data Cor = Preta | Branca
  deriving (Show, Read, Eq)
  
data Peca = Peca
  { codigo          :: String
  , nome            :: String
  , tamanho         :: Tamanho
  , cor             :: Cor
  , stockDisponivel :: Int
  , stockMinimo     :: Int
  , stockAlvo       :: Int
  , vendas          :: Int
  } deriving (Show, Read, Eq)

-- Converte o texto introduzido num tamanho válido.
lerTamanho :: String -> Maybe Tamanho
lerTamanho "XS" = Just XS
lerTamanho "S"  = Just S
lerTamanho "M"  = Just M
lerTamanho "L"  = Just L
lerTamanho _    = Nothing

-- Converte o texto introduzido numa cor válida.
lerCor :: String -> Maybe Cor
lerCor "Preta"  = Just Preta
lerCor "Branca" = Just Branca
lerCor _        = Nothing

-- Verifica se os dados de uma peça respeitam as regras do inventário.
validarPeca :: Peca -> Either String Peca
validarPeca peca
  | vazio (codigo peca) = Left "O código não pode estar vazio."
  | vazio (nome peca) = Left "O nome não pode estar vazio."
  | stockDisponivel peca < 0 = Left "O stock não pode ser negativo."
  | stockMinimo peca < 0 = Left "O stock mínimo não pode ser negativo."
  | stockAlvo peca < stockMinimo peca = Left "O stock alvo não pode ser inferior ao mínimo."
  | vendas peca < 0 = Left "As vendas não podem ser negativas."
  | otherwise = Right peca
  where
    -- Verifica se o texto está vazio ou contém apenas espaços.
    vazio :: String -> Bool
    vazio [] = True
    vazio (caracter:resto) = isSpace caracter && vazio resto

-- Formata os dados principais de uma peça para apresentação.
formatarPeca :: Peca -> String
formatarPeca peca =
  codigo peca ++ " | "
    ++ nome peca ++ " | "
    ++ show (tamanho peca) ++ " | "
    ++ show (cor peca) ++ " | Stock: "
    ++ show (stockDisponivel peca) ++ " | Mínimo: "
    ++ show (stockMinimo peca) ++ " | Alvo: "
    ++ show (stockAlvo peca)
