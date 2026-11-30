return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  build = ":TSUpdate",
  lazy = false, -- the main branch does not support lazy-loading
  config = function()
    local ts = require("nvim-treesitter")

    ts.install({
      "bash",
      "c",
      "c_sharp",
      "cpp",
      "css",
      "html",
      "javascript",
      "json",
      "lua",
      "markdown",
      "python",
      "rust",
      "typescript",
      "vim",
    })

    local available = {}
    for _, lang in ipairs(ts.get_available()) do
      available[lang] = true
    end

    local function enable(buf, lang)
      if not vim.api.nvim_buf_is_valid(buf) then
        return
      end
      if not pcall(vim.treesitter.start, buf) then
        return
      end
      -- only override indentexpr when there are treesitter indent rules for
      -- this language; otherwise keep the built-in indent/<ft>.vim (e.g. C#)
      local ok, query = pcall(vim.treesitter.query.get, lang, "indents")
      if ok and query then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter_setup", { clear = true }),
      callback = function(args)
        local buf = args.buf
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then
          return
        end

        if vim.treesitter.language.add(lang) then
          enable(buf, lang)
        elseif available[lang] then
          -- auto_install: fetch the missing parser, then enable it
          ts.install(lang):await(function(err)
            if not err then
              vim.schedule(function()
                enable(buf, lang)
              end)
            end
          end)
        end
      end,
    })
  end,
}
