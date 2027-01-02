// 只用 mihomo 的出站协议，在 127.0.0.1 开一个 CONNECT 代理给 App 自己用。
// 不启动 mihomo 的规则、DNS、TUN，也不需要任何系统权限。
package main

/*
#include <stdlib.h>
*/
import "C"

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"net"
	"net/http"
	"sync"
	"time"
	"unsafe"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/common/convert"
	"github.com/metacubex/mihomo/common/yaml"
	CT "github.com/metacubex/mihomo/constant"
)

var (
	mu       sync.Mutex
	nodes    = map[string]CT.Proxy{}
	selected CT.Proxy
	listener net.Listener
)

// load 解析订阅内容：Clash YAML，或 base64 / 链接列表
func load(text string) (any, error) {
	var doc struct {
		Proxies []map[string]any `yaml:"proxies"`
	}
	buf := []byte(text)
	if err := yaml.Unmarshal(buf, &doc); err != nil || len(doc.Proxies) == 0 {
		list, err := convert.ConvertsV2Ray(buf)
		if err != nil {
			return nil, errors.New("无法识别订阅内容")
		}
		doc.Proxies = list
	}
	parsed := map[string]CT.Proxy{}
	names := []string{}
	for _, mapping := range doc.Proxies {
		p, err := adapter.ParseProxy(mapping)
		if err != nil {
			continue
		}
		if _, ok := parsed[p.Name()]; ok {
			continue
		}
		parsed[p.Name()] = p
		names = append(names, p.Name())
	}
	if len(names) == 0 {
		return nil, errors.New("订阅里没有可用节点")
	}
	mu.Lock()
	old := nodes
	nodes, selected = parsed, nil
	mu.Unlock()
	for _, p := range old {
		_ = p.Close()
	}
	return map[string]any{"names": names}, nil
}

// test 并发测速，返回能连通的节点延迟（毫秒）
func test(arg string) (any, error) {
	var req struct {
		URL     string   `json:"url"`
		Timeout int      `json:"timeout"`
		Names   []string `json:"names"`
	}
	if err := json.Unmarshal([]byte(arg), &req); err != nil {
		return nil, err
	}
	delays := map[string]int{}
	var (
		wg     sync.WaitGroup
		result sync.Mutex
	)
	limit := make(chan struct{}, 16)
	for _, name := range req.Names {
		mu.Lock()
		p := nodes[name]
		mu.Unlock()
		if p == nil {
			continue
		}
		wg.Add(1)
		limit <- struct{}{}
		go func(name string, p CT.Proxy) {
			defer wg.Done()
			defer func() { <-limit }()
			ctx, cancel := context.WithTimeout(context.Background(), time.Duration(req.Timeout)*time.Millisecond)
			defer cancel()
			if d, err := p.URLTest(ctx, req.URL, nil); err == nil {
				result.Lock()
				delays[name] = int(d)
				result.Unlock()
			}
		}(name, p)
	}
	wg.Wait()
	return map[string]any{"delays": delays}, nil
}

// alive 检查本地监听是否还在（iOS 挂起后可能被系统回收）
func alive(l net.Listener) bool {
	c, err := net.DialTimeout("tcp", l.Addr().String(), 500*time.Millisecond)
	if err != nil {
		return false
	}
	_ = c.Close()
	return true
}

// selectNode 切换节点，返回本地代理端口
func selectNode(name string) (any, error) {
	mu.Lock()
	defer mu.Unlock()
	p := nodes[name]
	if p == nil {
		return nil, errors.New("节点不存在")
	}
	selected = p
	if listener != nil && !alive(listener) {
		_ = listener.Close()
		listener = nil
	}
	if listener == nil {
		l, err := net.Listen("tcp", "127.0.0.1:0")
		if err != nil {
			return nil, err
		}
		listener = l
		server := &http.Server{Handler: http.HandlerFunc(handle), ReadHeaderTimeout: 10 * time.Second}
		go func() { _ = server.Serve(l) }()
	}
	return map[string]any{"port": listener.Addr().(*net.TCPAddr).Port}, nil
}

// handle 只处理 HTTPS 的 CONNECT
func handle(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodConnect {
		http.Error(w, "CONNECT only", http.StatusMethodNotAllowed)
		return
	}
	mu.Lock()
	p := selected
	mu.Unlock()
	if p == nil {
		http.Error(w, "no node", http.StatusBadGateway)
		return
	}
	metadata := &CT.Metadata{NetWork: CT.TCP}
	if err := metadata.SetRemoteAddress(r.Host); err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	ctx, cancel := context.WithTimeout(r.Context(), 10*time.Second)
	defer cancel()
	remote, err := p.DialContext(ctx, metadata)
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadGateway)
		return
	}
	hijacker, ok := w.(http.Hijacker)
	if !ok {
		_ = remote.Close()
		return
	}
	client, buffered, err := hijacker.Hijack()
	if err != nil {
		_ = remote.Close()
		return
	}
	if _, err = client.Write([]byte("HTTP/1.1 200 Connection established\r\n\r\n")); err != nil {
		_ = client.Close()
		_ = remote.Close()
		return
	}
	done := make(chan struct{}, 2)
	go func() { _, _ = io.Copy(remote, buffered); done <- struct{}{} }()
	go func() { _, _ = io.Copy(client, remote); done <- struct{}{} }()
	<-done
	_ = client.Close()
	_ = remote.Close()
}

func dispatch(method, arg string) (any, error) {
	switch method {
	case "load":
		return load(arg)
	case "test":
		return test(arg)
	case "select":
		return selectNode(arg)
	default:
		return nil, errors.New("unknown method")
	}
}

//export PiliClashCall
func PiliClashCall(method, arg *C.char) (out *C.char) {
	defer func() {
		// 不能让内核的 panic 带崩整个 App
		if recover() != nil {
			out = C.CString(`{"error":"代理内核出错"}`)
		}
	}()
	value, err := dispatch(C.GoString(method), C.GoString(arg))
	if err != nil {
		value = map[string]any{"error": err.Error()}
	}
	data, _ := json.Marshal(value)
	return C.CString(string(data))
}

//export PiliClashFree
func PiliClashFree(ptr *C.char) {
	C.free(unsafe.Pointer(ptr))
}

func main() {}
