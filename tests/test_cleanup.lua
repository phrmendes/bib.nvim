local test = require("mini.test")
local utils = dofile("tests/utils.lua")
local eq = test.expect.equality
local T = test.new_set()

T["child test state is isolated and removed"] = function()
  local original = test.new_set
  local hooks = nil ---@type {pre_case: fun(), post_case: fun(), post_once: fun()}|nil
  ---@param opts {hooks: {pre_case: fun(), post_case: fun(), post_once: fun()}}
  local function capture(opts)
    hooks = opts.hooks
    return original(opts)
  end
  rawset(test, "new_set", capture)
  local child = utils.new_child_set()
  rawset(test, "new_set", original)
  assert(hooks)
  local parent_home = vim.env.HOME ---@type string|nil
  local ok, result = xpcall(function()
    hooks.pre_case()
    ---@type {home: string, data: string, config: string, state: string, cache: string}
    return child.lua([[return { home = vim.env.HOME, data = vim.env.XDG_DATA_HOME, config = vim.env.XDG_CONFIG_HOME, state = vim.env.XDG_STATE_HOME, cache = vim.env.XDG_CACHE_HOME }]])
  end, debug.traceback)
  hooks.post_case()
  hooks.post_once()
  assert(ok, result)
  assert(result.home ~= parent_home and result.home ~= "")
  eq(result.data, vim.fs.joinpath(result.home, "data"))
  eq(result.config, vim.fs.joinpath(result.home, "config"))
  eq(result.state, vim.fs.joinpath(result.home, "state"))
  eq(result.cache, vim.fs.joinpath(result.home, "cache"))
  eq(vim.uv.fs_stat(result.home), nil)
  eq(vim.env.HOME, parent_home)
end

T["child cleanup reports directory removal failures"] = function()
  local original = test.new_set
  local hooks = nil ---@type {pre_case: fun(), post_case: fun(), post_once: fun()}|nil
  ---@param opts {hooks: {pre_case: fun(), post_case: fun(), post_once: fun()}}
  local function capture(opts)
    hooks = opts.hooks
    return original(opts)
  end
  rawset(test, "new_set", capture)
  local child = utils.new_child_set()
  rawset(test, "new_set", original)
  assert(hooks)
  hooks.pre_case()
  local root = child.lua_get("vim.env.HOME") ---@type string
  local remove = vim.fn.delete
  rawset(vim.fn, "delete", function(path, ...)
    if path == root then error("injected cleanup failure") end
    return remove(path, ...)
  end)
  local ok, err = pcall(hooks.post_case)
  rawset(vim.fn, "delete", remove)
  hooks.post_once()
  vim.fn.delete(root, "rf")

  eq(ok, false)
  assert(tostring(err):find("injected cleanup failure", 1, true))
end

T["child cleanup reports stat failures"] = function()
  local original = test.new_set
  local hooks = nil ---@type {pre_case: fun(), post_case: fun(), post_once: fun()}|nil
  ---@param opts {hooks: {pre_case: fun(), post_case: fun(), post_once: fun()}}
  local function capture(opts)
    hooks = opts.hooks
    return original(opts)
  end
  rawset(test, "new_set", capture)
  local child = utils.new_child_set()
  rawset(test, "new_set", original)
  assert(hooks)
  hooks.pre_case()
  local root = child.lua_get("vim.env.HOME") ---@type string
  local stat = vim.uv.fs_stat
  rawset(vim.uv, "fs_stat", function(path, ...)
    if path == root then return nil, "injected stat failure", "EACCES" end
    return stat(path, ...)
  end)
  local ok, err = pcall(hooks.post_case)
  rawset(vim.uv, "fs_stat", stat)
  hooks.post_once()
  vim.fn.delete(root, "rf")

  eq(ok, false)
  assert(tostring(err):find("injected stat failure", 1, true))
end

return T
