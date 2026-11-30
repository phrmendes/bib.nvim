local format_item = require("bib.utils").format_item
local handle_selection = require("bib.utils").handle_selection
local load = require("bib.utils.backends").load

local commands = {}

--- Search bib (or zotero) and open reference
---@param args? string Use `zotero` to restrict the search to Zotero.
function commands.search(args)
  local zotero_only = vim.trim(args or "") == "zotero"
  local win = vim.api.nvim_get_current_win()
  local bufnr = vim.api.nvim_get_current_buf()

  vim.schedule(function()
    if not vim.api.nvim_win_is_valid(win) or not vim.api.nvim_buf_is_valid(bufnr) then return end

    vim.api.nvim_win_call(win, function()
      local backend, err = load.search(bufnr, zotero_only)

      if not backend and err ~= nil then vim.lsp.log.warn("[bib] search backend failed: " .. tostring(err)) end

      if not backend then
        vim.notify("No entries found", vim.log.levels.INFO)
        return
      end

      local raw = backend:all()

      if not raw or #raw == 0 then
        vim.notify("No entries found", vim.log.levels.INFO)
        return
      end

      ---@param entry BibEntryLike
      ---@return {display: string, key: string, zotkey: string|nil}
      local function picker_item(entry) return { display = format_item(entry), key = entry.key, zotkey = entry.zotkey } end
      local items = vim.iter(raw):map(picker_item):totable()

      vim.ui.select(items, {
        prompt = "References:",
        format_item = function(v) return v.display end,
      }, function(item)
        if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_call(win, function() handle_selection(item, backend) end) end
      end)
    end)
  end)
end

return commands
