-- GitHub's default themes use the same colours as Rex's Merino themes.
-- The theme has no auto mode, so follow 'background', which nvim sets from the terminal.
local function apply()
  local name = vim.o.background == "light" and "github_light_default" or "github_dark_default"
  if vim.g.colors_name ~= name then
    vim.cmd.colorscheme(name)
  end
end

return {
  {
    "projekt0n/github-nvim-theme",
    name = "github-theme",
    lazy = false,
    priority = 1000,
    config = function()
      -- No editor background of its own: the terminal's theme shows through.
      -- Quieter surfaces than the theme's own, one step off Merino's background.
      local function surfaces(bg, select, border)
        return {
          Pmenu = { bg = bg },
          PmenuSel = { bg = select },
          CursorLine = { bg = bg },
          StatusLine = { bg = "NONE", fg = "fg1" },
          TabLine = { bg = "NONE" },
          TabLineFill = { bg = "NONE" },
          WinSeparator = { fg = border },
          FloatBorder = { fg = border },
        }
      end
      require("github-theme").setup({
        options = { transparent = true },
        groups = {
          github_dark_default = surfaces("#161b22", "#1f2a3d", "#30363d"),
          github_light_default = surfaces("#f6f8fa", "#ddf4ff", "#d0d7de"),
        },
      })
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      -- Clear the middle of the status line; the mode and branch blocks keep their colour.
      opts.options.theme = function()
        local theme = vim.deepcopy(require("lualine.themes." .. vim.g.colors_name))
        for _, mode in pairs(theme) do
          if mode.c then
            mode.c.bg = "NONE"
          end
        end
        return theme
      end
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        apply()
        vim.api.nvim_create_autocmd("OptionSet", {
          group = vim.api.nvim_create_augroup("follow_background", { clear = true }),
          pattern = "background",
          nested = true,
          callback = apply,
        })
      end,
    },
  },
}
