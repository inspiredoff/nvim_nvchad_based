local M = {}
M.count = 0

M.insert_python_log_variable = function()
  local api = vim.api
  local mode = vim.fn.mode()

  if mode == "v" or mode == "V" or mode == "\22" then
    vim.cmd 'noau normal! "vy'
    local var_name = vim.fn.getreg "v"
    var_name = var_name:gsub("^%s+", ""):gsub("%s+$", "")

    if var_name and #var_name > 0 then
      M.count = M.count + 1
      local log_sep = string.format('logging.error("=" * 150)')
      local log_header = string.format('logging.error("= Log #%d =")', M.count)
      local log_text = string.format('logging.error("%s: %%s", %s)', var_name, var_name)
      local keys = api.nvim_replace_termcodes(
        'o' .. log_sep .. '<Esc>'
        .. 'o' .. log_header .. '<Esc>'
        .. 'o' .. log_text .. '<Esc>',
        true, false, true
      )
      api.nvim_feedkeys(keys, 'n', false)
    else
      print "No valid variable name selected"
    end
  else
    print "Please select text in visual mode"
  end
end

M.log_variable_under_cursor = function()
  local api = vim.api
  local word = vim.fn.expand "<cword>"
  if word and #word > 0 then
    M.count = M.count + 1
    local log_sep = string.format('logging.error("=" * 150)')
    local log_header = string.format('logging.error("= Log #%d =")', M.count)
    local log_text = string.format('logging.error("%s: %%s", %s)', word, word)
    local keys = api.nvim_replace_termcodes(
      'o' .. log_sep .. '<Esc>'
      .. 'o' .. log_header .. '<Esc>'
      .. 'o' .. log_text .. '<Esc>',
      true, false, true
    )
    api.nvim_feedkeys(keys, 'n', false)
  else
    print "No word under cursor"
  end
end

M.reset_count = function()
  M.count = 0
  print("Log counter reset")
end

return M

