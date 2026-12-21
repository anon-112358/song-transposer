module Appdata where

getServers :: IO [String]
-- note: fetched URLs must be hostnames, not full URLS (i.e: "api.google.com")
-- TODO implement
getServers = pure ["midi-server.hacker01110001.workers.dev"]
