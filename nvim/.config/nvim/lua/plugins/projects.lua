local function normalize_path(path, fallback)
  if path and #path > 0 then
    return vim.fn.expand(path)
  end
  if fallback and #fallback > 0 then
    return vim.fn.expand(fallback)
  end
  return nil
end

local dec_home = normalize_path(vim.env.DEC_HOME, "~/DEC")
local devel_dir = normalize_path(vim.env.DEC_DEVEL, dec_home and (dec_home .. "/devel") or "~/DEC/devel")
local function devel_label()
  if not devel_dir or #devel_dir == 0 then
    return "DEC projects"
  end
  return vim.fn.fnamemodify(devel_dir, ":~")
end

local function open_devel_project()
  if not devel_dir then
    vim.notify("Cannot resolve DEC project directory. Set DEC_DEVEL or DEC_HOME.", vim.log.levels.ERROR)
    return
  end

  if vim.fn.isdirectory(devel_dir) == 0 then
    vim.notify("Projects directory " .. devel_dir .. " does not exist", vim.log.levels.WARN)
    return
  end

  local ok_scan, scan = pcall(require, "plenary.scandir")
  if not ok_scan then
    vim.notify("plenary.nvim is required to list projects", vim.log.levels.ERROR)
    return
  end

  local ok_pickers, pickers = pcall(require, "telescope.pickers")
  if not ok_pickers then
    vim.notify("telescope is not available", vim.log.levels.ERROR)
    return
  end

  local dirs = scan.scan_dir(devel_dir, { depth = 1, only_dirs = true, hidden = false })
  table.sort(dirs, function(a, b)
    return a:lower() < b:lower()
  end)

  if vim.tbl_isempty(dirs) then
    vim.notify("No projects found in " .. devel_dir, vim.log.levels.WARN)
    return
  end

  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")
  local builtin = require("telescope.builtin")

  pickers
    .new({}, {
      prompt_title = devel_label() .. " projects",
      finder = finders.new_table({
        results = dirs,
        entry_maker = function(dir)
          return {
            value = dir,
            display = vim.fn.fnamemodify(dir, ":t"),
            ordinal = dir,
          }
        end,
      }),
      sorter = conf.generic_sorter({}),
      attach_mappings = function()
        actions.select_default:replace(function(prompt_bufnr)
          local selection = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          if not selection or not selection.value then
            return
          end

          -- Jump into the project and immediately open file picker scoped to it.
          vim.cmd("cd " .. vim.fn.fnameescape(selection.value))
          builtin.find_files({ cwd = selection.value, hidden = true })
        end)
        return true
      end,
    })
    :find()
end

return {
  -- Project root detection + recent projects
  {
    "ahmedkhalf/project.nvim",
    event = "VeryLazy",
    opts = {
      manual_mode = false, -- auto-detect roots
      detection_methods = { "pattern", "lsp" }, -- use .git/Makefile/etc and LSP roots
      patterns = { ".git", "Makefile", "package.json", "pyproject.toml", "Cargo.toml" },
      -- where project.nvim stores its recent projects file
      datapath = vim.fn.stdpath("data"),
      projects_path = devel_dir,
      show_hidden = false,
    },
    config = function(_, opts)
      require("project_nvim").setup(opts)
      -- Telescope integration: :Telescope projects
      pcall(require("telescope").load_extension, "projects")
    end,
  },

  -- Quality-of-life Telescope bindings for *your* projects dir
  {
    "nvim-telescope/telescope.nvim",
    optional = true,
    keys = {
      {
        "<leader>fd",
        function()
          if not devel_dir then
            vim.notify("Set DEC_DEVEL or DEC_HOME to use this mapping", vim.log.levels.WARN)
            return
          end
          require("telescope.builtin").find_files({ cwd = devel_dir, hidden = true })
        end,
        desc = "Find files in " .. devel_label(),
      },
      {
        "<leader>fD",
        function()
          if not devel_dir then
            vim.notify("Set DEC_DEVEL or DEC_HOME to use this mapping", vim.log.levels.WARN)
            return
          end
          require("telescope.builtin").live_grep({
            cwd = devel_dir,
            additional_args = function()
              return { "--hidden" }
            end,
          })
        end,
        desc = "Grep in " .. devel_label(),
      },
      {
        "<leader>pp",
        open_devel_project,
        desc = "Projects in " .. devel_label(),
      },
    },
  },
}
