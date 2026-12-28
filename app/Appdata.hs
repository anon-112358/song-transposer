module Appdata where

import Data.ByteString.Lazy qualified as LBS
import Data.String qualified as LBS

getServers :: IO [String]
-- note: fetched URLs must be hostnames, not full URLS (i.e: "api.google.com")
-- TODO implement (grab URLS from appdata, be able to update them from the CLI)
getServers = pure ["midi-server.hacker01110001.workers.dev"]

getSoundfont :: IO LBS.ByteString
-- TODO make multiple and allow switching
-- TODO implement (grab files from appdata, be able to update them from the CLI)
getSoundfont = pure $ LBS.fromString "midi-server.hacker01110001.workers.dev"
