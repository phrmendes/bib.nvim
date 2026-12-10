vim.g.did_bib_plugin = true

local root = assert(vim.uv.cwd())
vim.opt.runtimepath:prepend(root)
package.path = vim.fs.joinpath(root, "lua", "?.lua") .. ";" .. vim.fs.joinpath(root, "lua", "?", "init.lua") .. ";" .. package.path

if #vim.api.nvim_list_uis() == 0 then
  local mini = vim.env.MINI_NVIM ---@type string|nil
  local sqlite = vim.env.SQLITE_LUA ---@type string|nil
  assert(mini and mini ~= "", "MINI_NVIM is not set. Run this config through `devenv test`.")
  assert(sqlite and sqlite ~= "", "SQLITE_LUA is not set. Run this config through devenv test.")
  vim.opt.runtimepath:append(mini)
  vim.opt.runtimepath:append(sqlite)

  local grammars_dir = vim.env.BIB_GRAMMARS ---@type string|nil

  if grammars_dir then
    vim.iter({ "bibtex", "latex", "markdown", "markdown_inline", "yaml" }):each(function(name)
      local so = vim.fs.joinpath(grammars_dir, name .. ".so")
      if not vim.uv.fs_stat(so) then return end

      pcall(vim.treesitter.language.add, name, { path = so })
    end)
  end

  require("mini.test").setup()
  require("mini.doc").setup({
    hooks = {
      doc_pre = function(lines) return lines end,
    },
  })
end
