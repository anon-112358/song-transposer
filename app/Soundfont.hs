{-# LANGUAGE CApiFFI #-}
{-# LANGUAGE ForeignFunctionInterface #-}

module Soundfont where

import Control.Exception (bracket)
import Foreign (Ptr)
import Foreign.C (CInt)
import Foreign.C.String (CString, withCString)

foreign import capi "tsf.h tsf_load_filename"
    c_loadFont :: CString -> IO (Ptr Tsf)
foreign import capi "tsf.h tsf_close"
    c_close :: Ptr Tsf -> IO ()
foreign import capi "tsf.h tsf_set_output"
    c_set_output :: Ptr Tsf -> CString -> CInt -> CInt -> IO ()

data Tsf

withSf :: FilePath -> (Ptr Tsf -> IO c) -> IO c
withSf p = bracket (withCString p c_loadFont) c_close

configureSf sf cb = do
    cb
