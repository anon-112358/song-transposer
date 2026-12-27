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
        ( "GET /api"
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
    \\"main\": \"./worker.js\",\
    \\"assets\": {\"directory\": \"./midi\",\"run_worker_first\": true,\"binding\": \"ASSETS\",\"html_handling\": \"auto-trailing-slash\",\"not_found_handling\": \"none\"}}"

workerJsCodeFileName :: String
workerJsCodeFileName = "worker.js"

workerJsCode :: String
workerJsCode =
    "\
    \\n\
    \class CodeError extends Error {\n\
    \    /**\n\
    \  * @param {String} msg\n\
    \  * @param {number} code\n\
    \  */\n\
    \    constructor(msg, code) {\n\
    \        super(code + \":\" + msg);\n\
    \        this.name = \"codeError\";\n\
    \        this.code = code;\n\
    \    }\n\
    \}\n\
    \\n\
    \\n\
    \export default {\n\
    \    /**\n\
    \   * @param {Request} r\n\
    \   * @param {Env} env\n\
    \   */\n\
    \    async fetch(r, env) {\n\
    \        const h = new Headers(r.headers);\n\
    \        const m = r.method;\n\
    \        const t = h.get(\"Content-Type\");\n\
    \        if (t === \""
        ++ customContentType
        ++ "\" && m === \"POST\") {\n\
           \            try { return (await go()) }\n\
           \         catch (e) {\n\
           \             const validStatus = (typeof e?.code === \"number\" && e.code >= 200 && e.code <= 599) ? e.code : 500;\n\
           \             return new Response(e.code + \":\" + e.message + \"\\n\" + e.stack + \"\\n\", { status: validStatus }); }\n\
           \        }\n\
           \        async function go() {\n\
           \            const data = await r.text();\n\
           \\n\
           \            const ps = data.match(/p:(.+\\.bin)/);\n\
           \            const ns = data.match(/n:(.+)/);\n\
           \            if (!ps || !ns) throw new CodeError(\"regex match failed\", 400);\n\
           \\n\
           \            /** @type {Response} */\n\
           \            const res = await env.ASSETS.fetch(new URL(ps[1], r.url));\n\
           \            if (!res.ok) throw new CodeError(ps[1] + \" not found\", 400)\n\
           \\n\
           \            const buffer = new Uint8Array(await res.arrayBuffer());\n\
           \            const separatorIndex = buffer.indexOf(0)\n\
           \            if (separatorIndex === -1) throw new CodeError(\"could not find null byte for file: \" + ps[1], 500);\n\
           \\n\
           \            const names = buffer.subarray(0, separatorIndex);\n\
           \            const songs = buffer.subarray(separatorIndex + 1);\n\
           \            if (!names || !songs) throw new CodeError(\"split failed on file: \" + ps[1], 500);\n\
           \\n\
           \            function convert(Uint8Arr) {\n\
           \                let buffer = Buffer.from(Uint8Arr);\n\
           \                let result = buffer.readBigUInt64LE(0);\n\
           \                return Number(result);\n\
           \            }\n\
           \\n\
           \            /**\n\
           \             * @param {Array.<number>} array\n\
           \             */\n\
           \\n\
           \            function Utf8ArrayToStr(array) {\n\
           \                var out, i, len, c;\n\
           \                var char2, char3;\n\
           \\n\
           \                out = \"\";\n\
           \                len = array.length;\n\
           \                i = 0;\n\
           \                while (i < len) {\n\
           \                    c = array[i++];\n\
           \                    switch (c >> 4) {\n\
           \                        case 0: case 1: case 2: case 3: case 4: case 5: case 6: case 7:\n\
           \                            // 0xxxxxxx\n\
           \                            out += String.fromCharCode(c);\n\
           \                            break;\n\
           \                        case 12: case 13:\n\
           \                            // 110x xxxx   10xx xxxx\n\
           \                            char2 = array[i++];\n\
           \                            out += String.fromCharCode(((c & 0x1F) << 6) | (char2 & 0x3F));\n\
           \                            break;\n\
           \                        case 14:\n\
           \                            // 1110 xxxx  10xx xxxx  10xx xxxx\n\
           \                            char2 = array[i++];\n\
           \                            char3 = array[i++];\n\
           \                            out += String.fromCharCode(((c & 0x0F) << 12) |\n\
           \                                ((char2 & 0x3F) << 6) |\n\
           \                                ((char3 & 0x3F) << 0));\n\
           \                            break;\n\
           \                    }\n\
           \                }\n\
           \\n\
           \                return out;\n\
           \            }\n\
           \\n\
           \            /** @type {Array.<Array.<number>>} */\n\
           \            let namesSplit = [[]];\n\
           \            /** @type {Array.<Uint8Array.<ArrayBuffer>>} */\n\
           \            let songsSplit = [];\n\
           \\n\
           \            names.forEach(c => {\n\
           \                // slash (/)\n\
           \                if (!(c === 0b00101111)) {\n\
           \                    namesSplit[namesSplit.length - 1].push(c)\n\
           \                }\n\
           \                else {\n\
           \                    namesSplit.push([])\n\
           \                }\n\
           \            });\n\
           \            console.log(\"namesSplitLen:\", namesSplit.length);\n\
           \            console.log(\"songsSplitLen:\", songsSplit.length);\n\
           \\n\
           \            let i = 0;\n\
           \\n\
           \            while (i < songs.length) {\n\
           \                const nbs = songs.subarray(i, i + 8);\n\
           \                const newI = convert(nbs) + i + 8;\n\
           \                if (newI === i) throw new CodeError(\"newI == i in fetch\", 500)\n\
           \                songsSplit.push(songs.subarray(i, newI));\n\
           \                // console.log(\"pushed song of len:\", songsSplit[songsSplit.length - 1].length);\n\
           \                i = newI;\n\
           \            }\n\
           \\n\
           \            const namesSplitStrs = namesSplit.map((ss) => Utf8ArrayToStr(ss))\n\
           \            console.log(\"namesSplitStrs len:\", namesSplitStrs.length);\n\
           \            const requestedI = namesSplitStrs.findIndex((s) => s === ns[1])\n\
           \            console.log(\"index found: \", requestedI);\n\
           \            const bytes = songsSplit[requestedI]\n\
           \            console.log(\"output bytes len:\", bytes.length);\n\
           \\n\
           \            return new Response(bytes, {\n\
           \                headers: { \"content-type\": \"application/octet-stream\" },\n\
           \            });\n\
           \        }\n\
           \        return new Response(\"Not Found\", { status: 404 });\n\
           \    },\n\
           \};"
