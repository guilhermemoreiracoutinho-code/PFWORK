module Examples (inventarioExemplo) where

import Model

-- Devolve doze variantes de quatro artigos para demonstrar o programa.
inventarioExemplo :: [Peca]
inventarioExemplo =
  [ Peca "CAM-01" "Camisola Básica" XS Preta   0 2 6 10
  , Peca "CAM-01" "Camisola Básica" S  Branca  4 2 5  6
  , Peca "CAM-01" "Camisola Básica" M  Preta   8 2 6  3
  , Peca "TSH-02" "T-shirt Clássica" S  Branca  1 3 7 54
  , Peca "TSH-02" "T-shirt Clássica" M  Preta   2 2 5 12
  , Peca "TSH-02" "T-shirt Clássica" L  Branca  5 2 6  7
  , Peca "CAL-03" "Calças de Ganga"  XS Preta   2 1 4  5
  , Peca "CAL-03" "Calças de Ganga"  S  Branca  0 1 4 20
  , Peca "CAL-03" "Calças de Ganga"  L  Branca  4 2 5  8
  , Peca "CAS-04" "Casaco Leve"      XS Preta   1 2 5 13
  , Peca "CAS-04" "Casaco Leve"      M  Preta   6 2 5  4
  , Peca "CAS-04" "Casaco Leve"      L  Branca  3 2 5  9
  ]
