#######################################################################################
# Colorize terminal
autoload -Uz colors
zmodload zsh/terminfo

if (( ${terminfo[colors]:-0} >= 8 )); then
    colors
fi

typeset -Ag FX FG BG

FX=(
    reset     $'%{\e[00m%}'
    bold      $'%{\e[01m%}' no-bold      $'%{\e[22m%}'
    italic    $'%{\e[03m%}' no-italic    $'%{\e[23m%}'
    underline $'%{\e[04m%}' no-underline $'%{\e[24m%}'
    blink     $'%{\e[05m%}' no-blink     $'%{\e[25m%}'
    reverse   $'%{\e[07m%}' no-reverse   $'%{\e[27m%}'
)

for code in {000..255}; do
    FG[$code]=$'%{\e[38;5;'"$code"$'m%}'
    BG[$code]=$'%{\e[48;5;'"$code"$'m%}'
done
unset code

ZSH_SPECTRUM_TEXT=${ZSH_SPECTRUM_TEXT:-Arma virumque cano Troiae qui primus ab oris}

# Show all 256 colors with color number
spectrum_ls() {
    emulate -L zsh
    local code
    for code in {000..255}; do
        print -P -- "${FG[$code]}$code: $ZSH_SPECTRUM_TEXT ${FX[reset]}"
    done
}

# Show all 256 colors where the background is set to specific color
spectrum_bls() {
    emulate -L zsh
    local code
    for code in {000..255}; do
        print -P -- "${BG[$code]}$code: $ZSH_SPECTRUM_TEXT ${FX[reset]}"
    done
}
