# 变更记录

## 2026-12-23 · SSH 复制到 WezTerm

[剪贴板配置](lua/plugins/clipboard.lua) 在 SSH 下通过 Neovim 内置 OSC 52 把普通复制操作发送到本机剪贴板，保留远端 `p`、`P` 与 Yanky 历史。本地继续使用 `unnamedplus`。用户已确认 tmux 启用 `set-clipboard on` 后复制成功，已移除临时调试输出。详见 [SSH 剪贴板](PLUGIN_REVIEW.md#ssh-剪贴板)。

## 2026-12-23 · Neovim 0.12.7 / lazy.nvim 11.17.5

本次以 `37092c0` 为对照，调整了 23 个 Lua 文件，其中删除了只包含重复设置的 `lua/lsp/bash.lua`。另行修复了本机的 fzf 原生库和四个 Tree-sitter 解析器。**已有的 Neovim 进程需要重启，才能加载新的原生库。**

### 日常使用会注意到的变化

| 场景 | 现在的行为 |
| --- | --- |
| 保存 Go 文件 | 先让 gopls 整理导入，再格式化。语言服务重连后，保存回调仍只有一个。 |
| 在新旧 TypeScript 项目之间切换 | 两种服务都安装时，按项目选择 `tsc` 或 `ts_ls`。同一文件只交给其中一个。 |
| 编辑 `hosts` 后切回代码 | `hosts` 里禁用补全，Tab 用于列对齐。其他缓冲区的补全键不再被覆盖。 |
| 使用 Emmet 和 Go 快捷键 | `<C-y>,` 只在 HTML、TypeScript 文件展开缩写，逗号是按键的一部分。`<Esc>e` 只在 Go 源文件生成错误处理代码。 |
| 在插入模式按 `<Esc>c` | 有 Copilot 建议时接受建议。没有建议时输入回车，避免插入字面文本 `<CR>`。 |
| 查看状态栏 | Lightline 显示磁盘文件的字节数和当前缓冲区的 Git 分支。无法获取时相应位置留空。 |
| 首次按 `<C-p>` 或空格加 `l` | 分别按需加载 Telescope 和 Leap。搜索仍优先使用 Git，双字符跳转仍限定当前窗口。 |

### 启动与插件依赖

- [lua/config/lazy.lua](lua/config/lazy.lua) 原来只把预期安装目录加入 `runtimepath`，新机器缺少 lazy.nvim 时会在 `require("lazy")` 处失败。现在先用 `vim.uv.fs_stat` 检查目录，缺失时用 Git 克隆 `stable` 分支，等待完成并报告失败原因。已有安装不会因此重新克隆。保留空格前导键、反斜杠局部前导键、关闭自动检查和关闭配置变动检测的设置。
- 本次核对了锁文件里的 33 个条目，包含 lazy.nvim 和间接依赖。移除两项未使用的声明后，本机实际配置有 31 个条目。保留 `lazy-lock.json`、现有插件版本和安装目录。以后 lazy.nvim 重写锁文件时，旧条目可能消失。
- `init.lua`、`restore.sh` 和 `autoload/lightline/colorscheme/zhengkai.vim` 保持原样。维护方法见 [AGENTS.md](AGENTS.md)，替代插件和迁移取舍见 [PLUGIN_REVIEW.md](PLUGIN_REVIEW.md)。

### LSP 启用、按键与保存

改动集中在 [lua/plugins/lsp.lua](lua/plugins/lsp.lua) 和 [lua/lsp/common.lua](lua/lsp/common.lua)。

1. **只启用可用的服务。** 原先直接把 `vim.fn.executable()` 的结果放进 `if`。Lua 把数字 `0` 也视为真，因此缺少程序时仍会尝试启动。现在统一检查 `== 1`，通过 `vim.lsp.enable()` 启用 PATH 中存在的服务。
2. **保留插件自带命令。** 原先各语言的 `on_attach` 会覆盖 nvim-lspconfig 自带的回调。现在用 `UserLsp` 组监听 `LspAttach`，只给配置清单内的客户端追加个人键位。这样能保留 clangd 的源文件和头文件切换、Pyright 的导入整理、`ts_ls` 的源码操作等命令。
3. **统一补全能力和位置编码。** 将 `cmp-nvim-lsp` 声明为 nvim-lspconfig 的依赖，通过 `vim.lsp.config("*", ...)` 设置公共补全能力，覆盖原先遗漏的 Python。移除公共配置中固定的 `offsetEncoding = { "utf-16" }`，按客户端实际协商的编码构造请求和应用编辑。
4. **更新 0.12 参数。** 键位和自动命令的局部作用域从 `buffer` 改为 `buf`。LSP 查询、格式化等接口按各自签名继续使用 `bufnr`。保留 `gD`、`gy`、`gi`、`gd`、`gr`、`K`、`rn`、`[d`、`]d`、`ca` 和 `gl`。全局 `<C-d>` 仍显示当前行完整诊断，严重程度名称改由 `vim.diagnostic.severity` 提供。
5. **避免重复格式化。** 每次连接格式化服务时，先清除本组在该缓冲区的旧 `BufWritePre`，再注册一次。保存时查找仍在线的客户端，按 ID 选定一个，并检查是否支持格式化。该机制只管理 LSP 保存回调，原有空白清理和备份逻辑仍独立执行。

| 客户端 | 启用所需程序 | 本次配置的保存行为 |
| --- | --- | --- |
| `gopls` | `gopls` | 仅 `go` 文件先整理导入，超时 1 秒。`go` 和 `gomod` 均按服务能力格式化，超时 1 秒。 |
| `tsc` | `tsc`，原生 LSP 需要 TypeScript 7 或更新版本 | 格式化，超时 1 秒。 |
| `ts_ls` | `typescript-language-server` 和可用的 `tsserver.js` | 为冷启动加载项目留出时间，每次保存的格式化等待上限为 6 秒。 |
| `clangd`、`lua_ls` | `clangd`、`lua-language-server` | 格式化，超时 1 秒。 |
| `pyright`、`bashls` | `pyright-langserver`、`bash-language-server` | 不新增保存格式化。 |

#### TypeScript、JavaScript 和其他语言

- [lua/lsp/ts.lua](lua/lsp/ts.lua) 解决了本机 TypeScript 7.1.2 缺少 `tsserver.js` 导致 `ts_ls` 初始化失败的问题。两种命令都可用时，先向上查找 `node_modules/typescript/package.json`。同一安装下有可读的 `lib/tsserver.js` 就选择 `ts_ls`，否则选择原生 `tsc`。
- 未找到项目内的 TypeScript 时，第一次打开相关文件会执行 `tsc --version`，最多等待 2 秒并缓存判断结果。主版本 7 及以上走 `tsc`，其他情况走 `ts_ls`。选定服务后仍调用上游的项目根目录判断，保留 Deno 排除规则。只安装一种服务时沿用该服务的上游配置。
- [lua/lsp/cpp.lua](lua/lsp/cpp.lua) 保留 C/C++ 文件类型、`build` 编译数据库目录、后台索引、clang-tidy、头文件插入和详细补全参数。移除重复的映射、补全能力和保存回调。
- [lua/lsp/lua.lua](lua/lsp/lua.lua) 将 LuaLS 的额外索引范围从整个 `runtimepath` 收窄到 `$VIMRUNTIME`，减少扫描全部插件的开销。保留 LuaJIT、全局 `vim`、关闭第三方库检查和遥测。插件内部的类型定义可能需要单独加入索引。
- [lua/lsp/python.lua](lua/lsp/python.lua) 只覆盖 `diagnosticMode = "workspace"`。自动搜索路径和从库代码读取类型沿用锁定版本的默认值。
- 删除 `lua/lsp/bash.lua`。原文件只有公共键位和补全设置，`bashls` 仍由统一入口启用，继续支持 `bash` 和 `sh`。

#### Go 工具与文档跳转

- [lua/plugins/golang.lua](lua/plugins/golang.lua) 去掉 `CmdlineEnter` 触发条件。仅在能找到 gopls 且打开 `go` 或 `gomod` 文件时加载 go.nvim 和它的界面依赖 guihua.lua。后者保留原来的 fzy 编译步骤。
- 将 `goimports = { "gopls" }` 改为插件实际判断的字符串 `goimports = "gopls"`。保留 `gofmt = "gopls"`，继续由公共配置管理 LSP 和键位。删除构建时批量更新全部 Go 工具的 `update_all_sync()`。需要 `iferr` 时可在 Go 文件里运行 `:GoInstallBinary iferr`。
- [lua/lsp/golang.lua](lua/lsp/golang.lua) 将保存顺序从“格式化、整理导入”改为“整理导入、格式化”。只向当前 gopls 同步请求 `source.organizeImports`，补上空诊断列表。返回结果中若同时有编辑和命令，会先应用编辑再执行命令。请求失败或超时会提示原因。移除本机 gopls 0.23.0 已不提供的 `useany` 分析项，保留其他分析项和 Staticcheck。
- `<C-u>` 只向 gopls 请求悬停文档，从返回内容提取 HTTP 或 HTTPS 链接，交给 `vim.ui.open()`。去掉对 Linux 命令 `xdg-open` 的直接依赖。找不到链接或打开失败时会给出提示。

#### 签名提示与调试

[lua/plugins/lsp.lua](lua/plugins/lsp.lua) 中的 lsp_signature.nvim 改用 `opts`，保留 🐾 提示前缀。nvim-dap-ui 明确指定入口模块 `dapui` 和依赖 nvim-dap、nvim-nio。nvim-dap-virtual-text 显式依赖 nvim-dap，初始化时开启 `all_frames`。go.nvim 关闭自身的 `dap_debug_vt`，避免重复管理调试虚拟文本。

### 补全、编辑和剪贴板

| 文件 | 具体改动 |
| --- | --- |
| [lua/config/filetype.lua](lua/config/filetype.lua) | 移除打开 `hosts` 时设置的全局 Tab 映射。保留 `tabstop = 20` 和自定义语法。删除全局重复启动 Tree-sitter 的回调。 |
| [lua/plugins/cmp.lua](lua/plugins/cmp.lua) | 通过 `cmp.setup.filetype("hosts", { enabled = false })` 限制禁用范围。Tab 和 Shift-Tab 改用 cmp 的下一项、上一项和内置回退，仍覆盖插入与选择模式。保留前缀匹配、`sort_text` 排序、vsnip 展开、回车确认、文档滚动和手动补全。搜索命令行继续补全缓冲区单词，冒号命令行保留四字符阈值和路径优先顺序。 |
| [lua/plugins/autopairs.lua](lua/plugins/autopairs.lua) | 用 `opts = {}` 表达默认初始化，仍在首次 `InsertEnter` 加载。 |
| [lua/plugins/copilot.lua](lua/plugins/copilot.lua) | 将 `copilot_no_tab_map` 提前到 `init`，防止插件初始化时占用 Tab。表达式映射关闭键码替换时，向 `copilot#Accept` 传入实际回车 `"\r"`。 |
| [lua/plugins/comment.lua](lua/plugins/comment.lua) | 清空与整行注释重复的普通模式操作符映射。保留普通模式 `//` 注释当前行、可视模式 `//` 注释选区、`gc` 选择注释文本对象。 |
| [lua/plugins/html-emmet.lua](lua/plugins/html-emmet.lua) | 加载前设置 `user_emmet_install_global = 0`，在 `html` 和 `typescript` 的 `FileType` 事件执行 `EmmetInstall`。打开这些文件后切到其他类型，Emmet 不会继续占用按键。 |
| [lua/plugins/clipboard.lua](lua/plugins/clipboard.lua) | Yanky 一直使用 ShaDa 存储，移除未用的 sqlite.lua 依赖和与默认值重复的剪贴板选项。保留 250 毫秒高亮、`p`、`P` 和 `<C-j>` / `<C-k>` 历史轮换。移除只做初始化、复制回调已注释的 nvim-osc52。保留 `unnamedplus`，未强制启用 SSH 远程复制。 |

### 查找、跳转和 Tree-sitter

- [lua/plugins/telescope.lua](lua/plugins/telescope.lua) 把快捷键和 `:Telescope` 声明为加载入口。首次调用时再加载 Telescope、plenary.nvim 和 fzf 扩展。普通与插入模式的回车统一使用 `actions.select_vertical`。保留顶部输入框、升序、忽略 `.lock` 和智能大小写匹配。
- `<C-p>` 在 Git 可用时优先调用 `git_files`。没有 Git 或在仓库外时回退到 `find_files`，其他 Git 异常会先提示。保留 `<C-_>` 和空格加 `ff/fg/fb/fh/fr/fc/fs`。fzf 加载失败时会提示一次并继续使用默认排序，可用 `:Lazy build telescope-fzf-native.nvim` 重建。
- [lua/plugins/leap.lua](lua/plugins/leap.lua) 用 `keys` 按需加载 Leap。将旧参数 `target_windows` 改为 `windows`，用 `nvim_get_current_win()` 取得当前窗口。
- [lua/plugins/treesitter.lua](lua/plugins/treesitter.lua) 将高亮与折叠合并到 `UserTreesitter` 组。先将文件类型转换为解析器名，明确让 `mysql` 使用 `sql`，沿用 `sh` 到 `bash` 的映射。解析器未安装时保留原语法，已有高亮时跳过重复启动。查询出错时提示对应的 `:TSUpdate` 命令。只有列表内的语言才为当前缓冲区设置表达式折叠，默认仍展开。
- 构建步骤从直接执行 `:TSUpdate` 改为调用更新接口并等待完成，最多并发 2 项，等待上限 5 分钟。这样无界面还原插件时能等到编译结束。平时启动仍异步补齐原有 24 个解析器，手动运行 `:TSInstallAll` 仍最多并发 4 项。
- 文本对象插件继续使用 `main` 分支的独立选择接口和 `lookahead`，保留函数及类的 `af/if/ac/ic`。上下文插件用 `opts` 保留行号显示。

### Git、配色与状态栏

- [lua/plugins/git.lua](lua/plugins/git.lua) 在 Gitsigns 附加后用 `buf` 直接绑定三个局部按键。空格加 `gt` 切换变更标记和当前行归属，`gb` 查看完整归属，`gn` 跳至下一处变更。保留默认隐藏独立标记列、用行号高亮变更。
- [lua/plugins/colorscheme.lua](lua/plugins/colorscheme.lua) 将未生效的 `CursorLineX` 改为 `CursorLine`，当前行背景为 `#444444`。三种 Git 行号颜色移入主题的 `group_overrides`，重新应用主题时也能生效。按 `:help 'colorcolumn'` 的 256 列上限，把原先生成到 999 的列表缩为第 81 列和第 120 至 374 列。
- [lua/plugins/lightline.lua](lua/plugins/lightline.lua) 提前到 `init` 写入 Lightline 设置。原先的 `FileSize` 是 Lua 函数，Vimscript 组件无法按同名 Vim 函数调用。现在显式通过 `v:lua.LightlineFileSize()` 调用，按千位分组，跳过特殊缓冲区和负数结果。分支名直接读取 `b:gitsigns_head`，不再调用未声明的 Fugitive 插件函数。保留自定义配色和原布局。

### 本机原生库修复与备份

以下文件位于 `~/.local/share/nvim/`，不会随配置仓库同步。四个旧解析器与已安装插件的查询文件不匹配，共触发六项查询错误。使用本机缓存中与锁定插件要求相符的源码，在临时目录编译、验证，再替换 `site/parser/` 下的库和 `site/parser-info/` 下的版本记录。

| 解析器 | 原版本 | 安装版本 | 修复的查询 |
| --- | --- | --- | --- |
| `comment` | `66272d2b` | `8694b207` | 高亮 |
| `proto` | `5a256fe3` | `0.6.1` | 高亮 |
| `scss` | `c478c686` | `db0072fc` | 高亮、折叠、缩进 |
| `sql` | `851e9cb2` | `df94628d` | 高亮，解决 `keyword_identity` 节点无效报错 |

Telescope 的 fzf 插件原来缺少编译产物。使用锁定版本源码构建并新增 `lazy/telescope-fzf-native.nvim/build/libfzf.so`。没有旧版 fzf 库需要覆盖。

**备份目录**为 `~/.local/share/nvim/backups/plugins-20261223-205733/`。`before.sha256` 记录 4 个旧库和 4 个原版本文件，`absent-before.txt` 记录原先不存在的 fzf 库路径，`installed.sha256` 记录修复后的 9 个文件。以下命令只校验文件。

```sh
root="$HOME/.local/share/nvim"
backup="$root/backups/plugins-20261223-205733"
(cd "$backup" && sha256sum -c before.sha256)
(cd "$root" && sha256sum -c "$backup/installed.sha256")
```

如需回退这次本机修复，先退出 Neovim，确认当前文件仍与安装清单相符。保留当前文件的副本，再按备份目录中的相对路径还原四组 `.so` 和 `.revision`，将新增的 `libfzf.so` 移出插件的 `build/` 目录。仅还原解析器会重新引入旧查询错误。Git 回退配置不会还原这些本机文件。

### 验证结果和已知限制

- 新进程从实际安装目录加载插件。lazy.nvim、`vim.deprecated`、`vim.lsp`、nvim-treesitter 和 Telescope 的健康检查没有错误。六项查询错误全部消失，fzf 文件排序器和通用排序器均通过检查。唯一警告是缺少可选的 `fd`，已有 `rg` 可用。
- 用临时项目验证了 Bash 和 Go 服务连接、重复触发 `LspAttach` 后的保存回调数量，以及 Go 导入整理和格式化。Go 示例把未使用的 `os` 替换为需要的 `fmt`。文档跳转捕获到 `https://pkg.go.dev/fmt#Println`，测试未实际打开浏览器。
- TypeScript 6.0.3 使用 `ts_ls`，7.1.2 使用 `tsc`。服务就绪后，两者都能把 `function f(){return  2}` 格式化为 `function f() { return 2 }`。测试中旧版服务刚连接时立即保存曾超过 3 秒，文件已写入但没有完成格式化，因此最终将该服务的上限调至 6 秒。
- 验证了手动触发补全后用 Tab 和回车确认、括号内回车换行、注释、跨文件键位作用域、状态栏组件和 Telescope 查找回退。未验证 Copilot 在线建议、真实 SSH 剪贴板和完整调试会话。本机缺少 clangd、LuaLS 和 Pyright，只检查了配置与跳过逻辑。
