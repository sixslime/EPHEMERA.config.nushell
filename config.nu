# config.nu
#
# Installed by:
# version = "0.108.0"
#
# This file is used to override default Nushell settings, define
# (or import) custom commands, or run any other startup tasks.
# See https://www.nushell.sh/book/configuration.html
#
# Nushell sets "sensible defaults" for most configuration settings, 
# so your `config.nu` only needs to override these defaults if desired.
#
# You can open this file in your default editor using:
#     config nu
#
# You can also pretty-print and page through the documentation for configuration
# options using:
#     config nu --doc | nu-highlight | less -R

# remove welcome message:
$env.config.show_banner = false;

# compatibility:
$env.XDG_CACHE_HOME = ($nu.home-dir | path join ".cache")
$env.XDG_DATA_HOME = ($nu.home-dir | path join ".local" "share")
$env.EDITOR = 'code';

# path:
$env.path ++= [
    ~/Desktop/user_PATH,
];

# config:
$env.config.hooks.display_output = {
    if (term size).columns >= 100 {
        table -e
    } else if (term size).columns >= 80 {
        table -e -d 1
    } else {
        table
    }
}
$env.config.color_config.separator = "white";
$env.config.color_config.row_index = "white_bold";

# modules:
use universal/std *;
use zoxide_h *;
use dp;

# direnv:
$env.DIRENV_CONFIG = [$nu.home-dir, '.config', 'direnv'] | path join;
$env.config.hooks.env_change.PWD = $env.config.hooks.env_change.PWD?
| default []
| append {||
    if (which direnv | is-empty) { return }
    let changes = ^direnv export json | from json | default {} | transpose name value
    hide-env --ignore-errors ...($changes | where value == null | get name)
    $changes | where value != null | transpose -rd | default -e {} | load-env
};

source ./commands.nu

# end command:
h -a
