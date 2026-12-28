module Player where

import Soundfont (withSf)

playSong :: String -> IO ()
playSong p = p `withSf` print
