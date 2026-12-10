local notes = {}

--- Extract text from HTML using pandoc.
---@param html string Zotero note content in HTML.
---@param callback fun(text: string|nil) Receives converted text, or nil when conversion fails.
function notes.to_markdown(html, callback)
  vim.async
    .run(
      ---@return nil
      function()
        local result = nil ---@type vim.SystemCompleted|nil
        vim.async.await(
          ---@param done fun(success: boolean)
          function(done)
            local ok = pcall(
              vim.system,
              { "pandoc", "-f", "html", "-t", "plain", "--wrap=none" },
              {
                stdin = html,
                text = true,
                timeout = 5000,
              },
              ---@param value vim.SystemCompleted
              function(value)
                result = value
                done(true)
              end
            )

            if not ok then
              result = { code = -1, signal = 0, stdout = "", stderr = "" }
              done(true)
            end
          end
        )

        vim.async.sleep(0)
        result = assert(result)
        callback(result.code == 0 and result.stdout or nil)
        return nil
      end
    )
    :raise_on_error()
end

return notes
