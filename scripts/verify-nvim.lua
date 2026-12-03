-- Run by verify.sh inside nvim: every plugin loads and every language server is on PATH.
local missing = {}
for _, bin in ipairs({
	'lua-language-server', 'basedpyright-langserver', 'typescript-language-server',
	'vscode-html-language-server', 'vscode-css-language-server', 'ngserver', 'svelteserver', 'jdtls',
}) do
	if vim.fn.executable(bin) == 0 then missing[#missing + 1] = bin end
end
for _, mod in ipairs({
	'snacks', 'blink.cmp', 'lualine', 'gitsigns', 'conform', 'jdtls',
	'auto-save', 'nvim-autopairs', 'tiny-inline-diagnostic', 'nvim-web-devicons',
}) do
	if not pcall(require, mod) then missing[#missing + 1] = 'module:' .. mod end
end
if not pcall(function() Snacks.dashboard.open() end) then missing[#missing + 1] = 'snacks-dashboard' end
for _, ls in ipairs({ 'angularls', 'basedpyright', 'cssls', 'html', 'lua_ls', 'ts_ls' }) do
	local c = vim.lsp.config[ls]
	if not (c and c.cmd) then missing[#missing + 1] = 'lsp-config:' .. ls end
end
io.stdout:write(#missing == 0 and 'ALL-OK' or table.concat(missing, ','))
