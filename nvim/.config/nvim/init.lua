-- =============================================================================
-- 1. LEADER & OPTIONS (Neovim >= 0.11)
-- =============================================================================
vim.g.mapleader, vim.g.maplocalleader = ' ', ' '
vim.g.loaded_netrw, vim.g.loaded_netrwPlugin = 1, 1

local opt = vim.opt
opt.number, opt.relativenumber = true, true
opt.mouse, opt.clipboard = 'a', 'unnamedplus'
opt.termguicolors, opt.cursorline, opt.signcolumn = true, true, 'yes'
opt.scrolloff, opt.wrap = 8, false
opt.splitright, opt.splitbelow = true, true
opt.undofile, opt.updatetime, opt.timeoutlen = true, 200, 300
opt.ignorecase, opt.smartcase, opt.hlsearch = true, true, true
opt.expandtab, opt.shiftwidth, opt.tabstop, opt.softtabstop = true, 4, 4, 4
opt.smartindent = true
vim.o.winborder = 'rounded'

-- =============================================================================
-- 2. GENERAL KEYMAPS & AUTOCOMMANDS
-- =============================================================================
local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { desc = desc, silent = true })
end

map('n', '<Esc>', '<cmd>nohlsearch<cr>', 'Clear highlight')
map('n', '<leader>w', '<cmd>write<cr>', 'Save')
map('n', '<leader>qq', '<cmd>confirm quitall<cr>', 'Quit all')
map('n', '<C-h>', '<C-w>h', 'Left window')
map('n', '<C-j>', '<C-w>j', 'Lower window')
map('n', '<C-k>', '<C-w>k', 'Upper window')
map('n', '<C-l>', '<C-w>l', 'Right window')
map('n', '<S-l>', '<cmd>bnext<cr>', 'Next buffer')
map('n', '<S-h>', '<cmd>bprevious<cr>', 'Prev buffer')
map('n', '<leader>bd', '<cmd>bdelete<cr>', 'Close buffer')
map('v', '<', '<gv', 'Indent left')
map('v', '>', '>gv', 'Indent right')
map('v', 'J', ":m '>+1<cr>gv=gv", 'Move selection down')
map('v', 'K', ":m '<-2<cr>gv=gv", 'Move selection up')
map('t', '<Esc><Esc>', '<C-\\><C-n>', 'Exit terminal mode')
map('n', '<leader>mk', '<cmd>silent make! | cwindow | redraw!<cr>', 'Run :make')
map('n', '<leader>qo', '<cmd>copen<cr>', 'Open quickfix')
map('n', '<leader>qc', '<cmd>cclose<cr>', 'Close quickfix')

local augroup = vim.api.nvim_create_augroup('UserConfig', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
  group = augroup, callback = function() vim.hl.on_yank() end,
})
vim.api.nvim_create_autocmd('BufReadPost', {
  group = augroup,
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})
vim.api.nvim_create_autocmd('FileType', {
  group = augroup,
  pattern = { 'html', 'css', 'javascript', 'typescript', 'typescriptreact', 'json', 'lua', 'yaml', 'markdown' },
  callback = function()
    vim.opt_local.shiftwidth, vim.opt_local.tabstop, vim.opt_local.softtabstop = 2, 2, 2
  end,
})

-- =============================================================================
-- 3. BOOTSTRAP LAZY.NVIM
-- =============================================================================
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ 'git', 'clone', '--filter=blob:none', '--branch=stable', 'https://github.com/folke/lazy.nvim.git', lazypath })
end
vim.opt.rtp:prepend(lazypath)

-- =============================================================================
-- 4. PLUGINS
-- =============================================================================
require('lazy').setup({
  { 'folke/tokyonight.nvim', priority = 1000, config = function() vim.cmd.colorscheme('tokyonight-night') end },

  { 'folke/which-key.nvim', event = 'VeryLazy', opts = {} },

-- Treesitter for accurate C++20/Go/TSX syntax & AST navigation
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'master',
    build = ':TSUpdate',
    event = { 'BufReadPost', 'BufNewFile' },
    main = 'nvim-treesitter.configs',
    opts = {
      ensure_installed = {
        'c', 'cpp', 'cmake', 'go', 'python', 'lua',
        'typescript', 'tsx', 'javascript', 'html', 'css', 'json', 'markdown',
      },
      highlight = { enable = true },
      indent = { enable = true },
    },
  },

  -- Statusline + Winbar breadcrumbs (Nerd Font ready)
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons', 'SmiteshP/nvim-navic' },
    opts = {
      options = { theme = 'auto', globalstatus = true },
      sections = {
        lualine_c = {
          'filename',
          { function() return require('nvim-navic').get_location() end, cond = function() return require('nvim-navic').is_available() end },
        },
      },
    },
  },
  { 'SmiteshP/nvim-navic', opts = { lsp = { auto_attach = true }, highlight = true, depth_limit = 3 } },

  -- File Explorer
  {
    'nvim-tree/nvim-tree.lua',
    keys = {
      { '<leader>t', '<cmd>NvimTreeToggle<cr>', desc = 'File tree: toggle' },
      { '<leader>T', '<cmd>NvimTreeFindFile<cr>', desc = 'File tree: reveal file' },
    },
    opts = { view = { width = 32 } },
  },

  -- Git decorations & blame for tracking trading logic changes
  { 'lewis6991/gitsigns.nvim', event = 'BufReadPre', opts = { current_line_blame = true } },

  -- Telescope (Lazy-loaded on keys)
  {
    'nvim-telescope/telescope.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    keys = function()
      local b = require('telescope.builtin')
      return {
        { '<leader>ff', b.find_files, desc = 'Find files' },
        { '<leader>fg', b.live_grep, desc = 'Grep text' },
        { '<leader>fw', b.grep_string, desc = 'Grep word under cursor' },
        { '<leader>fb', b.buffers, desc = 'Open buffers' },
        { '<leader>fr', b.oldfiles, desc = 'Recent files' },
        { '<leader>fd', b.diagnostics, desc = 'Diagnostics' },
        { '<leader>fs', b.lsp_document_symbols, desc = 'Buffer symbols' },
        { '<leader>fS', b.lsp_dynamic_workspace_symbols, desc = 'Workspace symbols' },
        { '<leader>gr', b.lsp_references, desc = 'LSP References' },
      }
    end,
    opts = {},
  },

  { 'windwp/nvim-autopairs', event = 'InsertEnter', opts = {} },

  -- Blink.cmp: Ultra-fast Rust-based completion (Replaces nvim-cmp + 3 plugins)
  {
    'saghen/blink.cmp',
    version = '*',
    event = 'InsertEnter',
    opts = {
      keymap = { preset = 'super-tab' },
      sources = { default = { 'lsp', 'path', 'snippets', 'buffer' } },
    },
  },

  -- Formatter (handles clang-format, gofmt, ruff, prettier cleanly)
  {
    'stevearc/conform.nvim',
    keys = {
      { '<leader>cf', function() require('conform').format({ async = true, lsp_fallback = true }) end, mode = { 'n', 'v' }, desc = 'Format code' },
    },
    opts = {
      formatters_by_ft = {
        c = { 'clang-format' },
        cpp = { 'clang-format' },
        go = { 'gofmt' },
        python = { 'ruff_format' },
        javascript = { 'prettier' },
        typescript = { 'prettier' },
        typescriptreact = { 'prettier' },
      },
    },
  },

  -- LSP Configuration
  { 'mason-org/mason.nvim', opts = {} },
  {
    'mason-org/mason-lspconfig.nvim',
    dependencies = { 'mason-org/mason.nvim', 'neovim/nvim-lspconfig', 'saghen/blink.cmp' },
    config = function()
      vim.lsp.config('*', {
        capabilities = require('blink.cmp').get_lsp_capabilities(),
      })

      vim.lsp.config('clangd', {
        cmd = {
          'clangd', '--background-index', '--clang-tidy',
          '--header-insertion=never', '--completion-style=detailed',
          '--pch-storage=memory', '-j=8',
        },
      })

      vim.lsp.config('lua_ls', {
        settings = { Lua = { diagnostics = { globals = { 'vim' } }, workspace = { checkThirdParty = false } } },
      })

      require('mason-lspconfig').setup({
        ensure_installed = {
          'clangd', 'gopls', 'pyright', 'ruff', 'ts_ls',
          'tailwindcss', 'html', 'cssls', 'perlnavigator', 'lua_ls',
        },
        automatic_enable = true,
      })
    end,
  },
}, { checker = { enabled = false }, change_detection = { notify = false } })

-- =============================================================================
-- 5. DIAGNOSTICS & LSP ATTACH
-- =============================================================================
vim.diagnostic.config({
  virtual_text = { prefix = '●' },
  severity_sort = true,
  update_in_insert = false,
  float = { source = true },
})
map('n', '<leader>e', vim.diagnostic.open_float, 'Diagnostic float')
map('n', '<leader>dl', vim.diagnostic.setloclist, 'Buffer diagnostics list')

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspKeymaps', { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    local function bmap(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, silent = true, desc = 'LSP: ' .. desc })
    end

    -- Note: K, [d, ]d, grn, gra, grr, gri are built-in to Neovim 0.11!
    bmap('n', 'gd', vim.lsp.buf.definition, 'Go to definition')
    bmap('n', 'gD', vim.lsp.buf.declaration, 'Go to declaration')
    bmap('n', '<leader>D', vim.lsp.buf.type_definition, 'Type definition')
    bmap('n', '<leader>rn', vim.lsp.buf.rename, 'Rename symbol')
    bmap({ 'n', 'v' }, '<leader>ca', vim.lsp.buf.code_action, 'Code action')

    if client and client:supports_method('textDocument/inlayHint') then
      bmap('n', '<leader>ih', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
      end, 'Toggle inlay hints')
    end

    if client and client.name == 'clangd' then
      bmap('n', '<leader>ch', '<cmd>LspClangdSwitchSourceHeader<cr>', 'Switch source/header')
    end
  end,
})