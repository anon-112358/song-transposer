import { readFileSync, writeFileSync } from "node:fs";

class CodeError extends Error {
    /**
  * @param {String} msg
  * @param {number} code
  */
    constructor(msg, code) {
        this.message = code + ":" + msg
        this.name = "codeError";
        this.code = code
    }
}


export default {
    /**
   * @param {Request} r
   * @param {Env} env
   */
    async fetch(r, env) {
        const h = new Headers(r.headers);
        const m = r.method;
        const t = h.get("Content-Type");
        // reminder: use var customContentType later
        if (t === "application/custom" && m === "POST") {
            try { return (await go()) }
            catch (e) { return new Response(e.message, { status: e.code ?? 500 }); }
        }
        async function go() {
            const data = await r.text();

            const ps = data.match(/^p:(.+\.bin)$/);
            const ns = data.match(/^n:(.+)$/);
            if (!ps || !ns) throw new CodeError("regex match failed", 400);

            /** @type {Response} */
            const res = await env.ASSETS.fetch(new URL(ps[1], r.url));
            if (!res.ok) throw new CodeError(ps[1] + " not found", 400)

            const buffer = new Uint8Array(await res.arrayBuffer());
            const separatorIndex = buffer.indexOf(0)
            if (separatorIndex === -1) throw new CodeError("could not find null byte for file: " + ps[1], 500);

            const names = buffer.subarray(0, separatorIndex);
            const songs = buffer.subarray(separatorIndex + 1);
            if (!names || !songs) throw new CodeError("split failed on file: " + ps[1], 500);

            function convert(Uint8Arr) {
                var length = Uint8Arr.length;
                let buffer = Buffer.from(Uint8Arr);
                var result = buffer.readUIntLE(0, length);
                return result;
            }

            /**
             * @param {Array.<number>} array
             */

            function Utf8ArrayToStr(array) {
                var out, i, len, c;
                var char2, char3;

                out = "";
                len = array.length;
                i = 0;
                while (i < len) {
                    c = array[i++];
                    switch (c >> 4) {
                        case 0: case 1: case 2: case 3: case 4: case 5: case 6: case 7:
                            // 0xxxxxxx
                            out += String.fromCharCode(c);
                            break;
                        case 12: case 13:
                            // 110x xxxx   10xx xxxx
                            char2 = array[i++];
                            out += String.fromCharCode(((c & 0x1F) << 6) | (char2 & 0x3F));
                            break;
                        case 14:
                            // 1110 xxxx  10xx xxxx  10xx xxxx
                            char2 = array[i++];
                            char3 = array[i++];
                            out += String.fromCharCode(((c & 0x0F) << 12) |
                                ((char2 & 0x3F) << 6) |
                                ((char3 & 0x3F) << 0));
                            break;
                    }
                }

                return out;
            }

            /** @type {Array.<Array.<number>>} */
            let namesSplit = [[]];
            /** @type {Array.<Uint8Array.<ArrayBuffer>>} */
            let songsSplit = [];

            names.forEach(c => {
                // slash (/)
                if (!(c === 0b00101111)) {
                    namesSplit[namesSplit.length - 1].push(c)
                }
                else {
                    namesSplit.push([])
                }
            });

            let i = 0;

            while (i < songs.length) {
                const nbs = songs.subarray(i, i + 8);
                const newI = convert(nbs) + i;
                if (newI === i) throw new Error("newI == i in fetch")
                songsSplit.push(songs.subarray(i, newI));
                i = newI;
            }

            const namesSplitStrs = namesSplit.map((ss) => Utf8ArrayToStr(ss))
            const requestedI = namesSplitStrs.findIndex((s) => s === n)
            const bytes = songsSplit[requestedI]

            return new Response(bytes, {
                headers: { "content-type": "application/octet-stream" },
            });
        }
        return env.ASSETS.fetch(request);
    },
};