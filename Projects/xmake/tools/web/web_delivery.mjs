import {createHash} from "node:crypto";
import {gzipSync} from "node:zlib";

export function delivery(path, url, data, compress = false) {
	const file = {path, url, size: data.byteLength, sha256: createHash("sha256").update(data).digest("hex")};
	if (compress) {
		const packed = gzipSync(data, {level: 6});
		if (packed.byteLength < data.byteLength) {
			return {
				file: {...file, url: url + ".gz.bin", encoding: "gzip", encodedSize: packed.byteLength},
				bytes: packed,
			};
		}
	}
	return {file, bytes: data};
}
