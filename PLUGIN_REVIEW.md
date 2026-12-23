# Neovim 0.12.7 插件检查与建议

2026-12-23 · lazy.nvim 11.17.5

本机安装的 33 个锁定条目与 `lazy-lock.json` 的提交一致。检查包含 lazy.nvim 本身、直接插件和依赖。调整后本机配置使用 31 个条目。`nvim-osc52` 和 `sqlite.lua` 已从 Lua 声明移除，保留原锁文件和磁盘目录。之后由 lazy.nvim 正常重写锁文件时，这两个旧条目可能消失。

## 建议先做什么

1. **重启已有的 Neovim 进程。** 已加载的原生库不会随磁盘文件替换自动更新。新进程已验证四个解析器和 fzf。
2. **保留当前补全、跳转和状态栏。** 本次已修复能复现的问题。若以后想减少配置量，优先试下表中的状态栏或补全方案，每次只换一项。
3. **按实际需要补齐工具。** 本机未找到 `clangd`、`lua-language-server`、`pyright-langserver`，对应服务会跳过。Telescope 能使用现有的 `rg`，缺少可选的 `fd` 不影响本次测试。

## 备选方案

| 现用方案 | 可以试用 | 何时值得换 |
| --- | --- | --- |
| [lightline.vim](https://github.com/itchyny/lightline.vim) | [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | 想用 Lua 函数直接写组件时优先考虑。检查时两者 GitHub 星标约为 6.9k 和 8.2k，星标仅反映关注度。迁移需重写 `autoload/lightline/colorscheme/zhengkai.vim` 的配色和布局。 |
| [nvim-cmp](https://github.com/hrsh7th/nvim-cmp) 及多个来源 | [blink.cmp](https://github.com/saghen/blink.cmp) | 想合并 LSP、路径、缓冲区、命令行和签名提示时试用。先对照严格前缀匹配、Tab、回车、vsnip 片段与 Copilot，避免两个补全引擎同时接管按键。 |
| [Leap](https://codeberg.org/andyg/leap.nvim) | [flash.nvim](https://github.com/folke/flash.nvim) | 想用任意长度搜索或语法树节点跳转时试用。现有的空格加 l 已能在当前窗口双字符跳转。 |
| mini.comment、lsp_signature.nvim、vim-vsnip | [内置注释](https://neovim.io/doc/user/various/#commenting)、[LSP](https://neovim.io/doc/user/lsp/)、[vim.snippet](https://neovim.io/doc/user/lua/#vim.snippet) | 只需基本功能时可逐项精简。先确认是否接受原生 `gc` / `gcc`、按需签名帮助和不同的片段跳转方式。原生片段展开不会自动提供个人片段库。 |

### SSH 剪贴板

[WezTerm 支持 OSC 52 写入，忽略读取请求](https://wezterm.org/escape-sequences.html)。直接 SSH 连接时通常无需修改 WezTerm。远端加载这份配置后，[clipboard.lua](lua/plugins/clipboard.lua) 会在 `SSH_TTY`、`SSH_CONNECTION` 或 `SSH_CLIENT` 任一非空时启用 [Neovim 内置 OSC 52](https://neovim.io/doc/user/provider/#clipboard-osc52) 复制。所有符合条件的 SSH 会话都生效，无须转发 WezTerm 专用环境变量。

- 普通 `y`、`yy`、`yiw` 和选区复制写入本机系统剪贴板。整行保留末尾换行。`d`、`c` 和显式指定寄存器的操作不会触发这条自动复制规则。需要只在远端暂存时可用 `"ayy`。
- SSH 下移除 `unnamedplus` 并关闭 Yanky 的系统剪贴板焦点同步。`p`、`P` 和历史轮换使用远端寄存器。要把本机剪贴板内容粘进远端，使用 WezTerm 默认的 [Ctrl+Shift+V](https://wezterm.org/config/default-keys.html)。本地会话保持原样。
- 验证时在远端 Neovim 中复制一行独特的文字，切回本机文本编辑器粘贴。如未收到，可在远端执行 `:autocmd SshYank` 确认规则已加载。若使用 tmux 或 screen，先在普通 SSH 会话里测试，排除中间层拦截。

#### tmux 转发

用户已确认启用 `set-clipboard on` 后，远端 `yy` 能复制到本机 WezTerm。临时调试输出已移除。[tmux 的通用透传选项](https://github.com/tmux/tmux/wiki/FAQ#what-is-the-passthrough-escape-sequence-and-how-do-i-use-it) 自 3.3 起提供，专用于程序以 `tmux;` 包装的控制序列。这里使用普通 OSC 52，旧版可省略该选项。

本机 tmux 3.4 已具备 `Ms` 能力。在独立会话中实测，`set-clipboard off` 拦截了 Neovim 的复制，改为 `on` 后终端收到完整的中文和换行。要允许转发，在 tmux 内运行 `tmux set -s set-clipboard on`，并将 `~/.tmux.conf` 中的 `set -g set-clipboard off` 替换为 `set -s set-clipboard on`。无需开启 `allow-passthrough`。此设置允许同一 tmux 服务内的其他程序写入剪贴板，详见 [tmux 剪贴板说明](https://github.com/tmux/tmux/wiki/Clipboard)。

## 逐项检查

| 插件或依赖 | 结论和处理 |
| --- | --- |
| lazy.nvim | 缺失时按[官方安装方式](https://lazy.folke.io/installation)克隆 stable，已有安装不更新。保留关闭自动检查和配置变动检测。按[插件规范](https://lazy.folke.io/spec)区分 `init`、`opts` 和 `config`。 |
| nvim-lspconfig | 保留原生启用方式。修正 Lua 中数字 0 也为真的判断。通过 `LspAttach` 追加映射，保留 clangd、Pyright、ts_ls 的命令。保存前只选已连接的指定服务，重连不会叠加格式化。见 [0.12 弃用项](https://neovim.io/doc/user/deprecated/#deprecated-0.12) 和 [LSP 事件](https://neovim.io/doc/user/lsp/#LspAttach)。 |
| cmp-nvim-lsp | 为全部服务提供补全能力，补上 Python。删除通用的 `offsetEncoding` 覆盖，由服务协商编码。 |
| nvim-cmp、cmp-buffer、cmp-path、cmp-cmdline | 保留严格前缀匹配、排序、路径优先和命令行四字符阈值。Tab 使用内置选择及回退。仅对 hosts 禁用补全，避免污染其他文件。 |
| vim-vsnip、cmp-vsnip | 片段展开与候选来源仍匹配，继续使用。 |
| nvim-autopairs、copilot.vim | 配对在首次插入时加载。Copilot 在插件加载前禁用 Tab，`<Esc>c` 无建议时回退到真正的回车键。 |
| lsp_signature.nvim | 保留自动签名提示及爪印前缀，使用 `opts`。 |
| go.nvim、guihua.lua | 仅在有 gopls 且打开 Go 或 go.mod 时加载。按[上游示例](https://github.com/ray-x/go.nvim)将 goimports 改为字符串，界面依赖随 Go 加载。`<Esc>e` 仅作用于 Go 缓冲区。更新插件时不再批量更新系统工具，需要时可在 Go 文件中执行 `:GoInstallBinary iferr`。 |
| nvim-dap、nvim-dap-ui、nvim-nio、nvim-dap-virtual-text | 明确 DAP 与 UI 的依赖，显式初始化虚拟文本，关闭 go.nvim 对虚拟文本的重复管理。保留 Go 调试界面联动。 |
| nvim-treesitter | 使用 [main 分支 API](https://github.com/nvim-treesitter/nvim-treesitter)，保留常驻加载、指定语言列表和 `:TSInstallAll`。统一 FileType 回调，按解析器名处理 sh 和 mysql，避免重复高亮。构建时等待更新完成，最多并发 2 项。 |
| nvim-treesitter-textobjects、nvim-treesitter-context | 保留 main 的独立选择接口、向前查找和 `af/if/ac/ic`。上下文窗口继续显示行号。 |
| telescope.nvim、plenary.nvim、telescope-fzf-native.nvim | 按命令和按键加载，保留 Git 优先、竖向打开、顶部输入框及忽略 .lock。原生库缺失时提示并使用默认排序。构建方式见 [fzf-native 文档](https://github.com/nvim-telescope/telescope-fzf-native.nvim)。 |
| leap.nvim | 用 `windows` 取代旧别名 `target_windows`，只搜索当前窗口。 |
| mini.comment | 移除普通模式重复绑定。保留 `//` 当前行与选区注释、`gc` 注释文本对象。 |
| emmet-vim | 限制在 HTML 和 TypeScript 缓冲区，默认展开键为 `<C-y>,`，包含末尾逗号。 |
| yanky.nvim、sqlite.lua、nvim-osc52 | 保留 ShaDa 历史、250 毫秒高亮和粘贴轮换键。移除未使用的 SQLite 依赖和 OSC 52 插件。 |
| gitsigns.nvim、lightline.vim | Git 键位使用局部 `buf`。分支从 `b:gitsigns_head` 读取，去掉对未声明的 FugitiveHead 的依赖。文件大小通过 `v:lua` 调用，空缓冲区不显示负数。 |
| vscode.nvim | 使用生效的 `CursorLine` 高亮，将 Git 行号颜色放进主题覆盖项。按照 `:help 'colorcolumn'` 的 256 列上限，保留第 81 列及第 120 至 374 列。 |

## 语言服务与保存

- **Go** 使用 gopls v0.23.0。通过 `gopls api-json` 核对分析器，移除该版本没有的 `useany`。保存 Go 源文件先向 gopls 请求整理导入，再格式化。`<C-u>` 只查询 gopls，通过 `vim.ui.open` 打开文档链接。
- **TypeScript / JavaScript** 同时有 `tsc` 和 `typescript-language-server` 时，优先检查项目的 TypeScript 包。有 `lib/tsserver.js` 走 `ts_ls`，新版走 `tsc`。缺少项目包时按 PATH 上的 TypeScript 主版本判断。保留上游对 Deno 和项目根目录的判断。两代服务每个缓冲区只连接一个。旧版 `ts_ls` 冷启动保存的格式化等待上限调到 6 秒，其他服务为 1 秒。依据为[旧服务对 tsserver 的依赖](https://github.com/typescript-language-server/typescript-language-server)及本机锁定的 nvim-lspconfig 中 `lsp/tsc.lua`。
- **C/C++、Lua、Python、Bash** 保留 clangd 参数和 Python 的工作区诊断。LuaLS 只额外索引 Neovim 运行时，减少插件目录扫描，需要额外的插件类型时再按项目加入。Bash 没有独立覆盖项，已合并到公共入口。

## 本机修复及回退

使用锁定提交的 fzf-native 源码和本机缓存中与 nvim-treesitter 指定版本匹配的源码包，在临时目录编译并验证。只安装以下产物，未更换插件提交。

| 目标 | 本次安装的版本或文件 |
| --- | --- |
| comment | `8694b207` |
| proto | `0.6.1` |
| scss | `db0072fc` |
| sql | `df94628d` |
| telescope-fzf-native.nvim | `build/libfzf.so`，原来缺失 |

备份在 `~/.local/share/nvim/backups/plugins-20261223-205733/`。其中 `site/parser/` 和 `site/parser-info/` 分别保留四个原始动态库和四个版本文件。`absent-before.txt` 记录原来缺失的 fzf 库。以下命令只校验文件。

```sh
root="$HOME/.local/share/nvim"
backup="$root/backups/plugins-20261223-205733"
(cd "$backup" && sha256sum -c before.sha256)
(cd "$root" && sha256sum -c "$backup/installed.sha256")
```

如需回退，先退出所有 Neovim 进程并检查上述校验结果。若安装文件后来有过更新，先另行保留新版。把备份的八个文件按相对路径复制回 `$root/site/` 下的对应目录，把新增的 `libfzf.so` 移出插件的 `build/` 目录。回退会恢复原有查询版本不匹配的问题。以后只需重建时，可用 `:Lazy build telescope-fzf-native.nvim` 和 `:TSUpdate comment proto scss sql`，等任务结束后重启。

## 验证范围

- 本机实际安装运行 `:checkhealth lazy vim.deprecated vim.lsp nvim-treesitter telescope`，未报告错误。原有六项查询错误消失，fzf 原生库及文件和通用排序器通过。唯一警告是未安装可选的 fd。检查前已加载 Telescope。
- 临时项目实测 Go 整理导入、格式化与文档链接提取，Bash 附加，TypeScript 6.0.3 和 7.1.2 分别附加及保存。模拟重复附加后确认没有叠加保存回调。
- 验证 Tab 选择、回车确认与括号内换行，hosts 补全隔离，Emmet 跨文件映射，行注释，Git 分支及大小显示，Telescope 非 Git 目录回退，SQL、SCSS、Protobuf 等文件的高亮。
- 未进行 Copilot 在线请求、SSH 终端剪贴板往返、完整 DAP 会话或从空目录联网安装。未安装的三个语言服务只核对配置、启用条件及上游回调。
