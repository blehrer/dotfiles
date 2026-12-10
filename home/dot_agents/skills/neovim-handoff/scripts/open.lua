local findings_path = assert(vim.env.NVIM_HANDOFF_FINDINGS, 'Missing findings file')
local thread = assert(vim.env.NVIM_HANDOFF_THREAD, 'Missing source thread ID')
-- Older launchers supplied only the Codex thread ID.
local agent = vim.env.NVIM_HANDOFF_AGENT or 'codex'
local fork_args = {
  claude = { '--resume', thread, '--fork-session' },
  codex = { 'fork', thread },
}
local args = assert(fork_args[agent], 'Unsupported handoff agent: ' .. agent)
local executable = vim.fn.exepath(agent)
assert(thread ~= '' and executable ~= '', 'A source session ID and the ' .. agent .. ' CLI are required')

local findings = vim.json.decode(table.concat(vim.fn.readfile(findings_path), '\n'))
assert(type(findings.title) == 'string' and findings.title ~= '', 'Name the quickfix list')
assert(vim.islist(findings.items) and #findings.items > 0, 'Provide at least one finding')
assert(vim.fn.setqflist({}, ' ', { title = findings.title, items = findings.items }) == 0)
vim.cmd.cfirst()
vim.cmd('copen ' .. math.min(#findings.items, 8))
vim.cmd.wincmd('p')

local sessions = require('sidekick.cli.session')
sessions.setup()
local tool = require('sidekick.config').get_tool(agent):clone({
  cmd = vim.list_extend({ executable }, args),
})
local session = sessions.new({ tool = tool, backend = 'terminal' })
session.opts.layout = 'right'
session.opts.split.width = 0.5
require('sidekick.cli.state').attach({ tool = tool, session = session }, { show = true, focus = true })
