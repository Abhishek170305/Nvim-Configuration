-- Small shared helpers.
local M = {}

-- Files/folders that mark the root of a project.
M.root_markers = {
    ".git", "Makefile", "CMakeLists.txt", "go.mod", "Cargo.toml",
    "pyproject.toml", "package.json", "pom.xml", "build.gradle",
}

-- Project root of the current file (falls back to the current directory).
function M.root(buf)
    return vim.fs.root(buf or 0, M.root_markers) or vim.fn.getcwd()
end

return M
