# Z252: `impasto` alone switches the desktop to Impasto (as `zaetherion` alone does to ZÆTHERION); with words it is
# Impasto's own tool (~/.local/bin/impasto), unchanged. Linked into ~/.config/fish/functions.
function impasto --wraps impasto --description "alone: switch to Impasto; with words: Impasto's own tool"
    if test (count $argv) -eq 0
        $HOME/src/zaetherion-shell/tools/frontend impasto
    else
        command impasto $argv
    end
end
