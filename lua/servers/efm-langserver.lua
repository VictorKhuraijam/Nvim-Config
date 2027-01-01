-- ================================================================================================
-- TITLE : efm-langserver
-- ABOUT : a general purpose language server protocol implemented here for linters/formatters
-- LINKS :
--   > github : https://github.com/mattn/efm-langserver
--   > configs: https://github.com/creativenull/efmls-configs-nvim/tree/main
-- ================================================================================================

-- @param capabilities table LSP client capabilities (from nvim-cmp)
-- @return nil
--return function(capabilities)
return function()
	local luacheck = require("efmls-configs.linters.luacheck") -- lua linter
	local stylua = require("efmls-configs.formatters.stylua") -- lua formatter
	--	local flake8 = require("efmls-configs.linters.flake8") -- python linter
	--	local black = require("efmls-configs.formatters.black") -- python formatter
	local golangci_lint = require("efmls-configs.linters.golangci_lint") -- go linter
	golangci_lint.rootMarkers = { "go.mod" }
	golangci_lint.lintCommand =
		'golangci-lint run --color never --output.tab.path=stdout --path-mode=abs "$(dirname "${INPUT}")"'
	golangci_lint.lintFormats = { "%f:%l:%c %m" }

	local gofumpt = require("efmls-configs.formatters.gofumpt") -- go formatter
	local prettier = require("efmls-configs.formatters.prettier") -- ts/js/solidity/json/docker/html/css/react/svelte/vue formatter
	local eslint_d = require("efmls-configs.linters.eslint_d") -- ts/js/solidity/json/react/svelte/vue linter
	local fixjson = require("efmls-configs.formatters.fixjson") -- json formatter
	local shellcheck = require("efmls-configs.linters.shellcheck") -- bash linter
	local shfmt = require("efmls-configs.formatters.shfmt") -- bash formatter
	--	local hadolint = require("efmls-configs.linters.hadolint") -- docker linter
	--	local cpplint = require("efmls-configs.linters.cpplint") -- c/cpp linter
	--	local clangformat = require("efmls-configs.formatters.clang_format") -- c/cpp formatter
	--	local solhint = require("efmls-configs.linters.solhint") -- solidity linter
	local sqlfluff_linter = require("efmls-configs.linters.sqlfluff")
	local sqlfluff_formatter = require("efmls-configs.formatters.sqlfluff")
	sqlfluff_linter.lintCommand = sqlfluff_linter.lintCommand:gsub(" %-%-dialect ansi", "")
	sqlfluff_formatter.formatCommand = 'sqlfluff format --nocolor --disable-progress-bar --stdin-filename "${INPUT}" -'
	sqlfluff_formatter.formatStdin = true

	local templ_format = {
		formatCommand = "templ fmt -", -- Runs 'templ fmt' command via stdin/stdout
		formatStdin = true,
	}

	vim.lsp.config("efm", {
		--		capabilities = capabilities,
		cmd = { "efm-langserver" },
		-- 🌟 CRITICAL: EFM won't start unless it finds one of these root files in your project directory
		root_markers = { ".git", "go.mod", "package.json" },

		filetypes = {
			--			"c",
			--			"cpp",
			"css",
			--			"docker",
			"go",
			"html",
			"javascript",
			"javascriptreact",
			"json",
			"jsonc",
			"lua",
			"markdown",
			--			"python",
			"sh",
			"sql",
			--			"solidity",
			--			"svelte",
			"templ",
			"typescript",
			"typescriptreact",
			--			"vue",
		},
		init_options = {
			documentFormatting = true,
			documentRangeFormatting = true,
			hover = true,
			documentSymbol = true,
			codeAction = true,
			completion = true,
		},
		settings = {
			languages = {
				--				c = { clangformat, cpplint },
				--				cpp = { clangformat, cpplint },
				css = { prettier },
				--				docker = { hadolint, prettier_d },
				go = { gofumpt, golangci_lint },
				html = { prettier },
				javascript = { eslint_d, prettier },
				javascriptreact = { eslint_d, prettier },
				json = { eslint_d, fixjson },
				jsonc = { eslint_d, fixjson },
				lua = { luacheck, stylua },
				markdown = { prettier },
				--				python = { flake8, black },
				sh = { shellcheck, shfmt },
				sql = { sqlfluff_linter, sqlfluff_formatter },
				--				solidity = { solhint, prettier_d },
				--				svelte = { eslint_d, prettier_d },
				templ = { templ_format },
				typescript = { eslint_d, prettier },
				typescriptreact = { eslint_d, prettier },
				--				vue = { eslint_d, prettier_d },
			},
		},
	})
	vim.lsp.enable("efm")
end
