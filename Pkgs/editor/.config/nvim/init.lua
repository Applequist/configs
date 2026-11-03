vim.cmd('colorscheme catppuccin')

---------------------------------------------------------
-- Options
---------------------------------------------------------
local opt = vim.opt

-- Some globals
vim.g.mapleader = ' '
vim.g.localmapleader = ' '
vim.g.have_nerd_font = true
vim.g.autoformat = true

-- Gutter settings
opt.number = true -- Line numbers
opt.relativenumber = true -- Relative line numbers
opt.numberwidth = 5 -- default to 4 but 1 space is wasted between number and start of line
opt.signcolumn = "yes" -- Always show sign column

-- Line settings: indentation, wrapping...
opt.tabstop = 4 -- Tab width
opt.shiftwidth = 4 -- Indent width
opt.softtabstop = 4 -- Soft tab stop
opt.expandtab = false -- Do not expand tab
opt.smartindent = true -- Smart auto-indenting
opt.wrap = false -- Don't wrap line

-- Visual settings
opt.winborder = "rounded" -- Default border for floating windows (hover, diagnostics, signature help...)
opt.pumborder = "rounded" -- Border around the completion menu
opt.conceallevel = 0 -- Never conceal
opt.concealcursor = "nc" -- conceal at cursor lines in normal and command line editingi mode
opt.list = true -- Show some invisible characters (tabs...)
opt.listchars = 'tab:^ ,nbsp:¬,extends:»,precedes:«,trail:•'
opt.cursorline = true -- Highlight the current line
opt.showmatch = true -- Highlight matching brackets
opt.matchtime = 2 -- How long to show matching brackets
opt.scrolloff = 2 -- Keep n lines above/below cursor
opt.cmdheight = 1 -- Command line height
opt.showmode = false -- Don't show mode in command line
opt.pumheight = 10 -- Popup menu height
opt.virtualedit = "block" -- Allow cursor to move where there is no text in visual block mode
opt.winminwidth = 5 -- Minimum window width

-- Split behavior
opt.splitbelow = true -- Horizontal split goes below
opt.splitright = true -- Vertical split goes right

-- Search settings
opt.ignorecase = true -- Case insensitive search
opt.smartcase = true  -- Case sensitive search if uppercase in search
opt.grepprg = "rg --vimgrep" -- Use ripgrep for search
opt.grepformat = "%f:%l:%c:%m" -- Define :grep result format

-- File handling settings
opt.confirm = true -- Confirm to save changes before exiting modified buffer
opt.writebackup = false -- Don't create backup before writing
opt.swapfile = false -- Don't create swap files
opt.undofile = true -- Persistent undo
opt.undolevels = 10000 -- 10x the default value!

-- Behavior settings
opt.mouse = "" -- Disable mouse support
opt.iskeyword:append("-") -- Treat dash as part of word
opt.path:append("**") -- Include subdirectories in search
opt.clipboard = vim.env.SSH_TTY and "" or "unnamedplus" -- Disable system clipboard when SSHing to remote server but enable it locally

-- Completion
opt.completeopt = "fuzzy,menuone,noinsert,popup"
opt.wildoptions = "fuzzy,pum"

---------------------------------------------------------
-- Keymaps
---------------------------------------------------------
local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Disable arrow keys to force ourselves to use home row keys
map({ 'n', 'i' }, '<Up>', '<nop>')
map({ 'n', 'i' }, '<Down>', '<nop>')
map('i', '<Left>', '<nop>') -- mapped to :bp in normal mode below
map('i', '<Right>', '<nop>') -- mapped to :bn in normal mode below

-- Split window
map("n", "<leader>-", "<C-w>s", { desc = "Split window below" })
map("n", "<leader>|", "<C-w>v", { desc = "Split window right" })

-- Move between windows with Ctrl+hjkl (like tmux)
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window", remap = true })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window", remap = true })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window", remap = true })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window", remap = true })

-- Resize windows with Ctrl-Shift+arrows 
map("n", "<C-S-Up>", "<cmd>resize +5<CR>", opts )
map("n", "<C-S-Down>", "<cmd>resize -5<CR>", opts )
map("n", "<C-S-Left>", "<cmd>vertical resize -5<CR>", opts )
map("n", "<C-S-Right>", "<cmd>vertical resize +5<CR>", opts )

-- Navigate buffers in current window
map("n", "<S-h>", ":bp<CR>", { desc = "Previous buffer" })
map("n", "<Left>", ":bp<CR>", { desc = "Previous buffer" })
map("n", "<S-l>", ":bn<CR>", { desc = "Next buffer" })
map("n", "<Right>", ":bn<CR>", { desc = "Next buffer" })

-- Search
-- Always center next match vertically
map('n', 'n', 'nzz', { silent = true })
map('n', 'N', 'Nzz', { silent = true })
map('n', '*', '*zz', { silent = true })
map('n', '#', '#zz', { silent = true })
map('n', 'g*', 'g*zz', { silent = true })
-- Clear highlight
map({ "i", "n" }, "<esc>", "<cmd>nohl<CR><esc>", { desc = "Clear hlsearch and escape" })

-- Better visual block indenting (stay in visual mode)
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Smart undo "break-points" (create undo points at logical stops)
map("i", ",", ",<C-g>u")
map("i", ".", ".<C-g>u")
map("i", ";", ";<C-g>u")

-- Better paste (doesn't replace clipboard with deleted text)
map("v", "p", '"_dP', opts)

-- Terminal mode navigation
map("t", "<esc><esc>", "<C-\\><C-n>", { desc = "Enter normal mode" })
map("t", "<C-h>", "<cmd>wincmd h<CR>", { desc = "Go to left window" })
map("t", "<C-j>", "<cmd>wincmd j<CR>", { desc = "Go to lower window" })
map("t", "<C-k>", "<cmd>wincmd k<CR>", { desc = "Go to upper window" })
map("t", "<C-l>", "<cmd>wincmd l<CR>", { desc = "Go to right window" })
map("t", "<C-/>", "<cmd>close<CR>", { desc = "Hide Terminal" })

---------------------------------------------------------
-- Diagnostics
---------------------------------------------------------
-- * If multiple diagnostic on a line, show sign for highest severity,
-- * Disable diagnostic messages at the end of line ('virtual_text')
-- * Enable 'virtual_lines' but only for the current line
vim.diagnostic.config({
	severity_sort = true,
	virtual_text = false,
	virtual_lines = { current_line = true },
})

---------------------------------------------------------
-- Autocommands
---------------------------------------------------------
local function augroup(name)
	return vim.api.nvim_create_augroup("user_" .. name, { clear = true })
end

-- Hightlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup("highlight_yank"),
	callback = function()
		(vim.hl or vim.highlight).on_yank()
	end,
})

-- Resize splits if window got resized
vim.api.nvim_create_autocmd("VimResized", {
	group = augroup("resize_splits"),
	callback = function()
		local current_tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. current_tab)
	end,
})

-- Make floating windows stand out from the editor background:
-- slightly darker background (the menu one), normal text color and a visible, discreet border.
-- Colors are derived from the current colorscheme so it works for both dark and light variants.
local function float_highlights()
	local function get(name) return vim.api.nvim_get_hl(0, { name = name, link = false }) end
	local normal, pmenu, thumb, title = get('Normal'), get('Pmenu'), get('PmenuThumb'), get('FloatTitle')
	local bg = pmenu.bg or normal.bg
	local border = { fg = thumb.bg or normal.fg, bg = bg }
	local hl = vim.api.nvim_set_hl

	hl(0, 'NormalFloat', { fg = normal.fg, bg = bg })
	hl(0, 'FloatBorder', border)
	hl(0, 'FloatTitle', { fg = title.fg, bg = bg, bold = true })
	hl(0, 'PmenuBorder', border)

	-- Telescope uses the editor background by default
	hl(0, 'TelescopeNormal', { link = 'NormalFloat' })
	hl(0, 'TelescopeBorder', { link = 'FloatBorder' })
	hl(0, 'TelescopeTitle', { link = 'FloatTitle' })
	-- Neo-tree floats (<leader>be, <leader>ge)
	hl(0, 'NeoTreeFloatNormal', { link = 'NormalFloat' })
	hl(0, 'NeoTreeFloatBorder', { link = 'FloatBorder' })
	hl(0, 'NeoTreeFloatTitle', { link = 'FloatTitle' })
end

float_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = augroup("float_highlights"),
	callback = float_highlights,
})

-- Auto create dir when saving a file
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
	group = augroup("auto_create_dir"),
	callback = function(event)
		local file = vim.uv.fs_realpath(event.match) or event.match
		vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
	end,
})


---------------------------------------------------------
-- Plugins
---------------------------------------------------------
vim.pack.add({
  {
    src = 'https://github.com/kylechui/nvim-surround',
    version = vim.version.range("4.x"),
  },
	'https://github.com/nvim-tree/nvim-web-devicons',
	'https://github.com/nvim-lualine/lualine.nvim',
	'https://github.com/nvim-treesitter/nvim-treesitter',
})

require('lualine').setup({
  sections = {
    lualine_c = {
      {
        'filename',
        newfile_status = true,
        path = 1,
      }
    },
    lualine_y = {}
  }
})
-- Nvim already includes these parsers: C, Lua, Markdown...
-- See ':h treesitter'
require('nvim-treesitter').install({'bash', 'go', 'rust', 'python'})


---------------------------------------------------------
-- Telescope
---------------------------------------------------------
vim.pack.add({
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/nvim-telescope/telescope.nvim',
  {
    src = 'https://github.com/nvim-telescope/telescope-fzf-native.nvim',
    build = function()
      vim.fn.system({ 'cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release --target install' })
    end
  },
})

require('telescope').load_extension('fzf')
require('telescope').setup({
  defaults = {
    sorting_strategy = 'ascending',
    layout_config = {
      prompt_position = 'top',
    },
  },
})
local builtin = require('telescope.builtin')

-- Find files
map('n', '<Leader>ff', builtin.find_files, { desc = "Find files" })
map('n', '<Leader>fg', builtin.live_grep, { desc = "Find files using pattern" })
map('n', '<Leader>fr', builtin.git_files, { desc = "Find files in repository" })

-- Find buffers
map('n', '<Leader>fb', builtin.buffers, { desc = "Find buffers" })


-- Find code structures
-- Remap defaults using telescope builtin functions.
map('n', 'grS', builtin.lsp_dynamic_workspace_symbols, { desc = "Find workspace symbol" })
map('n', 'gO',  builtin.lsp_document_symbols, { desc = "Find document symbol" })
map('n', 'grv', builtin.lsp_definitions, { desc = "Find declaration" })
map('n', 'grr', builtin.lsp_references, { desc = "Find references" })
map('n', 'grt', builtin.lsp_type_definitions, { desc = "Find type definition" })
map('n', 'grd', builtin.lsp_definitions, { desc = "Find definition" })
map('n', 'gri', builtin.lsp_implementations, { desc = "Find implementation" })
-- gra : code action
-- grn : rename

-- Find help 
map('n', '<Leader>fh', builtin.help_tags, { desc = "Find help" })

-- Find keymaps
map('n', '<Leader>fm', builtin.keymaps, { desc = "Find keymaps" })

---------------------------------------------------------
-- File tree (Neo-tree)
---------------------------------------------------------
vim.pack.add({
  'https://github.com/MunifTanjim/nui.nvim',
  {
    src = 'https://github.com/nvim-neo-tree/neo-tree.nvim',
    version = 'v3.x',
  },
})

-- Run a Telescope picker scoped to the directory of the node under the cursor
local function neotree_telescope(picker)
  return function(state)
    local node = state.tree:get_node()
    local path = node:get_id()
    if node.type ~= 'directory' then
      path = vim.fn.fnamemodify(path, ':h')
    end
    builtin[picker]({ cwd = path })
  end
end

require('neo-tree').setup({
  close_if_last_window = true, -- Quit Neovim instead of leaving the tree alone
  popup_border_style = 'rounded',
  sources = { 'filesystem', 'buffers', 'git_status' },
  source_selector = { winbar = true }, -- Tabs to switch between sources
  window = {
    width = 35,
    mappings = {
      -- Home-row navigation
      ['l'] = 'open',
      ['h'] = 'close_node',
      ['<space>'] = 'none', -- Leave <space> to the leader key
    },
  },
  filesystem = {
    follow_current_file = { enabled = true }, -- Reveal the current buffer in the tree
    use_libuv_file_watcher = true, -- Refresh on external changes (e.g. Claude Code)
    hijack_netrw_behavior = 'open_current', -- `nvim .` opens Neo-tree in place of netrw
    filtered_items = {
      visible = true, -- Show hidden/ignored files, dimmed
      hide_dotfiles = false,
      hide_gitignored = true,
      never_show = { '.DS_Store', '.git' },
    },
    commands = {
      telescope_find = neotree_telescope('find_files'),
      telescope_grep = neotree_telescope('live_grep'),
    },
    window = {
      mappings = {
        -- Same keys as the global Telescope maps, but scoped to the node's directory
        ['<leader>ff'] = 'telescope_find',
        ['<leader>fg'] = 'telescope_grep',
      },
    },
  },
})

map('n', '<leader>e', '<cmd>Neotree toggle<CR>', { desc = "Toggle file tree" })
map('n', '<leader>E', '<cmd>Neotree reveal<CR>', { desc = "Reveal current file in tree" })
map('n', '<leader>be', '<cmd>Neotree float buffers<CR>', { desc = "Buffer explorer" })
map('n', '<leader>ge', '<cmd>Neotree float git_status<CR>', { desc = "Git explorer" })

---------------------------------------------------------
-- LSP
---------------------------------------------------------
-- step 1: manual config
-- vim.lsp.config() or put config in <config_dir>/lsp/<my_lang_server>/
-- vim.lsp.enable(<my_lang_server>)
vim.lsp.enable {
	'gopls',
	'lua_ls',
  'pylsp',
	'rust_analyzer',
  'ruff',
}

-- LSP floats (hover, signature help) render markdown with concealcursor='', so the
-- concealed ``` fence lines reappear under the cursor and the view jumps around.
-- Keep text concealed on the cursor line in normal and command mode.
local open_floating_preview = vim.lsp.util.open_floating_preview
---@diagnostic disable-next-line: duplicate-set-field
vim.lsp.util.open_floating_preview = function(...)
	local bufnr, winnr = open_floating_preview(...)
	vim.wo[winnr].concealcursor = 'nc'
	return bufnr, winnr
end

--
-- step 2: Use nvim-lspconfig plugin
-- vim.pack.add({ src = https://github.com/neovim/nvim-lspconfig })
-- vim.lsp.enable({ <lang_servers> })
-- opt: override part of a config by adding a config in lsp/<lang_server>/. Config are merged.
--
-- step 3: Use mason to install language server and mason-lspconfig to enable servers
-- using:
-- vim.pack.add(
	--   { src = https://github.com/mason-org/mason.nvim },
	--   { src = "https://github.comm/mason-org/mason-lspconfig.nvim" },
	-- )
	-- require('mason').setup({})
	-- require('mason-lspconfig').setup({
		--   ensure_installed = { lua_ls, ts_ls }
		-- })
		-- -- no more vim.lsp.enable({...}) required.
		--
		-- step 4: Use mason tool installer for linters
		-- vim.pack.add(
			--   { src = https://github.com/mason-org/mason.nvim },
			--   { src = "https://github.comm/mason-org/mason-lspconfig.nvim" },
			--   { src = "https://github.com/mason-org/mason-tool-installer.nvim" },
			-- )
			-- require('mason').setup({})
			-- require('mason-lspconfig').setup({})
			-- require('mason-tool-installer').setup({
				--   ensure_installed = { lua_ls, ts_ls, eslint_d }
				-- })
				--



---------------------------------------------------------
-- Auto-reload file (useful when using Claude Code on the side)
---------------------------------------------------------
-- Enable global autoread to automatically load file changes
vim.o.autoread = true

-- 1. Reload files whenever you shift focus or move inside Neovim
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  pattern = "*",
  callback = function()
    if vim.fn.mode() ~= 'c' then
      vim.cmd("checktime")
    end
  end,
})

-- 2. Optional: Background watch loop (Triggers every 2 seconds)
-- Essential if you keep Neovim visible side-by-side with Claude Code in Tmux/Zellij
local timer = vim.loop.new_timer()
timer:start(0, 2000, vim.schedule_wrap(function()
  vim.cmd("checktime")
end))
