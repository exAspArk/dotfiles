return {
  -- Text editing --------------------------------------------------------------

  { -- syntax highlight
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function() require("config.nvim-treesitter") end,
  },
  { -- selection expansion
    'terryma/vim-expand-region',
    event = 'BufRead',
    keys = { '+', '-' },
  },
  { -- autocomplete and LSP: coc-solargraph, coc-tsserver
    'neoclide/coc.nvim',
    branch = 'release',
    event = 'BufRead',
    keys = { '<TAB>', '<S-TAB>', '<CR>', 'gd', 'gy', 'gi', 'gr', 'K', 're', '<leader>n' },
    config = function()
      -- Accept the selected completion, or start a new undo step and insert a newline.
      vim.keymap.set("i", "<CR>", [[coc#pum#visible() ? coc#pum#confirm() : "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"]], {silent = true, noremap = true, expr = true, replace_keycodes = false})

      -- Jump to the symbol definition.
      vim.keymap.set("n", "gd", "<Plug>(coc-definition)", {silent = true})
      -- Jump to the symbol's type definition.
      vim.keymap.set("n", "gy", "<Plug>(coc-type-definition)", {silent = true})
      -- Find implementations of the symbol.
      vim.keymap.set("n", "gi", "<Plug>(coc-implementation)", {silent = true})
      -- List references to the symbol.
      vim.keymap.set("n", "gr", "<Plug>(coc-references)", {silent = true})
      -- Use K to show documentation in preview window
      vim.keymap.set("n", "K", '<CMD>lua _G.show_docs()<CR>', {silent = true})
      -- Symbol renaming
      vim.keymap.set("n", "re", "<Plug>(coc-rename)", {silent = true})
      -- Next diagnostic
      vim.keymap.set("n", "<leader>n", "<Plug>(coc-diagnostic-next)", {silent = true})
      require("config.coc")
    end,
  },
  { -- smart autocompletion
    event = 'InsertEnter',
    'github/copilot.vim',
  },
  { -- lint
    'dense-analysis/ale',
    event = 'BufRead',
    config = function() require("config.ale") end,
  },
  { -- bracket actions
    'tpope/vim-surround',
    event = 'BufRead',
  },
  { -- auto-close brackets
    'Raimondi/delimitMate',
    event = 'InsertEnter',
  },
  { -- auto-close HTML tags
    'windwp/nvim-ts-autotag',
    event = 'InsertEnter',
    config = function() require('nvim-ts-autotag').setup() end,
  },
  { -- multi-cursor selection
    'mg979/vim-visual-multi',
    event = 'BufRead',
    init = function()
      -- Start a multi-cursor search from the word or subword under the cursor.
      -- Use [ and ] to move between matches and q to skip a match.
      vim.g.VM_maps = {
        ["Find Under"] = "<A-n>",
        ["Find Subword Under"] = "<A-n>",
      }
    end,
  },
  { -- coerce camelCase / snake_case
    'tpope/vim-abolish',
    keys = { 'crs', 'crm', 'crc', 'cru', 'cr-', 'cr.' },
  },

  -- Navigation ----------------------------------------------------------------

  { -- find and replace
    'windwp/nvim-spectre',
    dependencies = { 'nvim-lua/plenary.nvim' },
    keys = { '<leader>s' },
    config = function()
      -- Open search and replace with the word under the cursor selected.
      vim.keymap.set('n', '<leader>s', function() require('spectre').open_visual({ select_word = true }) end, { noremap = true })
      require("config.nvim-spectre")
    end,
  },
  { -- fuzzy search
    'ibhagwan/fzf-lua',
    keys = { '<leader>p' },
    commit = '9b84b53f3297d4912d7eb95b979e9b27e2e61281', -- to avoid treesitter issues when opening a file
    config = function()
      -- Find files under the current directory with the configured exclusions.
      vim.keymap.set('n', '<leader>p', function()
        require('fzf-lua').files({
          winopts = { preview = { hidden = 'hidden', layout = 'vertical' } },
          fd_opts = [[
            --type file --follow --hidden --ignore-case --no-ignore --strip-cwd-prefix \
            --exclude .deliver \
            --exclude .pnpm-store \
            --exclude .devbox \
            --exclude .git \
            --exclude .next \
            --exclude .output \
            --exclude .terraform \
            --exclude .venv \
            --exclude _build \
            --exclude build \
            --exclude deps \
            --exclude dist \
            --exclude log \
            --exclude node_modules \
            --exclude temp \
            --exclude tmp
          ]],
        })
      end, { noremap = true })
    end,
    -- Find recently opened files in the current directory, including this session.
    vim.keymap.set('n', '<leader>h', function()
      require('fzf-lua').oldfiles({
        winopts = { preview = { hidden = 'hidden', layout = 'vertical' } },
        cwd_only = true,
        include_current_session = true,
      })
    end, { noremap = true })
  },
  { -- text search
    'dyng/ctrlsf.vim',
    cmd = 'CtrlSF',
    keys = { '<leader>f', '<leader>F' },
    config = function()
      -- Start a text search that skips the spec directory.
      vim.keymap.set('n', '<leader>f', '_:CtrlSF -ignoredir spec<Space>', { noremap = true })
      -- Start a text search with the default exclusions.
      vim.keymap.set('n', '<leader>F', '_:CtrlSF<Space>', { noremap = true })
      require("config.ctrlsf")
    end,
  },
  { -- file tree
    'nvim-tree/nvim-tree.lua',
    keys = { '<leader><leader>', '<leader>c' },
    config = function()
      -- Show or hide the file tree.
      vim.keymap.set('n', '<leader><leader>', ':NvimTreeToggle<CR>', { noremap = true })
      -- Reveal the current file in the tree.
      vim.keymap.set('n', '<leader>c', ':NvimTreeFindFile<CR>', { noremap = true })
      require("config.nvim-tree")
    end,
  },
  { -- open file with line and column number
    'kopischke/vim-fetch',
  },

  -- Themes --------------------------------------------------------------------

  { -- buffer tabs
    'akinsho/bufferline.nvim',
    event = 'BufRead',
    config = function() require("config.bufferline") end,
  },
  { -- status line
    'nvim-lualine/lualine.nvim',
    event = 'BufRead',
    config = function() require("config.lualine") end,
  },
  { -- indent columns
    'lukas-reineke/indent-blankline.nvim',
    event = 'BufRead',
    config = function() require('config.indent-blankline') end,
  },
  { -- show colours in the code
    'norcalli/nvim-colorizer.lua',
    event = 'BufRead',
    config = function() require('colorizer').setup() end,
  },
  { -- highlight matching tags
    'andymass/vim-matchup',
  },

  -- Files ---------------------------------------------------------------------

  { -- UNIX shell commands (mkdir, rename, etc.)
    'tpope/vim-eunuch',
    cmd = { 'Move', 'Rename', 'Remove', 'Mkdir', 'SudoWrite' },
  },

  -- Git -----------------------------------------------------------------------

  { -- gutter signs
    'lewis6991/gitsigns.nvim',
    event = 'BufRead',
    config = function()
      local gitsigns = require('gitsigns')
      gitsigns.setup({
        on_attach = function(bufnr)
          -- Jump to the next Git hunk outside a diff window.
          vim.keymap.set('n', '<leader>j', function()
            if vim.wo.diff then vim.cmd.normal({'<leader>j', bang = true}) else gitsigns.nav_hunk('next') end
          end, { buffer = bufnr })
          -- Jump to the previous Git hunk outside a diff window.
          vim.keymap.set('n', '<leader>k', function()
            if vim.wo.diff then vim.cmd.normal({'<leader>k', bang = true}) else gitsigns.nav_hunk('prev') end
          end, { buffer = bufnr })
          -- Discard the changes in the current hunk.
          vim.keymap.set('n', '<leader>u', gitsigns.reset_hunk, { buffer = bufnr })
          -- Discard all Git changes in the current buffer.
          vim.keymap.set('n', '<leader>U', gitsigns.reset_buffer, { buffer = bufnr })
          -- Open a diff for the current buffer.
          vim.keymap.set('n', '<leader>d', gitsigns.diffthis, { buffer = bufnr })
        end
      })
    end,
  },
  { -- git commands
    'tpope/vim-fugitive',
    cmd = { 'G' },
  },
  { -- git UI
    "NeogitOrg/neogit",
    lazy = true,
    dependencies = { "terryma/vim-expand-region" },
    keys = { { "<leader>g", "<cmd>Neogit<cr>", desc = "Show Neogit UI" } },
    cmd = "Neogit",
    config = function()
      require("neogit").setup({
        prompt_amend_commit = false,
        commit_view = { kind = "tab" },
      })

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("DotfilesNeogitPush", { clear = true }),
        pattern = "NeogitPopup",
        callback = function(event)
          local popup = require("neogit.lib.popup").instance
          if not popup or popup.state.name ~= "NeogitPushPopup" then return end

          local push = vim.fn.maparg("p", "n", false, true)
          if push.buffer ~= 1 or not push.callback then return end

          local force = vim.iter(popup.state.args):find(function(arg)
            return arg.type == "switch" and arg.cli == "force"
          end)
          if not force then return end

          -- Force-push to the same destination as p in the push popup.
          vim.keymap.set("n", "P", function()
            if not force.enabled then popup:toggle_switch(force) end
            push.callback()
          end, { buffer = event.buf, desc = "Force push to the push remote" })
        end,
      })

      local function status_ui()
        local status = require("neogit.buffers.status").instance(vim.fn.getcwd())
        return status and status.buffer and status.buffer.ui
      end

      local function fold_status(open)
        local ui = status_ui()
        if not ui then return end

        -- Opening status folds through Neogit also loads their diffs.
        if open then
          ui.layout:open_all_folds(ui, 3)
        else
          ui.layout:close_all_folds(ui)
        end
        ui:update()
      end

      -- Neogit sets nowrap before assigning these filetypes.
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("DotfilesNeogitDiffWindows", { clear = true }),
        pattern = { "NeogitStatus", "NeogitDiffView", "NeogitCommitView" },
        callback = function(event)
          vim.opt_local.wrap = true
          vim.opt_local.linebreak = true
          vim.opt_local.breakindent = true

          local opts = { buffer = event.buf }
          local toggle_fold = vim.fn.maparg("<Tab>", "n", false, true).callback
          -- Use Vim's cursor and word motions instead of Neogit popup shortcuts.
          for _, key in ipairs({ "h", "j", "k", "l", "w", "e", "b", "f", "t", "$" }) do
            vim.keymap.set({ "n", "x" }, key, key, opts)
          end
          -- Start characterwise Visual mode with v in diff buffers.
          vim.keymap.set("n", "v", "v", opts)
          -- Yank the selected text in Visual mode.
          vim.keymap.set("x", "y", "y", opts)
          -- Keep inner text objects such as iw available to vim-expand-region.
          vim.keymap.set("x", "i", "i", opts)
          -- Expand the selection with vim-expand-region.
          vim.keymap.set({ "n", "x" }, "+", "<Plug>(expand_region_expand)", opts)
          if event.match == "NeogitStatus" then
            -- Reuse Neogit's status actions without changing shared mappings in other views.
            local open_item = vim.fn.maparg("<CR>", "n", false, true).callback
            local show_refs = vim.fn.maparg("y", "n", false, true).callback
            -- Open the file or commit under the cursor.
            vim.keymap.set("n", "O", open_item, opts)
            -- Open commit rows, or toggle the current change's fold.
            vim.keymap.set("n", "<CR>", function()
              local ui = status_ui()
              local ref = ui and ui:get_yankable_under_cursor()
              if ui and (ui:get_commit_under_cursor()
                  or (ref and ref ~= "(initial)" and not ui:get_fold_under_cursor())) then
                open_item()
              else
                toggle_fold()
              end
            end, opts)
            -- Copy the repo-relative file path to the clipboard when on a file or hunk.
            vim.keymap.set("n", "y", function()
              local ui = status_ui()
              local item = ui and ui:get_item_under_cursor()
              if item and item.absolute_path then
                vim.fn.setreg("+", item.name)
              else
                show_refs()
              end
            end, opts)
            -- Discard the current change or Visual selection through Neogit's x action.
            vim.keymap.set({ "n", "x" }, "d", "x", { buffer = event.buf, remap = true, desc = "Discard changes" })
            -- Close the fold under the cursor.
            vim.keymap.set("n", "q", "zc", { buffer = event.buf, remap = true, desc = "Close current fold" })
            -- Close all status folds.
            vim.keymap.set("n", "FA", function() fold_status(false) end, opts)
            -- Open all status folds and load collapsed diffs.
            vim.keymap.set("n", "FU", function() fold_status(true) end, opts)
          else
            if event.match == "NeogitCommitView" then
              -- Edit the working-tree file from the current commit hunk.
              local edit_file = vim.fn.maparg("a", "n", false, true).callback
              vim.keymap.set("n", "O", edit_file, opts)
            end
            -- Toggle the current fold in the commit or staged diff view.
            vim.keymap.set("n", "<CR>", toggle_fold, opts)
            if event.match == "NeogitDiffView" then
              -- Close the current fold in the staged diff view.
              vim.keymap.set("n", "q", "zc", opts)
            end
            -- Close all folds in the commit or staged diff view.
            vim.keymap.set("n", "FA", "zM", opts)
            -- Open all folds in the commit or staged diff view.
            vim.keymap.set("n", "FU", "zR", opts)
          end
        end,
      })

      local function highlight_light_diff()
        if vim.o.background ~= "light" then return end

        local groups = {
          DiffAdd             = { fg = "#155026", bg = "#e8f5eb" },
          DiffAddHighlight    = { fg = "#155026", bg = "#d9efdf" },
          DiffAddCursor       = { fg = "#155026", bg = "#c6e6ce", bold = true },
          DiffAddInline       = { fg = "#103b1d", bg = "#add9b8", bold = true },
          DiffDelete          = { fg = "#812323", bg = "#fcebec" },
          DiffDeleteHighlight = { fg = "#812323", bg = "#f8dfe0" },
          DiffDeleteCursor    = { fg = "#721d21", bg = "#f2c9cc", bold = true },
          DiffDeleteInline    = { fg = "#61191d", bg = "#edb3b8", bold = true },
          HunkHeader          = { fg = "#244768", bg = "#e8eff6", bold = true },
          HunkHeaderHighlight = { fg = "#244768", bg = "#dbe8f4", bold = true },
          HunkHeaderCursor    = { fg = "#204261", bg = "#cbddef", bold = true },
        }
        for name, colors in pairs(groups) do
          vim.api.nvim_set_hl(0, "Neogit" .. name, colors)
        end
      end

      highlight_light_diff()
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("DotfilesNeogitHighlights", { clear = true }),
        callback = highlight_light_diff,
      })
    end,
  },

  -- Markdown ------------------------------------------------------------------

  {
    'instant-markdown/vim-instant-markdown',
    ft = { "markdown" },
    keys = { '<leader>m' },
    build = 'pnpm -g install instant-markdown-d',
    init = function() vim.g.instant_markdown_autostart = 0 end,
    config = function()
      -- instant-markdown-d is a global pnpm binary; make sure Neovim can find it
      -- even when launched from a process with a minimal PATH (e.g. lazygit)
      local pnpm_home = vim.env.PNPM_HOME or vim.fn.expand('~/Library/pnpm')
      if not (':' .. vim.env.PATH .. ':'):find(':' .. pnpm_home .. ':', 1, true) then
        vim.env.PATH = pnpm_home .. ':' .. vim.env.PATH
      end

      -- Start or restart the Markdown preview.
      vim.keymap.set('n', '<leader>m', function()
        -- Buffer-local commands are missing if the plugin was lazy-loaded after
        -- the buffer's FileType event (e.g. file opened from lazygit)
        if vim.fn.exists(':InstantMarkdownPreview') ~= 2 then
          vim.cmd('doautocmd FileType markdown')
        end
        vim.cmd([[
          try
            InstantMarkdownStop
          catch
          finally
            InstantMarkdownPreview
          endtry
        ]])
      end, { noremap = true })
    end,
  },

  -- Ruby ----------------------------------------------------------------------

  { -- auto 'end'
    'RRethy/nvim-treesitter-endwise',
    ft = { 'ruby', 'elixir', 'lua', 'vim', 'bash' },
  },
}
