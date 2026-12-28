module ArgsParse where

import CreateOnlineDb (uploadServer)
import Player (playSong)

parse :: [String] -> IO ()
parse args
    | ["db", b] <- args = uploadServer b
    | ["play", b] <- args = playSong b
    | args `elem` [[], ["-h"], ["--help"]] = help
    | otherwise = putStrLn "Unknown command or option."
  where
    help =
        putStrLn
            "\
            \Usage: song-transposer  [options]\n\
            \Commands:\n\
            \  db <path-to-midi.zip>\n\
            \      Create the online database that songs are pulled from.\n\
            \  play <path-to.midi>\n\
            \      Play the midi file.\n\
            \\n\
            \  Requirements:\n\
            \    - npm and npx available on PATH\n\
            \    - A Cloudflare account, either:\n\
            \        * able to be logged in via your browser, or\n\
            \        * provided through the CLOUDFLARE_API_TOKEN environment variable\n\
            \\n\
            \\n\
            \Options:\n\
            \  -h, --help    Show this help message and exit.\n\
            \"