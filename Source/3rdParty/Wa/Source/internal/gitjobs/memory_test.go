//go:build !js

package gitjobs

import (
	"bytes"
	"errors"
	"io"
	"math/rand"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"testing/iotest"

	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/format/packfile"
	"github.com/go-git/go-git/v5/plumbing/storer"
)

func TestBoundedPreview(t *testing.T) {
	for _, tc := range []struct{ input, mode string }{
		{"", "empty"},
		{strings.Repeat("x", (32<<10)-1) + "多萝🎮", "diff"},
		{strings.Repeat("a", maxPreviewDiffBytes), "diff"},
		{strings.Repeat("a", maxPreviewDiffBytes) + "多", "large"},
		{strings.Repeat("a", maxPreviewDiffBytes) + "\x00more", "binary"},
		{"truncated\xe4\xb8", "binary"},
		{"raw\x00" + strings.Repeat("x", maxPreviewDiffBytes), "binary"},
	} {
		p, err := readPreview(strings.NewReader(tc.input))
		if err != nil {
			t.Fatal(err)
		}
		result := previewResult(map[string]any{}, diffPreview{}, p)
		if result["mode"] != tc.mode || p.size != int64(len(tc.input)) {
			t.Fatalf("size %d expected %s got %v size %d", len(tc.input), tc.mode, result["mode"], p.size)
		}
		if tc.mode == "diff" && string(p.text) != tc.input {
			t.Fatal("text changed")
		}
		if (tc.mode == "binary" || tc.mode == "large") && p.text != nil {
			t.Fatal("retained preview")
		}
	}
	p, err := readPreview(iotest.OneByteReader(strings.NewReader("多萝🎮")))
	if err != nil || p.binary || string(p.text) != "多萝🎮" {
		t.Fatal(p, err)
	}
	if _, err = readPreview(iotest.ErrReader(io.ErrUnexpectedEOF)); !errors.Is(err, io.ErrUnexpectedEOF) {
		t.Fatal(err)
	}
}

func TestLargeGitAssets(t *testing.T) {
	dir, _ := createTestRepository(t, 1)
	src, err := git.PlainOpen(dir)
	if err != nil {
		t.Fatal(err)
	}
	wt, err := src.Worktree()
	if err != nil {
		t.Fatal(err)
	}
	data := make([]byte, 2<<20)
	rand.New(rand.NewSource(73)).Read(data)
	var hashes []plumbing.Hash
	for i, name := range []string{"one", "two", "three"} {
		data[1024*i]++
		if err := os.WriteFile(filepath.Join(dir, name), data, 0644); err != nil {
			t.Fatal(err)
		}
		hash, err := wt.Add(name)
		if err != nil {
			t.Fatal(err)
		}
		hashes = append(hashes, hash)
		if pointer, err := readIndexPointer(src, name); err != nil || pointer != nil {
			t.Fatal("not a pointer", err)
		}
	}
	for _, ofs := range []bool{true, false} {
		dst, err := git.PlainInit(t.TempDir(), false)
		if err != nil {
			t.Fatal(err)
		}
		w, err := dst.Storer.(storer.PackfileWriter).PackfileWriter()
		if err != nil {
			t.Fatal(err)
		}
		_, err = packfile.NewEncoder(w, src.Storer, ofs).Encode(hashes, 10)
		closeErr := w.Close()
		if err != nil || closeErr != nil {
			t.Fatal(err, closeErr)
		}
		for _, h := range hashes {
			blob, err := dst.BlobObject(h)
			if err != nil {
				t.Fatal(err)
			}
			r, err := blob.Reader()
			if err != nil {
				t.Fatal(err)
			}
			var out bytes.Buffer
			_, err = io.Copy(&out, r)
			closeErr = r.Close()
			if err != nil || closeErr != nil || plumbing.ComputeHash(plumbing.BlobObject, out.Bytes()) != h {
				t.Fatalf("bad blob %s: %v %v", h, err, closeErr)
			}
		}
	}
}

func TestPreviewWorktreeAndIndex(t *testing.T) {
	dir, _ := createTestRepository(t, 1)
	data := bytes.Repeat([]byte("x"), maxPreviewDiffBytes+1)
	path := filepath.Join(dir, "tracked.txt")
	if err := os.WriteFile(path, data, 0644); err != nil {
		t.Fatal(err)
	}
	cmd := gitCommand{paths: []string{"tracked.txt"}}
	result, err := execDiff(dir, cmd)
	if err != nil || result["mode"] != "large" {
		t.Fatal(result["mode"], err)
	}
	data[len(data)-1] = 0
	if err := os.WriteFile(path, data, 0644); err != nil {
		t.Fatal(err)
	}
	repo, err := git.PlainOpen(dir)
	if err != nil {
		t.Fatal(err)
	}
	wt, err := repo.Worktree()
	if err != nil {
		t.Fatal(err)
	}
	if _, err = wt.Add("tracked.txt"); err != nil {
		t.Fatal(err)
	}
	cmd.staged = true
	result, err = execDiff(dir, cmd)
	if err != nil || result["mode"] != "binary" || result["newSize"] != int64(len(data)) {
		t.Fatal(result["mode"], result["newSize"], err)
	}
}
