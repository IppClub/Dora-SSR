//go:build !js

package gitjobs

import (
	"bytes"
	"io"
	"unicode/utf8"
)

type diffPreview struct {
	text   []byte
	size   int64
	binary bool
}

// Keep at most the preview budget. Continue checking oversized text for
// invalid UTF-8 or NUL so binary previews still report exact byte counts.
func readPreview(r io.Reader) (diffPreview, error) {
	var p diffPreview
	buf := make([]byte, 32<<10)
	carry := 0
	for {
		n, err := r.Read(buf[carry:])
		if err != nil && err != io.EOF {
			return diffPreview{}, err
		}
		if n == 0 && err == nil {
			continue
		}
		p.size += int64(n)
		if p.size <= maxPreviewDiffBytes {
			p.text = append(p.text, buf[carry:carry+n]...)
		} else {
			p.text = nil
		}
		data := buf[:carry+n]
		end := len(data)
		if err == nil {
			// Leave an incomplete final code point for the next block.
			i := end - 1
			for i > 0 && end-i < utf8.UTFMax && !utf8.RuneStart(data[i]) {
				i--
			}
			if !utf8.FullRune(data[i:]) {
				end = i
			}
		}
		if bytes.IndexByte(data[:end], 0) >= 0 || !utf8.Valid(data[:end]) {
			p.binary = true
			p.text = nil
			rest, err := io.Copy(io.Discard, r)
			p.size += rest
			return p, err
		}
		if err != nil {
			return p, nil
		}
		carry = copy(buf, data[end:])
	}
}

func previewResult(result map[string]any, old, next diffPreview) map[string]any {
	switch {
	case old.binary || next.binary:
		result["mode"], result["binary"] = "binary", true
		result["oldSize"], result["newSize"] = old.size, next.size
	case old.size+next.size > maxPreviewDiffBytes:
		result["mode"], result["message"] = "large", "File is too large to preview"
	default:
		result["mode"] = "diff"
		if bytes.Equal(old.text, next.text) {
			result["mode"] = "empty"
		}
		result["oldText"], result["newText"] = string(old.text), string(next.text)
	}
	return result
}
