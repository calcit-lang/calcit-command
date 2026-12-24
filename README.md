## Calcit Command

> binds to `std::process:command` and provides a portable Static Core CLI argument parser (`command.args`)

在 <a href="https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit-command" target="_blank" rel="noopener noreferrer">Calcit Viewer</a> 中在线浏览 `calcit.cirru` 源码。

当前源码面向 Calcit **0.78.0**（`deps.cirru` 声明模块版本 **0.1.1**），提供 100% 纯 Static Core 的跨后端 CLI 参数解析器 `command.args`（Native / JS / WASM 通用）与基于核心 `get-args` 的显式 `:schema` 入口辅助 `command.cli/parse-current-args`（兼容 Native 脚本与 WASI）。历史正式版 **0.1.0** 配对 Calcit **0.76.1**，**0.0.33** 配对正式 Calcit **0.66.0**；已发布的 0.0.32 对应预发布 Calcit 0.66.0-rc.1，已发布的 0.0.31 对应预发布 Calcit 0.65.0-rc.1，已发布的 0.0.30 对应正式 Calcit 0.64.0，已发布的 0.0.29 对应预发布 Calcit 0.62.0-alpha.5，已发布的 0.0.28 对应 Calcit 0.58.2，已发布的 0.0.27 对应 Calcit 0.58.1，已发布的 0.0.26 对应 Calcit 0.58.0，0.0.25 对应 Calcit 0.57.0，0.0.24 对应 Calcit 0.53.0。请同步 CLI 并通过 Caps 安装，由 Caps 构建当前平台的原生库。已发布的 0.0.20 对应 Calcit 0.37.0。

`run-command` 接收 String 命令名和可选 `Option (List String)` 参数列表（不再使用已在 Calcit 0.65.0 移除的用户变长 `& args`），返回 UTF-8 stdout，执行失败沿用原错误处理。原生库继续使用 C-safe buffer ABI v1，Cargo crate 版本仍为 0.0.13。

API 设计: https://github.com/calcit-lang/calcit/discussions/116 .

### Usages

APIs:

```cirru
command.core/run-command |git $ Some $ [] |rev-parse |HEAD
```

### Portable CLI Argument Parser (`command.args` / `command.cli`)

`command.args` is a 100% pure Static Core argument parser (`List String -> Result ParsedCommand CliParseError`) with no native dylib dependency. It runs identically on Native, JS, and WASM/WASI, supporting subcommands, `--long-flag`, `--key=value`, `-s` short flags (including grouped boolean flags such as `-vf`), positional arguments, the `--` terminator, and generated `--help` usage text (`format-usage`).

For Native scripts and WASI CLI binaries, `command.cli/parse-current-args` wraps core `(get-args)` and passes `(rest (get-args))` (the arguments after `argv[0]` or a leading `--` separator) to `command.args/parse-args`:

```bash
calcit --script tool.cirru -- --flag val
```

```cirru
ns app.tool $ :require
  command.args :refer $ CliSpec SubcommandSpec value-flag format-error
  command.cli :refer $ parse-current-args

defn run-tool! () $ let
    flags $ [] $ value-flag |flag (Some |f) "|Target flag value"
    subs $ assert-type ([]) (List SubcommandSpec)
    spec $ CliSpec :name |tool :description "|Script CLI demo" :flags flags :subcommands subs
  match (parse-current-args spec)
    (:ok parsed) (:options parsed)
    (:err err)
      do
        eprintln $ format-error err
        {}
```

```cirru
ns app.cli $ :require $ command.args :refer (CliSpec FlagSpec SubcommandSpec bool-flag value-flag parse-args format-usage)

let
    flags $ []
      bool-flag |verbose (Some |v) "|Enable verbose logging"
      value-flag |output (Some |o) "|Output file path"
    subs $ assert-type ([]) (List SubcommandSpec)
    spec $ CliSpec :name |my-tool :description "|Portable Calcit CLI" :flags flags :subcommands subs
  parse-args spec $ [] |--verbose |--output=dist/out.wasm |input.cirru
```

See [Process execution boundary](docs/process-execution.md) for blocking,
output, error, and realtime-application placement rules. The page is indexed
by `calcit docs read/search`.

Install with `caps add calcit-lang/calcit-command@<tag>` and run `caps`. Caps builds the native library for the current platform. The project-local
`.calcit/modules/` view points at the versioned global module store. To build
from source, run `sh build.sh` in a checkout of this module.

The native library exports the C-safe buffer FFI v1 protocol. This module source
uses the Calcit 0.78.0 declared in deps.cirru.
Shared descriptors, buffer ownership, Cirru EDN transport,
and adapters come from
[`calcit_native_ffi`](https://github.com/calcit-lang/calcit-native-ffi).

当前源码使用 deps.cirru 声明的正式版本 0.78.0；共享 `calcit_native_ffi`
维护 descriptor、buffer ownership、Cirru EDN transport 与 adapter，不再在本
仓库复制协议模板。Legacy Rust ABI symbols are intentionally no longer exported.

### Workflow

https://github.com/calcit-lang/dylib-workflow

### License

MIT
