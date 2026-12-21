module Api where

import Appdata (getServers)
import Control.Exception qualified as E
import Data.ByteString.Char8 qualified as C
import Data.List.NonEmpty qualified as NE
import Data.List.Split (wordsBy)
import Embeds (getRequest, lookupTableName)
import Network.Socket (
    AddrInfo (addrAddress, addrSocketType),
    HostName,
    ServiceName,
    Socket,
    SocketType (Stream),
    close,
    connect,
    defaultHints,
    getAddrInfo,
    openSocket,
 )
import Network.Socket.ByteString (recv, sendAll)

-- [(serverHostName, batch, [(pos, name)])]
listSongs :: IO [(String, String, [(Int, String)])]
listSongs = fmap concat ((>>=) getServers (mapM getList))
  where
    getList :: String -> IO [(String, String, [(Int, String)])]
    getList hostName = do
        let response = sendGetReq hostName lookupTableName
        format hostName response

filterHeader :: IO C.ByteString -> IO (Maybe C.ByteString)
filterHeader requestResult = undefined
  where
    str = C.unpack <$> requestResult
    split = lines <$> str

format :: String -> IO C.ByteString -> IO [(String, String, [(Int, String)])]
format serverName requestResult = res
  where
    str = C.unpack <$> requestResult
    split = filter (not . null) . map (wordsBy (== '/')) . lines <$> str
    res = map (\b -> (serverName, head b, zip [0 ..] (tail b))) <$> split

sendGetReq :: String -> String -> IO C.ByteString
sendGetReq host file = do
    runTCPClient
        host
        "http"
        ( \s -> do
            sendAll s (getRequest host file)
            recieveFromSocket s
        )

recieveFromSocket :: Socket -> IO C.ByteString
recieveFromSocket s = C.concat <$> recieveFromSocket' s mempty

recieveFromSocket' :: Socket -> IO [C.ByteString] -> IO [C.ByteString]
recieveFromSocket' s acc = recv s 4096 >>= (\chunk -> if C.null chunk then fmap reverse acc else recieveFromSocket' s ((chunk :) <$> acc))

runTCPClient :: HostName -> ServiceName -> (Socket -> IO a) -> IO a
runTCPClient host port client = do
    addr <- resolve
    E.bracket (open addr) close client
  where
    resolve = do
        let hints = defaultHints{addrSocketType = Stream}
        NE.head <$> getAddrInfo (Just hints) (Just host) (Just port)
    open addr = E.bracketOnError (openSocket addr) close $ \sock -> do
        connect sock $ addrAddress addr
        return sock