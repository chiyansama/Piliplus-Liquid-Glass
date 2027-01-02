module pili_clash

go 1.22

require github.com/metacubex/mihomo v1.19.36

// mihomo 自己的 replace 在依赖里不生效，需要照抄
replace google.golang.org/protobuf => github.com/metacubex/protobuf-go v0.0.0-20260306035419-7ceee0674686
