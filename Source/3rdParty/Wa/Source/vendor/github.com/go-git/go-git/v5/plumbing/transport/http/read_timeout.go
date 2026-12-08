package http

import (
	"context"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"time"
)

var (
	ErrReadTimeout     = errors.New("Git HTTP transfer timed out waiting for data")
	ErrReadInterrupted = errors.New("Git HTTP transfer was interrupted")
)

type readTimeoutKey struct{}

type readTimeout struct {
	limit  time.Duration
	cancel context.CancelCauseFunc
}

// WithReadTimeout bounds each wait for a response or body read. Time the
// caller spends processing received data does not count toward the timeout.
func WithReadTimeout(ctx context.Context, limit time.Duration) (context.Context, context.CancelFunc) {
	ctx, cancel := context.WithCancelCause(ctx)
	return context.WithValue(ctx, readTimeoutKey{}, readTimeout{limit, cancel}), func() { cancel(nil) }
}

func doRequest(client *http.Client, req *http.Request) (*http.Response, error) {
	timeout, enabled := req.Context().Value(readTimeoutKey{}).(readTimeout)
	if !enabled {
		return client.Do(req)
	}
	timer := timeout.start()
	res, err := client.Do(req)
	timer.Stop()
	if err != nil {
		var networkError net.Error
		if errors.Is(err, io.EOF) || errors.Is(err, io.ErrUnexpectedEOF) ||
			(errors.As(err, &networkError) && networkError.Timeout()) {
			timeout.interrupt(err)
		}
		return nil, err
	}
	res.Body = &timedBody{ReadCloser: res.Body, timeout: timeout}
	return res, nil
}

func (t readTimeout) start() *time.Timer {
	return time.AfterFunc(t.limit, func() { t.cancel(ErrReadTimeout) })
}

func (t readTimeout) interrupt(err error) {
	t.cancel(fmt.Errorf("%w: %w", ErrReadInterrupted, err))
}

type timedBody struct {
	io.ReadCloser
	timeout readTimeout
}

func (b *timedBody) Read(p []byte) (int, error) {
	timer := b.timeout.start()
	defer timer.Stop()
	n, err := b.ReadCloser.Read(p)
	if err != nil && err != io.EOF {
		b.timeout.interrupt(err)
	}
	return n, err
}
