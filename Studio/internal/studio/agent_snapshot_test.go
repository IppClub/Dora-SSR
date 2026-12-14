package studio

import "testing"

func TestLaunchSnapshotOwnsIndexedBytes(t *testing.T) {
	source := AgentSnapshot{Files: []AgentFile{
		{Path: "a", Bytes: []byte("first")},
		{Path: "a", Bytes: []byte("duplicate")},
		{Path: "b", Bytes: []byte("second")},
	}}
	snapshot := cloneSnapshot(source)
	source.Files[0].Bytes[0] = 'X'
	if string(snapshot.fileByPath["a"]) != "first" || string(snapshot.fileByPath["b"]) != "second" {
		t.Fatal("lookup must retain the first match and isolate the original bytes")
	}
	if _, ok := snapshot.fileByPath["missing"]; ok {
		t.Fatal("unexpected file")
	}
}
