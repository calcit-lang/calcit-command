## Calcit Command

> binds to `std::process:command`

正式版 **0.0.33** 配对正式 Calcit **0.66.0**；已发布的 0.0.32 对应预发布 Calcit 0.66.0-rc.1，已发布的 0.0.31 对应预发布 Calcit 0.65.0-rc.1，已发布的 0.0.30 对应正式 Calcit 0.64.0，已发布的 0.0.29 对应预发布 Calcit 0.62.0-alpha.5，已发布的 0.0.28 对应 Calcit 0.58.2，已发布的 0.0.27 对应 Calcit 0.58.1，已发布的 0.0.26 对应 Calcit 0.58.0，0.0.25 对应 Calcit 0.57.0，0.0.24 对应 Calcit 0.53.0。请同步 CLI 并通过 Caps 安装，由 Caps 构建当前平台的原生库。已发布的 0.0.20 对应 Calcit 0.37.0。

`run-command` 接收 String 命令名和可选 `Option (List String)` 参数列表（不再使用已在 Calcit 0.65.0 移除的用户变长 `& args`），返回 UTF-8 stdout，执行失败沿用原错误处理。原生库继续使用 C-safe buffer ABI v1，Cargo crate 版本仍为 0.0.13。

API 设计: https://github.com/calcit-lang/calcit/discussions/116 .

### Usages

APIs:

```cirru
command.core/run-command |git $ Some $ [] |rev-parse |HEAD
```

See [Process execution boundary](docs/process-execution.md) for blocking,
output, error, and realtime-application placement rules. The page is indexed
by `calcit docs read/search`.

Install with `caps add calcit-lang/calcit-command@<tag>` and run `caps`. Caps builds the native library for the current platform. The project-local
`.calcit/modules/` view points at the versioned global module store. To build
from source, run `sh build.sh` in a checkout of this module.

The native library exports the C-safe buffer FFI v1 protocol. This module release
uses the Calcit 0.66.0 declared in deps.cirru.
Shared descriptors, buffer ownership, Cirru EDN transport,
and adapters come from
[`calcit_native_ffi`](https://github.com/calcit-lang/calcit-native-ffi).

当前源码使用 deps.cirru 声明的正式版本 0.66.0；共享 `calcit_native_ffi`
维护 descriptor、buffer ownership、Cirru EDN transport 与 adapter，不再在本
仓库复制协议模板。Legacy Rust ABI symbols are intentionally no longer exported.

### Workflow

https://github.com/calcit-lang/dylib-workflow

### License

MIT
