module Embeds where

import Data.ByteString (ByteString)
import Data.ByteString.Char8 qualified as C

indexHtmlA :: String
indexHtmlA =
    "<!DOCTYPE html>\n\
    \<html>\n\
    \<head>\n\
    \  <meta charset=\"utf-8\">\n\
    \  <title>Index of /</title>\n\
    \  <style>\n\
    \    body {\n\
    \      background-color: #ffffff;\n\
    \      color: #000000;\n\
    \      font-family: -apple-system, BlinkMacSystemFont, \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, monospace;\n\
    \      padding: 15px;\n\
    \    }\n\
    \    h1 {\n\
    \      font-size: 1.5em;\n\
    \      font-weight: normal;\n\
    \    }\n\
    \    hr {\n\
    \      border: 0;\n\
    \      border-bottom: 1px solid #ccc;\n\
    \    }\n\
    \    table {\n\
    \      font-family: monospace;\n\
    \      font-size: 13px;\n\
    \      border-collapse: collapse;\n\
    \    }\n\
    \    td {\n\
    \      padding-right: 40px;\n\
    \      white-space: nowrap;\n\
    \    }\n\
    \    td.size {\n\
    \      text-align: right;\n\
    \      padding-right: 0;\n\
    \    }\n\
    \    a {\n\
    \      color: #002bb8;\n\
    \      text-decoration: none;\n\
    \    }\n\
    \    a:hover {\n\
    \      text-decoration: underline;\n\
    \    }\n\
    \  </style>\n\
    \</head>\n\
    \<body>\n\
    \  <h1>Index of /</h1>\n\
    \  <hr>\n\
    \  <table>\n\
    \    <tbody>\n"

-- todo basic html sanitization (check if is needed)
indexHtmlElement :: String -> String -> String -> String
indexHtmlElement name date size =
    "      <tr><td><a href=\"" ++ name ++ "\">" ++ name ++ "</a></td><td>" ++ date ++ "</td><td class=\"size\">" ++ size ++ "</td></tr>\n"

customContentType :: String
customContentType = "application/custom"

indexHtmlB :: String
indexHtmlB =
    "    </tbody>\n\
    \  </table>\n\
    \  <hr>\n\
    \</body>\n\
    \</html>\n"

lookupTableName :: String
lookupTableName = "lookup.txt"

-- example: "a.com", "batch33.bin", "beetles"
lookupPostRequest :: String -> String -> String -> ByteString
lookupPostRequest host file songName =
    C.pack
        ( "POST /"
            ++ " HTTP/1.1\r\n\
               \Host: "
            ++ host
            ++ "\r\n\
               \Content-Type: "
            ++ customContentType
            ++ "\r\n\
               \Connection: close\r\n\
               \\r\n"
            ++ "p:"
            ++ file
            ++ "\r\n"
            ++ "n:"
            ++ songName
        )

getRequest :: String -> String -> ByteString
getRequest host path =
    C.pack
        ( "GET /"
            ++ path
            ++ " HTTP/1.1\r\n\
               \Host: "
            ++ host
            ++ "\r\n\
               \Connection: close\r\n\
               \\r\n\
               \"
        )

wranglerConfig :: String
wranglerConfig =
    "{\"name\": \"midi-server\",\
    \\"compatibility_date\": \"2026-12-09\",\
    \\"run_worker_first\": true,\
    \\"assets\": \\{\"directory\": \"./midi\",\"html_handling\": \"auto-trailing-slash\",\"not_found_handling\": \"none\"}}"