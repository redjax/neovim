--
-- [ PLUGIN AUTOCOMMANDS ]
--

local plugin_group = vim.api.nvim_create_augroup("MinimalPlugins", {
  clear = true,
})

--
-- [ EXTERNAL REQUIREMENTS ]
--

-- Check executables visible to this Neovim process.
local function has_executable(command)
  return vim.fn.executable(command) == 1
end

-- Return any missing commands from a prerequisite list.
local function missing_commands(commands)
  local missing = {}

  for _, command in ipairs(commands) do
    if not has_executable(command) then
      missing[#missing + 1] = command
    end
  end

  return missing
end

-- Find the first available executable from a list.
local function first_executable(commands)
  for _, command in ipairs(commands) do
    if has_executable(command) then
      return command
    end
  end
end

-- Record unavailable optional features without startup notifications.
local unavailable_features = {}

local function record_unavailable(feature, reason)
  unavailable_features[feature] = reason
end

-- Guard interactive actions so missing tools produce a useful message.
local function guarded_action(feature, check, action)
  return function(...)
    local available, reason = check()

    if not available then
      vim.notify(feature .. ": " .. (reason or "required tool unavailable"), vim.log.levels.WARN)
      return
    end

    return action(...)
  end
end

vim.api.nvim_create_user_command("ConfigTools", function()
  local lines = {}

  for feature, reason in pairs(unavailable_features) do
    lines[#lines + 1] = feature .. ": " .. reason
  end

  table.sort(lines)

  vim.notify(
    #lines == 0 and "No optional features were skipped during setup."
      or "Unavailable optional features:\n" .. table.concat(lines, "\n"),
    vim.log.levels.INFO
  )
end, {
  force = true,
  desc = "Show optional features skipped during setup",
})

--
-- [ FILETYPES ]
--

-- Detect Ansible content in standalone repositories and in collections.
local ansible_patterns = {
  [".*/playbooks/.*%.ya?ml"] = "yaml.ansible",
}

for _, directory in ipairs({ "tasks", "handlers", "defaults", "vars" }) do
  ansible_patterns[".*/roles/[^/]+/" .. directory .. "/.*%.ya?ml"] = "yaml.ansible"
end

vim.filetype.add({
  pattern = ansible_patterns,

  -- Jinja templates.
  extension = {
    j2 = "jinja",
    jinja = "jinja",
    jinja2 = "jinja",
  },
})

-- Add languages to treesitter
vim.treesitter.language.register("yaml", "yaml.ansible")
vim.treesitter.language.register("yaml", "yaml.docker-compose")

--
-- [ PLUGINS ]
--

-- Install missing plugins and make them available to this session.
vim.pack.add({
  -- Blink completion, restricted to v1 releases.
  -- The branch-only Renovate manager deliberately skips this version range.
  {
    src = "https://github.com/saghen/blink.cmp",
    version = vim.version.range("1.*"),
  },

  -- Theme selection and persistence.
  {
    src = "https://github.com/zaldih/themery.nvim",
    version = "main",
  },

  -- Magit-like Git interface.
  {
    src = "https://github.com/NeogitOrg/neogit",
    version = "master",
  },

  -- Default language-server configurations.
  {
    src = "https://github.com/neovim/nvim-lspconfig",
    version = "master",
  },

  -- Language-server installation and management.
  {
    src = "https://github.com/mason-org/mason.nvim",
    version = "main",
  },

  -- Integration between Mason installations and Neovim LSP configurations.
  {
    src = "https://github.com/mason-org/mason-lspconfig.nvim",
    version = "main",
  },

  -- Install formatters & other non-LSP tools through Mason.
  {
    src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
    version = "main",
  },

  -- Lua utility dependency used by Telescope and other plugins.
  {
    src = "https://github.com/nvim-lua/plenary.nvim",
    version = "master",
  },

  -- Fuzzy finder, picker, and previewer.
  {
    src = "https://github.com/nvim-telescope/telescope.nvim",
    version = "master",
  },

  -- Keybinding hints.
  {
    src = "https://github.com/folke/which-key.nvim",
    version = "main",
  },

  -- Merge conflict resolution.
  {
    src = "https://github.com/spacedentist/resolve.nvim",
  },

  -- Visual hints for learning and discovering Vim motions.
  {
    src = "https://github.com/tris203/precognition.nvim",
    version = "main",
  },

  -- Git change indicators, hunk actions, and blame.
  {
    src = "https://github.com/lewis6991/gitsigns.nvim",
    version = "main",
  },

  -- Treesitter parser and syntax infrastructure.
  {
    src = "https://github.com/nvim-treesitter/nvim-treesitter",
    version = vim.fn.has("nvim-0.12") == 1 and "main" or "master",
  },

  -- Keybinding ergonomics and suggestions.
  {
    src = "https://github.com/tris203/hawtkeys.nvim",
    version = "main",
  },

  -- Mini.nvim is a library with many Lua modules
  {
    src = "https://github.com/nvim-mini/mini.nvim",
    version = "stable",
  },

  -- Diagnostics, references, quickfix, and search-result lists.
  {
    src = "https://github.com/folke/trouble.nvim",
  },

  -- Multiline diagnostic messages.
  {
    src = "https://git.sr.ht/~whynothugo/lsp_lines.nvim",
  },

  -- Filesystem tree.
  {
    src = "https://github.com/SidOfc/carbon.nvim",
  },

  -- Discover and open local repositories through Telescope.
  {
    src = "https://github.com/cljoly/telescope-repo.nvim",
  },

  -- Buffer switcher ranked by frequency and recency.
  {
    src = "https://github.com/dzfrias/arena.nvim",
  },

  -- Preview color literals in buffer text.
  {
    src = "https://github.com/catgoose/nvim-colorizer.lua",
  },

  -- Additional colorschemes.
  {
    src = "https://github.com/ChristianChiarulli/nvcode-color-schemes.vim",
  },

  -- Clickable breadcrumbs and symbol navigation.
  {
    src = "https://github.com/Bekaboo/dropbar.nvim",
  },

  -- Clickable file-buffer tabs.
  {
    src = "https://github.com/akinsho/bufferline.nvim",
  },

  -- Highlight references to the symbol under the cursor.
  {
    src = "https://github.com/RRethy/vim-illuminate",
  },

  -- Org documents, agenda, capture, and task management.
  {
    src = "https://github.com/nvim-orgmode/orgmode",
  },

  -- Search Org headings and select refile destinations through Telescope.
  {
    src = "https://github.com/nvim-orgmode/telescope-orgmode.nvim",
  },

  -- Debug Adapter Protocol client.
  {
    src = "https://github.com/mfussenegger/nvim-dap",
  },

  -- Async utilities required by nvim-dap-ui.
  {
    src = "https://github.com/nvim-neotest/nvim-nio",
  },

  -- Debugger panels for variables, watches, stacks, and breakpoints.
  {
    src = "https://github.com/rcarriga/nvim-dap-ui",
  },

  -- Install and configure debug adapters through Mason.
  {
    src = "https://github.com/jay-babu/mason-nvim-dap.nvim",
  },

  -- Auto-formatting on save.
  {
    src = "https://github.com/stevearc/conform.nvim",
    version = "master",
  },

  -- Linters that are not language servers.
  {
    src = "https://github.com/mfussenegger/nvim-lint",
    version = "master",
  },
}, {
  -- Install missing plugins without asking for confirmation.
  confirm = false,
})

--
-- [ ICON PROVIDER ]
--

local mini_icons = require("mini.icons")

mini_icons.setup({
  style = "glyph",
})

-- Supply mini.icons to plugins that expect nvim-web-devicons.
mini_icons.mock_nvim_web_devicons()

--
-- [ NVIM-TREE FILE EXPLORER ]
--

-- local function nvimtree_on_attach(bufnr)
--   local api = require("nvim-tree.api")

--   local function opts(desc)
--     return {
--       desc = "nvim-tree: " .. desc,
--       buffer = bufnr,
--       noremap = true,
--       silent = true,
--       nowait = true,
--     }
--   end

--   -- Register nvim-tree's default mappings.
--   api.config.mappings.default_on_attach(bufnr)

--   -- Navigate to the parent directory.
--   vim.keymap.set("n", "<C-t>", api.tree.change_root_to_parent, opts("Up"))

--   -- Display available keybindings.
--   vim.keymap.set("n", "?", api.tree.toggle_help, opts("Help"))
-- end

-- require("nvim-tree").setup({
--   on_attach = nvimtree_on_attach,

--   experimental = {
--     session_restore_nvim = false,
--   },

--   sort = {
--     sorter = "case_sensitive",
--   },

--   view = {
--     width = 35,
--   },

--   renderer = {
--     -- Collapse chains of directories with only one subdirectory.
--     group_empty = true,

--     -- Use simple ASCII indicators instead of Nerd Font icons.
--     icons = {
--       show = {
--         file = false,
--         folder = false,
--         folder_arrow = true,
--         git = false,
--         modified = false,
--         diagnostics = false,
--         bookmarks = false,
--       },

--       -- Use ASCII characters for directory indicators.
--       glyphs = {
--         folder = {
--           arrow_closed = "+",
--           arrow_open = "-",
--         },
--       },
--     },

--     -- Visually distinguish directories from files.
--     highlight_git = false,
--   },

--   filters = {
--     dotfiles = false,
--   },
-- })

-- vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", {
--   desc = "Toggle file explorer",
-- })

--
-- [ CARBON FILE EXPLORER ]
--

require("carbon").setup({})

-- Toggle the explorer sidebar.
vim.keymap.set("n", "<leader>e", "<cmd>ToggleSidebarCarbon<CR>", {
  desc = "Toggle file explorer",
})

-- Explore in the current window.
vim.keymap.set("n", "<leader>E", "<cmd>Carbon<CR>", {
  desc = "Explore directory in current window",
})

--
-- [ DROPBAR BREADCRUMBS ]
--

vim.opt.mousemoveevent = true

local dropbar_kinds = {}

for _, kind in ipairs(vim.lsp.protocol.SymbolKind) do
  local icon = mini_icons.get("lsp", kind)
  dropbar_kinds[kind] = icon .. " "
end

require("dropbar").setup({
  icons = {
    enable = true,

    kinds = {
      symbols = dropbar_kinds,

      dir_icon = function(path)
        local icon, hl = mini_icons.get("directory", path)
        return icon .. " ", hl
      end,

      file_icon = function(path)
        local icon, hl = mini_icons.get("file", path)
        return icon .. " ", hl
      end,
    },

    ui = {
      bar = {
        separator = " > ",
        extends = "...",
      },
      menu = {
        separator = " ",
        indicator = "> ",
      },
    },
  },
})

vim.keymap.set("n", "<leader>;", function()
  require("dropbar.api").pick()
end, {
  desc = "Navigate breadcrumbs",
})

--
-- [ TROUBLE DIAGNOSTICS ]
--

-- Use mini.icons for LSP symbol kinds.
local trouble_kinds = {}

for _, kind in ipairs(vim.lsp.protocol.SymbolKind) do
  local icon = mini_icons.get("lsp", kind)
  trouble_kinds[kind] = icon .. " "
end

require("trouble").setup({
  focus = true,

  icons = {
    kinds = trouble_kinds,
    folder_closed = "+ ",
    folder_open = "- ",
    indent = {
      top = "| ",
      middle = "|-",
      last = "`-",
      fold_open = "- ",
      fold_closed = "+ ",
      ws = "  ",
    },
  },
})

vim.keymap.set("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", {
  desc = "Toggle diagnostics list",
})

vim.keymap.set(
  "n",
  "<leader>xX",
  "<cmd>Trouble diagnostics toggle filter.buf=0<CR>",
  { desc = "Toggle current-buffer diagnostics" }
)

vim.keymap.set("n", "<leader>xq", "<cmd>Trouble qflist toggle<CR>", {
  desc = "Toggle quickfix list",
})

vim.keymap.set("n", "<leader>xl", "<cmd>Trouble loclist toggle<CR>", {
  desc = "Toggle location list",
})

--
-- [ BLINK COMPLETION ]
--

require("blink.cmp").setup({
  -- Use Blink's built-in default keybindings.
  -- keymap = {
  --   preset = "default",
  -- },

  -- Use tab to iterate over suggestions
  keymap = {
    preset = "default",
    ["<Tab>"] = { "snippet_forward", "select_next", "fallback" },
    ["<S-Tab>"] = { "snippet_backward", "select_prev", "fallback" },
  },

  completion = {
    -- Make tab work predictably where there's a list of suggestions
    list = {
      selection = {
        preselect = false,
        auto_insert = true,
      },
    },

    -- Automatically display documentation for completion items.
    documentation = {
      auto_show = true,
    },
  },

  -- Use the Lua matcher instead of a native binary.
  fuzzy = {
    implementation = "lua",
  },
})

--
-- [ DIAGNOSTIC LINES ]
--

require("lsp_lines").setup()

-- Avoid displaying each message twice.
-- Show multiline diagnostics only for the cursor's current line.
vim.diagnostic.config({
  virtual_text = false,
  virtual_lines = {
    only_current_line = true,
  },
})

vim.keymap.set("n", "<leader>ul", require("lsp_lines").toggle, {
  desc = "Toggle diagnostic lines",
})

--
-- [ ORGMODE ]
--

-- Initialize cross-platform org homedir path
local org_home = vim.env.ORG_HOME

if not org_home or org_home == "" then
  org_home = vim.fs.joinpath(vim.uv.os_homedir(), "org")
end

org_home = vim.fs.normalize(org_home)

-- Create the Org directory if it does not exist.
vim.fn.mkdir(org_home, "p")

-- Helper for Org files
local function org_file(name)
  return vim.fs.joinpath(org_home, name .. ".org")
end

require("orgmode").setup({
  -- Continue recognizing existing Org files.
  org_agenda_files = {
    org_home .. "/**/*.org",
  },

  -- Use the existing inbox as the default notebook.
  org_default_notes_file = org_file("refile"),

  -- Only two task states for now.
  org_todo_keywords = {
    "TODO",
    "|",
    "BLOCKED",
    "DONE",
  },

  -- Avoid extra bookkeeping while learning.
  org_log_done = false,

  -- Open files with their contents visible.
  org_startup_folded = "showeverything",

  -- One optional capture action, one destination.
  org_capture_templates = {
    t = {
      description = "Task",
      template = "* TODO %?",
      target = org_file("refile"),
    },
  },

  mappings = {
    global = {
      org_agenda = { "<leader>oa", desc = "Open agenda" },
      org_capture = { "<leader>oc", desc = "Capture task" },
    },

    -- Disable org refile maping to avoid buffer-local binding.
    -- Fixes having to type ~/org/ before .org files, i.e. for refiling.
    org = {
      org_refile = false,
    },
  },
})

-- Open inbox
vim.keymap.set("n", "<leader>oI", function()
  vim.cmd.edit(vim.fn.fnameescape(org_file("refile")))
end, {
  desc = "Open Org inbox",
})

-- Open notes
vim.keymap.set("n", "<leader>on", function()
  vim.cmd.edit(vim.fn.fnameescape(org_file("notes")))
end, {
  desc = "Open Org notes",
})

-- Open projects
vim.keymap.set("n", "<leader>op", function()
  vim.cmd.edit(vim.fn.fnameescape(org_file("projects")))
end, {
  desc = "Open Org projects",
})

-- Search archives
vim.keymap.set("n", "<leader>oz", function()
  local org_dir = vim.fs.normalize(vim.env.ORGHOME or vim.fs.joinpath(vim.uv.os_homedir(), "org"))
  local archives = vim.fn.glob(org_dir .. "/*_archive", false, true)

  if #archives == 0 then
    vim.notify("No Org archive files found", vim.log.levels.WARN)
    return
  end

  require("telescope.builtin").live_grep({
    prompt_title = "Org archives",
    search_dirs = archives,
  })
end, {
  desc = "Search Org archives",
})

-- Open today's journal entry, creating it if necessary.
vim.keymap.set("n", "<leader>oj", function()
  vim.cmd.edit(vim.fn.fnameescape(org_file("journal")))

  local bufnr = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local date = os.date("%Y-%m-%d")
  local heading = "* " .. date .. " " .. os.date("%A")
  local heading_line

  -- Reuse an existing top-level heading for today.
  for i, line in ipairs(lines) do
    if line == "* " .. date or line:sub(1, 13) == "* " .. date .. " " then
      heading_line = i
      break
    end
  end

  if not heading_line then
    -- Create today's heading at the end of the file.
    if #lines == 1 and lines[1] == "" then
      vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, {
        heading,
        "",
      })
      heading_line = 1
    else
      vim.api.nvim_buf_set_lines(bufnr, -1, -1, false, {
        "",
        heading,
        "",
      })
      heading_line = #lines + 2
    end

    lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  end

  -- Find the end of today's entry, including any child headings.
  local entry_end = #lines

  for i = heading_line + 1, #lines do
    if lines[i]:match("^%* ") then
      entry_end = i - 1
      break
    end
  end

  -- Continue on a blank line after the entry's existing content.
  local last_content = entry_end

  while last_content > heading_line and lines[last_content]:match("^%s*$") do
    last_content = last_content - 1
  end

  if last_content == entry_end then
    vim.api.nvim_buf_set_lines(bufnr, entry_end, entry_end, false, { "" })
  end

  vim.api.nvim_win_set_cursor(0, { last_content + 1, 0 })
  vim.cmd("normal! zv")
  vim.cmd("startinsert")
end, {
  desc = "Open today's journal entry",
})
---
--- [ NEOGIT ]
---

-- Initialize Neogit with its default settings and automatic Telescope integration.
require("neogit").setup({})

-- Open the Git status interface in a new tab.
vim.keymap.set("n", "<leader>gg", "<cmd>Neogit<CR>", {
  desc = "Open Neogit",
})

--
-- [ GITSIGNS ]
--

require("gitsigns").setup({
  -- Use ASCII signs without requiring a Nerd Font.
  signs = {
    add = { text = "+" },
    change = { text = "~" },
    delete = { text = "_" },
    topdelete = { text = "-" },
    changedelete = { text = "~" },
    untracked = { text = "?" },
  },

  signs_staged = {
    add = { text = "+" },
    change = { text = "~" },
    delete = { text = "_" },
    topdelete = { text = "-" },
    changedelete = { text = "~" },
    untracked = { text = "?" },
  },

  -- Keep blame annotations hidden until explicitly enabled.
  current_line_blame = false,

  current_line_blame_opts = {
    -- Wait 750 milliseconds before showing inline blame.
    delay = 750,
  },

  on_attach = function(bufnr)
    local gitsigns = require("gitsigns")

    -- Register mappings only for buffers attached to Gitsigns.
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, {
        buffer = bufnr,
        desc = desc,
      })
    end

    -- Navigate Git hunks, preserving native navigation in diff windows.
    map("n", "]c", function()
      if vim.wo.diff then
        vim.cmd.normal({ "]c", bang = true })
      else
        gitsigns.nav_hunk("next")
      end
    end, "Next Git hunk")

    map("n", "[c", function()
      if vim.wo.diff then
        vim.cmd.normal({ "[c", bang = true })
      else
        gitsigns.nav_hunk("prev")
      end
    end, "Previous Git hunk")

    -- Inspect and stage the hunk under the cursor.
    map("n", "<leader>gp", gitsigns.preview_hunk, "Preview Git hunk")
    map("n", "<leader>gs", gitsigns.stage_hunk, "Stage/unstage Git hunk")

    -- Stage only the selected lines.
    map("x", "<leader>gs", function()
      gitsigns.stage_hunk({
        vim.fn.line("."),
        vim.fn.line("v"),
      })
    end, "Stage/unstage selected lines")

    -- Inspect blame without keeping annotations visible.
    map("n", "<leader>gB", function()
      gitsigns.blame_line({ full = true })
    end, "Show line blame")

    -- Toggle inline blame.
    map("n", "<leader>gb", gitsigns.toggle_current_line_blame, "Toggle Git blame")

    -- Compare the current buffer with the Git index.
    map("n", "<leader>gd", gitsigns.diffthis, "Diff against index")

    -- Select a Git hunk as a text object.
    map({ "o", "x" }, "ih", gitsigns.select_hunk, "Select Git hunk")
  end,
})

--
-- [ LSP ]
--

-- Initialize Mason using its default settings.
require("mason").setup()

-- Advertise Blink's completion capabilities to all language servers.
vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})

-- Define the language servers to configure, install, and enable.
local servers = {
  -- Lua.
  lua_ls = {
    settings = {
      Lua = {
        diagnostics = {
          globals = { "vim" },
        },

        workspace = {
          checkThirdParty = false,
          library = { vim.env.VIMRUNTIME },
        },
      },
    },
  },

  -- SQL language server.
  sqls = {},

  -- Go.
  gopls = {},

  -- Bash.
  bashls = {},

  -- PowerShell Editor Services.
  powershell_es = {},

  -- Python completion and analysis.
  pyright = {},

  -- Python linting & formatting.
  ruff = {},

  -- Ansible playbooks, roles, and collections.
  ansiblels = {},

  -- Terraform.
  terraformls = {},
  tflint = {},

  -- Terragrunt.
  terragrunt_ls = {},

  -- Jinja templates.
  jinja_lsp = {},

  -- JSON.
  jsonls = {},

  -- Dockerfiles.
  dockerls = {},

  -- Docker Compose files.
  docker_compose_language_service = {},

  -- YAML and pipeline schema associations.
  yamlls = {
    -- (keep your existing yamlls settings block here, unchanged)
  },

  -- Markdown.
  marksman = {},

  -- TOML.
  taplo = {},
}

-- Prerequisites for automatic installation and use.
-- Servers without an entry here have no additional runtime gate.
local server_requirements = {
  ansiblels = { "node", "npm" },
  bashls = { "node", "npm" },
  dockerls = { "node", "npm" },
  docker_compose_language_service = { "node", "npm" },
  jsonls = { "node", "npm" },
  pyright = { "node", "npm" },
  yamlls = { "node", "npm" },

  gopls = { "go" },
  sqls = { "go" },

  powershell_es = { "pwsh" },
}

local enabled_servers = {}
local skipped_servers = {}

for name, config in pairs(servers) do
  local missing = missing_commands(server_requirements[name] or {})

  if #missing == 0 then
    vim.lsp.config(name, config)
    enabled_servers[#enabled_servers + 1] = name
  else
    local reason = "missing " .. table.concat(missing, ", ")

    skipped_servers[#skipped_servers + 1] = name .. ": " .. reason
    record_unavailable("LSP " .. name, reason)
  end
end

table.sort(enabled_servers)
table.sort(skipped_servers)

require("mason-lspconfig").setup({
  ensure_installed = enabled_servers,

  -- Limit activation too, including previously installed servers.
  automatic_enable = enabled_servers,
})

-- Formatters and linters installed through Mason, with their prerequisites.
local tools = {
  -- Formatters.
  stylua = {},
  shfmt = {},
  dockerfmt = {},
  goimports = { "go" },
  prettier = { "node", "npm" },
  ["sql-formatter"] = { "node", "npm" },
  ["markdown-toc"] = { "node", "npm" },

  -- Linters.
  shellcheck = {},
  hadolint = {},
  actionlint = {},
  ["ansible-lint"] = { "python3" },
}

local ensure_tools = {}

for name, requirements in pairs(tools) do
  local missing = missing_commands(requirements)

  if #missing == 0 then
    ensure_tools[#ensure_tools + 1] = name
  else
    record_unavailable("Tool " .. name, "missing " .. table.concat(missing, ", "))
  end
end

table.sort(ensure_tools)

require("mason-tool-installer").setup({
  ensure_installed = ensure_tools,
})

-- Report skipped servers only when requested.
vim.api.nvim_create_user_command("LspSkipped", function()
  local message = #skipped_servers == 0 and "No language servers skipped."
    or "Skipped language servers:\n" .. table.concat(skipped_servers, "\n")

  vim.notify(message, vim.log.levels.INFO)
end, {
  force = true,
  desc = "Show language servers skipped because prerequisites are missing",
})

-- Add buffer-local mappings when a language server attaches.
vim.api.nvim_create_autocmd("LspAttach", {
  group = plugin_group,
  callback = function(event)
    -- Jump to the definition under the cursor.
    vim.keymap.set("n", "grd", vim.lsp.buf.definition, {
      buffer = event.buf,
      desc = "Go to definition",
    })

    -- Let Pyright answer hover requests; Ruff's hover would duplicate them.
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end
  end,
})

--
-- [ DEBUGGING / DAP ]
--

local dap = require("dap")
local dapui = require("dapui")

-- Check Python's environment-creation modules before requesting debugpy.
local python_command = first_executable({ "python3", "python" })
local python_debug_ready = false
local python_debug_reason = "missing python3 or python"

if python_command then
  local ok, result = pcall(function()
    return vim
      .system({
        python_command,
        "-c",
        "import sys; assert sys.version_info.major == 3; import venv, ensurepip",
      }, {
        text = true,
      })
      :wait(3000)
  end)

  python_debug_ready = ok and result.code == 0

  if not python_debug_ready then
    python_debug_reason = "Python 3 needs working venv and ensurepip modules"
  end
end

-- Only request adapters whose language runtimes are available.
local available_adapters = {
  python = python_debug_ready,
  delve = has_executable("go"),
}

if not available_adapters.python then
  record_unavailable("DAP Python", python_debug_reason)
end

if not available_adapters.delve then
  record_unavailable("DAP Go", "missing go")
end

local ensure_adapters = {}

for name, available in pairs(available_adapters) do
  if available then
    ensure_adapters[#ensure_adapters + 1] = name
  end
end

table.sort(ensure_adapters)

require("mason-nvim-dap").setup({
  ensure_installed = ensure_adapters,

  -- Do not install additional adapters implicitly.
  automatic_installation = false,

  handlers = {
    function(config)
      -- Also skip configuration of previously installed adapters
      -- when the corresponding runtime is unavailable.
      if available_adapters[config.name] then
        require("mason-nvim-dap").default_setup(config)
      end
    end,
  },
})

-- Initialize debugger panels.
dapui.setup({})

-- Open the panels once a debug session has initialized.
dap.listeners.after.event_initialized["minimal_dapui"] = function()
  dapui.open()
end

-- Close the panels when the session ends.
dap.listeners.before.event_terminated["minimal_dapui"] = function()
  dapui.close()
end

dap.listeners.before.event_exited["minimal_dapui"] = function()
  dapui.close()
end

-- Use ASCII breakpoint and execution markers.
vim.fn.sign_define("DapBreakpoint", {
  text = "B",
  texthl = "DiagnosticError",
})

vim.fn.sign_define("DapBreakpointCondition", {
  text = "C",
  texthl = "DiagnosticWarn",
})

vim.fn.sign_define("DapLogPoint", {
  text = "L",
  texthl = "DiagnosticInfo",
})

vim.fn.sign_define("DapStopped", {
  text = ">",
  texthl = "DiagnosticInfo",
  linehl = "Visual",
})

vim.fn.sign_define("DapBreakpointRejected", {
  text = "!",
  texthl = "DiagnosticError",
})

-- Avoid starting a session without a configuration for this filetype.
local debug_continue = guarded_action("Debug", function()
  if dap.session() then
    return true
  end

  local configurations = dap.configurations[vim.bo.filetype]

  return configurations ~= nil and #configurations > 0,
    "no debug configuration for filetype " .. vim.bo.filetype
end, function()
  dap.continue()
end)

--
-- [ DEBUGGING KEYBINDINGS ]
--

-- Launch a session or resume execution.
vim.keymap.set("n", "<leader>dc", debug_continue, {
  desc = "Debug: start / continue",
})

-- Toggle a breakpoint on the current line.
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, {
  desc = "Debug: toggle breakpoint",
})

-- Stop only when an expression evaluates to true.
vim.keymap.set("n", "<leader>dB", function()
  vim.ui.input({
    prompt = "Breakpoint condition: ",
  }, function(condition)
    if condition and condition ~= "" then
      dap.set_breakpoint(condition)
    end
  end)
end, {
  desc = "Debug: conditional breakpoint",
})

vim.keymap.set("n", "<leader>dn", dap.step_over, {
  desc = "Debug: step over",
})

vim.keymap.set("n", "<leader>di", dap.step_into, {
  desc = "Debug: step into",
})

vim.keymap.set("n", "<leader>do", dap.step_out, {
  desc = "Debug: step out",
})

vim.keymap.set("n", "<leader>dt", dap.terminate, {
  desc = "Debug: terminate",
})

vim.keymap.set("n", "<leader>dr", dap.run_last, {
  desc = "Debug: run last",
})

vim.keymap.set("n", "<leader>du", dapui.toggle, {
  desc = "Debug: toggle panels",
})

vim.keymap.set("n", "<leader>dR", function()
  dap.repl.toggle()
end, {
  desc = "Debug: toggle REPL",
})

vim.keymap.set({ "n", "x" }, "<leader>de", function()
  dapui.eval()
end, {
  desc = "Debug: evaluate expression",
})

--
-- [ TREESITTER ]
--

local treesitter_languages = {
  -- Documentation.
  "markdown",
  "markdown_inline",

  -- Go and module/workspace files.
  "go",
  "gomod",
  "gosum",
  "gowork",

  -- Python.
  "python",

  -- Shell scripting.
  "bash",
  "powershell",

  -- Infrastructure as code.
  "bicep",
  "hcl",
  "terraform",

  -- Structured data, configuration, and YAML-based automation.
  "json",
  "json5",
  "toml",
  "yaml",

  -- Containers.
  "dockerfile",

  -- Databases.
  "sql",

  -- Templates.
  "jinja",
  "jinja_inline",
  "gotmpl",
  "helm",
  "html",

  -- Useful if you write AWS CDK applications in TypeScript/JavaScript.
  "typescript",
  "javascript",

  -- Neovim configuration and documentation.
  "lua",
  "luadoc",
  "vim",
  "vimdoc",
  "query",
}

local treesitter_missing = missing_commands({ "curl", "tar" })

if not first_executable({ "cc", "gcc", "clang", "cl", "zig" }) then
  treesitter_missing[#treesitter_missing + 1] = "C compiler"
end

if vim.fn.has("nvim-0.12") == 1 and not has_executable("tree-sitter") then
  treesitter_missing[#treesitter_missing + 1] = "tree-sitter"
end

local can_install_parsers = #treesitter_missing == 0

if not can_install_parsers then
  record_unavailable(
    "Treesitter automatic installation",
    "missing " .. table.concat(treesitter_missing, ", ")
  )
end

if vim.fn.has("nvim-0.12") == 1 then
  -- Neovim 0.12+: use the rewritten main-branch API.
  local treesitter = require("nvim-treesitter")

  treesitter.setup({})

  -- Install missing parsers asynchronously.
  if can_install_parsers then
    treesitter.install(treesitter_languages)
  end

  -- Enable highlighting when a file is opened.
  vim.api.nvim_create_autocmd("FileType", {
    group = plugin_group,
    desc = "Enable Tree-sitter highlighting when a parser is available",
    callback = function(event)
      -- Skip special buffers such as terminals and plugin interfaces.
      if vim.bo[event.buf].buftype ~= "" then
        return
      end

      -- Files without an installed parser retain traditional highlighting.
      pcall(vim.treesitter.start, event.buf)
    end,
  })
else
  -- Neovim 0.11: use the legacy master-branch API.
  require("nvim-treesitter.configs").setup({
    ensure_installed = can_install_parsers and treesitter_languages or {},
    sync_install = false,
    auto_install = false,

    highlight = {
      enable = true,
      additional_vim_regex_highlighting = false,
    },

    -- Preserve your existing indentation behavior.
    indent = {
      enable = false,
    },
  })
end

--
-- [ FORMATTING ]
--

local formatters_by_ft = {
  python = { "ruff_fix", "ruff_organize_imports", "ruff_format" },
  lua = { "stylua" },
  sh = { "shfmt" },
  bash = { "shfmt" },
  go = { "goimports", "gofmt" },
  json = { "prettier" },
  jsonc = { "prettier" },
  yaml = { "prettier" },
  ["yaml.ansible"] = { "prettier" },
  ["yaml.docker-compose"] = { "prettier" },
  toml = { "taplo" },
  dockerfile = { "dockerfmt" },
  markdown = { "markdown-toc" },
  sql = { "sql_formatter" },
}

-- These formatters call programs that Mason does not install.
if has_executable("terraform") then
  formatters_by_ft.terraform = { "terraform_fmt" }
  formatters_by_ft["terraform-vars"] = { "terraform_fmt" }
end

if has_executable("terragrunt") then
  formatters_by_ft.hcl = { "terragrunt_hclfmt" }
end

require("conform").setup({
  formatters_by_ft = formatters_by_ft,

  format_on_save = {
    timeout_ms = 2000,
    lsp_format = "fallback",
  },
})

vim.keymap.set({ "n", "x" }, "<leader>f", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, {
  desc = "Format buffer",
})

--
-- [ LINTING ]
--

local lint = require("lint")

-- Command-line names for linters run through nvim-lint.
local linter_commands = {
  hadolint = "hadolint",
  actionlint = "actionlint",
}

local function run_linter(name)
  if has_executable(linter_commands[name]) then
    lint.try_lint(name)
  end
end

vim.api.nvim_create_autocmd({ "BufReadPost", "FileType", "BufWritePost" }, {
  group = plugin_group,
  desc = "Run linters that are not language servers",
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" then
      return
    end

    local filetype = vim.bo[event.buf].filetype
    local path = vim.api.nvim_buf_get_name(event.buf):gsub("\\", "/")

    if filetype == "dockerfile" then
      run_linter("hadolint")
    elseif filetype:match("^yaml") and path:match("/%.github/workflows/") then
      run_linter("actionlint")
    end
  end,
})

--
-- [ HAWTKEYS KEYBIND ERGONOMICS ]
--

require("hawtkeys").setup({
  leader = " ",
  keyboardLayout = "qwerty",
})

--
-- [ TELESCOPE SEARCH ]
--

-- Initialize Telescope with its default settings.
require("telescope").setup({
  defaults = {
    mappings = {
      i = {
        ["<C-t>"] = require("trouble.sources.telescope").open,
      },
      n = {
        ["<C-t>"] = require("trouble.sources.telescope").open,
      },
    },
  },
})

-- Work around telescope-orgmode closing on already-opened picker.
local tele_actions = require("telescope.actions")
local tele_state = require("telescope.actions.state")
local original_close = tele_actions.close

tele_actions.close = setmetatable({}, {
  __call = function(_, prompt_bufnr, ...)
    if tele_state.get_current_picker(prompt_bufnr) == nil then
      return
    end

    return original_close(prompt_bufnr, ...)
  end,

  __index = original_close,
})

require("telescope").load_extension("repo")

-- Load Telescope's built-in search pickers.
local pickers = require("telescope.builtin")

local function check_ripgrep()
  return has_executable("rg"), "install ripgrep (rg)"
end

if not has_executable("rg") then
  record_unavailable("Telescope content search", "missing rg")
end

local search_word = guarded_action("Search current word", check_ripgrep, function()
  pickers.grep_string()
end)

local search_grep = guarded_action("Search file contents", check_ripgrep, function()
  pickers.live_grep()
end)

if not has_executable("man") then
  record_unavailable("Manual-page search", "missing man")
end

local search_manuals = guarded_action("Search manuals", function()
  return has_executable("man"), "install man and manual pages"
end, function()
  pickers.man_pages()
end)

-- Keep indexed repository discovery optional.
local function locate_command()
  return first_executable({ "plocate", "locate", "glocate" })
end

if not locate_command() then
  record_unavailable("Repository search", "missing plocate, locate, or glocate")
end

local search_repositories = guarded_action("Search repositories", function()
  return locate_command() ~= nil, "install a locate implementation and populate its database"
end, function()
  require("telescope").extensions.repo.cached_list({
    bin = locate_command(),
  })
end)

vim.keymap.set("n", "<leader>t", "<cmd>Telescope<CR>", {
  desc = "Open Telescope",
})

-- List available Telescope pickers.
vim.keymap.set("n", "<leader>sp", pickers.builtin, {
  desc = "Search pickers",
})

-- Search open buffers.
vim.keymap.set("n", "<leader>sb", pickers.buffers, {
  desc = "Search buffers",
})

-- Search filenames in the working directory.
vim.keymap.set("n", "<leader>sf", pickers.find_files, {
  desc = "Search files",
})

-- Search for the word under the cursor.
vim.keymap.set("n", "<leader>sw", search_word, {
  desc = "Search current word",
})

-- Search file contents interactively.
vim.keymap.set("n", "<leader>sg", search_grep, {
  desc = "Search by grep",
})

-- Reopen the previous Telescope picker.
vim.keymap.set("n", "<leader>sr", pickers.resume, {
  desc = "Resume search",
})

-- Search Neovim and plugin help tags.
vim.keymap.set("n", "<leader>sh", pickers.help_tags, {
  desc = "Search help",
})

-- Search available system manual pages.
vim.keymap.set("n", "<leader>sm", search_manuals, {
  desc = "Search manuals",
})

-- Find repositories using the system's filesystem index.
vim.keymap.set("n", "<leader>sR", search_repositories, {
  desc = "Search repositories",
})

-- Configure Telescope's orgmode integration
require("telescope").load_extension("orgmode")

vim.keymap.set("n", "<leader>or", function()
  require("telescope").extensions.orgmode.refile_heading()
end, {
  desc = "Refile Org heading",
})

vim.keymap.set("n", "<leader>oh", function()
  require("telescope").extensions.orgmode.search_headings()
end, {
  desc = "Search Org headings",
})

--
-- [ COLOR PREVIEWS ]
--

require("colorizer").setup({
  user_default_options = {
    -- Avoid highlighting ordinary words such as "red".
    names = false,

    RGB = true,
    RGBA = true,
    RRGGBB = true,
    RRGGBBAA = true,

    rgb_fn = true,
    hsl_fn = true,
    mode = "background",
  },
})

vim.keymap.set("n", "<leader>uc", "<cmd>ColorizerToggle<CR>", {
  desc = "Toggle color previews",
})

--
-- [ SYMBOL REFERENCE HIGHLIGHTING ]
--

require("illuminate").configure({
  delay = 200,
  disable_keymaps = true,

  providers = {
    "lsp",
    "treesitter",
    "regex",
  },

  min_count_to_highlight = 2,

  filetypes_denylist = {
    "dirbuf",
    "dirvish",
    "fugitive",
    "carbon",
    "Trouble",
    "TelescopePrompt",
  },
})

vim.keymap.set("n", "<leader>ui", function()
  require("illuminate").toggle()
end, {
  desc = "Toggle reference highlighting",
})

--
-- [ PRECOGNITION MOTION HINTS ]
--

require("precognition").setup({
  -- Display motion hints immediately.
  startVisible = true,

  -- Hide empty virtual hint lines.
  showBlankVirtLine = false,

  -- Match the active colorscheme's comment highlighting.
  highlightColor = {
    link = "Comment",
  },

  -- Hide the dense per-character f/F hints.
  targetedMotionHints = {
    enabled = false,
  },
})

-- Toggle motion hints with Space+u+p.
vim.keymap.set("n", "<leader>up", "<cmd>Precognition toggle<CR>", {
  desc = "Toggle motion hints",
})

-- Show motion hints until the next cursor movement with Space+u+P.
vim.keymap.set("n", "<leader>uP", "<cmd>Precognition peek<CR>", {
  desc = "Peek motion hints",
})

--
-- [ ARENA BUFFER SWITCHER ]
--

require("arena").setup({
  max_items = 10,
  devicons = true,
})

vim.keymap.set("n", "<leader>ba", "<cmd>ArenaToggle<CR>", {
  desc = "Open frequently used buffers",
})

--
-- [ WHICH-KEY ]
--

require("which-key").setup({
  -- Disable decorative mapping icons.
  icons = {
    mappings = true,
  },

  -- Label keybinding prefixes; individual mappings supply their own descriptions.
  spec = {
    { "<leader>d", group = "Debug" },
    { "<leader>g", group = "Git" },
    { "<leader>s", group = "Search" },
    { "<leader>u", group = "UI" },
    { "<leader>b", group = "Buffers" },
    { "<leader>x", group = "Diagnostics / lists" },
    { "<leader>o", group = "Org" },
  },
})

--
-- [ MINI.NVIM MODULES ]
--

-- Better text objects.
require("mini.ai").setup({})

-- Surround manipulation.
require("mini.surround").setup({})

-- Consistent bracket-based navigation.
require("mini.bracketed").setup({})

-- Highlight and remove trailing whitespace.
require("mini.trailspace").setup({})

-- Automatically remove trailing whitespace in normal files, except Markdown.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = plugin_group,
  desc = "Trim trailing whitespace and blank lines",
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" or vim.bo[event.buf].filetype == "markdown" then
      return
    end

    MiniTrailspace.trim()
    MiniTrailspace.trim_last_lines()
  end,
})

-- Visualize indentation scope.
require("mini.indentscope").setup({
  draw = {
    delay = 100,
    animation = require("mini.indentscope").gen_animation.none(),
  },
})

-- Better buffer deletion.
require("mini.bufremove").setup({})

-- Text manipulation operators.
require("mini.operators").setup({
  -- Avoid conflicts with Neovim's built-in LSP gr mappings.
  replace = {
    prefix = "gR",
  },
})

-- Move lines and visual selections.
require("mini.move").setup({
  mappings = {
    -- Move selections in all four directions.
    left = "<M-h>",
    right = "<M-l>",
    down = "<M-j>",
    up = "<M-k>",

    -- Move lines in normal mode.
    line_left = "<M-h>",
    line_right = "<M-l>",
    line_down = "<M-j>",
    line_up = "<M-k>",
  },
})

-- Automatically insert matching brackets and quotes.
require("mini.pairs").setup({})

-- Interactive text alignment.
require("mini.align").setup({})

-- Useful statusline without another plugin dependency.
require("mini.statusline").setup({
  use_icons = true,
})

--
-- [ MINI.NVIM KEYBINDINGS ]
--

local wk = require("which-key")

wk.add({
  -- mini.operators
  { "gx", desc = "Exchange text" },
  { "gX", desc = "Replace with register" },
  { "gm", desc = "Multiply text" },
  { "gs", desc = "Sort text" },
  { "g=", desc = "Evaluate text" },

  -- mini.move
  { "<M-h>", desc = "Move selection left", mode = { "n", "v" } },
  { "<M-j>", desc = "Move selection down", mode = { "n", "v" } },
  { "<M-k>", desc = "Move selection up", mode = { "n", "v" } },
  { "<M-l>", desc = "Move selection right", mode = { "n", "v" } },

  -- mini.pairs
  { "(", desc = "Insert matching parentheses", mode = "i" },
  { "[", desc = "Insert matching brackets", mode = "i" },
  { "{", desc = "Insert matching braces", mode = "i" },
  { '"', desc = "Insert matching quotes", mode = "i" },
  { "'", desc = "Insert matching quotes", mode = "i" },
  { "`", desc = "Insert matching backticks", mode = "i" },

  -- mini.align
  { "ga", desc = "Align text" },
  { "gA", desc = "Align text with preview" },
})

--
-- [ BUFFERLINE ]
--

local function close_buffer(bufnr)
  -- Preserve window layouts and do not force-discard unsaved changes.
  require("mini.bufremove").delete(bufnr, false)
end

require("bufferline").setup({
  options = {
    mode = "buffers",

    show_buffer_icons = true,
    show_buffer_close_icons = true,
    show_close_icon = false,

    buffer_close_icon = "x",
    modified_icon = "+",
    left_trunc_marker = "<",
    right_trunc_marker = ">",

    indicator = {
      style = "none",
    },

    separator_style = { "|", "|" },

    close_command = close_buffer,
    right_mouse_command = false,
    middle_mouse_command = close_buffer,

    diagnostics = "nvim_lsp",
    diagnostics_indicator = function(count)
      return "(" .. count .. ")"
    end,

    always_show_bufferline = true,
  },
})

vim.keymap.set("n", "<leader>bn", "<cmd>BufferLineCycleNext<CR>", {
  desc = "Next buffer",
})

vim.keymap.set("n", "<leader>bp", "<cmd>BufferLineCyclePrev<CR>", {
  desc = "Previous buffer",
})

vim.keymap.set("n", "<leader>bd", function()
  close_buffer(0)
end, {
  desc = "Close buffer",
})

--
-- [ PLUGIN UPDATES ]
--

-- Immediately update one plugin to its configured version.
-- Usage: :PluginUpdate nvim-lspconfig
-- This skips confirmation but still respects the plugin's version constraint.
-- No minimum release age is enforced.
vim.api.nvim_create_user_command("PluginUpdate", function(opts)
  vim.pack.update({ opts.args }, {
    force = true,
  })
end, {
  nargs = 1,
  desc = "Update one plugin without confirmation",
})

-- Immediately update all managed plugins to their configured versions.
-- Usage: :PluginsUpdate
-- No minimum release age is enforced.
vim.api.nvim_create_user_command("PluginsUpdate", function()
  vim.pack.update(nil, {
    force = true,
  })
end, {
  nargs = 0,
  desc = "Update all plugins without confirmation",
})

--
-- [ MINI.STARTER START SCREEN ]
--

local starter = require("mini.starter")

starter.setup({
  -- Show the start screen when launching Neovim without a target.
  autoopen = true,

  -- Require Enter to execute an item after filtering.
  evaluate_single = false,

  header = function()
    return "Neovim v" .. tostring(vim.version())
  end,

  items = {
    {
      name = "Find files",
      action = function()
        require("telescope.builtin").find_files()
      end,
      section = "Search",
    },
    {
      name = "Grep project",
      action = search_grep,
      section = "Search",
    },
    {
      name = "Repositories",
      action = search_repositories,
      section = "Search",
    },
    {
      name = "Buffers",
      action = function()
        require("telescope.builtin").buffers()
      end,
      section = "Search",
    },

    {
      name = "New file",
      action = "enew",
      section = "Actions",
    },
    {
      name = "Explore directory",
      action = "Carbon",
      section = "Actions",
    },
    {
      name = "Git status",
      action = "Neogit",
      section = "Actions",
    },
    {
      name = "Choose theme",
      action = "Themery",
      section = "Actions",
    },
    {
      name = "Quit",
      action = "quit",
      section = "Actions",
    },

    -- Recent files across all directories.
    starter.sections.recent_files(5, false),
  },

  content_hooks = {
    starter.gen_hook.adding_bullet("> "),
    starter.gen_hook.aligning("center", "center"),
  },

  footer = "Type an item prefix, or use Up/Down and Enter. Backspace clears characters.",
})

-- Reopen the start screen with Space+u+s.
vim.keymap.set("n", "<leader>us", function()
  starter.open()
end, {
  desc = "Open start screen",
})
