# Neovim 配置维护

## 本次需求与范围

2026-12-23，用户使用 Neovim 0.12.7 和 lazy.nvim，要求逐一检查插件配置，修复过时的 API 和不合理的用法。可直接改动 `lua/`，在本文件记录需求和处理方式，另写一份包含常用替代方案的建议文档。用户随后同意修复本机 fzf 和四个解析器，并要求保留原文件备份。

本次保留现有插件版本、个人快捷键和系统安装的语言服务。插件逐项结论、可选迁移、验证范围及本机备份位置见 [PLUGIN_REVIEW.md](PLUGIN_REVIEW.md)。未修改 `init.lua`、`lazy-lock.json` 和自定义 Vim 配色文件。

用户另要求在 SSH 下用 `y` 把内容传回 NixOS 上的 WezTerm 0-unstable-2026-11-20。由 `lua/plugins/clipboard.lua` 检测 SSH 环境，通过 `TextYankPost` 和 Neovim 内置 OSC 52 单向写入。保留本地 `unnamedplus`、远端 Yanky 历史及普通粘贴。复测时用伪终端捕获并解码控制序列，分别覆盖本地和 SSH、字符和整行、中文、块选区、删除与粘贴。

## 配置入口

- `init.lua` 决定载入顺序。`lua/config/lazy.lua` 引导 lazy.nvim、定义前导键并导入 `lua/plugins/`。补全、文件类型、状态栏与保存逻辑存在跨文件影响。
- `lua/plugins/lsp.lua` 启用 PATH 中可用的服务，`lua/lsp/` 提供语言差异和公共回调。使用 `vim.lsp.config`、`vim.lsp.enable` 及 `LspAttach`，保留 nvim-lspconfig 自带的命令。Bash 直接使用上游配置。
- `lua/plugins/treesitter.lua` 统一负责解析器安装、高亮及折叠。文件类型和解析器名可能不同。检查 `lua/config/filetype.lua` 的自定义规则。
- 个人快捷键以当前映射和 README 为线索。尤其留意 Tab、回车、`//`、`gr`、`rn`、`<C-d>`、`<C-u>`、`<C-p>` 和空格前导键。

## 本次检查方法

1. 查看工作区差异、`nvim --version`、`lazy-lock.json` 和安装目录的 Git 提交。按声明和依赖清点，避免把安装目录中残留的旧插件算进去。
2. 优先核对当前版本的 `:help deprecated-0.12`、插件自带的帮助、默认值和源码，再查上游文档。区分配置问题、缺少可执行文件、二进制未编译与解析器版本不匹配。
3. 纯 setup 优先使用 `opts`。Vimscript 全局开关放在 `init`，需额外操作时用 `config`。缓冲区键位和自动命令用 `buf`，LSP 参数按函数签名保留 `bufnr`。判断 `vim.fn.executable(...)` 时明确比较 `== 1`。
4. 在临时配置、数据和状态目录测试。复制锁文件及插件目录，避免 lazy.nvim 将逐个软链接的插件误判为缺失。涉及保存时使用示例项目，隔离撤销、备份、凭据和构建缓存。修改本机二进制前备份原文件与版本号，替换后校验并重启进程复查。
5. 运行 `git diff --check`、无界面启动和针对性测试。覆盖首次懒加载、跨文件映射、LSP 重连后保存次数、Go 导入、两代 TypeScript、补全与配对、状态栏及查询。报告已验证和未覆盖的行为。

## 快速复查

已有完整安装时，可执行下面两条命令。Telescope 按需加载，检查前先加载它。

```sh
nvim --headless -n -i NONE --cmd 'let g:loaded_copilot = 1' '+lua assert(vim.v.errmsg == "", vim.v.errmsg)' +qa
nvim --headless -n -i NONE --cmd 'let g:loaded_copilot = 1' '+lua require("lazy").load({plugins={"telescope.nvim"}})' '+checkhealth lazy vim.deprecated vim.lsp nvim-treesitter telescope' '+%print' +qa!
```

检查输出中的错误和警告。仅看退出码可能漏掉插件回调错误。`restore.sh` 会拉取仓库并还原插件版本，日常检查无需执行。
