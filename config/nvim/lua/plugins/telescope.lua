return {
  'nvim-telescope/telescope.nvim',
  version = '*',
  dependencies = {
    'nvim-lua/plenary.nvim',
    -- optional but recommended
    { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
  },
  config = function()
    local builtin = require('telescope.builtin')
    local actions = require("telescope.actions")
    local find_files = { hidden = true }
    if vim.fn.executable('rg') == 1 then
      find_files.find_command = function()
        return { 'rg', '--files', '--color', 'never', '--glob', '!.git' }
      end
    end

    require("telescope").setup{
      defaults = {
        mappings = {
          i = {
            ["<esc>"] = actions.close -- exit instead of going into normal mode
          },
        },
      },
      pickers = {
        find_files = find_files,
        live_grep = {
          additional_args = { '--hidden', '--glob', '!.git' },
        },
      },
    }
    require("telescope").load_extension("fzf")

    vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
    vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
    vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
    vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
    vim.keymap.set('n', '<leader>fc', builtin.current_buffer_fuzzy_find, { desc = 'Telescope fuzzy find in current buffer' })
  end
}
