//go:build !js

package gitjobs

import (
	"bytes"
	"context"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/format/packfile"
	"github.com/go-git/go-git/v5/plumbing/format/pktline"
	"github.com/go-git/go-git/v5/plumbing/protocol/packp"
	"github.com/go-git/go-git/v5/plumbing/protocol/packp/capability"
	"github.com/go-git/go-git/v5/plumbing/transport"
	githttp "github.com/go-git/go-git/v5/plumbing/transport/http"
)

func TestCloneTransferRecoveryStatus(t *testing.T) {
	remotePath, latest := createTestRepository(t, 1)
	repo, err := git.PlainOpen(remotePath)
	if err != nil {
		t.Fatal(err)
	}
	head, err := repo.Head()
	if err != nil {
		t.Fatal(err)
	}
	commit, err := repo.CommitObject(head.Hash())
	if err != nil {
		t.Fatal(err)
	}
	file, err := commit.File("tracked.txt")
	if err != nil {
		t.Fatal(err)
	}
	hash := head.Hash()
	refs := packp.NewAdvRefs()
	refs.Prefix = [][]byte{[]byte("# service=git-upload-pack"), pktline.Flush}
	refs.Head = &hash
	refs.References[head.Name().String()] = hash
	if err := refs.Capabilities.Set(capability.Shallow); err != nil {
		t.Fatal(err)
	}
	var advertised, response bytes.Buffer
	if err := refs.Encode(&advertised); err != nil {
		t.Fatal(err)
	}
	encoder := pktline.NewEncoder(&response)
	if err := encoder.Encodef("shallow %s\n", hash); err != nil {
		t.Fatal(err)
	}
	if err := encoder.Flush(); err != nil {
		t.Fatal(err)
	}
	if err := encoder.EncodeString("NAK\n"); err != nil {
		t.Fatal(err)
	}
	packStart := response.Len()
	if _, err := packfile.NewEncoder(&response, repo.Storer, false).Encode(
		[]plumbing.Hash{hash, commit.TreeHash, file.Hash}, 0,
	); err != nil {
		t.Fatal(err)
	}

	for _, test := range []struct {
		name          string
		expectedError error
	}{
		{name: "slow but active"},
		{name: "stall", expectedError: githttp.ErrReadTimeout},
		{name: "truncated", expectedError: githttp.ErrReadInterrupted},
		{name: "missing repo", expectedError: transport.ErrRepositoryNotFound},
		{name: "canceled"},
	} {
		t.Run(test.name, func(t *testing.T) {
			const idle = 300 * time.Millisecond
			ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
			defer cancel()
			server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				if test.name == "missing repo" {
					http.NotFound(w, r)
					return
				}
				if r.URL.Path == "/info/refs" {
					w.Header().Set("Content-Type", "application/x-git-upload-pack-advertisement")
					_, _ = w.Write(advertised.Bytes())
					return
				}
				_, _ = io.Copy(io.Discard, r.Body)
				w.Header().Set("Content-Type", "application/x-git-upload-pack-result")
				payload := response.Bytes()
				switch test.name {
				case "slow but active":
					for offset := 0; offset < len(payload); offset += 16 {
						_, _ = w.Write(payload[offset:min(offset+16, len(payload))])
						w.(http.Flusher).Flush()
						time.Sleep(idle / 5)
					}
				case "stall":
					_, _ = w.Write(payload[:packStart+18])
					w.(http.Flusher).Flush()
					<-r.Context().Done()
				case "truncated":
					_, _ = w.Write(payload[:packStart+18])
				case "canceled":
					cancel()
				}
			}))
			defer server.Close()

			workspace := t.TempDir()
			command := "clone --depth 1 --no-tags --no-lfs --read-timeout " + idle.String() + " " + server.URL + " checkout"
			cmd, err := parseGitCommand(workspace, command)
			if err != nil {
				t.Fatal(err)
			}
			j := &job{ctx: ctx, req: cloneRequest{cmd: commandRequest{repoPath: workspace, parsed: cmd}}}
			runCommand(ctx, j)
			if test.name == "canceled" {
				if j.state != StateCanceled || j.data != nil {
					t.Fatalf("expected cancellation without retry, got %s, %+v", j.state, j.data)
				}
				return
			}
			if test.expectedError == nil {
				if j.state != StateDone || j.data["head"] != latest {
					t.Fatalf("clone failed: %s, %s, %+v", j.state, j.err, j.data)
				}
				if _, err := git.PlainOpen(filepath.Join(workspace, "checkout")); err != nil {
					t.Fatal(err)
				}
				return
			}
			if j.state != StateError || !strings.Contains(j.err, test.expectedError.Error()) {
				t.Fatalf("expected %v, got %s, %s", test.expectedError, j.state, j.err)
			}
			if got := j.data["retryable"] == true; got != (test.name != "missing repo") {
				t.Fatalf("unexpected retryable status: %+v", j.data)
			}
			entries, err := os.ReadDir(filepath.Join(workspace, "checkout"))
			if err != nil || len(entries) != 0 {
				t.Fatalf("failed clone left files in its target: %v, %v", entries, err)
			}
		})
	}
}
