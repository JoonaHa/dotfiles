return {
    "nvim-tree/nvim-web-devicons",
    lazy = false,
    config = function ()
        local web_devicons = require('nvim-web-devicons')
        web_devicons.set_icon(
          {
            deb = { icon = "", name = "Deb" },
            lock = { icon = "", name = "Lock" },
            mp3 = { icon = "", name = "Mp3" },
            mp4 = { icon = "", name = "Mp4" },
            out = { icon = "", name = "Out" },
            ["robots.txt"] = { icon = "ﮧ", name = "Robots" },
            ttf = { icon = "", name = "TrueTypeFont" },
            rpm = { icon = "", name = "Rpm" },
            woff = { icon = "", name = "WebOpenFontFormat" },
            woff2 = { icon = "", name = "WebOpenFontFormat2" },
          }
        )

        -- dir.lua lists directories with a trailing "/"
        local function geticon(line)
            if line:sub(-1) == "/" then
                return " ", "Directory" -- same folder glyph oil.nvim uses
            end
            return web_devicons.get_icon(line, vim.fn.fnamemodify(line, ":e"), { default = true })
        end
        local getlinechunk = vim.func._memoize("concat", function(line)
            local icon, icon_hl = geticon(line)
            return { { icon, icon_hl }, { " " } }
        end)

        -- Inline virt_text is not drawn when set as ephemeral from a decoration
        -- provider (unlike the overlay/eol marks in :h dir-decorate), so set
        -- persistent extmarks each time dir.lua renders a listing (:h DirReadPost).
        local ns = vim.api.nvim_create_namespace("my.dir.icons")
        vim.api.nvim_create_autocmd("User", {
            pattern = "DirReadPost",
            group = vim.api.nvim_create_augroup("my.dir.icons", { clear = true }),
            callback = function(args)
                vim.api.nvim_buf_clear_namespace(args.buf, ns, 0, -1)
                for row, line in ipairs(vim.api.nvim_buf_get_lines(args.buf, 0, -1, true)) do
                    vim.api.nvim_buf_set_extmark(args.buf, ns, row - 1, 0, {
                        virt_text = getlinechunk(line),
                        virt_text_pos = "inline",
                    })
                end
            end,
        })
    end
}
