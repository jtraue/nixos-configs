-- nix run nixpkgs#luau -- format_test.luau
local formatAge = require("./format")

assert(formatAge(-5) == "0h")
assert(formatAge(3599) == "0h")
assert(formatAge(3600) == "1h")
assert(formatAge(24 * 3600 - 1) == "23h")
assert(formatAge(24 * 3600) == "1d")
assert(formatAge(9 * 86400 + 5) == "9d")
print("ok")
