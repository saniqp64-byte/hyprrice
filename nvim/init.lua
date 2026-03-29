-- 1. Установка менеджера плагинов lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

-- 2. Системные настройки (Интерфейс)
vim.opt.clipboard = "unnamedplus"   -- СИСТЕМНЫЙ БУФЕР (Ctrl+C / Ctrl+V)
vim.opt.number = true               -- Номера строк
vim.opt.relativenumber = true       -- Относительные номера
vim.opt.termguicolors = true        -- Поддержка 24-битных цветов
vim.opt.shiftwidth = 4              -- Табы (4 пробела)
-- vim.opt.tabstop = 4
vim.opt.cursorline = true           -- Подсветка текущей строки
vim.opt.mouse = 'a'                 -- Поддержка мышки

-- 3. Список плагинов
require("lazy").setup({

    -- Автозакрытие скобок
    {
        "robitx/gp.nvim",
        config = function()
            local conf = {
                -- Сюда Gemini ключ (БЕЗ русских букв, только сам код!)
                openai_api_key = "AIzaSyCq1fNwxsblKBh6QUZleaf9NVh0cGu4cbI", 
                
                -- ГОВОРИМ ПЛАГИНУ ИСПОЛЬЗОВАТЬ GEMINI ПО УМОЛЧАНИЮ
                default_command_agent = "Gemini",
                default_chat_agent = "Gemini",

                providers = {
                    googleai = {
                        disable = false,
                        endpoint = "https://generativelanguage.googleapis.com/v1beta/models/{{model}}:streamGenerateContent?key={{secret}}",
                        secret = "AIzaSyCq1fNwxsblKBh6QUZleaf9NVh0cGu4cbI", -- Сюда тоже Gemini ключ
                    },
                },
                -- Добавим агента Gemini, чтобы он был доступен
                agents = {
                    {
                        name = "Gemini",
                        provider = "googleai",
                        model = { model = "gemini-1.5-pro-latest" }, -- или flash
                        system_prompt = "Ты — Санин бро-программист, помогаешь с Arch Linux и Python.",
                    },
                },
            }
            require("gp").setup(conf)
        end,
    }, 

    {
        "windwp/nvim-autopairs",
        event = "InsertEnter", -- Загружать только когда начинаешь печатать
        config = true,         -- Автоматически запустить с настройками по умолчанию
    },
    -- Выбор виртуального окружения Python
    {
        "linux-cultist/venv-selector.nvim",
        branch = "regexp",
	lazy = false,
        dependencies = { 
            "neovim/nvim-lspconfig", 
            "nvim-telescope/telescope.nvim", 
            "mfussenegger/nvim-dap-python",
            "nvim-lua/plenary.nvim",
        },
        opts = {
            name = ".venv",
            auto_activate = true,
        },
        keys = {
            { "<leader>vs", "<cmd>VenvSelect<cr>", desc = "Select Python Venv" },
        },
    },

    -- Эффект "Призрачной волны" курсора
    {
        "sphamba/smear-cursor.nvim",
        opts = {
            cursor_color = "#a7c080", 
            stiffness = 0.6,
            trailing_stiffness = 0.3,
            legacy_computing_symbols_support = true,
            distance_stop_animating = 0.1,
            hide_target_hack = false,
        },
    },

    -- Тема Everforest
    { "neanias/everforest-nvim", name = "everforest", priority = 1000 },
    
    -- Проводник файлов (Ctrl + n)
    { "nvim-tree/nvim-tree.lua", dependencies = { "nvim-tree/nvim-web-devicons" } },
    
    -- Терминал снизу (Ctrl + \)
    { "akinsho/toggleterm.nvim", version = "*", config = true },

    -- LSP и Подсказки
    { "neovim/nvim-lspconfig" },
    { "williamboman/mason.nvim", config = true },
    { "williamboman/mason-lspconfig.nvim" },
    
    -- Автодополнение
    { "hrsh7th/nvim-cmp" },
    { "hrsh7th/cmp-nvim-lsp" },
    { "L3MON4D3/LuaSnip" },
})

-- 4. Настройка цветовой схемы
vim.cmd.colorscheme "everforest"

-- 5. Настройка NvimTree
require("nvim-tree").setup({
    sort_by = "case_sensitive",
    view = { width = 30 },
    renderer = { group_empty = true },
})
vim.keymap.set('n', '<C-n>', ':NvimTreeToggle<CR>', { desc = "Toggle File Explorer" })

-- 6. Настройка Терминала
require("toggleterm").setup({
    open_mapping = [[<C-\>]], 
    direction = 'horizontal',  -- Строго горизонтально (снизу)
    size = 15,                 -- Высота 15 строк
    shade_terminals = true,
    start_in_insert = true,
    persist_size = true,       -- ЗАПОМИНАТЬ размер (чтобы не прыгал)
    close_on_exit = true,      -- Закрывать окно, если процесс завершен
})

-- 7. Настройка LSP (C++ и Python)
-- 7. Настройка LSP (Новый стандарт Neovim 0.11+)
require("mason-lspconfig").setup({
    ensure_installed = { "clangd", "pyright" } 
})

-- Если функция vim.lsp.config существует (0.11+), используем новый метод
if vim.lsp.config then
    -- Настройка для C++
    vim.lsp.config('clangd', {
        cmd = { "clangd" },
        filetypes = { "c", "cpp", "objc", "objcpp" },
    })
    vim.lsp.enable('clangd')

    -- Настройка для Python
    vim.lsp.config('pyright', {
        cmd = { "pyright-langserver", "--stdio" },
        filetypes = { "python" },
    })
    vim.lsp.enable('pyright')
else
    -- Если Neovim чуть старее, используем старый lspconfig без варнингов
    local lspconfig = require('lspconfig')
    lspconfig.clangd.setup({})
    lspconfig.pyright.setup({})
end

-- 8. Настройка автодополнения (cmp)
local cmp = require'cmp'
cmp.setup({
  snippet = {
    expand = function(args)
      require('luasnip').lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ['<Tab>'] = cmp.mapping.select_next_item(),
    ['<S-Tab>'] = cmp.mapping.select_prev_item(),
    ['<CR>'] = cmp.mapping.confirm({ select = true }),
    ['<C-Space>'] = cmp.mapping.complete(),
  }),
  sources = cmp.config.sources({
    { name = 'nvim_lsp' },
  })
})

-- 9. Полезные маппинги
vim.keymap.set('n', 'K', vim.lsp.buf.hover, {})
vim.keymap.set('n', 'gd', vim.lsp.buf.definition, {})

-- Быстрое перемещение между окнами через Alt + hjkl
vim.keymap.set('n', '<A-h>', '<C-w>h')
vim.keymap.set('n', '<A-j>', '<C-w>j')
vim.keymap.set('n', '<A-k>', '<C-w>k')
vim.keymap.set('n', '<A-l>', '<C-w>l')
